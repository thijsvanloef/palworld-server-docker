#!/bin/bash

#-------------------------------
# APComm definitions
#-------------------------------

MITMPROXY_PID=""
MITMPROXY_CONF_DIR="${DATA_DIR:-/palworld}/.mitmproxy"
MITMPROXY_CERT_DIR="/palworld/Pal/Content/Certificates"

#-------------------------------
# APComm functions
#-------------------------------
APComm_installCA() {
    local ca_key="${MITMPROXY_CONF_DIR}/ca.key"
    local ca_cert="${MITMPROXY_CONF_DIR}/ca.crt"
    local ca_bundle="${MITMPROXY_CONF_DIR}/mitmproxy-ca.pem"
    local tmp

    if [ ! -s "${ca_bundle}" ]; then
        install -d -m 700 "${MITMPROXY_CONF_DIR}" ||
            { LogError "Failed to create community proxy CA directory"; return 1; }
        if ! (
            umask 077
            openssl req -x509 -newkey rsa:2048 -nodes -sha256 -days 825 \
                -subj "/CN=palworld-local-ca" \
                -addext "basicConstraints=critical,CA:TRUE" \
                -addext "keyUsage=critical,keyCertSign" \
                -keyout "${ca_key}" -out "${ca_cert}" &&
            cat "${ca_key}" "${ca_cert}" > "${ca_bundle}"
        ); then
            rm -f "${ca_key}" "${ca_cert}" "${ca_bundle}"
            LogError "Failed to generate community proxy CA"
            return 1
        fi
        rm -f "${ca_key}" ||
            { LogError "Failed to remove temporary community proxy CA key"; return 1; }
        chmod 600 "${ca_bundle}" "${ca_cert}" ||
            { LogError "Failed to secure community proxy CA files"; return 1; }
    fi

    mkdir -p "${MITMPROXY_CERT_DIR}" ||
        { LogError "Failed to create Palworld certificate directory"; return 1; }
    tmp="$(mktemp "${MITMPROXY_CERT_DIR}/.cacert.XXXXXX")" ||
        { LogError "Failed to stage community proxy CA certificate"; return 1; }
    if ! openssl x509 -in "${ca_bundle}" -outform PEM -out "${tmp}" ||
        ! chmod 644 "${tmp}" ||
        ! mv -fT "${tmp}" "${MITMPROXY_CERT_DIR}/cacert.pem"; then
        rm -f "${tmp}"
        LogError "Failed to install community proxy CA certificate"
        return 1
    fi
}

APComm_stopProxy() {
    local status=0
    if [ -n "${MITMPROXY_PID:-}" ]; then
        if kill -0 "${MITMPROXY_PID}" 2>/dev/null; then
            LogInfo "Stopping community proxy"
            if ! kill -SIGTERM "${MITMPROXY_PID}"; then
                LogError "Failed to stop community proxy"
                return 1
            fi
        fi
        wait "${MITMPROXY_PID}" || status=$?
        if [ "${status}" -ne 0 ] && [ "${status}" -ne 143 ]; then
            LogWarn "Community proxy exited with status ${status}"
        fi
        MITMPROXY_PID=""
    fi
}

APComm_startProxy() {
    if ! { isTrue "${COMMUNITY}" && isTrue "${AUTO_PAUSE_ENABLED}" && PlayerLogging_isEnabled; }; then
        return 0
    fi

    LogAction "AUTO PAUSE with Community"

    if [ "$(id -u)" -eq 0 ]; then
        LogError "Community proxy must run as a non-root user"
        return 1
    fi

    APComm_installCA || return 1

    LogInfo "Launch proxy."
    local -r MITMPROXY_LOG_DIR="/home/steam/server/autopause/community/logs"
    local -r MITMPROXY_ADDONS_DIR="/home/steam/server/autopause/community/addons"
    local -r IGNORE_HOSTS=".steamcmd.net,.discord.com,.github.com,.githubusercontent.com,.sentry.io,.steamstatic.com,.steampowered.com,.steamserver.net,steamconnecttest.com,api.epicgames.dev,b.palworldgame.com,telemetry.palworldgame.com"
    local -r MITMPROXY_OPTIONS=(
        "--set" "block_global=false"
        "--set" "confdir=${MITMPROXY_CONF_DIR}"
        "--allow-hosts" '^api\.palworldgame\.com:443$'
        "-s" "${MITMPROXY_ADDONS_DIR}/PalCommCapture.py"
    )
    mkdir -p "${MITMPROXY_LOG_DIR}" ||
        { LogError "Failed to create community proxy log directory"; return 1; }
    if isTrue "${AUTO_PAUSE_DEBUG}"; then
        PYTHONUNBUFFERED=1 mitmweb --web-host 0.0.0.0 "${MITMPROXY_OPTIONS[@]}" &
        LogInfo "Web Interface URL: http://localhost:8081/"
    else
        mitmdump "${MITMPROXY_OPTIONS[@]}" > "${MITMPROXY_LOG_DIR}/mitmdump.log" &
    fi

    MITMPROXY_PID=$!
    trap APComm_stopProxy EXIT
    LogInfo "Wait until proxy is initialized..."
    while [ ! -d "${MITMPROXY_ADDONS_DIR}/__pycache__" ]; do
        if ! kill -0 "${MITMPROXY_PID}" 2>/dev/null; then
            LogError "Community proxy exited before initialization"
            return 1
        fi
        sleep 0.5
    done
    LogInfo "Proxy initialized."

    LogInfo "Using proxy now."
    export http_proxy="localhost:8080"
    export https_proxy="localhost:8080"
    export no_proxy="localhost,127.0.0.1,::1,192.168.0.0/16,172.16.0.0/12,10.0.0.0/8,.local,${IGNORE_HOSTS}"
}

#-------------------------------
# launch proxy
#-------------------------------
APComm_startProxy || exit 1
