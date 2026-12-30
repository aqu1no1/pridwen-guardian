#!/bin/sh
set -eu

usage='usage: deploy-podman.sh API_IMAGE API_DIGEST WEB_IMAGE WEB_DIGEST PORT AUTH_FILE'
api_image="${1:?$usage}"
api_digest="${2:?$usage}"
web_image="${3:?$usage}"
web_digest="${4:?$usage}"
port="${5:?$usage}"
auth_file="${6:?$usage}"

case "$port" in
  *[!0-9]*) echo 'invalid port' >&2; exit 64 ;;
esac
[ -r "$auth_file" ] || { echo 'registry auth file is not readable' >&2; exit 66; }

app=pridwen-guardian
release="$app-${api_image##*:}"
candidate="$app-candidate"

export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
if [ "${DEPLOY_LOCK_HELD:-0}" != 1 ]; then
  exec flock --exclusive --wait 30 --close "$XDG_RUNTIME_DIR/$app.lock" \
    env DEPLOY_LOCK_HELD=1 sh "$0" "$@"
fi

pull() {
  timeout 600 podman pull --quiet --authfile "$auth_file" "$1" >/dev/null
  podman image inspect --format '{{range .RepoDigests}}{{println .}}{{end}}' "$1" |
    grep -qF "@$2" || { echo "image digest does not match: $1" >&2; return 1; }
}

start() {
  name=$1
  shift
  podman pod create --name "$name" --hostname "$app" "$@" >/dev/null
  for service in api web; do
    case "$service" in
      api) image=$api_image ;;
      web) image=$web_image ;;
    esac
    timeout 45 podman run -d --pod "$name" --name "$name-$service" --restart always \
      --stop-timeout 20 "$image" >/dev/null
  done
}

ready() {
  attempts=0
  while [ "$attempts" -lt 30 ]; do
    if timeout 5 podman exec "$1-web" wget -q -O /dev/null http://127.0.0.1:8080/health; then
      return 0
    fi
    attempts=$((attempts + 1))
    sleep 1
  done
  echo "$1 did not become ready" >&2
  podman logs "$1-api" >&2 || true
  podman logs "$1-web" >&2 || true
  return 1
}

remove() {
  if podman pod exists "$1"; then
    timeout 60 podman pod rm -f "$1" >/dev/null
  fi
}

previous=$(podman pod ps --filter "label=app=$app" --format '{{.Name}}')
case "$previous" in
  *"
"*) echo 'more than one active release, check podman pod ps' >&2; exit 1 ;;
esac
[ "$previous" != "$release" ] || { echo 'this release is already active' >&2; exit 1; }

swapping=0
on_exit() {
  status=$?
  trap - EXIT
  set +e
  remove "$candidate"
  if [ "$swapping" = 1 ]; then
    remove "$release"
    if [ -n "$previous" ]; then
      echo 'deploy failed, restoring the previous version' >&2
      podman pod start "$previous" >/dev/null
      ready "$previous" && echo 'previous version restored' >&2
    fi
  fi
  exit "$status"
}
trap on_exit EXIT
trap 'exit 129' HUP
trap 'exit 130' INT
trap 'exit 143' TERM

pull "$api_image" "$api_digest"
pull "$web_image" "$web_digest"

remove "$candidate"
start "$candidate"
ready "$candidate"
remove "$candidate"

swapping=1
[ -z "$previous" ] || timeout 60 podman pod stop -t 20 "$previous" >/dev/null
remove "$release"
start "$release" --label "app=$app" -p "127.0.0.1:$port:8080"
ready "$release"
swapping=0

podman pod ps --filter "label=app=$app" --format '{{.Name}}' | while IFS= read -r name; do
  [ "$name" = "$release" ] || remove "$name"
done
for image in "$api_image" "$web_image"; do
  repository=${image%:*}
  podman image ls --format '{{.Repository}}:{{.Tag}}' | while IFS= read -r reference; do
    case "$reference" in
      "$image") ;;
      "$repository":*) podman rmi "$reference" >/dev/null || true ;;
    esac
  done
done

echo "deployed $release"
