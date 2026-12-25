#!/bin/sh
# fps-sum.sh <log> [<from s> [<to s>]]: the frame-rate lines of a run's log as a table, and one line
# that sums them up. ua_host writes such a line every UA_FPS seconds (10 in this port):
#   [fps] 19.4 fps, frame 51.5 avg / 78.8 p99 / 82.7 worst ms, ... (194 frames, 2975 total, 300 s) rss 1016 MB, p50 50.3 p90 57.0 ms
# A window counts when it ends after <from> and by <to> seconds from the first frame, so a run's
# start, its loads and its screenshots can be left out. Values are read by the words beside them,
# not by their place in the line.
set -u
log=${1:?usage: fps-sum.sh <log> [<from s> [<to s>]]}
[ -r "$log" ] || { echo "fps-sum.sh: no log $log" >&2; exit 2; }
awk -v from="${2:-0}" -v to="${3:-0}" '
/^\[fps\] / {
    fps = $2; avg = p99 = worst = frames = secs = rss = p50 = p90 = "?"
    for (i = 3; i <= NF; i++) {
        if ($i == "avg") avg = $(i - 1)
        else if ($i == "p99") p99 = $(i - 1)
        else if ($i == "worst") worst = $(i - 1)
        else if ($i == "frames,") { frames = $(i - 1); sub(/^\(/, "", frames) }
        else if ($i == "s)") secs = $(i - 1)
        else if ($i == "rss") rss = $(i + 1)
        else if ($i == "p50") p50 = $(i + 1)
        else if ($i == "p90") p90 = $(i + 1)
    }
    seen++
    last = secs + 0
    if (last <= from + 0 || (to + 0 > 0 && last > to + 0)) next
    if (!n) printf "%5s %6s %7s %7s %7s %7s %7s %7s %7s\n", "s", "fps", "avg ms", "p50", "p90", "p99", "worst", "frames", "rss MB"
    printf "%5s %6s %7s %7s %7s %7s %7s %7s %7s\n", secs, fps, avg, p50, p90, p99, worst, frames, rss
    # the time summed up is the frames own (their number by their average): the window ends above
    # are whole seconds, and now and then step by 11 where a window was 10 s long
    n++; f += frames; d += frames * avg / 1000; if (worst + 0 > w) w = worst + 0
    med[n] = p50 + 0; end = last
}
END {
    if (!seen) { print "fps-sum.sh: no [fps] line in the log"; exit 1 }
    if (!n) { printf "fps-sum.sh: no window ends after %s s%s\n", from, (to + 0 > 0 ? " and by " to " s" : ""); exit 1 }
    for (i = 2; i <= n; i++) { v = med[i]; for (j = i - 1; j >= 1 && med[j] > v; j--) med[j + 1] = med[j]; med[j + 1] = v }
    m = (n % 2) ? med[(n + 1) / 2] : (med[n / 2] + med[n / 2 + 1]) / 2
    printf "%s to %s s: %d windows, %d frames in %.1f s = %.1f fps; median frame %.1f ms (the middle of the windows%s medians), worst %.1f ms\n",
        from, end, n, f, d, f / d, m, "\047", w
}' "$log"
