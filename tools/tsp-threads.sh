#!/bin/sh
# tsp-threads.sh: what runs on the handheld while the port's game is in front, over 5 seconds.
#   tools/dev-ssh.sh tools/tsp-threads.sh
# Read-only (/proc and /sys); its four notes in /tmp are removed at the end. It goes to `sh -s`,
# so it takes no arguments. busybox ash: no stat, no timeout.
# Prints the game's threads by CPU (100 = one whole core) with their minor page faults a second,
# the other processes that used a CPU, the cores' clocks, the temperature and the memory.
# Its own shell uses 3 to 4 % of a core while it runs: not during a timed recording.
n=5
name=ua_host
p=$(pidof "$name") || { echo "$name is not running"; exit 1; }
p=${p%% *}
threads() {
    for t in /proc/"$p"/task/[0-9]*; do
        { read -r s < "$t/stat"; } 2>/dev/null || continue
        c=${s#*(}; c=${c%)*}; r=${s##*) }
        # shellcheck disable=SC2086
        set -- $r
        echo "${t##*/}|$(( ${12} + ${13} ))|$8|$c"
    done
}
procs() {
    for d in /proc/[0-9]*; do
        { read -r s < "$d/stat"; } 2>/dev/null || continue
        c=${s#*(}; c=${c%)*}; r=${s##*) }
        # shellcheck disable=SC2086
        set -- $r
        echo "${d##*/}|$(( ${12} + ${13} ))|$c"
    done
}
threads > /tmp/tc.a; procs > /tmp/tc.pa
sleep "$n"
threads > /tmp/tc.b; procs > /tmp/tc.pb
echo "$name pid $p over $n s: $(wc -l < /tmp/tc.b) threads; CPU (100 = one core), minor faults a second, thread:"
awk -F'|' -v n="$n" 'NR == FNR { a[$1] = $2; f[$1] = $3; next }
  ($1 in a) { d = $2 - a[$1]; m = $3 - f[$1]; sum += d; if (d > 0 || m > 0) printf "%6.1f %7.0f  %s (%s)\n", d / n, m / n, $4, $1 }
  END { printf "%6.1f          all of its threads together\n", sum / n }' /tmp/tc.a /tmp/tc.b | sort -n -r | head -n 24
echo "other processes that used a CPU:"
awk -F'|' -v n="$n" -v p="$p" 'NR == FNR { a[$1] = $2; next }
  ($1 in a) && $1 != p { d = $2 - a[$1]; if (d > 0) printf "%6.1f  %s (%s)\n", d / n, $3, $1 }' /tmp/tc.pa /tmp/tc.pb | sort -n -r | head -n 10
echo "cores online: $(cat /sys/devices/system/cpu/online)"
for c in /sys/devices/system/cpu/cpu[0-9]*; do
    [ -r "$c/cpufreq/scaling_cur_freq" ] || continue
    echo "${c##*/}: $(cat "$c/cpufreq/scaling_cur_freq") kHz now, $(cat "$c/cpufreq/scaling_min_freq") - $(cat "$c/cpufreq/scaling_max_freq"), governor $(cat "$c/cpufreq/scaling_governor")"
done
echo "temperature: $(cat /sys/class/thermal/thermal_zone0/temp); load: $(cat /proc/loadavg)"
grep -E 'MemAvailable|SwapFree' /proc/meminfo | tr '\n' ' '; echo
rm -f /tmp/tc.a /tmp/tc.b /tmp/tc.pa /tmp/tc.pb
