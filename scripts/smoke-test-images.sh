#!/bin/sh
set -eu

api_image="${1:?usage: smoke-test-images.sh API_IMAGE WEB_IMAGE}"
web_image="${2:?missing web image}"
port="${SMOKE_PORT:-3900}"
pod="pridwen-smoke-$$"
url="http://127.0.0.1:$port"

cleanup() {
  podman pod rm -f "$pod" >/dev/null 2>&1 || true
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

fail() {
  echo "smoke test failed: $1" >&2
  podman logs "$pod-api" >&2 || true
  podman logs "$pod-web" >&2 || true
  exit 1
}

expect_status() {
  status=$(curl -s -o /dev/null -w '%{http_code}' --max-time 10 "$url$1" || true)
  [ "$status" = "$2" ] || fail "$1 returned $status, expected $2"
  echo "ok: $1 -> $status"
}

podman pod create --name "$pod" -p "127.0.0.1:$port:8080" >/dev/null
podman run -d --pod "$pod" --name "$pod-api" "$api_image" >/dev/null
podman run -d --pod "$pod" --name "$pod-web" "$web_image" >/dev/null

attempt=0
until curl -fs -o /dev/null --max-time 3 "$url/health"; do
  attempt=$((attempt + 1))
  [ "$attempt" -lt 30 ] || fail "the application did not become ready"
  sleep 1
done

expect_status / 200
expect_status /rota-do-spa 200
expect_status /api/openapi.json 200
expect_status /api/smoke-test-missing 404
expect_status /assets/smoke-test-missing.js 404

asset=$(curl -fs --max-time 10 "$url/" | grep -o '/assets/[^"]*\.css' | head -n 1 || true)
[ -n "$asset" ] || fail "no stylesheet found in the home page"
expect_status "$asset" 200

for path in / "$asset"; do
  headers=$(curl -fsI --max-time 10 "$url$path")
  for header in content-security-policy strict-transport-security x-content-type-options \
    x-frame-options referrer-policy permissions-policy; do
    printf '%s\n' "$headers" | grep -qi "^$header:" || fail "missing header $header in $path"
  done
  echo "ok: security headers in $path"
done

for service in api web; do
  [ "$(podman exec "$pod-$service" id -u)" != 0 ] || fail "$service runs as root"
done
echo "smoke test passed"
