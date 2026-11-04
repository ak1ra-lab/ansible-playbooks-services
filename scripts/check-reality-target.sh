#!/usr/bin/env bash

# Validate one REALITY / AnyTLS JLS target from the current host.
#
# The script checks TLS 1.3, HTTP/2, ALPN, certificate verification, and
# whether the target negotiates the X25519MLKEM768 hybrid group.  Run it on
# the VPS for a shortlisted target only; do not use it to scan a network.
# OpenSSL must know X25519MLKEM768 (OpenSSL 3.5+) to test the hybrid group.
#
# Usage:
#   ./scripts/check-reality-target.sh <host[:port]> [sni]
#
# Examples:
#   ./scripts/check-reality-target.sh www.debian.org:443
#   ./scripts/check-reality-target.sh 203.0.113.10:443 cover.example.com

set -o errexit -o nounset

target="${1:?Usage: $0 <host[:port]> [sni]}"
sni="${2:-}"

case "${target}" in
    \[*\]:*)
        connect_target="${target}"
        sni_host="${target%:*}"
        ;;
    \[*\])
        connect_target="${target}:443"
        sni_host="${target}"
        ;;
    *:*)
        connect_target="${target}"
        sni_host="${target%:*}"
        ;;
    *)
        connect_target="${target}:443"
        sni_host="${target}"
        ;;
esac

sni_host="${sni_host#[}"
sni_host="${sni_host%]}"
port="${connect_target##*:}"
if [[ -z "${sni}" ]]; then
    sni="${sni_host}"
fi

for cmd in curl openssl; do
    if ! command -v "${cmd}" >/dev/null 2>&1; then
        echo "missing required command: ${cmd}" >&2
        exit 1
    fi
done

failed=0

echo "target: ${target}"
echo "sni:    ${sni}"
echo

echo "== curl (TLS 1.3 + HTTP/2) =="
if ! curl_output="$(
    curl -sS -o /dev/null -D - \
        --max-time 15 --tlsv1.3 --http2 \
        --connect-to "${sni}:${port}:${connect_target}" \
        -w '\nHTTP_VERSION=%{http_version}\nSSL_VERIFY=%{ssl_verify_result}\n' \
        "https://${sni}:${port}/" 2>&1
)"; then
    printf '%s\n' "${curl_output}" >&2
    echo "curl failed" >&2
    exit 1
fi

http_version="$(printf '%s\n' "${curl_output}" | sed -n 's/^HTTP_VERSION=//p')"
ssl_verify="$(printf '%s\n' "${curl_output}" | sed -n 's/^SSL_VERIFY=//p')"
http_status="$(printf '%s\n' "${curl_output}" | awk '/^HTTP\// { status=$2 } END { print status }')"
location="$(printf '%s\n' "${curl_output}" | sed -n 's/^[Ll]ocation: //p' | head -n 1 | tr -d '\r')"

printf 'status:   %s\n' "${http_status}"
printf 'version:  %s\n' "${http_version}"
printf 'verify:   %s\n' "${ssl_verify}"
printf '%s\n' "${curl_output}" |
    grep -iE '^(server|location|cf-ray|x-akamai|x-cache|x-served-by|via):' |
    tr -d '\r' || true

if [[ "${http_version}" != "2" ]]; then
    echo "warning: HTTP/2 was not negotiated" >&2
    failed=1
fi
if [[ "${ssl_verify}" != "0" ]]; then
    echo "warning: curl certificate verification failed (${ssl_verify})" >&2
    failed=1
fi
if [[ -n "${location}" ]]; then
    echo "warning: target redirects to ${location}" >&2
    failed=1
fi

echo
echo "== openssl s_client (TLS 1.3 / ALPN / certificate) =="
if ! openssl_output="$(
    echo | openssl s_client \
        -connect "${connect_target}" \
        -servername "${sni}" \
        -tls1_3 -groups X25519MLKEM768:X25519 -alpn h2 2>&1
)"; then
    printf '%s\n' "${openssl_output}" >&2
    echo "openssl s_client failed" >&2
    exit 1
fi

protocol="$(printf '%s\n' "${openssl_output}" | sed -n 's/^Protocol: //p' | head -n 1)"
group="$(printf '%s\n' "${openssl_output}" | sed -n 's/^Negotiated TLS1.3 group: //p' | head -n 1)"
if [[ -z "${group}" ]]; then
    group="$(printf '%s\n' "${openssl_output}" | sed -n 's/^Peer Temp Key: //p' | head -n 1 | cut -d, -f1)"
fi
if [[ -z "${group}" ]]; then
    group="$(printf '%s\n' "${openssl_output}" | sed -n 's/^Server Temp Key: //p' | head -n 1 | cut -d, -f1)"
fi
alpn="$(printf '%s\n' "${openssl_output}" | sed -n 's/^ALPN protocol: //p' | head -n 1)"
subject="$(printf '%s\n' "${openssl_output}" | sed -n 's/^subject=//p' | head -n 1)"
issuer="$(printf '%s\n' "${openssl_output}" | sed -n 's/^issuer=//p' | head -n 1)"
verify="$(printf '%s\n' "${openssl_output}" | sed -n 's/^Verify return code: //p' | head -n 1)"

printf 'protocol: %s\n' "${protocol:-unknown}"
printf 'group:    %s\n' "${group:-unknown}"
printf 'alpn:     %s\n' "${alpn:-none}"
printf 'subject:  %s\n' "${subject:-unknown}"
printf 'issuer:   %s\n' "${issuer:-unknown}"
printf 'verify:   %s\n' "${verify:-unknown}"

if [[ "${protocol}" != "TLSv1.3" ]]; then
    echo "warning: TLS 1.3 was not negotiated" >&2
    failed=1
fi
if [[ "${alpn}" != "h2" ]]; then
    echo "warning: ALPN h2 was not negotiated" >&2
    failed=1
fi
if [[ "${verify%% *}" != "0" ]]; then
    echo "warning: certificate verification failed" >&2
    failed=1
fi
if [[ "${group}" == "X25519MLKEM768" ]]; then
    echo "hybrid:   yes"
else
    echo "hybrid:   no (${group:-unknown})"
fi

exit "${failed}"
