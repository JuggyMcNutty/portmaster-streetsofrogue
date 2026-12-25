#!/bin/bash
# tsp-scn.sh: the handheld's side of a scenario run (tools/tsp-scn-device.sh) against a fake card:
# a folder for the port, stand-ins for pidof and killall, and a "game" that is a sleeping shell.
# No handheld and nothing of the game is needed. Times are seconds, kept short.
set -u
ROOT=$(cd "$(dirname "$0")/.." && pwd)
DEV=$ROOT/tools/tsp-scn-device.sh
W=$(mktemp -d) || exit 1
trap 'kill $(cat "$W"/fake*/game 2>/dev/null) 2>/dev/null; rm -rf "$W"' EXIT
fail=0; n=0
t() {   # t <what is checked> <findings: empty when it holds>
    n=$((n + 1))
    if [ -z "$2" ]; then echo "ok $n - $1"; else echo "not ok $n - $1:"; echo "$2" | sed 's/^/#   /'; fail=1; fi
}
sum() { md5sum < "$1" | cut -d' ' -f1; }

mkdir -p "$W/bin"
cat > "$W/bin/pidof" <<'EOF'
#!/bin/sh
# the menu is "up" while $FAKE/menu exists; the game "runs" while the pid in $FAKE/game lives
case $1 in
    MainUI) [ -e "$FAKE/menu" ] && echo 100 && exit 0 ;;
    ua_host) [ -e "$FAKE/game" ] && kill -0 "$(cat "$FAKE/game")" 2>/dev/null && cat "$FAKE/game" && exit 0 ;;
esac
exit 1
EOF
cat > "$W/bin/killall" <<'EOF'
#!/bin/sh
# killall MainUI: the menu goes, and what it would start comes up after FAKE_BOOT seconds
[ "$1" = MainUI ] || exit 1
rm -f "$FAKE/menu"; echo "$*" >> "$FAKE/killall.log"
[ "${FAKE_RUN:-0}" = never ] && exit 0
( sleep "${FAKE_BOOT:-0}"; sleep "${FAKE_RUN:-2}" & echo $! > "$FAKE/game"; wait; touch "$FAKE/menu" ) >/dev/null 2>&1 &
EOF
chmod +x "$W/bin/pidof" "$W/bin/killall"

TRACKED="export UA_PAD_NAME='Xbox Wireless Controller'"
card() {   # card <name>: a fresh fake card; sets G, T, FAKE
    FAKE=$W/fake-$1; G=$FAKE/card/streetsofrogue; T=$FAKE/tmp
    mkdir -p "$G/data/external" "$T"
    echo "$TRACKED" > "$G/port.env"
    echo save > "$G/data/external/SavedGame.dat"
    printf '%s\nexport UA_LEARN_SECS=2\n' "$TRACKED" > "$G/port.env.scn"
    : > "$G/Streets of Rogue.sh"; : > "$FAKE/launch.sh"; touch "$FAKE/menu"
}
arm() {    # arm [VAR=value ...]: the device script on the fake card, as tools/tsp-scn.sh sends it
    env PATH="$W/bin:$PATH" FAKE="$FAKE" SCN_G="$G" SCN_TMP="$T" SCN_PORT_SH="$G/Streets of Rogue.sh" \
        SCN_LAUNCH="$FAKE/launch.sh" SCN_SECS=2 SCN_VARIANT=v1 SCN_FRESH=0 SCN_SHOTS= SCN_PROF= \
        SCN_MD5_TRACKED="$(echo "$TRACKED" | md5sum | cut -d' ' -f1)" SCN_MD5_NEW="$(sum "$G/port.env.scn")" \
        SCN_START_WAIT=5 SCN_GRACE=3 "$@" sh "$DEV" 2>&1
}
done_wait() { i=0; while [ ! -e "$T/scn.done" ] && [ $i -lt "${1:-15}" ]; do sleep 1; i=$((i + 1)); done; }

# 1. what it refuses, leaving the card as it was
card refuse; echo "export UA_PROF=250" >> "$G/port.env"; before=$(sum "$G/port.env")
out=$(arm); rc=$?
t "a port.env on the card that is not the tracked one: refused, nothing changed, the menu left up" \
  "$( [ "$rc" != 0 ] || echo "status 0"; echo "$out" | grep -q 'not the tracked one' || echo "output: $out"
      [ "$(sum "$G/port.env")" = "$before" ] || echo "port.env changed"; [ -e "$FAKE/menu" ] || echo "the menu was ended"
      [ ! -e "$G/.scn" ] || echo "a data folder was made"; [ ! -e "$T/cmd_to_run.sh" ] || echo "a launch line was written" )"
card nomenu; rm "$FAKE/menu"; out=$(arm); rc=$?
t "the menu not in front: refused" "$( [ "$rc" != 0 ] || echo "status 0"; echo "$out" | grep -q 'menu' || echo "output: $out"; [ ! -e "$T/cmd_to_run.sh" ] || echo "a launch line was written" )"
card busy; echo x > "$T/cmd_to_run.sh"; out=$(arm); rc=$?
t "a launch in progress: refused, its line left alone" "$( [ "$rc" != 0 ] || echo "status 0"; echo "$out" | grep -q 'running already' || echo "output: $out"; [ "$(cat "$T/cmd_to_run.sh")" = x ] || echo "the line changed"; [ "$(sum "$G/port.env")" = "$(echo "$TRACKED" | md5sum | cut -d' ' -f1)" ] || echo "port.env changed" )"
card damaged; out=$(arm SCN_MD5_NEW=00000000000000000000000000000000); rc=$?
t "a scenario port.env that arrived damaged: refused and removed" "$( [ "$rc" != 0 ] || echo "status 0"; [ ! -e "$G/port.env.scn" ] || echo "port.env.scn is still there"; [ -e "$FAKE/menu" ] || echo "the menu was ended" )"
card badname; out=$(arm SCN_VARIANT='../x'); rc=$?
t "a data folder name with anything but a-z, 0-9 and -: refused" "$( [ "$rc" != 0 ] || echo "status 0"; echo "$out" | grep -q 'data folder name' || echo "output: $out"; [ -e "$FAKE/menu" ] || echo "the menu was ended" )"

# 2. a run that ends by itself
card run; new=$(sum "$G/port.env.scn"); tracked=$(sum "$G/port.env")
out=$(arm FAKE_RUN=6 SCN_SECS=4 SCN_SHOTS="1" SCN_PROF="1 5"); rc=$?
t "armed: status 0, the scenario's port.env in place, the tracked one kept beside it" \
  "$( [ "$rc" = 0 ] || echo "status $rc: $out"; [ "$(sum "$G/port.env")" = "$new" ] || echo "port.env is not the scenario's"
      [ -f "$G/port.env.tracked" ] && [ "$(sum "$G/port.env.tracked")" = "$tracked" ] || echo "no tracked copy" )"
t "armed: the data folder is a copy, and the menu's own launch line was written before the menu ended" \
  "$( [ "$(cat "$G/.scn/v1/external/SavedGame.dat" 2>/dev/null)" = save ] || echo "no copy of the data folder"
      [ "$(cat "$T/cmd_to_run.sh")" = "\"$FAKE/launch.sh\" \"$G/Streets of Rogue.sh\"" ] || echo "the line: $(cat "$T/cmd_to_run.sh" 2>&1)"
      [ "$(cat "$FAKE/killall.log" 2>/dev/null)" = MainUI ] || echo "killall: $(cat "$FAKE/killall.log" 2>&1)" )"
sleep 3
t "while it runs: the screenshot and the recording were asked for at their second" \
  "$( [ -e "$G/shot.req" ] || echo "no shot.req"; [ "$(cat "$G/prof.req" 2>/dev/null)" = 5 ] || echo "prof.req: $(cat "$G/prof.req" 2>&1)"
      grep -q '^1 s: a screenshot asked for$' "$T/scn-watch.log" || echo "the watcher's log: $(cat "$T/scn-watch.log" 2>&1)"
      grep -q '^1 s: a recording of 5 s asked for$' "$T/scn-watch.log" || echo "no line for the recording" )"
done_wait
t "after it: the tracked port.env is back by itself, and the end is written down as the game's own" \
  "$( [ "$(sum "$G/port.env")" = "$tracked" ] || echo "port.env is not the tracked one"; [ ! -e "$G/port.env.tracked" ] || echo "port.env.tracked left"
      grep -q "^self md5=$tracked\$" "$T/scn.done" 2>/dev/null || echo "scn.done: $(cat "$T/scn.done" 2>&1)"; [ ! -e "$T/scn.pid" ] || echo "scn.pid left" )"
t "after it: the player's data folder is as it was" "$( [ "$(cat "$G/data/external/SavedGame.dat")" = save ] || echo "it changed"; [ "$(ls "$G/data/external")" = SavedGame.dat ] || echo "files added" )"

# 3. the data folder is kept between runs, and made again when asked
echo mark > "$G/.scn/v1/mark"; rm -f "$T/cmd_to_run.sh" "$T/scn.done"; printf '%s\nexport UA_LEARN_SECS=2\n' "$TRACKED" > "$G/port.env.scn"
out=$(arm FAKE_RUN=1 SCN_SECS=1); done_wait
t "a second run of the same name keeps its data folder" "$( [ -e "$G/.scn/v1/mark" ] || echo "the folder was made again: $out" )"
rm -f "$T/cmd_to_run.sh" "$T/scn.done"; printf '%s\nexport UA_LEARN_SECS=2\n' "$TRACKED" > "$G/port.env.scn"
out=$(arm FAKE_RUN=1 SCN_SECS=1 SCN_FRESH=1); done_wait
t "asked for a fresh one: the folder is the player's data again" "$( [ ! -e "$G/.scn/v1/mark" ] || echo "the old folder is still there: $out"; [ -e "$G/.scn/v1/external/SavedGame.dat" ] || echo "no copy" )"

# 4. a game that does not end, one that ends before its time, and one that never starts
card early; tracked=$(sum "$G/port.env")
out=$(arm FAKE_RUN=2 SCN_SECS=60 SCN_SLICE=1); done_wait 10
t "a game that ends long before its time: noticed at once, port.env back, written down as early" \
  "$( grep -q "^early md5=$tracked\$" "$T/scn.done" 2>/dev/null || echo "scn.done: $(cat "$T/scn.done" 2>&1)"
      [ "$(sum "$G/port.env")" = "$tracked" ] || echo "port.env is not the tracked one" )"
card hang; tracked=$(sum "$G/port.env")
out=$(arm FAKE_RUN=60 SCN_SECS=1 SCN_GRACE=2); done_wait 20
t "a game still running after its time and the grace: stopped, port.env back, written down as stopped" \
  "$( grep -q "^stopped md5=$tracked\$" "$T/scn.done" 2>/dev/null || echo "scn.done: $(cat "$T/scn.done" 2>&1)"
      [ "$(sum "$G/port.env")" = "$tracked" ] || echo "port.env is not the tracked one"
      env PATH="$W/bin:$PATH" FAKE="$FAKE" pidof ua_host >/dev/null && echo "the game still runs" )"
card nostart; tracked=$(sum "$G/port.env")
out=$(arm FAKE_RUN=never SCN_START_WAIT=2); done_wait
t "a game that never starts: port.env back, written down as not started, nothing asked of it" \
  "$( grep -q "^no-start md5=$tracked\$" "$T/scn.done" 2>/dev/null || echo "scn.done: $(cat "$T/scn.done" 2>&1)"
      [ "$(sum "$G/port.env")" = "$tracked" ] || echo "port.env is not the tracked one"; [ ! -e "$G/shot.req" ] || echo "a shot.req was left" )"

# 5. the PC's side (tools/tsp-scn.sh): what it refuses before anything is made or sent
PC=$ROOT/tools/tsp-scn.sh; O=$W/out; mkdir -p "$O"
pc() { SCN_OUT="$O" bash "$PC" "$@" 2>&1; }
refuses() {   # refuses <a word of the message> <arguments...>
    local word=$1 o r; shift; o=$(pc "$@"); r=$?
    [ "$r" = 2 ] || echo "status $r for: $*"; echo "$o" | grep -q -e "$word" || echo "no '$word' in: $o"
    [ -z "$(ls "$O")" ] || echo "something was made for: $*"
}
t "the PC's side refuses a bad name, seconds, screenshot times, recording, value or option, and makes nothing" \
  "$( refuses 'name' make 'Bad Name' 10; refuses 'seconds' make t0 abc; refuses 'shots' make t0 10 --shots x
      refuses 'prof' make t0 10 --prof 5; refuses 'quote' make t0 10 'UA_X=a"b'; refuses 'not an option' make t0 10 --bogus
      refuses 'no run' start nosuch; refuses 'no run' fetch nosuch; refuses 'tsp-scn.sh' )"

# 6. the one script it sends: a run's settings, its port.env and the device script, on the fake card
card pc; cp "$ROOT/port/streetsofrogue/port.env" "$G/port.env"; rm -f "$G/port.env.scn"; tracked=$(sum "$G/port.env")
mkdir -p "$O/t1"; { cat "$ROOT/port/streetsofrogue/port.env"; echo "export UA_LEARN_SECS='3'"; } > "$O/t1/port.env"
printf "secs='3'\ndata='pc-1'\nfresh='0'\nshots='1'\nprof=''\n" > "$O/t1/run.conf"
out=$(pc compose t1); rc=$?
t "compose: status 0 and a script that parses, with the run's port.env in it line for line" \
  "$( [ "$rc" = 0 ] || echo "status $rc: $out"; sh -n "$O/t1/arm.sh" 2>&1
      [ "$(sed -n "/<<'SCN_PORT_ENV'\$/,/^SCN_PORT_ENV\$/p" "$O/t1/arm.sh" 2>/dev/null | sed '1d;$d' | md5sum | cut -d' ' -f1)" = "$(sum "$O/t1/port.env")" ] || echo "the port.env in the script is not the run's" )"
out=$(env PATH="$W/bin:$PATH" FAKE="$FAKE" SCN_G="$G" SCN_TMP="$T" SCN_PORT_SH="$G/Streets of Rogue.sh" SCN_LAUNCH="$FAKE/launch.sh" \
      SCN_START_WAIT=5 SCN_GRACE=3 FAKE_RUN=5 sh "$O/t1/arm.sh" 2>&1); rc=$?
t "the composed script on the card: armed with the run's port.env and its own data folder" \
  "$( [ "$rc" = 0 ] || echo "status $rc: $out"; [ "$(sum "$G/port.env")" = "$(sum "$O/t1/port.env")" ] || echo "port.env is not the run's"
      [ -e "$G/.scn/pc-1/external/SavedGame.dat" ] || echo "no data folder .scn/pc-1" )"
done_wait
t "the composed script on the card: afterwards the tracked port.env is back and the screenshot was asked for" \
  "$( grep -q "^self md5=$tracked\$" "$T/scn.done" 2>/dev/null || echo "scn.done: $(cat "$T/scn.done" 2>&1)"
      [ "$(sum "$G/port.env")" = "$tracked" ] || echo "port.env is not the tracked one"
      grep -q '^1 s: a screenshot asked for$' "$T/scn-watch.log" || echo "the watcher's log: $(cat "$T/scn-watch.log" 2>&1)" )"
echo "1..$n"
exit $fail
