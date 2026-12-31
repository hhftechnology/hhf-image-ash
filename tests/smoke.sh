#!/bin/sh
set -eu
image=${1:?usage: smoke.sh IMAGE}
test "$(docker image inspect "$image" --format '{{.Config.User}}')" = "1000:1000"
docker run --rm -i --network none --read-only --cap-drop ALL --security-opt no-new-privileges --tmpfs /tmp:rw,noexec,nodev,nosuid,mode=1777 --entrypoint /bin/ash "$image" -s <<'SCRIPT'
set -eu
test "$(id -u):$(id -g)" = 1000:1000
test "$(printf '%s' hello)" = hello
if touch /work/denied; then echo "unexpected root filesystem write" >&2; exit 1; fi
: > /tmp/ok
test ! -e /sbin/apk
test ! -e /bin/bash
echo 'PASS: minimal BusyBox shell, read-only, rootless, explicit writable tmp'
SCRIPT
