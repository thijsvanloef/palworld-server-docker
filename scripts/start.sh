#!/bin/bash
# shellcheck source=scripts/helper_functions.sh
source "/home/steam/server/helper_functions.sh"
update_server_status "starting" 20

# shellcheck source=scripts/negative_delta_recovery.sh
source "/home/steam/server/negative_delta_recovery.sh"

if ! ValidateNegativeDeltaRecoverySetting; then
    LogError "PALWORLD_ALLOW_NEGATIVE_DELTA_TIME must be true or false."
    exit 1
fi

# Helper Functions for installation & updates
# shellcheck source=scripts/helper_install.sh
source "/home/steam/server/helper_install.sh"

LogAction "Checking Installation"

dirExists "/palworld" || exit
isWritable "/palworld" || exit
isExecutable "/palworld" || exit

cd /palworld || exit

# Get the architecture using dpkg
architecture=$(dpkg --print-architecture)
platform=$(ServerPlatform)
settings_file=$(PalworldSettingsFilePath)
settings_dir=$(dirname "${settings_file}")

LogInfo "Server platform is ${SERVER_PLATFORM:-Linux}"

clean_platform_linux() {
    LogInfo "Cleaning up linux platform files on /palworld"

    (cd /palworld && \
        rm -rf ./*.sh ./*.so Manifest_*_Linux.txt linux64 Engine steamapps && \
        cd Pal && \
            rm -rf .sentry-native Binaries/Linux Content Intermediate Plugins
    )
    sleep 1
}

clean_platform_windows() {
    LogInfo "Cleaning up windows platform files on /palworld"

    (cd /palworld && \
        rm -rf ./*.exe ./*.dll Manifest_*_Win64.txt _CommonRedist Engine steamapps && \
        cd Pal && \
            rm -rf .sentry-native Content Intermediate Plugins && \
            cd Binaries/Win64 && \
                rm -rf appcache config logs D3D12 steam_appid.txt ./*.exe boost_*.dll OpenImageDenoise.dll steam*.dll tbb*.dll tier*.dll vstdlib*.dll
    )
    sleep 1
}

migrate_GUS() {
    local -r windows_gus_file="/palworld/Pal/Saved/Config/WindowsServer/GameUserSettings.ini"
    local -r linux_gus_file="/palworld/Pal/Saved/Config/LinuxServer/GameUserSettings.ini"
    local new_gus_file old_gus_file new_platform old_platform
    if [ "${platform}" = "windows" ]; then
        new_gus_file="${windows_gus_file}"
        old_gus_file="${linux_gus_file}"
        new_platform="Windows"
        old_platform="Linux"
    else
        new_gus_file="${linux_gus_file}"
        old_gus_file="${windows_gus_file}"
        new_platform="Linux"
        old_platform="Windows"
    fi
    if [ -f "${old_gus_file}" ]; then
        LogWarn "Migrating GameUserSettings.ini from ${old_platform} to ${new_platform}"
        if [ -f "${new_gus_file}" ]; then
            local old_dedicated_server_name
            old_dedicated_server_name=$(grep -E 'DedicatedServerName=' "${old_gus_file}" | sed -E 's/.*DedicatedServerName=([0-9A-Z]+).*/\1/g')
            LogInfo "Preserving DedicatedServerName=${old_dedicated_server_name} in ${new_gus_file}"
            sed -i "s/DedicatedServerName=.*/DedicatedServerName=${old_dedicated_server_name}/g" "${new_gus_file}"
        else
            mkdir -p "$(dirname "${new_gus_file}")"
            cp -v "${old_gus_file}" "${new_gus_file}"
        fi
        [ -f "${old_gus_file}.bak" ] && rm -f "${old_gus_file}.bak"
        mv -vf "${old_gus_file}" "${old_gus_file}.bak"
    fi
}


if [ "${platform}" = "windows" ] && [ -f /palworld/PalServer.sh ] && [ ! -f /palworld/PalServer.exe ] ; then
    clean_platform_linux
    migrate_GUS
elif [ "${platform}" = "linux" ] && [ -f /palworld/PalServer.exe ] && [ ! -f /palworld/PalServer.sh ] ; then
    clean_platform_windows
    migrate_GUS
fi

ensure_windows_runtime() {
    if [ "${architecture}" != "amd64" ]; then
        LogError "SERVER_PLATFORM=Windows is supported only on amd64 hosts. Current architecture: ${architecture}."
        exit 1
    fi

    export WINEPREFIX="${WINEPREFIX:-/opt/wine}"
    export WINEARCH="${WINEARCH:-win64}"
    export WINEDEBUG="${WINEDEBUG:--all}"
    export WINEDLLOVERRIDES="${WINEDLLOVERRIDES:-"mscoree,mshtml=d;dwmapi,d3d9=n,b"}"
    export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/home/steam/.xdg-runtime}"

    # Ensure XDG_RUNTIME_DIR exists with proper permissions
    if [ ! -d "${XDG_RUNTIME_DIR}" ]; then
        mkdir -p "${XDG_RUNTIME_DIR}"
        chmod 700 "${XDG_RUNTIME_DIR}"
    fi

    if ! command -v wine > /dev/null 2>&1; then
        LogError "wine binary is not installed in this image. Rebuild image with Wine dependencies."
        exit 1
    fi

    # Wine prefix init and VCRT installation are delegated to update-wine-rt,
    # which handles Xvfb, wine group ownership, and the vcrun2022 marker.
    if [ ! -f "${WINEPREFIX}/.vcrun2022-installed" ]; then
        if command -v update-wine-rt > /dev/null 2>&1; then
            update-wine-rt
        else
            LogWarn "VCRT not installed and update-wine-rt not found. Server may not start correctly."
        fi
    fi
}

if [ "${platform}" = "windows" ] && [ "${architecture}" = "arm64" ]; then
    LogError "SERVER_PLATFORM=Windows is not supported on arm64. Use SERVER_PLATFORM=Linux on arm64 hosts."
    exit 1
fi

IsInstalled
ServerInstalled=$?
if [ "$ServerInstalled" == 1 ]; then
    LogInfo "Server installation not detected."
    LogAction "Starting Installation"
    InstallServer || exit 1
fi

# Always update on boot even if the server is installed, to prevent appmanifest issues
if [ "$ServerInstalled" == 0 ] && [ "${UPDATE_ON_BOOT,,}" == true ]; then
    if UpdateRequired; then
        rm /palworld/steamapps/appmanifest_2394010.acf
        InstallServer || exit 1
    fi
fi

#Validate Installation
server_binary="$(PalworldServerBinaryPath)"
if ! fileExists "${server_binary}"; then
    LogError "Server Not Installed Properly"
    exit 1
fi
update_server_status "starting" 50

STARTCOMMAND=("${server_binary}")
STARTCOMMAND_NOARGS=("${server_binary}")

if [ "${platform}" = "windows" ]; then
    ensure_windows_runtime
    STARTCOMMAND=("wine-run" "${STARTCOMMAND[@]}" "Pal")
    STARTCOMMAND_NOARGS=("wine-run" "/palworld/PalServer.exe")
fi

# Check if the architecture is arm64
if [ "${platform}" = "linux" ] && [ "$architecture" == "arm64" ]; then
    # create an arm64 version of ./PalServer.sh

    cp ./PalServer.sh ./PalServer-arm64.sh
    
    sed -i "s|\(\"\$UE_PROJECT_ROOT\/Pal\/Binaries\/Linux\/PalServer-Linux-Shipping\" Pal \"\$@\"\)|LD_LIBRARY_PATH=/home/steam/steamcmd/linux64:\$LD_LIBRARY_PATH /usr/local/bin/box64 \1|" ./PalServer-arm64.sh
    chmod +x ./PalServer-arm64.sh
    STARTCOMMAND=("./PalServer-arm64.sh")
    STARTCOMMAND_NOARGS=("./PalServer-arm64.sh")
fi

if [ "${platform}" = "linux" ]; then
    isReadable "${STARTCOMMAND[0]}" || exit
    if ! isExecutable "${STARTCOMMAND[0]}"; then
        LogWarn "Attempt to make \"${STARTCOMMAND[0]}\" executable"
        chmod +x "${STARTCOMMAND[0]}" || exit
        isExecutable "${STARTCOMMAND[0]}" || exit
    fi
fi

# Prepare Arguments
if [ -n "${PORT}" ]; then
    STARTCOMMAND+=("-port=${PORT}")
fi

if [ -n "${QUERY_PORT}" ]; then
    STARTCOMMAND+=("-queryport=${QUERY_PORT}")
fi

if [ "${COMMUNITY,,}" = true ]; then
    STARTCOMMAND+=("-publiclobby")
fi

if [ "${ENABLE_PERF_THREADING_ARGS,,}" = true ]; then
    STARTCOMMAND+=("-useperfthreads" "-NoAsyncLoadingThread" "-UseMultithreadForDS")
fi

if [ "${PALWORLD_ALLOW_NEGATIVE_DELTA_TIME,,}" = true ]; then
    STARTCOMMAND+=("-ini:Engine:[ConsoleVariables]:Pal.AllowNegativeDeltaTime=1")
fi

if [ -n "${WORKER_THREADS_SERVER}" ]; then
    STARTCOMMAND+=("-NumberOfWorkerThreadsServer=${WORKER_THREADS_SERVER}")
fi

# Backward compatibility (deprecated)
if [ "${MULTITHREADING,,}" = true ]; then
    LogWarn "MULTITHREADING is deprecated. Use ENABLE_PERF_THREADING_ARGS and WORKER_THREADS_SERVER instead."
    if [ "${ENABLE_PERF_THREADING_ARGS,,}" != true ]; then
        STARTCOMMAND+=("-useperfthreads" "-NoAsyncLoadingThread" "-UseMultithreadForDS")
    fi

    if [ -z "${WORKER_THREADS_SERVER}" ]; then
        STARTCOMMAND+=("-NumberOfWorkerThreadsServer=$(nproc --all)")
    fi
fi

if [ "${ENABLE_GAMEDATA_API,,}" = true ]; then
    STARTCOMMAND+=("-enable-gamedata-api")
fi

if [ "${NOSTEAM,,}" = true ]; then
    STARTCOMMAND+=("-nosteam")
fi

if ! isTrue "${MOD_ENABLED}"; then
    STARTCOMMAND+=("-NoMods")
fi

LogAction "Checking for available container updates"
container_version_check

if [ "${DISABLE_GENERATE_SETTINGS,,}" = true ]; then
  LogAction "GENERATING CONFIG"
  LogWarn "Env vars will not be applied due to DISABLE_GENERATE_SETTINGS being set to TRUE!"
  mkdir -p "${settings_dir}" || exit

  # shellcheck disable=SC2143
  if [ ! "$(grep -s '[^[:space:]]' "${settings_file}")" ]; then
      LogAction "GENERATING CONFIG"
      # SETUP_ONLY must not start the server, so skip the generation run and only
      # copy the default settings; the server writes its other ini files on its
      # first real start.
      if ! isTrue "${SETUP_ONLY}"; then
          # Server will generate all ini files after first run.
          timeout --preserve-status 15s "${STARTCOMMAND_NOARGS[@]}" 1> /dev/null

          # Wait for shutdown
          sleep 5
      fi
      cp /palworld/DefaultPalWorldSettings.ini "${settings_file}"
  fi

  if ini_admin_password="$(get_admin_password_from_settings)"; then
      if [ -z "${ADMIN_PASSWORD}" ]; then
          LogInfo "ADMIN_PASSWORD is not set, using AdminPassword from PalWorldSettings.ini to authenticate against the REST API"
      elif [ "${ADMIN_PASSWORD}" != "${ini_admin_password}" ]; then
          LogWarn "ADMIN_PASSWORD differs from AdminPassword in PalWorldSettings.ini, using the value from PalWorldSettings.ini to authenticate against the REST API"
      fi
  fi
  unset ini_admin_password
else
  LogAction "GENERATING CONFIG"
  LogInfo "Using Env vars to create PalWorldSettings.ini"
  /home/steam/server/compile-settings.sh || exit
fi

if [ "${DISABLE_GENERATE_ENGINE,,}" = false ]; then
    /home/steam/server/compile-engine.sh || exit
fi

if [ "${platform}" = "windows" ]; then
    if isTrue "${MOD_ENABLED}"; then
        if isTrue "${MOD_UPDATE_ON_BOOT}"; then
            LogAction "Update the Mods"
            mods-update || exit
            update_server_status "starting" 50
        fi
    else
        if [ -f "/palworld/Mods/.state.json" ]; then
            LogAction "Clean the Mods"
            mods-update clean|| exit
        fi
    fi
fi

if isTrue "${SETUP_ONLY}"; then
    LogSuccess "SETUP_ONLY is set: server files and config are ready, exiting without starting the server"
    exit 0
fi

LogAction "GENERATING CRONTAB"
truncate -s 0  "/home/steam/server/crontab"

if [ "${BACKUP_ENABLED,,}" = true ]; then
    LogInfo "BACKUP_ENABLED=${BACKUP_ENABLED,,}"
    LogInfo "Adding cronjob for auto backups"
    echo "$BACKUP_CRON_EXPRESSION bash /usr/local/bin/backup" >> "/home/steam/server/crontab"
    supercronic -quiet -test -no-reap "/home/steam/server/crontab" || exit
fi

if [ "${AUTO_UPDATE_ENABLED,,}" = true ] && [ "${UPDATE_ON_BOOT}" = true ]; then
    LogInfo "AUTO_UPDATE_ENABLED=${AUTO_UPDATE_ENABLED,,}"
    LogInfo "Adding cronjob for auto updating"
    echo "$AUTO_UPDATE_CRON_EXPRESSION bash /usr/local/bin/update" >> "/home/steam/server/crontab"
    supercronic -quiet -test -no-reap "/home/steam/server/crontab" || exit
fi

if [ "${AUTO_REBOOT_ENABLED,,}" = true ] && [ "${REST_API_ENABLED,,}" = true ]; then
    LogInfo "AUTO_REBOOT_ENABLED=${AUTO_REBOOT_ENABLED,,}"
    LogInfo "Adding cronjob for auto rebooting via REST API"
    echo "$AUTO_REBOOT_CRON_EXPRESSION bash /home/steam/server/auto_reboot.sh" >> "/home/steam/server/crontab"
    supercronic -quiet -test -no-reap "/home/steam/server/crontab" || exit
fi

if [ "${platform}" = "windows" ] && isTrue "${MOD_ENABLED}" && isTrue "${MOD_UPDATE_ON_BOOT}" && [ -n "${MOD_UPDATE_CRON_EXPRESSION:-}" ]; then
    LogInfo "MOD_UPDATE_CRON=${MOD_UPDATE_CRON_EXPRESSION}"
    LogInfo "Adding cronjob for workshop mod updates"
    echo "$MOD_UPDATE_CRON_EXPRESSION bash /home/steam/server/mods/update.sh" >> "/home/steam/server/crontab"
    supercronic -quiet -test -no-reap "/home/steam/server/crontab" || exit
fi

CRON_PID=""
if [ -s "/home/steam/server/crontab" ]; then
    supercronic -passthrough-logs -no-reap "/home/steam/server/crontab" &
    CRON_PID=$!
    LogInfo "Cronjobs started"
else
    LogInfo "No Cronjobs found"
fi

# Configure RCON settings.
# DEPRECATED: RCON will be removed in a future release.
# The password is written as a YAML single quoted scalar so that a backslash or a
# double quote in it does not get re-interpreted or break the file for rcon-cli
rcon_password="$(yaml_single_quoted "$(get_admin_password)")"
cat >/home/steam/server/rcon.yaml  <<EOL
default:
  address: "127.0.0.1:${RCON_PORT}"
  password: ${rcon_password}
EOL

CHILD_PIDS=()
if PlayerLogging_isEnabled; then
    if [ "$(id -u)" -eq 0 ]; then
        setpriv --reuid=steam --regid=steam --init-groups "${FORCE_CAPS[@]}" /home/steam/server/player_logging.sh &
    else
        /home/steam/server/player_logging.sh &
    fi
    CHILD_PIDS+=($!)
fi

if isTrue "${MOD_ENABLED}" && isTrue "${MOD_DEBUG}"; then
    if [[ "$(id -u)" -eq 0 ]]; then
        su steam -c /home/steam/server/mods/ue4ss_logging.sh &
    else
        /home/steam/server/mods/ue4ss_logging.sh &
    fi
    CHILD_PIDS+=($!)
fi

LogAction "Starting Server"
DiscordMessage "Start" "${DISCORD_PRE_START_MESSAGE}" "success" "${DISCORD_PRE_START_MESSAGE_ENABLED}" "${DISCORD_PRE_START_MESSAGE_URL}"

monitor_server_startup() {
    # Let any in-flight status update finish before the parent records stopping.
    trap 'exit 0' SIGTERM
    while true; do
        if [ "${REST_API_ENABLED,,}" = true ]; then
            if nc -z -w 1 127.0.0.1 "${REST_API_PORT}"; then
                update_server_status "starting" 90
                if curl --connect-timeout 1 --max-time 2 -fsS -o /dev/null \
                    -u "admin:${ADMIN_PASSWORD}" "http://127.0.0.1:${REST_API_PORT}/v1/api/info" 2>/dev/null; then
                    update_server_status "running" 100
                    break
                fi
            fi
        elif PalworldServerIsRunning; then
            update_server_status "starting" 90
            update_server_status "running" 100
            break
        fi
        sleep 0.5
    done
}

update_server_status "starting" 70
monitor_server_startup &
server_monitor_pid="$!"

echo "${STARTCOMMAND[*]}"
"${STARTCOMMAND[@]}"
kill -SIGTERM "${server_monitor_pid}" 2>/dev/null || true
wait "${server_monitor_pid}" 2>/dev/null || true
update_server_status "stopping" 100

LogAction "Ending Server"

if [ -n "$CRON_PID" ]; then
    LogInfo "Stopping cronjobs"
    kill -SIGTERM "$CRON_PID" 2>/dev/null
fi

if [ ${#CHILD_PIDS[@]} -ne 0 ]; then
    wait "${CHILD_PIDS[@]}"
fi

DiscordMessage "Stop" "${DISCORD_POST_SHUTDOWN_MESSAGE}" "failure" "${DISCORD_POST_SHUTDOWN_MESSAGE_ENABLED}" "${DISCORD_POST_SHUTDOWN_MESSAGE_URL}"
exit 0
