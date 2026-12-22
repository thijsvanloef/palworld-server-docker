#!/bin/bash

set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

fail() {
    printf 'test failure: %s\n' "$*" >&2
    exit 1
}

dockerfile="${repo_root}/Dockerfile"
proxy_start="${repo_root}/scripts/autopause/community/start.sh"
community_functions="${repo_root}/scripts/autopause/community/functions.sh"

if grep -Eq 'openssl (genrsa|req).*mitmproxy|mitmproxy-ca\.pem|mitmproxy\.crt' "${dockerfile}"; then
    fail "Dockerfile still generates or installs a mitmproxy CA"
fi

grep -F -- '--ssl-insecure' "${proxy_start}" >/dev/null &&
    fail "community proxy startup still disables upstream certificate verification"

grep -F "confdir=\${MITMPROXY_CONF_DIR}" "${proxy_start}" >/dev/null ||
    fail "community proxy does not use the persistent per-installation CA directory"

grep -F 'mitmproxy-ca.pem' "${proxy_start}" >/dev/null ||
    fail "community proxy startup does not generate mitmproxy-ca.pem"

# shellcheck disable=SC2016
if ! COMMUNITY=false MITMPROXY_PID=1234 bash -c '
    isTrue() { [ "$1" = true ]; }
    source "$1"
    [ -z "${MITMPROXY_PID}" ]
' _ "${proxy_start}"; then
    fail "disabled community proxy retained a stale PID"
fi

# shellcheck disable=SC2016
if ! bash -c '
    source "$1"
    curl() {
        [ "$1" = --noproxy ] && [ "$2" = "*" ] || return 1
        printf "{}\n__APCOMM_CURL_META__\n0\n200\nok"
    }
    [ "$(APComm_API server/update "{}")" = "{}" ]
' _ "${community_functions}"; then
    fail "community update requests do not bypass the proxy"
fi

echo "community proxy CA tests passed"
