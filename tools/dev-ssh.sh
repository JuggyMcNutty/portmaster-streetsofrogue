#!/bin/sh
# dev-ssh.sh: runs a local script, or one command, on the handheld over SSH.
#   tools/dev-ssh.sh tools/tsp-facts.sh > build/tsp-facts.txt      the script goes to `sh -s`
#   tools/dev-ssh.sh -c 'tail -20 /mnt/SDCARD/Roms/PORTS/streetsofrogue/log.txt'
#   tar -cf - -C build/pkg . | tools/dev-ssh.sh -c 'tar -xf - -C /mnt/SDCARD/Roms/PORTS'
# The login belongs to one command: DEVICE=<ip> DEVICE_USER=<user> DEVICE_PASS=<password> on its
# command line, never exported (an exported login is the next device's too). The defaults are the
# TrimUI Smart Pro of TSPHARDWAREFACTS.md with spruceOS's stock login.
set -eu
DEVICE=${DEVICE:-192.168.1.191}
DEVICE_USER=${DEVICE_USER:-spruce}
DEVICE_PASS=${DEVICE_PASS:-happygaming}
on_device() {
    SSHPASS=$DEVICE_PASS sshpass -e ssh -o ConnectTimeout=12 -o PubkeyAuthentication=no \
        -o PreferredAuthentications=password "$DEVICE_USER@$DEVICE" "$@"
}
case ${1:-} in
    -c) shift; [ $# -gt 0 ] || { echo "dev-ssh.sh -c '<command>'" >&2; exit 2; }; on_device "$@" ;;
    '') echo "usage: dev-ssh.sh <local script> | -c '<command>'" >&2; exit 2 ;;
    *) [ -r "$1" ] || { echo "dev-ssh.sh: no script $1" >&2; exit 2; }; on_device 'sh -s' < "$1" ;;
esac
