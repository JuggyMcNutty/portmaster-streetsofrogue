#!/bin/bash
# blit-by-gpu.sh: the port's pre_convert hook (port/hooks/blit-by-gpu.sh), sourced as the setup
# sources it: in the setup's own shell, with setup.env's ANDROID_DATA_ARGS there. The handheld's
# GPU is a stand-in: a folder for /dev and one for /sys/class/drm, which the hook takes from two
# variables. Nothing of the game is needed.
set -u
ROOT=$(cd "$(dirname "$0")/.." && pwd)
H=$ROOT/port/hooks/blit-by-gpu.sh
T=$(mktemp -d) || exit 1
trap 'rm -rf "$T"' EXIT
fail=0; n=0
t() {   # t <what is checked> <findings: empty when it holds>
    n=$((n + 1))
    if [ -z "$2" ]; then echo "ok $n - $1"; else echo "not ok $n - $1:"; echo "$2" | sed 's/^/#   /'; fail=1; fi
}
gpu() {   # gpu <name> [node] [<drm device>=<its driver> ...]: a handheld's /dev and /sys/class/drm; prints the folder
    local g=$T/$1 a; shift
    mkdir -p "$g/dev" "$g/drm" "$g/drivers"; : > "$g/drm/version"
    for a in "$@"; do
        case $a in
            node) : > "$g/dev/pvrsrvkm" ;;
            *=*) mkdir -p "$g/drivers/${a#*=}" "$g/drm/${a%%=*}/device" &&
                 ln -s "../../../drivers/${a#*=}" "$g/drm/${a%%=*}/device/driver" ;;
        esac
    done
    echo "$g"
}
hook() {   # hook <gpu's folder> <the options as setup.env has them> ...: the options afterwards, then the hook's lines
    local g=$1; shift
    HOOK=$H BLIT_PVR_NODE=$g/dev/pvrsrvkm BLIT_DRM_CLASS=$g/drm bash -c '
        ANDROID_DATA_ARGS=("$@")
        fail() { echo "PATCH_FAIL_MSG:$1"; exit 1; }
        . "$HOOK" || fail "the hook ended with a status"
        for a in "${ANDROID_DATA_ARGS[@]}"; do echo "ARG:$a"; done' hook "$@" 2>&1
}
args() { echo "$1" | sed -n 's/^ARG://p' | tr '\n' ' ' | sed 's/ $//'; }   # args <output>: the options after the hook
said() { echo "$1" | grep -q "^the first screens: $2" || echo "no line \"the first screens: $2\" in: $1"; }

g=$(gpu r36h card0=rockchip-drm renderD128=rockchip-drm)
out=$(hook "$g" --blit always); rc=$?
t "an R36H's GPU (DRM devices of rockchip-drm, no PowerVR node): the game is packed with --blit always" \
  "$( [ "$rc" = 0 ] || echo "status $rc"; [ "$(args "$out")" = "--blit always" ] || echo "the options: $(args "$out")"
      said "$out" "no PowerVR GPU" )"

g=$(gpu node node card0=sunxi-drm)
out=$(hook "$g" --blit always); rc=$?
t "PowerVR's own node, /dev/pvrsrvkm: --blit auto, Unity's blit only once the game sets a size" \
  "$( [ "$rc" = 0 ] || echo "status $rc"; [ "$(args "$out")" = "--blit auto" ] || echo "the options: $(args "$out")"
      said "$out" "a PowerVR GPU" )"

g=$(gpu smartpro card0=pvrsrvkm controlD64=pvrsrvkm renderD128=pvrsrvkm)
out=$(hook "$g" --blit always); rc=$?
t "a Smart Pro's GPU under spruceOS (no node, DRM devices of pvrsrvkm): --blit auto" \
  "$( [ "$rc" = 0 ] || echo "status $rc"; [ "$(args "$out")" = "--blit auto" ] || echo "the options: $(args "$out")"
      said "$out" "a PowerVR GPU" )"

out=$(hook "$(gpu alike card0=notpvrsrvkm renderD128=pvrsrvkm-dc)" --blit always); rc=$?
t "drivers whose names only hold PowerVR's are not it: --blit always" \
  "$( [ "$rc" = 0 ] || echo "status $rc"; [ "$(args "$out")" = "--blit always" ] || echo "the options: $(args "$out")" )"

out=$(hook "$g" --first 1 --blit always --last); rc=$?
t "the converter's other options stay as port.toml has them: only the word after --blit changes" \
  "$( [ "$rc" = 0 ] || echo "status $rc"
      [ "$(args "$out")" = "--first 1 --blit auto --last" ] || echo "the options: $(args "$out")" )"

g=$(gpu other card0=rockchip-drm)
out=$(hook "$g" --blit auto); rc=$?
t "the hook's choice, not port.toml's word: without a PowerVR GPU --blit auto becomes always" \
  "$( [ "$rc" = 0 ] || echo "status $rc"; [ "$(args "$out")" = "--blit always" ] || echo "the options: $(args "$out")"
      said "$out" "no PowerVR GPU" )"

out=$(hook "$g" --first 1); rc=$?
out2=$(hook "$(gpu node2 node)"); rc2=$?
t "no --blit among the options (port.toml without the word, or no option at all): the hook adds its own" \
  "$( [ "$rc" = 0 ] && [ "$rc2" = 0 ] || echo "status $rc and $rc2"
      [ "$(args "$out")" = "--first 1 --blit always" ] || echo "the options without a PowerVR GPU: $(args "$out")"
      [ "$(args "$out2")" = "--blit auto" ] || echo "the options with one, from none: $(args "$out2")" )"

S=$ROOT/port/streetsofrogue/setup
t "the port's setup has the hook: port.toml names it at pre_convert, and the generated copy is the same file" \
  "$( grep -q '^hooks = {.*pre_convert = "hooks/blit-by-gpu.sh".*}$' "$ROOT/port/port.toml" || echo "port.toml's [files] hooks does not name it at pre_convert"
      cmp -s "$H" "$S/hooks/pre_convert" || echo "port/streetsofrogue/setup/hooks/pre_convert is not port/hooks/blit-by-gpu.sh (pmu port new)" )"

# A setup that is interrupted after its conversion goes on without the hook (the setup asks it inside
# that step only): what setup.env has is then what the converter gets, on every handheld.
t "a setup continued after its conversion packs with --blit always: port.toml's and setup.env's own word" \
  "$( grep -q '^args = \["--blit", "always"\]$' "$ROOT/port/port.toml" || echo "port.toml's [android_data] args: $(grep '^args = ' "$ROOT/port/port.toml")"
      grep -q '^ANDROID_DATA_ARGS=(--blit always)$' "$S/setup.env" || echo "setup.env: $(grep '^ANDROID_DATA_ARGS=' "$S/setup.env")" )"

# The setup as generated: its own hook function, its setup.env and its copy of the hook, in one
# shell as patchscript has them. The hook's word must be the one the converter is then given.
gen() {   # gen <gpu's folder>: the converter's options after the generated setup's pre_convert
    BLIT_PVR_NODE=$1/dev/pvrsrvkm BLIT_DRM_CLASS=$1/drm bash -c '
        S=$1; step() { :; }; fail() { echo "PATCH_FAIL_MSG:$1"; exit 1; }
        eval "$(sed -n "/^hook() {/,/^}/p" "$S/patchscript")"
        . "$S/setup.env"
        hook pre_convert
        for a in "${ANDROID_DATA_ARGS[@]}"; do echo "ARG:$a"; done' gen "$S" 2>&1
}
before=$(grep -n '^  hook pre_convert$' "$S/patchscript" | cut -d: -f1)
pack=$(grep -n 'pm android-data .*"\${ANDROID_DATA_ARGS\[@\]}"' "$S/patchscript" | cut -d: -f1)
t "the generated setup gives the converter the hook's word: auto on a Smart Pro, always on an R36H" \
  "$( [ "$(args "$(gen "$T/smartpro")")" = "--blit auto" ] || echo "on the Smart Pro's stand-in: $(gen "$T/smartpro" | tr '\n' ' ')"
      [ "$(args "$(gen "$T/r36h")")" = "--blit always" ] || echo "on the R36H's stand-in: $(gen "$T/r36h" | tr '\n' ' ')"
      [ -n "$before" ] && [ -n "$pack" ] && [ "$before" -lt "$pack" ] || echo "patchscript: hook pre_convert at line '$before', the converter's call with the options at line '$pack'" )"

echo "1..$n"
exit $fail
