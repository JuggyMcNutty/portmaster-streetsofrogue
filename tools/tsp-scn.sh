#!/bin/bash
# tsp-scn.sh: one run of the port on the handheld without hands (a "scenario"): started as the menu
# starts it, ended by the game itself, the player's saves and settings never written.
#   tools/tsp-scn.sh run     <name> <seconds> [options] [UA_X=value ...]   make, start, wait, fetch
#   tools/tsp-scn.sh make    <name> <seconds> [options] [UA_X=value ...]   only build/scn/<name>/ (no handheld)
#   tools/tsp-scn.sh compose <name>    the script to send, again, from the run's port.env and run.conf
#   tools/tsp-scn.sh start   <name>    arm the handheld and start the port: one SSH login
#   tools/tsp-scn.sh fetch   <name>    after the run: its log, screenshots, recordings; checks the card
#   tools/tsp-scn.sh clean             remove the runs' data folders from the card
# Options:
#   --data <folder>      the run's data folder on the card, .scn/<folder> (default: the run's name). It
#                        starts as a copy of the player's and is kept: a later run finds what an
#                        earlier one set in the game's own menus
#   --fresh              make that folder again from the player's
#   --shots "<s> ..."    screenshots, at these seconds after the game's start
#   --prof "<at> <s>"    one recording of the profiler, <s> seconds long, <at> seconds after the start
#   --presses "<script>" buttons in UA_INPUT_SCRIPT's syntax (deps/portmaster-unity/docs/runtime.md)
# A run's settings reach the game through port.env, as AGENTS.md says: made by `pmu port new` in a
# scratch copy of the committed port/ with the run's keys under [runtime], never in the tracked one.
# tools/tsp-scn-device.sh is the handheld's side: it puts the tracked port.env back by itself when
# the game ends, connection or not. Nothing logs in while a run is measured.
# Tell the owner before a run: the screen shows the game by itself for <seconds>.
set -u -o pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
OUT=${SCN_OUT:-$ROOT/build/scn}
CARD=/mnt/SDCARD/Roms/PORTS/streetsofrogue
SSH=$ROOT/tools/dev-ssh.sh
TRACKED=$ROOT/port/streetsofrogue/port.env
die() { echo "tsp-scn.sh: $*" >&2; exit 2; }
sum() { md5sum < "$1" | cut -d' ' -f1; }
name_ok() { case $1 in ''|*[!a-z0-9-]*) return 1 ;; esac; }
usage() { sed -n '2,22p' "$0" | sed 's/^# \{0,1\}//'; exit 2; }

gen() {   # gen <name> <seconds> [options] [UA_X=value ...]: build/scn/<name>/port.env and run.conf
    local name=${1:-} secs=${2:-} data fresh=0 shots='' prof='' presses='' keys=() kv S missing
    name_ok "$name" || die "a run's name is a-z, 0-9 and - only: '$name'"
    case $secs in ''|*[!0-9]*) die "seconds must be a number: '$secs'" ;; esac
    shift 2; data=$name
    keys=("UA_LEARN_SECS=$secs" "UA_INPUT_LOG=1")
    while [ $# -gt 0 ]; do
        case $1 in
            --data) data=${2:-}; shift 2 ;;
            --fresh) fresh=1; shift ;;
            --shots) shots=${2:-}; shift 2 ;;
            --prof) prof=${2:-}; shift 2 ;;
            --presses) presses=${2:-}; shift 2 ;;
            UA_*=*) keys+=("$1"); shift ;;
            *) die "not an option: $1" ;;
        esac
    done
    name_ok "$data" || die "a data folder's name is a-z, 0-9 and - only: '$data'"
    case $shots in *[!0-9\ ]*) die "--shots takes seconds: '$shots'" ;; esac
    [[ -z $prof || $prof =~ ^[0-9]+\ [0-9]+$ ]] || die "--prof takes \"<at> <seconds>\": '$prof'"
    keys+=("UA_DATA_DIR=$CARD/.scn/$data")
    [ -z "$presses" ] || keys+=("UA_INPUT_SCRIPT=$presses")
    [ -z "$prof" ] || keys+=("UA_PROF=250" "UA_PROF_SECS=${prof#* }" "UA_PROF_THREADS=UnityMain,UnityGfxDeviceW,ua_glthread,Job.Worker*,FMOD*")
    for kv in "${keys[@]}"; do
        case $kv in *[\"\\\']*) die "no quote or backslash in a value: $kv" ;; esac
    done
    # everything asked for is in order: only now is anything made
    S=$OUT/$name; rm -rf "${S:?}/port"; mkdir -p "$S/port"
    for kv in "${keys[@]}"; do printf '%s = "%s"\n' "${kv%%=*}" "${kv#*=}"; done > "$S/runtime.add"
    git -C "$ROOT" archive HEAD port | tar -x -C "$S/port" --strip-components=1 || die "git archive failed"
    awk -v f="$S/runtime.add" '{ print } /^\[runtime\]$/ { while ((getline l < f) > 0) print l }' \
        "$S/port/port.toml" > "$S/port.toml.new" && mv "$S/port.toml.new" "$S/port/port.toml"
    # shellcheck disable=SC1091
    ( . "$ROOT/tools/env.sh" && cd "$ROOT" && pmu port new streetsofrogue --data gamefiles --out "$S/port" ) \
        > "$S/port-new.log" 2>&1 || die "pmu port new failed: $S/port-new.log"
    cp "$S/port/streetsofrogue/port.env" "$S/port.env"
    # the run's port.env is the tracked one and one line more for each key, or it is not sent
    missing=$(grep -v -x -F -f "$S/port.env" "$TRACKED" || true)
    [ -z "$missing" ] || die "the run's port.env lost lines of the tracked one: $missing"
    for kv in "${keys[@]}"; do
        grep -q "^export ${kv%%=*}=" "$S/port.env" || die "pmu wrote no line for ${kv%%=*}"
    done
    [ $(($(wc -l < "$S/port.env") - $(wc -l < "$TRACKED"))) = "${#keys[@]}" ] ||
        die "the run's port.env is not the tracked one plus ${#keys[@]} lines: diff $TRACKED $S/port.env"
    printf "secs='%s'\ndata='%s'\nfresh='%s'\nshots='%s'\nprof='%s'\n" "$secs" "$data" "$fresh" "$shots" "$prof" > "$S/run.conf"
}

compose() {   # compose <name>: build/scn/<name>/arm.sh, the one script that goes to the handheld
    local S=$OUT/${1:-} secs='' data='' fresh='' shots='' prof=''
    [ -n "${1:-}" ] && [ -f "$S/port.env" ] && [ -f "$S/run.conf" ] || die "no run '${1:-}' was made (tsp-scn.sh make)"
    # shellcheck disable=SC1091
    . "$S/run.conf"
    ! grep -q -x 'SCN_PORT_ENV' "$S/port.env" || die "the run's port.env has the line that ends it in the script"
    {
        echo '#!/bin/sh'
        echo "# made by tools/tsp-scn.sh for the run '$1': the run's settings, its port.env, then tools/tsp-scn-device.sh"
        echo "SCN_SECS='$secs'; SCN_VARIANT='$data'; SCN_FRESH='$fresh'; SCN_SHOTS='$shots'; SCN_PROF='$prof'"
        echo "SCN_MD5_TRACKED='$(sum "$TRACKED")'; SCN_MD5_NEW='$(sum "$S/port.env")'"
        echo "cat > \"\${SCN_G:-$CARD}/port.env.scn\" <<'SCN_PORT_ENV'"
        cat "$S/port.env"
        echo 'SCN_PORT_ENV'
        sed '1d' "$ROOT/tools/tsp-scn-device.sh"
    } > "$S/arm.sh"
    sh -n "$S/arm.sh" || die "the composed script does not parse: $S/arm.sh"
}

start() {   # start <name>
    [ -n "${1:-}" ] && [ -f "$OUT/$1/arm.sh" ] || die "no run '${1:-}' was made (tsp-scn.sh make)"
    "$SSH" "$OUT/$1/arm.sh"
}

fetch() {   # fetch <name>
    local S=$OUT/${1:-} meta f
    [ -n "${1:-}" ] && [ -d "$S" ] || die "no run '${1:-}'"
    meta=$("$SSH" -c "cat /tmp/scn.done 2>/dev/null || echo not-ended; pidof MainUI >/dev/null && echo menu-up || echo menu-gone; ls '$CARD' | grep -E '^(shot-[0-9]+\.ppm|prof-[0-9]+\.txt)\$'; true") ||
        die "the handheld did not answer"
    echo "$meta" | sed 's/^/  on the handheld: /'
    case $meta in not-ended*) die "the run has not ended: nothing fetched" ;; esac
    echo "$meta" > "$S/done.txt"
    rm -f "$S"/shot-*.ppm "$S"/shot-*.png "$S"/prof-*.txt "$S/run.log" "$S/watch.log"
    # one stream: the game's log, the watcher's, the screenshots and the recordings
    "$SSH" -c "cd '$CARD' && { cp /tmp/scn-watch.log scn-watch.log 2>/dev/null || : > scn-watch.log; } && set -- log.txt scn-watch.log && for f in shot-*.ppm prof-*.txt; do [ -f \"\$f\" ] && set -- \"\$@\" \"\$f\"; done; tar -cf - \"\$@\" | gzip -1" > "$S/fetch.tgz" ||
        die "fetching failed: the files are still on the handheld"
    gzip -dc "$S/fetch.tgz" | tar -xf - -C "$S" || die "what was fetched does not unpack: $S/fetch.tgz"
    [ -s "$S/log.txt" ] || die "no log came: $S/fetch.tgz"
    mv "$S/log.txt" "$S/run.log"; mv "$S/scn-watch.log" "$S/watch.log"; rm -f "$S/fetch.tgz"
    for f in "$S"/shot-*.ppm; do
        [ -f "$f" ] || continue
        magick "$f" "${f%.ppm}.png" && rm -f "$f"
    done
    # only now, with everything here, the handheld's copies go
    "$SSH" -c "cd '$CARD' && rm -f scn-watch.log shot-*.ppm prof-*.txt" || echo "tsp-scn.sh: the fetched files are still on the handheld" >&2
    case $meta in
        *"md5=$(sum "$TRACKED")"*) echo "  the card's port.env is the tracked one again" ;;
        *) echo "tsp-scn.sh: THE CARD'S port.env IS NOT THE TRACKED ONE: put it back before anything else" >&2; return 3 ;;
    esac
    find "$S" -maxdepth 1 \( -name 'run.log' -o -name 'watch.log' -o -name 'shot-*.png' -o -name 'prof-*.txt' \) -printf '%f ' | sort; echo
    "$ROOT/tools/fps-sum.sh" "$S/run.log" | tail -n 1
    grep -E '^game exited' "$S/run.log" || echo "tsp-scn.sh: the log has no 'game exited' line" >&2
}

case ${1:-} in
    make) shift; gen "$@"; compose "$1"; echo "made $OUT/$1: port.env ($(sum "$OUT/$1/port.env")), arm.sh" ;;
    compose) compose "${2:-}"; echo "made $OUT/$2/arm.sh" ;;
    start) start "${2:-}" ;;
    fetch) fetch "${2:-}" ;;
    run)
        shift; gen "$@"; compose "$1"; start "$1" || die "the handheld refused or did not answer: nothing was started"
        secs=$2; echo "tsp-scn.sh: started at $(date '+%T'); no login for $((secs + 30)) s"
        sleep $((secs + 30))
        i=0
        while [ $i -lt 12 ]; do   # an idle handheld can be off Wi-Fi for up to a minute
            if out=$("$SSH" -c 'cat /tmp/scn.done 2>/dev/null') && [ -n "$out" ]; then break; fi
            sleep 20; i=$((i + 1))
        done
        fetch "$1" ;;
    clean)
        "$SSH" -c "if pidof ua_host >/dev/null || [ -e '$CARD/port.env.tracked' ]; then echo 'a run is not over: nothing removed'; exit 1; fi; rm -rf '$CARD/.scn'; [ ! -e '$CARD/.scn' ] && echo 'the runs data folders are gone from the card'" ;;
    *) usage ;;
esac
