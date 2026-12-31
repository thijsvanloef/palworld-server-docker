#!/bin/bash
# This file contains functions which can be used in multiple scripts

# Backward compatibility: DEBUG is deprecated, use LOG_LEVEL instead.
if [ -n "${DEBUG}" ]; then
    echo "WARNING: DEBUG is deprecated and will be removed in a future release. Use LOG_LEVEL=DEBUG instead." >&2
    if [ -z "${LOG_LEVEL}" ] && [[ "${DEBUG,,}" =~ ^(true|on|1)$ ]]; then
        export LOG_LEVEL="DEBUG"
    fi
fi

# Enable shell tracing for all scripts that source this file when LOG_LEVEL=DEBUG.
# This can expose command arguments (including secrets) in logs.
if [ "${LOG_LEVEL^^}" = "DEBUG" ]; then
    set -x
fi

# Checks if a given path is a directory
# Returns 0 if the path is a directory
# Returns 1 if the path is not a directory or does not exists and produces an output message
dirExists() {
    local path="$1"
    local return_val=0
    if ! [ -d "${path}" ]; then
        LogError "${path} does not exist."
        return_val=1
    fi
    return "$return_val"
}

# Checks if a given path is a regular file
# Returns 0 if the path is a regular file
# Returns 1 if the path is not a regular file or does not exists and produces an output message
fileExists() {
    local path="$1"
    local return_val=0
    if ! [ -f "${path}" ]; then
        LogError "${path} does not exist."
        return_val=1
    fi
    return "$return_val"
}

# Checks if a given path exists and is readable
# Returns 0 if the path exists and is readable
# Returns 1 if the path is not readable or does not exists and produces an output message
isReadable() {
    local path="$1"
    local return_val=0
    if ! [ -r "${path}" ]; then
        LogError "${path} is not readable."
        return_val=1
    fi
    return "$return_val"
}

# Checks if a given path is writable
# Returns 0 if the path is writable
# Returns 1 if the path is not writable or does not exists and produces an output message
isWritable() {
    local path="$1"
    local return_val=0
    # Directories may be writable but not deletable causing -w to return false
    if [ -d "${path}" ]; then
        temp_file=$(mktemp -q -p "${path}")
        if [ -n "${temp_file}" ]; then
            rm -f "${temp_file}"
        else
            LogError "${path} is not writable."
            return_val=1
        fi
    # If it is a file it must be writable
    elif ! [ -w "${path}" ]; then
        LogError "${path} is not writable."
        return_val=1
    fi
    return "$return_val"
}

# Checks if a given path is executable
# Returns 0 if the path is executable
# Returns 1 if the path is not executable or does not exists and produces an output message
isExecutable() {
    local path="$1"
    local return_val=0
    if ! [ -x "${path}" ]; then
        LogError "${path} is not executable."
        return_val=1
    fi
    return "$return_val"
}

isTrue() {
    if [[ "${1,,}" =~ (true|on|1) ]]; then return 0; fi
    return 1
}

ServerPlatform() {
    local platform="${SERVER_PLATFORM:-Linux}"
    platform="${platform,,}"

    case "${platform}" in
        linux)
            echo "linux"
            ;;
        windows)
            echo "windows"
            ;;
        *)
            echo "linux"
            ;;
    esac
}

PalworldConfigSubdir() {
    local platform
    platform="$(ServerPlatform)"

    if [ "${platform}" = "windows" ]; then
        echo "WindowsServer"
        return 0
    fi

    echo "LinuxServer"
}

PalworldSettingsFilePath() {
    echo "/palworld/Pal/Saved/Config/$(PalworldConfigSubdir)/PalWorldSettings.ini"
}

PalworldEngineFilePath() {
    echo "/palworld/Pal/Saved/Config/$(PalworldConfigSubdir)/Engine.ini"
}

PalworldInstallMarkerPath() {
    local platform
    platform="$(ServerPlatform)"

    if [ "${platform}" = "windows" ]; then
        echo "/palworld/PalServer.exe"
        return 0
    fi

    echo "/palworld/PalServer.sh"
}

PalworldServerBinaryPath() {
    local platform
    platform="$(ServerPlatform)"

    if [ "${platform}" = "windows" ]; then
        echo "/palworld/Pal/Binaries/Win64/PalServer-Win64-Shipping-Cmd.exe"
        return 0
    fi

    echo "/palworld/PalServer.sh"
}

PalworldServerProcessMatch() {
    local platform
    platform="$(ServerPlatform)"

    if [ "${platform}" = "windows" ]; then
        printf '%s' '^Z:\\palworld\\Pal\\Binaries\\Win64\\PalServer-Win64-Shipping-Cmd\.exe'
        return 0
    fi

    echo "PalServer-Linux-Shipping"
}

PalworldServerPid() {
    pgrep -f "$(PalworldServerProcessMatch)"
}

PalworldServerIsRunning() {
    # Checks launcher is running, if the platform is windows.
    if [ "$(ServerPlatform)" = "windows" ]; then
        pgrep -f "wine-run" >/dev/null
        return $?
    fi
    if [ -n "$(PalworldServerPid)" ]; then
        return 0
    fi
    return 1
}

PalworldSteamPlatformType() {
    local platform
    platform="$(ServerPlatform)"

    if [ "${platform}" = "windows" ]; then
        echo "windows"
        return 0
    fi

    echo "linux"
}

PalworldDepotDownloaderOS() {
    PalworldSteamPlatformType
}

PalworldDepotId() {
    if [ -n "${PALWORLD_DEPOT_ID:-}" ]; then
        echo "${PALWORLD_DEPOT_ID}"
    elif [ "$(ServerPlatform)" = "windows" ]; then
        echo "2394011"
    else
        echo "2394012"
    fi
}

PlayerLogging_isEnabled() {
    isTrue "${ENABLE_PLAYER_LOGGING}" && [[ "${PLAYER_LOGGING_POLL_PERIOD}" =~ ^[0-9]+$ ]] && { isTrue "${REST_API_ENABLED}" || isTrue "${RCON_ENABLED}"; }
}

# Convert player list from JSON format
convert_JSON_to_CSV_players() {
    echo 'name,playeruid,platform_userid'
    echo -n "${1}" | \
        jq -r '.players[] | [ .name, .playerId, .userId ] | @csv' 2>/dev/null | \
        sed -re 's/"None"/"00000000000000000000000000000000"/' \
        -re 's/"//g'
}

# Lists players
# Outputs nothing if REST API or RCON is not enabled and returns 1
# Outputs player list if REST API or RCON is enabled and returns 0
get_players_list() {
    if autopause status '(paused|sleeping)' >/dev/null 2>&1; then
        echo ""
        return 0
    fi
    # Prefer REST API
    if isTrue "${REST_API_ENABLED}"; then
        convert_JSON_to_CSV_players "$(REST_API players)"
        return 0
    fi
    if isTrue "${RCON_ENABLED}"; then
        RCON "ShowPlayers"
        return 0
    fi
    return 1
}

# Checks how many players are currently connected
get_player_count() {
    local player_list
    if ! player_list=$(get_players_list); then
        return 1
    fi
    
    echo -n "${player_list}" | wc -l
    return 0
}

#
# Log Definitions
#
export LINE=$'\n'
export RESET=$'\033[0m'       # Text Reset
export WhiteText=$'\033[0;37m'        # White
export GrayText=$'\033[0;90m'            # Gray

# Bold
export RedBoldText=$'\033[1;31m'         # Red
export GreenBoldText=$'\033[1;32m'       # Green
export YellowBoldText=$'\033[1;33m'      # Yellow
export CyanBoldText=$'\033[1;36m'        # Cyan

PalServerLog_fifo="/home/steam/server/.palserver_log_fifo"

LogLevelToNumber() {
    local level="${1^^}"
    case "${level}" in
        DEBUG)
            echo 10
            ;;
        INFO|SUCCESS|ACTION)
            echo 20
            ;;
        WARN|WARNING)
            echo 30
            ;;
        ERROR)
            echo 40
            ;;
        OFF)
            echo 99
            ;;
        *)
            # Invalid levels fall back to INFO behavior.
            echo 20
            ;;
    esac
}

ShouldLogLevel() {
    local current_level="$1"
    local configured_level="${LOG_LEVEL:-INFO}"
    [ "$(LogLevelToNumber "${current_level}")" -ge "$(LogLevelToNumber "${configured_level}")" ]
}

LogDebug() {
    Log "$1" "$WhiteText" "DEBUG" && LogFlush
}
LogInfo() {
    Log "$1" "$WhiteText" "INFO"
}
LogWarn() {
    Log "$1" "$YellowBoldText" "WARN" && LogFlush
}
LogError() {
    Log "$1" "$RedBoldText" "ERROR" && LogFlush
}
LogSuccess() {
    Log "$1" "$GreenBoldText" "SUCCESS" && LogFlush
}
LogAction() {
    Log "****$1****" "$CyanBoldText" "ACTION" && LogFlush
}
LogProgress() {
    Log "--- $1 ---" "$GrayText" "PROGRESS"
}
LogFlush() {
    if [ -p "${PalServerLog_fifo}" ]; then
        if ! timeout 1s echo "LOG_FLUSH" > "${PalServerLog_fifo}"; then
            echo "WARNING: Failed to flush log to FIFO" >&2
        fi
    fi
}
Log() {
    local message="$1"
    local color="$2"
    local level="$3"
    if ! ShouldLogLevel "${level}"; then
        return 1
    fi

    local now timestamp
    now="$(date +"%s")"
    printf -v timestamp '%(%Y-%m-%d %H:%M:%S)T' "$now"
    local type="${LOG_FORMAT_TYPE,,}"
    local formatted_message=""

    # If LOG_FILTER_ENABLED is true AND LOG_FORMAT_TYPE is one of the structured types or explicit 'colored'/'plain',
    # output in the format that pal_logger.py expects for parsing ([time] [level] msg).
    if isTrue "${LOG_FILTER_ENABLED}" && [[ "${type}" =~ ^(json|logfmt|colored|plain)$ ]]; then
        formatted_message=$(printf '%s' "[${timestamp}] [${level^^}] ${color}${message}${RESET}")
    else
        # Otherwise (filter disabled OR type is default/empty/unknown), use the simple colored format.
        # This preserves the original behavior for users who haven't opted into the new logging system.
        formatted_message=$(printf '%s' "${color}${message}${RESET}")
    fi

    if [ -p "${PalServerLog_fifo}" ]; then
        if ! timeout 1s echo "LOG:${formatted_message}" > "${PalServerLog_fifo}"; then
            echo "${formatted_message}"
        fi
    else
        echo "${formatted_message}"
    fi
}

# Send Discord Message
# Level is optional variable defaulting to info
DiscordMessage() {
  local title="$1"
  local message="$2"
  local level="$3"
  local enabled="$4"
  local webhook_url="$5"
  if [ -z "$level" ]; then
    level="info"
  fi
  if [ -n "${DISCORD_WEBHOOK_URL}" ]; then
    /home/steam/server/discord.sh "$title" "$message" "$level" "$enabled" "$webhook_url" &
  fi
}

# Reads AdminPassword from the given settings file, defaulting to PalWorldSettings.ini
# Only the quoted form written by the server and by compile-settings.sh is matched
# Returns 0 and prints the password if one is set
# Returns 1 if the file is unreadable or holds no AdminPassword
get_admin_password_from_settings() {
    local -r config_file="${1:-$(PalworldSettingsFilePath)}"
    local -r pattern='AdminPassword[[:space:]]*=[[:space:]]*"([^"]*)"'
    local line password=""

    if [ ! -r "${config_file}" ]; then
        return 1
    fi

    # Commented out lines are skipped and the last value wins, so a file that keeps
    # an old or empty AdminPassword above the live one still resolves correctly
    while IFS= read -r line; do
        line="${line//$'\r'/}"
        if [[ "${line}" =~ ^[[:space:]]*[\;#] ]]; then
            continue
        fi
        if [[ "${line}" =~ $pattern ]] && [ -n "${BASH_REMATCH[1]}" ]; then
            password="${BASH_REMATCH[1]}"
        fi
    done < "${config_file}"

    if [ -n "${password}" ]; then
        printf '%s' "${password}"
        return 0
    fi

    return 1
}

# Returns the password used to authenticate against the server's own REST API
# With DISABLE_GENERATE_SETTINGS=true env vars are not applied and the .ini is what the
# server authenticates against, so its AdminPassword wins and ADMIN_PASSWORD is only a
# fallback for an .ini that holds none
# Otherwise the .ini is generated from ADMIN_PASSWORD, so ADMIN_PASSWORD wins and the
# .ini is only read when ADMIN_PASSWORD is unset
# Takes an optional settings file path, only used by the tests
# shellcheck disable=SC2120
get_admin_password() {
    if [ "${DISABLE_GENERATE_SETTINGS,,}" = true ] && get_admin_password_from_settings "$@"; then
        return 0
    fi

    if [ -n "${ADMIN_PASSWORD:-}" ]; then
        printf '%s' "${ADMIN_PASSWORD}"
        return 0
    fi

    get_admin_password_from_settings "$@"
}

# Renders the given value as a YAML single quoted scalar
# Single quoted scalars process no escape sequences, only a literal quote is doubled,
# so a password holding a backslash or a double quote survives unchanged
yaml_single_quoted() {
    printf "'%s'" "${1//\'/\'\'}"
}

# REST API Call
# Usage: REST_API [--no-proxy|--only-if-cached] <api> [data]
REST_API() {
    local no_proxy=false
    local -a common_opts=("--connect-timeout" "5" "-m" "35" "-sfL")
    while [[ $# -gt 0 ]] && { [[ -z "$1" ]] || [[ "$1" =~ ^- ]]; }; do
        if [ "$1" = "--no-proxy" ]; then
            no_proxy=true
        elif [ "$1" = "--only-if-cached" ]; then
            common_opts+=("-H" "Cache-Control: only-if-cached")
        fi
        shift
    done
    local -r api="${1}"
    local -r data="${2:-}"
    local port="${REST_API_PORT}"
    local request_path="/v1/api/${api}"
    [[ "${api}" =~ ^/ ]] && request_path="${api}"
    local skip_resume=false
    if isTrue "${API_PROXY_ENABLED:-false}" && ! isTrue "${no_proxy}"; then
        local -r cached_api="players|game-data|metrics|info|settings|save"
        [[ "${api}" =~ ${cached_api} ]] && skip_resume=true
        port="${API_PROXY_PORT}"
    fi
    if [[ "${skip_resume}" != true ]]; then
        autopause resume "REST_API ${api}" > /dev/null
    fi
    local -r url="http://127.0.0.1:${port}${request_path}"
    local -r userpass="admin:${ADMIN_PASSWORD}"
    local -r post_api="save|stop"
    local -r down_api="shutdown|stop"
    local -i result=0
    local output error_message
    if [ "${data}" = "" ] && [[ ! ${api} =~ ${post_api} ]]; then
        output=$(curl "${common_opts[@]}" -X GET  "${url}" -u "${userpass}" -H "Accept: application/json")
        result=$?
    else
        output=$(curl "${common_opts[@]}" -X POST "${url}" -u "${userpass}" --json "${data}")
        result=$?
    fi
    if [ "${result}" -ne 0 ]; then
        error_message="$(curl --manual | sed -n '/^EXIT CODES$/,/^    XX$/p' | sed -nE "/^    ${result}\$/,/^    [0-9X]+\$/{s/^\\t+//p}" | tr '\n' ' ')"
        if [ -z "${error_message}" ]; then
            error_message="Unknown error (curl exit code ${result})"
        fi
        LogError "REST_API ${api} failed: ${error_message}"
    else
        if [[ ${api} =~ ${down_api} ]]; then
            autopause stop > /dev/null
            update_server_status "stopping" 10
        fi
        printf '%s' "${output}"
    fi
    return ${result}
}

# RCON Call
RCON() {
  local args="$1"
  LogWarn "RCON IS DEPRECATED AND WILL BE REMOVED IN A FUTURE RELEASE. PLEASE USE THE REST API INSTEAD."
  rcon-cli -c /home/steam/server/rcon.yaml "$args"
}

# Given a message this will broadcast in game
# Since RCON does not support spaces this will replace all spaces with underscores
# Returns 0 on success
# Returns 1 if not able to broadcast
broadcast_command() {
    local return_val=0
    if isTrue "${REST_API_ENABLED}"; then
        local json="{\"message\":\"${1}\"}" result
        result="$(REST_API announce "${json}")"
        if [ ! "${result}" = "OK" ]; then
            return_val=1
        fi
        return "$return_val"
    fi
    # Replaces spaces with underscore
    local message="${1// /_}"
    if [[ $message = *[![:ascii:]]* ]]; then
        LogWarn "Unable to broadcast since the message contains non-ascii characters: \"${message}\""
        return_val=1
    elif ! RCON "broadcast ${message}" > /dev/null; then
        return_val=1
    fi
    return "$return_val"
}

# Saves the server
# options: [--no-proxy]
# Returns 0 if it saves
# Returns 1 if it is not able to save
save_server() {
    if autopause status '(paused|sleeping)' >/dev/null 2>&1; then
        LogInfo "Server is paused; skipping save (world already saved before pause)."
        return 0
    fi
    local return_val=0
    local opt="$1"
    if [[ ! "${opt}" =~ ^- ]]; then
        opt=""
    fi
    if ! REST_API "${opt}" save; then
        return_val=1
    fi
    return "$return_val"
}

# Saves then shutdowns the server
# Returns 0 if it is shutdown
# Returns 1 if it is not able to be shutdown
shutdown_server() {
    local return_val=0
    # Do not shutdown if not able to save
    if save_server --no-proxy; then
        if rest-cli --no-proxy shutdown 1 "Shutting down"; then
            update_server_status "stopping" 10
            # for windows
            for ((i = 0; i < 30; i++)); do
                if ! PalworldServerPid > /dev/null; then
                    break
                fi
                sleep 1s
            done
            if PalworldServerPid > /dev/null; then
                LogWarn "Forcing shutdown"
                kill -KILL "$(PalworldServerPid)" > /dev/null 2>&1
                return_val=1
            fi
        else
            return_val=1
        fi
    else
        return_val=1
    fi
    return "$return_val"
}

# Given an amount of time in minutes and a message prefix
# Will skip countdown if no players are in the server, Will only check the mtime if there are players in the server
# Returns 0 on success
# Returns 1 if mtime is empty
# Returns 2 if mtime is not an integer
countdown_message() {
    local mtime="$1"
    local message_prefix="$2"
    local return_val=0

    # Only do countdown if there are players
    if [ "$(get_player_count)" -gt 0 ]; then
        if [[ "${mtime}" =~ ^[0-9]+$ ]]; then
            autopause stop "countdown_message"
            for ((i = "${mtime}" ; i > 0 ; i--)); do
                case "$i" in
                    1 ) 
                        broadcast_command "${message_prefix} in ${i} minute"
                        sleep 30s
                        broadcast_command "${message_prefix} in 30 seconds"
                        sleep 20s
                        broadcast_command "${message_prefix} in 10 seconds"
                        sleep 10s
                        ;;
                    2 )
                        ;&
                    3 )
                        ;&
                    10 )
                        ;&
                    15 )
                        ;&
                    "$mtime" )
                        broadcast_command "${message_prefix} in ${i} minutes"
                        ;&
                    * ) 
                        sleep 1m
                        # Checking for players every minute
                        # Checking after sleep since it is ran in the beginning of the function
                        if [ "$(get_player_count)" -eq 0 ]; then
                            break
                        fi
                        ;;
                esac
            done
        # If there are players but mtime is empty
        elif [ -z "${mtime}" ]; then
            return_val=1
        # If there are players but mtime is not an integer
        else
            return_val=2
        fi
    fi
    return "$return_val"
}

container_version_check() {
    local current_version
    local latest_version

    current_version=$(cat /home/steam/server/GIT_VERSION_TAG)
    latest_version=$(get_latest_version)

    if [ "${current_version}" != "${latest_version}" ]; then
        LogWarn "New version available: ${latest_version}"
        LogWarn "Learn how to update the container: https://palworld-server-docker.loef.dev/guides/update-the-container"
    else
        LogSuccess "The container is up to date!"

    fi
}
# Get latest release version from thijsvanloef/palworld-server-docker repository
# Returns the latest release version
get_latest_version() {
    local latest_version

    latest_version=$(curl https://api.github.com/repos/thijsvanloef/palworld-server-docker/releases/latest -s | jq .name -r)

    echo "$latest_version"
}

# Update server container status
update_server_status() {
    local status="$1"
    local progress="$2"
    local status_file="/palworld/.status"
    local temp_file

    case "${status}" in
        starting|updating|running|stopping|stopped|paused) ;;
        *)
            LogError "Invalid server status: ${status}"
            return 1
            ;;
    esac
    if ! [[ "${progress}" =~ ^[0-9]{1,3}$ ]] || (( 10#${progress} > 100 )); then
        LogError "Invalid server status progress: ${progress}"
        return 1
    fi
    progress=$((10#${progress}))

    if ! temp_file="$(mktemp "/palworld/.status.XXXXXX")"; then
        LogError "Failed to create temporary server status file."
        return 1
    fi
    if ! printf '{"status":"%s","progress":%s}\n' "${status}" "${progress}" > "${temp_file}"; then
        rm -f "${temp_file}"
        LogError "Failed to write temporary server status file."
        return 1
    fi
    if [[ "$(id -u)" -eq 0 ]] && ! chown steam:steam "${temp_file}"; then
        rm -f "${temp_file}"
        LogError "Failed to set temporary server status file owner to steam:steam."
        return 1
    fi
    if ! mv -f "${temp_file}" "${status_file}"; then
        rm -f "${temp_file}"
        LogError "Failed to atomically update ${status_file}."
        return 1
    fi
    [ "${LOG_LEVEL^^}" = "DEBUG" ] && LogProgress "${status} / ${progress}%"
    return 0
}
