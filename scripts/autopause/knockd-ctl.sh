#!/bin/bash
# shellcheck source=scripts/helper_functions.sh
source "/home/steam/server/helper_functions.sh"

# shellcheck source=scripts/autopause/functions.sh
source "/home/steam/server/autopause/functions.sh"

basedir="/home/steam/server/autopause"
Knockd_baseConfig="${basedir}/knockd"
Nflog_pidFile="${basedir}/.nflog.pid"
Nflog_logFile="${basedir}/.nflog.log"
Nflog_stateFile="${basedir}/.nflog.state"
Nflog_chainBase="${AUTO_PAUSE_NFLOG_CHAIN_BASE:-PalServer_AutoPause_Nflog}"
Nflog_groupStart="${AUTO_PAUSE_NFLOG_GROUP:-100}"
Nflog_groupEnd="${AUTO_PAUSE_NFLOG_GROUP_MAX:-199}"
Nflog_chainName=""
Nflog_group=""

# AUTO_PAUSE_KNOCKD_IF configuration:
#   - "any" (default): Listen on all interfaces
#   - "auto" (deprecated): Treated as "any"
#   - Explicit list: Space-separated interface names (e.g., "eth0 lo wlan0")
# This is necessary when the container shares the host's network namespace
# (docker run --network=host or compose.yaml network_mode: host) where interface
# names may change dynamically depending on host OS and network configuration.
Knockd_interfaces="${AUTO_PAUSE_KNOCKD_IF:-any}"
Nflog_interfaces=(any)  # NFLOG backend always uses "any" to match all incoming packets via iptables rules.

declare -a Knockd_resolvedInterfaces=()
declare -r AP_monitor_backend_file="/home/steam/server/autopause/.monitor-backend"

# Add an interface to the Knockd_resolvedInterfaces array if it exists and is not already present.
# Validates interface exists via /sys/class/net and prevents duplicates.
Knockd_appendInterface() {
    local iface="${1}" existing

    [ -z "${iface}" ] && return
    
    # Verify interface exists in sysfs
    if [ ! -d "/sys/class/net/${iface}" ]; then
        APLog_warn "Interface '${iface}' does not exist."
        return
    fi

    # Check for duplicates
    for existing in "${Knockd_resolvedInterfaces[@]}"; do
        [ "${existing}" = "${iface}" ] && return
    done

    Knockd_resolvedInterfaces+=("${iface}")
}

Knockd_resolveInterfaces() {
    local iface

    Knockd_resolvedInterfaces=()
    if [[ "${Knockd_interfaces}" =~ (^|[[:space:]])any($|[[:space:]]) ]]; then
        Knockd_resolvedInterfaces=("any")
    elif [[ "${Knockd_interfaces}" =~ (^|[[:space:]])auto($|[[:space:]]) ]]; then
        APLog_warn "AUTO_PAUSE_KNOCKD_IF=auto is deprecated, treated as 'any'."
        Knockd_resolvedInterfaces=("any")
    elif [ -n "${Knockd_interfaces}" ]; then
        # Explicit interface specification mode: parse space-separated list
        for iface in ${Knockd_interfaces}; do
            Knockd_appendInterface "${iface}"
        done
    fi
}

# ============================================================================
# NFLOG Backend Functions
# ============================================================================

Nflog_waitTcpdumpExit() {
    local -i i=0
    while pgrep -f "tcpdump -n -l -i nflog:${Nflog_group}" >/dev/null 2>&1; do
        ((i++))
        if [ "${i}" -ge 30 ]; then
            return 1
        fi
        sleep 0.1
    done
    return 0
}

Nflog_killTcpdump() {
    # Ensure stale NFLOG tcpdump instances do not keep the group bound.
    pkill -TERM -f "tcpdump -n -l -i nflog:${Nflog_group}" 2>/dev/null || true
    Nflog_waitTcpdumpExit || pkill -KILL -f "tcpdump -n -l -i nflog:${Nflog_group}" 2>/dev/null || true
}

Nflog_loadState() {
    if [ ! -r "${Nflog_stateFile}" ]; then
        return 1
    fi

    # shellcheck disable=SC1090
    . "${Nflog_stateFile}"
    if [ -z "${Nflog_chainName:-}" ] || [ -z "${Nflog_group:-}" ]; then
        return 1
    fi
    return 0
}

Nflog_saveState() {
    cat > "${Nflog_stateFile}" << EOF
Nflog_chainName='${Nflog_chainName}'
Nflog_group='${Nflog_group}'
EOF
}

Nflog_setupRules() {
    local iface

    iptables -F "${Nflog_chainName}" || return 1

    iptables -A "${Nflog_chainName}" -p udp --dport "${PORT:-8211}" -j NFLOG --nflog-group "${Nflog_group}" --nflog-prefix "LOGIN" || return 1
    iptables -A "${Nflog_chainName}" -p tcp --dport "${RCON_PORT:-25575}" -j NFLOG --nflog-group "${Nflog_group}" --nflog-prefix "RCON" || return 1
    iptables -A "${Nflog_chainName}" -p tcp --dport "${REST_API_PORT:-8212}" -j NFLOG --nflog-group "${Nflog_group}" --nflog-prefix "REST_API" || return 1

    for iface in "${Nflog_interfaces[@]}"; do
        if [ "${iface}" = "any" ]; then
            iptables -C INPUT -j "${Nflog_chainName}" 2>/dev/null || iptables -I INPUT 1 -j "${Nflog_chainName}" || return 1
        else
            iptables -C INPUT -i "${iface}" -j "${Nflog_chainName}" 2>/dev/null || iptables -I INPUT 1 -i "${iface}" -j "${Nflog_chainName}" || return 1
        fi
    done
}

Nflog_teardownRules() {
    local iface

    for iface in "${Nflog_interfaces[@]}"; do
        if [ "${iface}" = "any" ]; then
            while iptables -C INPUT -j "${Nflog_chainName}" 2>/dev/null; do
                iptables -D INPUT -j "${Nflog_chainName}"
            done
        else
            while iptables -C INPUT -i "${iface}" -j "${Nflog_chainName}" 2>/dev/null; do
                iptables -D INPUT -i "${iface}" -j "${Nflog_chainName}"
            done
        fi
    done

    iptables -F "${Nflog_chainName}" 2>/dev/null || true
    iptables -X "${Nflog_chainName}" 2>/dev/null || true
}

Nflog_startMonitor() {
    local detected="false" line ip

    tcpdump -n -l -i "nflog:${Nflog_group}" 2>&1 | while read -r line; do
        printf '%s\n' "${line}" >> "${Nflog_logFile}"
        if isTrue "${AUTO_PAUSE_DEBUG:-false}"; then
            APLog "nflog: ${line}"
        fi

        if [ "${detected}" = "false" ]; then
            if [[ "${line}" =~ \>\ [0-9]+\.[0-9]+\.[0-9]+\.[0-9]+\.${PORT:-8211}:.*UDP ]]; then
                ip=$(echo "${line}" | awk '{print $3}' | cut -d. -f1-4)
                autopause resume "LOGIN from ${ip} on any"
                detected="true"
            fi
            if [[ "${line}" =~ \>\ [0-9]+\.[0-9]+\.[0-9]+\.[0-9]+\.${RCON_PORT:-25575}: ]]; then
                ip=$(echo "${line}" | awk '{print $3}' | cut -d. -f1-4)
                autopause resume "RCON from ${ip} on any"
                detected="true"
            fi
            if [[ "${line}" =~ \>\ ([0-9]+\.[0-9]+\.[0-9]+\.[0-9]+|::1)\.${REST_API_PORT:-8212}: ]]; then
                ip=$(echo "${line}" | awk '{print $3}' | cut -d. -f1-4)
                autopause resume "REST_API from ${ip} on any"
                detected="true"
            fi
        fi
    done
}

Nflog_startBackend() {
    local candidate monitorPid

    if isTrue "${AUTO_PAUSE_DEBUG:-false}"; then
        APLog "NFLOG backend listening on all interfaces (kernel socket mode)"
    fi

    if [ -f "${Nflog_pidFile}" ] && kill -0 "$(cat "${Nflog_pidFile}")" 2>/dev/null; then
        APLog_warn "NFLOG monitor already running (PID:$(cat "${Nflog_pidFile}"))"
        return 0
    fi

    if ! command -v iptables > /dev/null 2>&1; then
        APLog_warn "NFLOG backend requires iptables."
        return 1
    fi
    if ! command -v tcpdump > /dev/null 2>&1; then
        APLog_warn "NFLOG backend requires tcpdump."
        return 1
    fi

    if ! [[ "${Nflog_groupStart}" =~ ^[0-9]+$ ]] || ! [[ "${Nflog_groupEnd}" =~ ^[0-9]+$ ]] || [ "${Nflog_groupStart}" -gt "${Nflog_groupEnd}" ]; then
        APLog_warn "Invalid NFLOG range: start=${Nflog_groupStart}, max=${Nflog_groupEnd}"
        return 1
    fi

    rm -f "${Nflog_stateFile}"

    for candidate in $(seq "${Nflog_groupStart}" "${Nflog_groupEnd}"); do
        Nflog_group="${candidate}"
        Nflog_chainName="${Nflog_chainBase}${candidate}"

        # Atomic collision check: only winner can create this chain.
        if ! iptables -N "${Nflog_chainName}" 2>/dev/null; then
            continue
        fi

        : > "${Nflog_logFile}"
        Nflog_setupRules || {
            Nflog_teardownRules
            continue
        }

        Nflog_startMonitor &
        monitorPid="$!"

        # If tcpdump cannot bind NFLOG group, it exits immediately.
        sleep 0.2
        if kill -0 "${monitorPid}" 2>/dev/null; then
            if ! echo "${monitorPid}" > "${Nflog_pidFile}" || ! Nflog_saveState; then
                APLog_warn "Failed to save NFLOG monitor state."
                pkill -TERM -P "${monitorPid}" 2>/dev/null || true
                kill -TERM "${monitorPid}" 2>/dev/null || true
                Nflog_teardownRules
                rm -f "${Nflog_pidFile}" "${Nflog_stateFile}" "${Nflog_logFile}"
                return 1
            fi
            APLog_debug "Start NFLOG monitor (PID:${monitorPid}, chain:${Nflog_chainName}, group:${Nflog_group})"
            return 0
        fi

        if [ -s "${Nflog_logFile}" ]; then
            APLog_warn "NFLOG monitor failed on chain=${Nflog_chainName}, group=${Nflog_group}: $(tail -n 1 "${Nflog_logFile}")"
            # Permission/capability problems are not solved by trying another number.
            if grep -qiE "operation not permitted|permission denied" "${Nflog_logFile}"; then
                Nflog_teardownRules
                return 1
            fi
        else
            APLog_warn "NFLOG monitor failed on chain=${Nflog_chainName}, group=${Nflog_group}. Trying next candidate."
        fi
        Nflog_teardownRules
    done

    APLog_warn "No available NFLOG chain/group candidates in range ${Nflog_groupStart}-${Nflog_groupEnd}."
    return 1
}

Nflog_stopBackend() {
    local pid

    # Restore the runtime-selected chain/group if available.
    Nflog_loadState || {
        Nflog_group="${Nflog_groupStart}"
        Nflog_chainName="${Nflog_chainBase}${Nflog_groupStart}"
    }

    if [ -f "${Nflog_pidFile}" ]; then
        pid="$(cat "${Nflog_pidFile}")"
        # Kill children before the parent: once the pipe wrapper (pid) exits,
        # its children (tcpdump and the "while read" loop) are reparented to
        # init and "pkill -P" can no longer find them by that PPID.
        pkill -TERM -P "${pid}" 2>/dev/null || true
        kill -TERM "${pid}" 2>/dev/null || true
        rm -f "${Nflog_pidFile}"
    fi
    Nflog_killTcpdump
    rm -f "${Nflog_logFile}"
    Nflog_teardownRules
    rm -f "${Nflog_stateFile}"

    APLog_debug "Stop NFLOG monitor (PID:${pid:-unknown}, chain:${Nflog_chainName}, group:${Nflog_group})"
    return 0
}

# ============================================================================
# Knockd Backend Functions
# ============================================================================

Knockd_startBackend() {
    local iface config pidFile attempt
    local -a knockdArgs
    # Verify knockd is available and has NET_RAW capability
    if ! command -v knockd > /dev/null 2>&1; then
        APLog_warn "knockd backend requires knockd binary (not found)."
        return 1
    fi

    if ! knockd --version > /dev/null 2>&1; then
        APLog_warn "knockd backend requires NET_RAW capability. e.g) podman run --cap-add=NET_RAW ..."
        return 1
    fi

    Knockd_resolveInterfaces
    if [ "${#Knockd_resolvedInterfaces[@]}" -eq 0 ]; then
        APLog_warn "AUTO_PAUSE_KNOCKD_IF=${Knockd_interfaces} did not resolve any usable interfaces."
        return 1
    fi
    knockdArgs=(-d)
    if isTrue "${AUTO_PAUSE_DEBUG:-false}"; then
        APLog "AUTO_PAUSE_KNOCKD_IF=\"${Knockd_interfaces}\" resolved to: \"${Knockd_resolvedInterfaces[*]}\""
        knockdArgs+=(-D -v)
    fi
    # Start knockd for each resolved interface with separate process/PID file
    # This allows listening on multiple interfaces simultaneously
    for iface in "${Knockd_resolvedInterfaces[@]}"; do
        config="${Knockd_baseConfig}-${iface}.cfg"
        if ! cat - << EOF > "${config}"
[options]
 logfile = /dev/null
[resume-by-player]
 sequence = ${PORT:-8211}:udp
 seq_cooldown = 5
 command = autopause resume "LOGIN from %IP% on ${iface}"
[resume-by-rcon]
 sequence = ${RCON_PORT:-25575}
 seq_timeout = 1
 command = autopause resume "RCON from %IP% on ${iface}"
 tcpflags = syn
[resume-by-rest]
 sequence = ${REST_API_PORT:-8212}
 seq_timeout = 1
 command = autopause resume "REST_API from %IP% on ${iface}"
 tcpflags = syn
EOF
        then
            APLog_warn "Failed to write knockd configuration for ${iface}."
            Knockd_stopBackend
            return 1
        fi
        pidFile="${basedir}/.knockd-${iface}.pid"
        rm -f "${pidFile}"
        if ! knockd "${knockdArgs[@]}" -i "${iface}" -p "${pidFile}" -c "${config}"; then
            APLog_warn "Failed to start knockd on ${iface}."
            Knockd_stopBackend
            return 1
        fi
        attempt=0
        while [ ! -s "${pidFile}" ] && [ "${attempt}" -lt 20 ]; do
            sleep 0.05
            ((attempt+=1))
        done
        if [ ! -s "${pidFile}" ] || ! kill -0 "$(cat "${pidFile}")" 2>/dev/null; then
            APLog_warn "knockd did not start successfully on ${iface}."
            Knockd_stopBackend
            return 1
        fi
    done

    local pids
    pids=$(pidof knockd)
    APLog_debug "Start knockd (PIDs:${pids})"
    return 0
}

Knockd_stopBackend() {
    local pids pidFile pid attempt
    pids=$(pidof knockd)
    APLog_debug "Stop knockd (PIDs:${pids})"

    # Kill all knockd processes and clean up their PID files
    for pidFile in "${basedir}"/.knockd-*.pid; do
        if [ -f "${pidFile}" ]; then
            pid="$(cat "${pidFile}")"
            kill -TERM "${pid}" 2>/dev/null || true
            attempt=0
            while [ -e "${pidFile}" ] && kill -0 "${pid}" 2>/dev/null && [ "${attempt}" -lt 20 ]; do
                sleep 0.05
                ((attempt+=1))
            done
            if [ -e "${pidFile}" ] && kill -0 "${pid}" 2>/dev/null; then
                kill -KILL "${pid}" 2>/dev/null || true
            fi
            rm -f "${pidFile}"
        fi
    done
}

#-------------------------------
# AutoPause Monitor Backend
#-------------------------------

APMonitor_detectAvailableBackend() {
    local monitorBackend
    local methods="${AUTO_PAUSE_METHODS:-knockd,nflog}"

    case "${methods}" in
        knockd,nflog|knockd|nflog|nflog,knockd) ;;
        *)
            APLog_warn "Invalid AUTO_PAUSE_METHODS='${methods}'; using knockd,nflog."
            methods="knockd,nflog"
            ;;
    esac

    rm -f "${AP_monitor_backend_file}" || return 1
    local -a backends
    IFS=, read -r -a backends <<< "${methods}"
    for monitorBackend in "${backends[@]}"; do
        APLog "Checking AUTO_PAUSE packet monitor: ${monitorBackend}."
        if [ "${monitorBackend}" = "knockd" ]; then
            if ! Knockd_startBackend; then
                continue
            fi
            Knockd_stopBackend
        else
            if ! Nflog_startBackend; then
                continue
            fi
            Nflog_stopBackend
        fi
        if ! printf '%s\n' "${monitorBackend}" > "${AP_monitor_backend_file}"; then
            APLog_error "Failed to save AUTO_PAUSE monitor selection."
            return 1
        fi
        APLog "AUTO_PAUSE packet monitor selected: ${monitorBackend}."
        return 0
    done
    APLog_error "No configured AUTO_PAUSE packet monitor could be started."
    return 1
}

APMonitor_determineBackend() {
    local backend
    [ -r "${AP_monitor_backend_file}" ] || return 1
    backend=$(cat "${AP_monitor_backend_file}") || return 1
    case "${backend}" in
        knockd|nflog) printf '%s\n' "${backend}" ;;
        *) return 1 ;;
    esac
}

# ============================================================================
# Main Dispatcher
# ============================================================================

COMMAND="${1:-}"

case "${COMMAND}" in
"start")
    if ! backend=$(APMonitor_determineBackend); then
        APLog_error "AUTO_PAUSE monitor selection is missing or invalid."
        exit 1
    fi
    if [ "${backend}" = "nflog" ]; then
        Nflog_startBackend
    else
        Knockd_startBackend
    fi
    ;;
"stop")
    if ! backend=$(APMonitor_determineBackend); then
        APLog_error "AUTO_PAUSE monitor selection is missing or invalid."
        exit 1
    fi
    if [ "${backend}" = "nflog" ]; then
        Nflog_stopBackend
    else
        Knockd_stopBackend
    fi
    ;;
"check")
    APMonitor_detectAvailableBackend
    ;;
*)
    echo "Usage: $(basename "${0}") <command>"
    echo "command:"
    echo "    start ... launch NFLOG or knockd based on .monitor-backend"
    echo "    stop  ... stop NFLOG or knockd"
    echo "    check ... detect available backend and write to .monitor-backend"
    exit 1
    ;;
esac
