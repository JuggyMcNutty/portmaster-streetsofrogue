#!/bin/sh
# docker-shim.sh: tools/bin/docker (the host's rootless podman behind the name docker) does what
# portmaster-unity's scripts need of Docker. The first run pulls alpine for linux/arm64 into the
# shim's own store (two images, about 8 MB); nothing touches the main podman store.
#   tests/docker-shim.sh        TAP lines; exit status 1 when a check fails
set -u
HERE=$(cd "$(dirname "$0")" && pwd)
PATH=$HERE/../tools/bin:$PATH
IMG=alpine:3.25
ME=$(id -u)
T=$(mktemp -d "${TMPDIR:-/tmp}/shimtest.XXXXXX")
trap 'rm -rf "$T"' EXIT
fail=0; n=0
t() {
    n=$((n + 1))
    if [ "$2" = "$3" ]; then echo "ok $n - $1"; else echo "not ok $n - $1: got '$2', want '$3'"; fail=1; fi
}
arm() { docker run --rm --platform linux/arm64 "$@" 2>/dev/null; }

t "the shim is the docker on PATH" "$(command -v docker)" "$HERE/../tools/bin/docker"
t "a store of its own" "$(docker info --format '{{.Store.GraphRoot}}' 2>/dev/null)" "${PMU_PODMAN_ROOT:-$HOME/.local/share/pmu-podman}/storage"
t "an arm64 container runs (QEMU user emulation)" "$(arm $IMG uname -m)" aarch64
t "--user with --init and --pull=never: the uid inside" \
  "$(arm --pull=never --init --user "$ME:$(id -g)" -v "$T:$T" -w "$T" $IMG sh -c 'touch a && id -u')" "$ME"
t "--user: its file on the bind mount is mine" "$(stat -c %u "$T/a" 2>/dev/null)" "$ME"
arm -v "$T:/w" $IMG touch /w/b
t "root in the container: its file on the bind mount is mine" "$(stat -c %u "$T/b" 2>/dev/null)" "$ME"
t "-e NAME takes this shell's value" "$(SHIM_T=v1 arm -e SHIM_T $IMG sh -c 'echo "$SHIM_T"')" v1
t "-e NAME=value stays" "$(arm -e SHIM_T=v2 $IMG sh -c 'echo "$SHIM_T"')" v2
t "-e NAME of an unset variable stays unset" "$(arm -e SHIM_UNSET $IMG sh -c 'echo "${SHIM_UNSET-unset}"')" unset
t "--cpuset-cpus as a quota of that many cores, --memory, --shm-size, --network none" \
  "$(arm --network none --cpuset-cpus=0-1 --shm-size=64m --memory=512m $IMG cat /sys/fs/cgroup/cpu.max /sys/fs/cgroup/memory.max | tr '\n' ' ')" \
  "200000 100000 536870912 "
t "image inspect fails for a missing image" \
  "$(if docker image inspect no-such-image-xyz >/dev/null 2>&1; then echo found; else echo missing; fi)" missing
t "stdout is binary-safe (1 MiB)" \
  "$(arm $IMG head -c 1048576 /dev/zero | sha256sum | cut -d' ' -f1)" \
  "$(head -c 1048576 /dev/zero | sha256sum | cut -d' ' -f1)"
mkdir -p "$T/ctx"
printf 'FROM %s\nRUN uname -m > /arch\n' "$IMG" > "$T/ctx/Dockerfile"
docker build -q --platform linux/arm64 -t shimtest-img "$T/ctx" >/dev/null 2>&1
t "build with RUN under emulation, then FROM a local name" "$(arm shimtest-img cat /arch)" aarch64
docker image rm shimtest-img >/dev/null 2>&1
docker volume create shimtest-vol >/dev/null 2>&1
t "a named volume" "$(arm -v shimtest-vol:/b $IMG sh -c 'touch /b/x && ls /b')" x
docker volume rm shimtest-vol >/dev/null 2>&1
t "an unqualified name resolves at docker.io without a prompt" "$(arm arm64v8/alpine:3.20 uname -m < /dev/null)" aarch64
echo "1..$n"
exit $fail
