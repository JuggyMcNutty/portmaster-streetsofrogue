#!/bin/sh
# galaxy-quiet.sh: the port's one patch of the game's code (port/patch/galaxy-quiet.sh), run as the
# setup runs it: <the game's Managed folder> <an empty folder>. The checks on the game's own file
# run only where gamefiles/ is; the others need nothing of the game.
set -u
ROOT=$(cd "$(dirname "$0")/.." && pwd)
P=$ROOT/port/patch/galaxy-quiet.sh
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

# a file the patch does not know: copied as it is
mkdir -p "$W/m" "$W/o" "$W/m0" "$W/o0"
head -c 900000 /dev/urandom > "$W/m/$F"
out=$(sh "$P" "$W/m" "$W/o" 2>&1); rc=$?
t "another build's file is copied as it is, with status 0 and one ok line" \
  "$( [ "$rc" = 0 ] || echo "status $rc"
      cmp -s "$W/m/$F" "$W/o/$F" || echo "the copy differs from the file"
      [ "$(echo "$out" | grep -c '^ok ')" = 1 ] && echo "$out" | grep -q 'left as it is' || echo "output: $out" )"

# no file at all: the setup must stop
out=$(sh "$P" "$W/m0" "$W/o0" 2>&1); rc=$?
t "a Managed folder without the file ends with a FAIL line and a status that stops the setup" \
  "$( [ "$rc" != 0 ] || echo "status 0"; echo "$out" | grep -q '^FAIL ' || echo "output: $out" )"

if [ -f "$G/$F" ]; then
    mkdir -p "$W/o1"
    before=$(sum "$G/$F")
    out=$(sh "$P" "$G" "$W/o1" 2>&1); rc=$?
    t "the game's file: status 0 and an ok line that names GalaxyManager.Update" \
      "$( [ "$rc" = 0 ] || echo "status $rc"; echo "$out" | grep -q '^ok .*GalaxyManager.Update' || echo "output: $out" )"
    t "the game's file: the call's five bytes at 785520 are no-ops before the ret, and nothing else differs" \
      "$( b=$(dd if="$W/o1/$F" bs=1 skip=785520 count=6 2>/dev/null | od -An -tx1 | tr -d ' \n')
          [ "$b" = 00000000002a ] || echo "the six bytes there: $b"
          cmp -l "$G/$F" "$W/o1/$F" 2>&1 | awk '$1 - 1 < 785520 || $1 - 1 > 785524 { print "differs at " $1 - 1 }' | head -n 5 )"
    t "the game's file in gamefiles/ is as it was" "$( [ "$(sum "$G/$F")" = "$before" ] || echo "its checksum changed" )"
else
    echo "# the checks on the game's own $F skipped: no gamefiles/"
fi
echo "1..$n"
exit $fail
