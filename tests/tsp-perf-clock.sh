#!/bin/bash
# tsp-perf-clock.sh: tools/tsp-perf-clock.sh against stand-ins: a pidof that knows a "game" and a
# folder in place of the cpufreq policy. No handheld is needed. The folder's scaling_cur_freq is a
# plain file: the test writes what the kernel would answer.
set -u
ROOT=$(cd "$(dirname "$0")/.." && pwd)
S=$ROOT/tools/tsp-perf-clock.sh
W=$(mktemp -d) || exit 1
trap 'chmod -R u+w "$W"; rm -rf "$W"' EXIT
fail=0; n=0
t() {   # t <what is checked> <findings: empty when it holds>
    n=$((n + 1))
    if [ -z "$2" ]; then echo "ok $n - $1"; else echo "not ok $n - $1:"; echo "$2" | sed 's/^/#   /'; fail=1; fi
}
mkdir -p "$W/bin" "$W/policy0"
cat > "$W/bin/pidof" <<'EOF'
#!/bin/sh
# the game "runs" while $FAKE/game exists
[ "$1" = ua_host ] && [ -e "$FAKE/game" ] && echo 300 && exit 0
exit 1
EOF
chmod 755 "$W/bin/pidof"
P=$W/policy0
policy() {   # policy <the file's mode> <what the clock reads afterwards>: as a start in Overclock leaves it
    chmod -R u+w "$P"
    echo performance > "$P/scaling_governor"; echo 408000 > "$P/scaling_min_freq"
    echo "408000 600000 816000 1008000 1200000 1416000 1608000 1800000 2000000" > "$P/scaling_available_frequencies"
    echo 2000000 > "$P/scaling_max_freq"; echo "$2" > "$P/scaling_cur_freq"
    chmod "$1" "$P/scaling_max_freq"
}
run() { env PATH="$W/bin:$PATH" FAKE="$W" CLOCK_POLICY="$P" CLOCK_WAIT=0 "$@" sh "$S" 2>&1; }

touch "$W/game"; policy 444 1800000; out=$(run); rc=$?
t "a game runs and spruceOS has locked the file: 1800000 is written, and the file is locked again" \
  "$( [ "$rc" = 0 ] || echo "status $rc: $out"
      [ "$(cat "$P/scaling_max_freq")" = 1800000 ] || echo "scaling_max_freq holds $(cat "$P/scaling_max_freq")"
      [ "$(stat -c %a "$P/scaling_max_freq")" = 444 ] || echo "its mode is $(stat -c %a "$P/scaling_max_freq")"
      echo "$out" | grep -E '^before: .*408000 to 2000000' >/dev/null || echo "no line of the state before: $out"
      echo "$out" | grep -E '^after: .*408000 to 1800000, now 1800000' >/dev/null || echo "no line of the state after: $out" )"

policy 644 1800000; out=$(run); rc=$?
t "the file found writable stays writable" \
  "$( [ "$rc" = 0 ] || echo "status $rc: $out"
      [ "$(cat "$P/scaling_max_freq")" = 1800000 ] || echo "scaling_max_freq holds $(cat "$P/scaling_max_freq")"
      [ "$(stat -c %a "$P/scaling_max_freq")" = 644 ] || echo "its mode is $(stat -c %a "$P/scaling_max_freq")" )"

rm -f "$W/game"; policy 444 2000000; out=$(run); rc=$?
t "no game runs: refused, and nothing is written" \
  "$( [ "$rc" != 0 ] || echo "status 0: $out"; echo "$out" | grep -F "no game runs" >/dev/null || echo "the output: $out"
      [ "$(cat "$P/scaling_max_freq")" = 2000000 ] || echo "scaling_max_freq holds $(cat "$P/scaling_max_freq")"
      [ "$(stat -c %a "$P/scaling_max_freq")" = 444 ] || echo "its mode is $(stat -c %a "$P/scaling_max_freq")" )"

touch "$W/game"; policy 444 2000000; out=$(run); rc=$?
t "the clock does not follow the write: said, with a status that is not 0" \
  "$( [ "$rc" != 0 ] || echo "status 0: $out"; echo "$out" | grep -F "the clock is 2000000, not 1800000" >/dev/null || echo "the output: $out" )"

policy 444 2000000; out=$(run CLOCK_KHZ=1700000); rc=$?
t "a clock the policy does not have: refused, and nothing is written" \
  "$( [ "$rc" != 0 ] || echo "status 0: $out"; echo "$out" | grep -F "1700000 is not one of the policy's clocks" >/dev/null || echo "the output: $out"
      [ "$(cat "$P/scaling_max_freq")" = 2000000 ] || echo "scaling_max_freq holds $(cat "$P/scaling_max_freq")" )"

echo "1..$n"
exit $fail
