#!/bin/bash

#-------------------------------
# launch proxy
#-------------------------------
if isTrue "${COMMUNITY}" && isTrue "${AUTO_PAUSE_ENABLED}" && PlayerLogging_isEnabled; then
    LogAction "AUTO PAUSE with Community"

    CA_DIR="${DATA_DIR:-/palworld}/.mitmproxy"
    if [ ! -s "${CA_DIR}/mitmproxy-ca.pem" ]; then
        if [ "$(id -u)" -eq 0 ]; then
            setpriv --reuid=steam --regid=steam --init-groups -- install -d -m 700 "${CA_DIR}" ||
                { LogError "Failed to create community proxy CA directory"; exit 1; }
        else
            install -d -m 700 "${CA_DIR}" ||
                { LogError "Failed to create community proxy CA directory"; exit 1; }
        fi
        if [ "$(id -u)" -eq 0 ]; then
            setpriv --reuid=steam --regid=steam --init-groups -- sh -c '
                umask 077
                openssl req -x509 -newkey rsa:2048 -nodes -sha256 -days 825 \
                    -subj "/CN=palworld-local-ca" \
                    -addext "basicConstraints=critical,CA:TRUE" \
                    -addext "keyUsage=critical,keyCertSign" \
                    -keyout "$1/ca.key" -out "$1/ca.crt"
                cat "$1/ca.key" "$1/ca.crt" > "$1/mitmproxy-ca.pem"
                rm -f "$1/ca.key"
            ' sh "${CA_DIR}"
        else
            (
                umask 077
                openssl req -x509 -newkey rsa:2048 -nodes -sha256 -days 825 \
                    -subj "/CN=palworld-local-ca" \
                    -addext "basicConstraints=critical,CA:TRUE" \
                    -addext "keyUsage=critical,keyCertSign" \
                    -keyout "${CA_DIR}/ca.key" -out "${CA_DIR}/ca.crt"
                cat "${CA_DIR}/ca.key" "${CA_DIR}/ca.crt" > "${CA_DIR}/mitmproxy-ca.pem"
                rm -f "${CA_DIR}/ca.key"
            )
        fi
        if [ "$(id -u)" -eq 0 ]; then
            setpriv --reuid=steam --regid=steam --init-groups -- chmod 600 "${CA_DIR}/mitmproxy-ca.pem" "${CA_DIR}/ca.crt" ||
                { LogError "Failed to secure community proxy CA files"; exit 1; }
        else
            chmod 600 "${CA_DIR}/mitmproxy-ca.pem" "${CA_DIR}/ca.crt" ||
                { LogError "Failed to secure community proxy CA files"; exit 1; }
        fi
    fi

    if ! CA_CERT="$(
        if [ "$(id -u)" -eq 0 ]; then
            setpriv --reuid=steam --regid=steam --init-groups -- \
                openssl x509 -in "${CA_DIR}/mitmproxy-ca.pem" -outform PEM
        else
            openssl x509 -in "${CA_DIR}/mitmproxy-ca.pem" -outform PEM
        fi
    )"; then
        LogError "Failed to read community proxy CA certificate"
        exit 1
    fi
    CA_CERT_TMP="$(mktemp /usr/local/share/ca-certificates/.palworld-local.XXXXXX)" ||
        { LogError "Failed to stage community proxy CA certificate"; exit 1; }
    if ! printf '%s\n' "${CA_CERT}" > "${CA_CERT_TMP}" ||
        ! install -m 644 -o root -g root "${CA_CERT_TMP}" /usr/local/share/ca-certificates/palworld-local.crt; then
        rm -f "${CA_CERT_TMP}"
        LogError "Failed to install community proxy CA certificate"
        exit 1
    fi
    rm -f "${CA_CERT_TMP}"
    update-ca-certificates

    LogInfo "Launch proxy."
    MITMPROXY_LOG_DIR="/home/steam/server/autopause/community/logs"
    MITMPROXY_ADDONS_DIR="/home/steam/server/autopause/community/addons"
    IGNORE_HOSTS=".steamcmd.net,.discord.com,.github.com,.githubusercontent.com,.sentry.io,.steamstatic.com,.steampowered.com,.steamserver.net"
    MITMPROXY_OPTIONS=(
        "--set" "block_global=false"
        "--set" "confdir=${CA_DIR}"
        "-s" "${MITMPROXY_ADDONS_DIR}/PalCommCapture.py"
    )
    mkdir -p "${MITMPROXY_LOG_DIR}"
    if isTrue "${AUTO_PAUSE_DEBUG}"; then
        PYTHONUNBUFFERED=1 mitmweb --web-host 0.0.0.0 "${MITMPROXY_OPTIONS[@]}" &
        LogInfo "Web Interface URL: http://localhost:8081/"
    else
        mitmdump "${MITMPROXY_OPTIONS[@]}" > "${MITMPROXY_LOG_DIR}/mitmdump.log" &
    fi

    LogInfo "Wait until proxy is initialized..."
    while [ ! -d "${MITMPROXY_ADDONS_DIR}/__pycache__" ]; do
        sleep 0.5
    done
    LogInfo "Proxy initialized."
    if [ "$(id -u)" -eq 0 ]; then
        chown -R "${PUID}:${PGID}" "${MITMPROXY_LOG_DIR}"
        chown -R "${PUID}:${PGID}" "${MITMPROXY_ADDONS_DIR}/__pycache__"
    fi

    LogInfo "Using proxy now."
    export http_proxy="localhost:8080"
    export https_proxy="localhost:8080"
    export no_proxy="localhost,127.0.0.1,::1,192.168.0.0/16,172.16.0.0/12,10.0.0.0/8,.local,${IGNORE_HOSTS}"
fi
