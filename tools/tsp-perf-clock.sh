#!/bin/sh
# tsp-perf-clock.sh: gives the game that runs now the clock of spruceOS's CPU Mode Performance,
# 1.8 GHz (platform/SmartPro.cfg: CPU_PERF_MAX_FREQ=1800000), on a handheld whose Ports system is
# set to Overclock (2.0 GHz). For measuring what a player with spruceOS's own setting gets.
# It runs ON the handheld, once, before a measured stretch:   tools/dev-ssh.sh tools/tsp-perf-clock.sh
# Nothing on the card changes: the menu puts its own mode back when the game ends, and the next
# start applies the Ports system's mode again.
P=${CLOCK_POLICY:-/sys/devices/system/cpu/cpufreq/policy0}
K=${CLOCK_KHZ:-1800000}
F=$P/scaling_max_freq
die() { echo "tsp-perf-clock: $*" >&2; exit 1; }
pidof ua_host >/dev/null || die "no game runs: nothing set"
case " $(cat "$P/scaling_available_frequencies") " in
    *" $K "*) ;;
    *) die "$K is not one of the policy's clocks: nothing set" ;;
esac
state() { echo "$1 $(cat "$P/scaling_governor"), $(cat "$P/scaling_min_freq") to $(cat "$F"), now $(cat "$P/scaling_cur_freq")"; }
state "before:"
# spruceOS locks the policy's files with chmod a-w, and sysfs then refuses root as well: the write
# bit goes on for the one write and off again, as spruce's own unlock_governor and lock_governor do
case $(ls -l "$F") in -r-*) locked=1 ;; *) locked=0 ;; esac
chmod u+w "$F"
echo "$K" > "$F"; rc=$?
[ "$locked" = 0 ] || chmod a-w "$F"
[ "$rc" = 0 ] || die "the write failed"
sleep "${CLOCK_WAIT:-1}"
state "after:"
now=$(cat "$P/scaling_cur_freq")
[ "$now" = "$K" ] || die "the clock is $now, not $K"
