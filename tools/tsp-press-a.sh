#!/bin/sh
# tsp-press-a.sh: one press of the pad's A on the TrimUI Smart Pro, for PortMaster's patcher when
# nobody is at the handheld. A setup waits there three times: after the greeting, at "Press A to
# start the patching process", and at "Press A to proceed" when it is done.
# It runs ON the handheld:   tools/dev-ssh.sh tools/tsp-press-a.sh
# Never with the menu in front: A there starts whatever is selected. It presses only while the
# patcher runs. Look at the panel before and after (AGENTS.md, "Runs without hands").
SYS=${PRESS_SYS:-/sys/class/input}
SEND=${PRESS_SENDEVENT:-/mnt/SDCARD/spruce/bin64/sendevent}
die() { echo "tsp-press-a: $*: nothing pressed" >&2; exit 1; }
pidof MainUI >/dev/null && die "the menu is in front"
pidof love.aarch64 >/dev/null || die "the patcher is not running"
n=''
for d in "$SYS"/event*; do
    [ "$(cat "$d/device/name" 2>/dev/null)" = "TRIMUI Player1" ] && n=/dev/input/${d##*/}
done
[ -n "$n" ] || die "no input node named TRIMUI Player1"
[ -x "$SEND" ] || die "no $SEND"
# a release, the press, a release: three writes of their own. One sendevent fed the press, a
# pause and the release through a pipe wrote the press alone, and the kernel then drops every
# further press of a button it holds for pressed
printf '1 304 0\n0 0 0\n' | "$SEND" "$n"
sleep "${PRESS_GAP:-1}"
printf '1 304 1\n0 0 0\n' | "$SEND" "$n"
usleep 200000 2>/dev/null || sleep 1
printf '1 304 0\n0 0 0\n' | "$SEND" "$n"
echo "tsp-press-a: pressed A on $n"
