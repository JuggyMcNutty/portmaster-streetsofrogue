#!/bin/sh
# assembly-csharp.sh: the port's patches of the game's code (port/patch/assembly-csharp.sh), run as
# the setup runs them: <the game's Managed folder> <an empty folder> <the port's folder>. The checks
# on the game's own file run only where gamefiles/ is; the others need nothing of the game.
set -u
ROOT=$(cd "$(dirname "$0")/.." && pwd)
P=${PATCH:-$ROOT/port/patch/assembly-csharp.sh}      # PATCH: a broken copy, to test this test
G=$ROOT/gamefiles/StreetsOfRogueLinux_Data/Managed
F=Assembly-CSharp.dll
W=$(mktemp -d) || exit 1
trap 'rm -rf "$W"' EXIT
fail=0; n=0
t() {   # t <what is checked> <findings: empty when it holds>
    n=$((n + 1))
    if [ -z "$2" ]; then echo "ok $n - $1"; else echo "not ok $n - $1:"; echo "$2" | sed 's/^/#   /'; fail=1; fi
}
sum() { md5sum < "$1" | cut -d' ' -f1; }
hex() { dd if="$1" bs=1 skip="$2" count="$3" 2>/dev/null | od -An -v -tx1 | tr -d ' \n'; }
# the shell that runs it: SH=dash, SH='busybox sh' for another handheld's
SH=${SH:-sh}
# where two files differ, as the names of the places the patches may touch
places() {
    cmp -l "$1" "$2" 2>&1 | awk '
        { a = $1 - 1; p = "elsewhere, at " a }
        a >= 785520 && a < 785525 { p = "galaxy" }
        a >= 411869 && a < 411886 { p = "buffs" }
        a >= 1054249 && a < 1054285 { p = "tooltip" }
        a >= 1758168 && a < 1759020 { p = "hud" }
        a >= 4024812 && a < 4024828 { p = "camera" }
        !(p in s) { s[p] = 1; print p }' | sort | head -n 8 | tr '\n' ' '
}
mkdir -p "$W/m" "$W/o" "$W/m0" "$W/o0" "$W/port" "$W/keep" "$W/o1" "$W/o2" "$W/o3"
: > "$W/keep/keep-16x9"

# a file the patch does not know: copied as it is
head -c 900000 /dev/urandom > "$W/m/$F"
out=$($SH "$P" "$W/m" "$W/o" "$W/port" 2>&1); rc=$?
t "another build's file is copied as it is, with status 0 and one ok line" \
  "$( [ "$rc" = 0 ] || echo "status $rc"
      cmp -s "$W/m/$F" "$W/o/$F" || echo "the copy differs from the file"
      [ "$(echo "$out" | grep -c '^ok ')" = 1 ] && echo "$out" | grep -q 'not the build.*left as it is' || echo "output: $out" )"

# no file at all: the setup must stop
out=$($SH "$P" "$W/m0" "$W/o0" "$W/port" 2>&1); rc=$?
t "a Managed folder without the file ends with a FAIL line and a status that stops the setup" \
  "$( [ "$rc" != 0 ] || echo "status 0"; echo "$out" | grep -q '^FAIL ' || echo "output: $out" )"

# the bytes in the script are the ones its source makes
t "the HUD's bytes in the script are tools/aspect-il.py's" \
  "$( python3 "$ROOT/tools/aspect-il.py" > "$W/want" 2>&1 || echo "tools/aspect-il.py failed"
      sed -n "/^hud='/,/'\$/p" "$P" | grep '^\\' | sed "s/'\$//" > "$W/have"
      cmp "$W/want" "$W/have" 2>&1 )"

# only the tools of the shell's own and these four: a handheld's busybox has failed at another
mkdir "$W/bin"; for c in cp dd md5sum cut; do ln -s "$(command -v $c)" "$W/bin/$c"; done
real=$(command -v "${SH%% *}")
if [ -f "$G/$F" ]; then
    before=$(sum "$G/$F")
    out=$($SH "$P" "$G" "$W/o1" "$W/port" 2>&1); rc=$?
    t "the game's file: status 0, and an ok line each for GalaxyManager.Update and the 4:3 picture" \
      "$( [ "$rc" = 0 ] || echo "status $rc"
          echo "$out" | grep -q '^ok .*GalaxyManager.Update' && echo "$out" | grep -q '^ok .*4:3' || echo "output: $out" )"
    t "the game's file: it differs in the five places and nowhere else" \
      "$( p=$(places "$G/$F" "$W/o1/$F"); [ "$p" = "buffs camera galaxy hud tooltip " ] || echo "differs in: $p" )"
    t "the game's file: the Galaxy call's five bytes are no-ops before the ret" \
      "$( b=$(hex "$W/o1/$F" 785520 6); [ "$b" = 00000000002a ] || echo "the six bytes there: $b" )"
    t "the game's file: the camera compares with 1.3" \
      "$( b=$(hex "$W/o1/$F" 4024812 16); [ "$b" = 226666a63f0c00000000000000000000 ] || echo "the bytes there: $b" )"
    out=$($SH "$P" "$G" "$W/o2" "$W/keep" 2>&1); rc=$?
    t "keep-16x9 in the port's folder: the Galaxy call alone is changed, and a line says so" \
      "$( [ "$rc" = 0 ] || echo "status $rc"
          p=$(places "$G/$F" "$W/o2/$F"); [ "$p" = "galaxy " ] || echo "differs in: $p"
          [ "$(hex "$W/o2/$F" 785520 6)" = 00000000002a ] || echo "the Galaxy call is not left out"
          echo "$out" | grep -q '^ok .*keep-16x9' || echo "output: $out" )"
    # a script whose result is not the one it knows: the game's file as it was
    sed 's/^\(patched[a-z0-9]*\)=.*/\1=0/' "$P" > "$W/broken.sh"
    out=$($SH "$W/broken.sh" "$G" "$W/o3" "$W/port" 2>&1); rc=$?
    t "a result that does not check: the game's file as it was, with status 0" \
      "$( [ "$rc" = 0 ] || echo "status $rc"
          cmp "$G/$F" "$W/o3/$F" 2>&1; echo "$out" | grep -q 'left as it is' || echo "output: $out" )"
    mkdir -p "$W/o4"
    out=$(PATH=$W/bin "$real" "$P" "$G" "$W/o4" "$W/port" 2>&1)
    t "with cp, dd, md5sum and cut alone the result is the same" \
      "$( cmp "$W/o1/$F" "$W/o4/$F" 2>&1 && echo "$out" | grep -q '^ok .*4:3' || echo "output: $out" )"
    t "the game's file in gamefiles/ is as it was" "$( [ "$(sum "$G/$F")" = "$before" ] || echo "its checksum changed" )"
else
    echo "# the checks on the game's own $F skipped: no gamefiles/"
fi
echo "1..$n"
exit $fail
