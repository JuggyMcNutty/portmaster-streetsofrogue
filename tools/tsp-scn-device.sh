#!/bin/sh
# tsp-scn-device.sh: the handheld's side of one scenario run. tools/tsp-scn.sh sends it with the
# run's settings in front (SCN_*) and the run's port.env already written beside the tracked one
# (port.env.scn). It runs ON the handheld, in busybox's shell, in one SSH login:
#   1. refuses unless the menu is in front, nothing is starting or running, and the card's
#      port.env is the tracked one;
#   2. gives the run its own data folder, <port>/.scn/<name>: a copy of the player's, made once
#      (SCN_FRESH=1: made again). The game is pointed at it by the run's port.env (UA_DATA_DIR),
#      so the player's saves and settings are never written;
#   3. puts the run's port.env in place and keeps the tracked one as port.env.tracked;
#   4. leaves a watcher behind, then starts the port as the menu does (tools/tsp-launch.sh's way).
# The watcher needs no connection: it asks for the screenshots (SCN_SHOTS, seconds) and the
# profiler's recording (SCN_PROF, "<at> <seconds>") at their times, waits for the game to end by
# itself (the run's port.env sets UA_LEARN_SECS), stops it if it has not SCN_GRACE seconds later,
# puts the tracked port.env back and writes how the run ended into /tmp/scn.done: self, early (it
# ended before its time, noticed within SCN_SLICE seconds), stopped or no-start.
set -u
G=${SCN_G:-/mnt/SDCARD/Roms/PORTS/streetsofrogue}
T=${SCN_TMP:-/tmp}
P=${SCN_PORT_SH:-/mnt/SDCARD/Roms/PORTS/Streets of Rogue.sh}
L=${SCN_LAUNCH:-/mnt/SDCARD/Emu/PORTS/../../spruce/scripts/emu/standard_launch.sh}
say() { echo "tsp-scn: $*"; }
sum() { md5sum < "$1" 2>/dev/null | cut -d' ' -f1; }
no() { say "$*"; rm -f "$G/port.env.scn"; exit 1; }

case ${SCN_VARIANT:-} in ''|*[!a-z0-9-]*) no "the data folder name must be a-z, 0-9 and - only: '${SCN_VARIANT:-}'" ;; esac
case ${SCN_SECS:-} in ''|*[!0-9]*) no "SCN_SECS is not a number of seconds: '${SCN_SECS:-}'" ;; esac
[ -f "$P" ] || no "no $P (install the port first)"
[ -f "$L" ] || no "no $L (not spruceOS?)"
[ -f "$G/port.env" ] || no "no port.env in $G"
[ ! -e "$T/cmd_to_run.sh" ] || no "something is running already: $(cat "$T/cmd_to_run.sh")"
pidof MainUI >/dev/null || no "the menu (MainUI) is not in front"
! pidof ua_host >/dev/null || no "the game is running"
if [ -f "$T/scn.pid" ] && kill -0 "$(cat "$T/scn.pid")" 2>/dev/null; then no "the watcher of an earlier run is still there"; fi
[ ! -e "$G/port.env.tracked" ] || no "port.env.tracked is there: an earlier run did not put port.env back"
[ "$(sum "$G/port.env")" = "$SCN_MD5_TRACKED" ] || no "the card's port.env is not the tracked one ($(sum "$G/port.env")): put it back first"
[ "$(sum "$G/port.env.scn")" = "$SCN_MD5_NEW" ] || no "the run's port.env arrived damaged"

D="$G/.scn/$SCN_VARIANT"
if [ "${SCN_FRESH:-0}" = 1 ] && [ -d "$D" ]; then rm -rf "${G:?}/.scn/${SCN_VARIANT:?}"; fi
if [ ! -d "$D" ]; then
    mkdir -p "$G/.scn" && cp -R "$G/data" "$D" || no "the data folder could not be copied to $D"
    say "data folder $D: a new copy of the player's"
else
    say "data folder $D: kept from an earlier run"
fi
rm -f "$G"/shot-*.ppm "$G"/prof-*.txt "$G/shot.req" "$G/prof.req" "$G/input.req" "$T/scn.done"

cat > "$T/scn-watch.sh" <<'WATCH'
#!/bin/sh
# scn-watch.sh: left on the handheld by tools/tsp-scn-device.sh for one run (see there)
echo $$ > "$T/scn.pid"
running() { pidof ua_host >/dev/null; }
finish() {   # finish <how the run ended>
    [ -f "$G/port.env.tracked" ] && mv -f "$G/port.env.tracked" "$G/port.env"
    rm -f "$G/shot.req" "$G/prof.req" "$G/input.req"
    echo "$1 md5=$(md5sum < "$G/port.env" | cut -d' ' -f1)" > "$T/scn.done"
    rm -f "$T/scn.pid"
    exit 0
}
i=0; while ! running && [ "$i" -lt "$START_WAIT" ]; do sleep 1; i=$((i + 1)); done
running || finish no-start
# t: the seconds of the run slept so far. Sleeps are slices of SLICE seconds at most, so a game
# that ends before its time (a crash, a quit) is noticed and port.env is not left as the run's
t=0
wait_until() {   # wait_until <second of the run>: returns then, or as soon as the game has ended
    while [ "$t" -lt "$1" ] && running; do
        s=$(($1 - t)); [ "$s" -gt "$SLICE" ] && s=$SLICE
        sleep "$s"; t=$((t + s))
    done
}
for at in $(echo "$SHOTS $PROF_AT" | tr ' ' '\n' | grep . | sort -n | uniq); do
    wait_until "$at"
    running || break
    for s in $SHOTS; do [ "$s" = "$at" ] && touch "$G/shot.req" && echo "$at s: a screenshot asked for"; done
    [ "$PROF_AT" = "$at" ] && echo "$PROF_SECS" > "$G/prof.req.tmp" && mv "$G/prof.req.tmp" "$G/prof.req" &&
        echo "$at s: a recording of $PROF_SECS s asked for"
done
wait_until "$SECS"
if ! running; then
    [ "$t" -lt $((SECS - 5)) ] && finish early
    finish self
fi
i=0; while running && [ "$i" -lt "$GRACE" ]; do sleep 1; i=$((i + 1)); done
running || finish self
for p in $(pidof ua_host); do kill "$p" 2>/dev/null; done
sleep 5
for p in $(pidof ua_host); do kill -9 "$p" 2>/dev/null; done
finish stopped
WATCH

cp "$G/port.env" "$G/port.env.tracked" || no "port.env could not be kept as port.env.tracked"
mv -f "$G/port.env.scn" "$G/port.env" || { mv -f "$G/port.env.tracked" "$G/port.env"; no "the run's port.env could not be put in place"; }
# shellcheck disable=SC2086  # SCN_PROF is two words on purpose
set -- ${SCN_PROF:-}
export G T
SECS="$SCN_SECS" SHOTS="${SCN_SHOTS:-}" PROF_AT="${1:-}" PROF_SECS="${2:-}" \
    START_WAIT="${SCN_START_WAIT:-600}" GRACE="${SCN_GRACE:-60}" SLICE="${SCN_SLICE:-10}" \
    setsid sh "$T/scn-watch.sh" < /dev/null > "$T/scn-watch.log" 2>&1 &
printf '"%s" "%s"\n' "$L" "$P" > "$T/cmd_to_run.sh"
killall MainUI
say "started $P for $SCN_SECS s; port.env is the run's ($SCN_MD5_NEW), the tracked one comes back when the game ends"
