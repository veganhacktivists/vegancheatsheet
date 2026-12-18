#!/usr/bin/env bash
# Builds the production image, starts it and checks that it serves the site
# the way production does.
# Usage: scripts/docker-smoke-test.sh [image-tag]
set -euo pipefail

image="${1:-vegancheatsheet:smoke-test}"
container="vegancheatsheet-smoke-test"
port=8080
base_url="http://localhost:$port"
sheet_url="https://docs.google.com/spreadsheets/d/19Cm5yHp16zSTSFrQ3B_3_vIK0b5QlJ8jpyPVrPrCKS0/edit#gid=0"
mobile_user_agent="Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1"

fail() {
    echo "FAIL: $*" >&2
    echo "--- container log ---" >&2
    docker logs --tail 50 "$container" >&2 || true
    exit 1
}

cleanup() {
    docker rm --force "$container" > /dev/null 2>&1 || true
}
trap cleanup EXIT

cd "$(dirname "$0")/.."
docker build --tag "$image" .

cleanup
docker run --detach --name "$container" --publish "127.0.0.1:$port:80" "$image" > /dev/null

echo "Waiting for the container's health check..."
for _ in $(seq 1 30); do
    status="$(docker inspect --format '{{.State.Health.Status}}' "$container" 2> /dev/null || echo "gone")"
    if [ "$status" = "healthy" ]; then
        break
    fi
    if [ "$status" != "starting" ]; then
        fail "container is $status"
    fi
    sleep 2
done
if [ "$status" != "healthy" ]; then
    fail "container not healthy after 60 seconds"
fi

# Checks one URL: expected status, then optionally a string the response
# (headers and body) must contain
check() {
    local path="$1" expected_status="$2" expected_text="${3:-}"
    local response status
    response="$(mktemp)"
    # || true: on a connection error curl prints 000, which fail reports
    status="$(curl --silent --include --output "$response" --write-out '%{http_code}' "$base_url$path" || true)"
    if [ "$status" != "$expected_status" ]; then
        fail "$path returned $status, expected $expected_status"
    fi
    if [ -n "$expected_text" ] && ! grep --quiet --fixed-strings "$expected_text" "$response"; then
        fail "$path doesn't contain '$expected_text'"
    fi
    rm "$response"
    echo "ok   $path $status $expected_text"
}

check / 200 '<title>Vegan Cheat Sheet'
check / 200 'X-Frame-Options: SAMEORIGIN'
check /index.php 200 "<iframe src=\"$sheet_url\""
check /favicon.ico 200 'Content-Type: image/x-icon'
check /does-not-exist 404
check /does-not-exist.php 404 'File not found.'
check /php-fpm.conf 404
check /.git/config 403

redirect="$(curl --silent --output /dev/null --write-out '%{http_code} %{redirect_url}' --user-agent "$mobile_user_agent" "$base_url/" || true)"
if [ "$redirect" != "302 $sheet_url" ]; then
    fail "a mobile visitor got '$redirect', expected '302 $sheet_url'"
fi
echo "ok   / redirects mobile visitors to the spreadsheet"

php_version="$(docker exec "$container" php -r 'echo PHP_MAJOR_VERSION . "." . PHP_MINOR_VERSION;')"
if [ "$php_version" != "8.3" ]; then
    fail "PHP $php_version, expected 8.3"
fi
echo "ok   PHP $php_version"

SECONDS=0
docker stop "$container" > /dev/null
if [ "$SECONDS" -ge 8 ]; then
    fail "docker stop took ${SECONDS}s, so the container ignores its stop signal"
fi
echo "ok   stopped in ${SECONDS}s"

echo "Docker smoke test passed"
