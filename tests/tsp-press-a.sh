#!/bin/bash
# tsp-press-a.sh: tools/tsp-press-a.sh against stand-ins: a pidof that knows a "menu" and a
# "patcher", a folder in place of /sys/class/input, and a sendevent that writes down what it is
# given. No handheld is needed.
set -u
ROOT=$(cd "$(dirname "$0")/.." && pwd)
S=$ROOT/tools/tsp-press-a.sh
W=$(mktemp -d) || exit 1
trap 'rm -rf "$W"' EXIT
fail=0; n=0
t() {   # t <what is checked> <findings: empty when it holds>
    n=$((n + 1))
    if [ -z "$2" ]; then echo "ok $n - $1"; else echo "not ok $n - $1:"; echo "$2" | sed 's/^/#   /'; fail=1; fi
}
mkdir -p "$W/bin" "$W/sys/event1/device" "$W/sys/event3/device"
echo "gpio-keys" > "$W/sys/event1/device/name"; echo "TRIMUI Player1" > "$W/sys/event3/device/name"
cat > "$W/bin/pidof" <<'EOF'
#!/bin/sh
# the menu is "up" while $FAKE/menu exists, the patcher "runs" while $FAKE/patcher exists
case $1 in
    MainUI) [ -e "$FAKE/menu" ] && echo 100 && exit 0 ;;
    love.aarch64) [ -e "$FAKE/patcher" ] && echo 200 && exit 0 ;;
esac
exit 1
EOF
printf '#!/bin/sh\nexit 0\n' > "$W/bin/usleep"
cat > "$W/sendevent" <<'EOF'
#!/bin/sh
echo "$1: $(tr '\n' '|')" >> "$FAKE/sent"
EOF
chmod 755 "$W/bin/pidof" "$W/bin/usleep" "$W/sendevent"
run() { env PATH="$W/bin:$PATH" FAKE="$W" PRESS_SYS="$W/sys" PRESS_SENDEVENT="$W/sendevent" PRESS_GAP=0 sh "$S" 2>&1; }

touch "$W/patcher"; out=$(run); rc=$?
t "the patcher in front: a release, a press and a release of code 304, each a write of its own, on the pad's node" \
  "$( [ "$rc" = 0 ] || echo "status $rc: $out"
      [ "$(cat "$W/sent" 2>/dev/null)" = "/dev/input/event3: 1 304 0|0 0 0|
/dev/input/event3: 1 304 1|0 0 0|
/dev/input/event3: 1 304 0|0 0 0|" ] || echo "sent: $(cat "$W/sent" 2>&1)" )"

rm -f "$W/sent"; touch "$W/menu"; out=$(run); rc=$?
t "the menu in front: refused, and nothing is pressed" \
  "$( [ "$rc" != 0 ] || echo "status 0: $out"; echo "$out" | grep -F "the menu is in front" >/dev/null || echo "the output: $out"
      [ ! -e "$W/sent" ] || echo "sent: $(cat "$W/sent")" )"

rm -f "$W/sent" "$W/menu" "$W/patcher"; out=$(run); rc=$?
t "no patcher running: refused, and nothing is pressed" \
  "$( [ "$rc" != 0 ] || echo "status 0: $out"; echo "$out" | grep -F "the patcher is not running" >/dev/null || echo "the output: $out"
      [ ! -e "$W/sent" ] || echo "sent: $(cat "$W/sent")" )"

rm -f "$W/sent"; touch "$W/patcher"; echo "another pad" > "$W/sys/event3/device/name"; out=$(run); rc=$?
t "no input node of the pad's name: refused, and nothing is pressed" \
  "$( [ "$rc" != 0 ] || echo "status 0: $out"; echo "$out" | grep -F "no input node named TRIMUI Player1" >/dev/null || echo "the output: $out"
      [ ! -e "$W/sent" ] || echo "sent: $(cat "$W/sent")" )"

echo "1..$n"
exit $fail
