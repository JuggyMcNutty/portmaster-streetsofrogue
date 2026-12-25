#!/bin/sh
# fps-sum.sh: tools/fps-sum.sh on lines in the form ua_host writes every UA_FPS seconds. The numbers
# in the lines below are made up; no log of the game is needed.
set -u
ROOT=$(cd "$(dirname "$0")/.." && pwd)
S=$ROOT/tools/fps-sum.sh
W=$(mktemp -d) || exit 1
trap 'rm -rf "$W"' EXIT
fail=0; n=0
t() {   # t <what is checked> <findings: empty when it holds>
    n=$((n + 1))
    if [ -z "$2" ]; then echo "ok $n - $1"; else echo "not ok $n - $1:"; echo "$2" | sed 's/^/#   /'; fail=1; fi
}
cat > "$W/log" <<'EOF'
[host] some other line
[fps] 7.9 fps, frame 126.6 avg / 691.3 p99 / 691.3 worst ms, late 79 hitch 78, gc 0 heap 144 MB (79 frames, 80 total, 10 s) rss 800 MB, p50 102.0 p90 156.3 ms
[fps] 10.0 fps, frame 100.0 avg / 120.0 p99 / 130.0 worst ms, late 100 hitch 99, gc 0 heap 160 MB (100 frames, 180 total, 20 s) rss 807 MB, p50 101.0 p90 109.0 ms
[hitch] a line between them
[fps] 20.0 fps, frame 50.0 avg / 70.0 p99 / 80.0 worst ms, late 200 hitch 10, gc 1 heap 160 MB (200 frames, 380 total, 30 s) rss 810 MB, p50 50.0 p90 60.0 ms
[fps] 19.0 fps, frame 52.6 avg / 75.0 p99 / 90.0 worst ms, late 190 hitch 12, gc 0 heap 170 MB (190 frames, 570 total, 40 s) rss 820 MB, p50 51.0 p90 58.0 ms
EOF
out=$(sh "$S" "$W/log" 2>&1); rc=$?
t "the whole log: status 0, one row for each of the four windows, under one heading" \
  "$( [ "$rc" = 0 ] || echo "status $rc"; [ "$(echo "$out" | grep -c -E '^ *[0-9]+ +[0-9.]+ ')" = 4 ] || echo "rows: $out"
      echo "$out" | sed -n '1p' | grep -q 'fps' || echo "no heading: $(echo "$out" | sed -n '1p')" )"
t "the whole log: a row carries the window's end, rate, average, median, 90th, 99th, worst, frames and memory" \
  "$( echo "$out" | grep -q -E '^ *30 +20\.0 +50\.0 +50\.0 +60\.0 +70\.0 +80\.0 +200 +810$' || echo "the 30 s row: $(echo "$out" | grep -E '^ *30 ')" )"
t "the whole log: the last line sums it up (569 frames in 40.0 s, the windows' median of medians, the worst frame)" \
  "$( [ "$(echo "$out" | tail -n 1)" = "0 to 40 s: 4 windows, 569 frames in 40.0 s = 14.2 fps; median frame 76.0 ms (the middle of the windows' medians), worst 691.3 ms" ] || echo "the last line: $(echo "$out" | tail -n 1)" )"
out=$(sh "$S" "$W/log" 20 40 2>&1); rc=$?
t "from 20 to 40 s: only the windows that end after 20 s and by 40 s" \
  "$( [ "$rc" = 0 ] || echo "status $rc"; [ "$(echo "$out" | grep -c -E '^ *[0-9]+ +[0-9.]+ ')" = 2 ] || echo "rows: $out"
      [ "$(echo "$out" | tail -n 1)" = "20 to 40 s: 2 windows, 390 frames in 20.0 s = 19.5 fps; median frame 50.5 ms (the middle of the windows' medians), worst 90.0 ms" ] || echo "the last line: $(echo "$out" | tail -n 1)" )"
# ua_host prints a window's end in whole seconds, and now and then the count steps by 11 where
# the window was 10 s long: the time summed up is the frames' own (frames x their average)
cat > "$W/step" <<'EOF'
[fps] 29.9 fps, frame 33.4 avg / 40.0 p99 / 44.0 worst ms, late 0 hitch 0, gc 0 heap 160 MB (300 frames, 900 total, 160 s) rss 999 MB, p50 33.7 p90 35.0 ms
[fps] 29.9 fps, frame 33.4 avg / 40.0 p99 / 44.0 worst ms, late 0 hitch 0, gc 0 heap 160 MB (300 frames, 1200 total, 171 s) rss 999 MB, p50 33.7 p90 35.0 ms
[fps] 29.9 fps, frame 33.4 avg / 40.0 p99 / 44.0 worst ms, late 0 hitch 0, gc 0 heap 160 MB (300 frames, 1500 total, 181 s) rss 999 MB, p50 33.7 p90 35.0 ms
EOF
out=$(sh "$S" "$W/step" 160 181 2>&1)
t "a window whose printed end steps by 11 s: the rate is the frames' own, 29.9, not 600 frames in 21 s" \
  "$( [ "$(echo "$out" | tail -n 1)" = "160 to 181 s: 2 windows, 600 frames in 20.0 s = 29.9 fps; median frame 33.7 ms (the middle of the windows' medians), worst 44.0 ms" ] || echo "the last line: $(echo "$out" | tail -n 1)" )"
echo "[host] nothing else" > "$W/empty"
out=$(sh "$S" "$W/empty" 2>&1); rc=$?
t "a log without such lines: said so, with a status that is not 0" "$( [ "$rc" != 0 ] || echo "status 0"; echo "$out" | grep -q 'no \[fps\] line' || echo "output: $out" )"
echo "1..$n"
exit $fail
