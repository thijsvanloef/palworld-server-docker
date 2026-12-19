#!/bin/bash

set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

fail() {
    printf 'test failure: %s\n' "$*" >&2
    exit 1
}

dockerfile="${repo_root}/Dockerfile"
proxy_init="${repo_root}/scripts/autopause/community/init.sh"

if grep -Eq 'openssl (genrsa|req).*mitmproxy|mitmproxy-ca\.pem|mitmproxy\.crt' "${dockerfile}"; then
    fail "Dockerfile still generates or installs a mitmproxy CA"
fi

grep -F -- '--ssl-insecure' "${proxy_init}" >/dev/null &&
    fail "community proxy startup still disables upstream certificate verification"

grep -F "confdir=\${CA_DIR}" "${proxy_init}" >/dev/null ||
    fail "community proxy does not use the persistent per-installation CA directory"

grep -F 'mitmproxy-ca.pem' "${proxy_init}" >/dev/null ||
    fail "community proxy startup does not generate mitmproxy-ca.pem"

grep -F 'palworld-local.crt' "${proxy_init}" >/dev/null ||
    fail "community proxy startup does not install its public CA certificate"

echo "community proxy CA tests passed"
