#!/bin/bash
# character-pack.sh: the port's post_install hook (port/hooks/character-pack.sh), sourced as the
# setup sources it: in the port's folder, with the setup's own variables and functions. Nothing of
# the game is needed: the pack's file here is a stand-in of random bytes.
set -u
ROOT=$(cd "$(dirname "$0")/.." && pwd)
H=$ROOT/port/hooks/character-pack.sh
N="Character Pack/CharacterPack.dat"
T=$(mktemp -d) || exit 1
trap 'chmod -R u+w "$T"; rm -rf "$T"' EXIT
fail=0; n=0
t() {   # t <what is checked> <findings: empty when it holds>
    n=$((n + 1))
    if [ -z "$2" ]; then echo "ok $n - $1"; else echo "not ok $n - $1:"; echo "$2" | sed 's/^/#   /'; fail=1; fi
}
head -c 4000 /dev/urandom > "$T/pack.dat"
port() {   # port <name>: a port folder as the setup has it at post_install; prints its path
    mkdir -p "$T/$1/setup/hooks" "$T/$1/gamedata/.setup"; echo "$T/$1"
}
pack_in() { mkdir -p "$1/Character Pack" && cp "$T/pack.dat" "$1/$N"; }   # pack_in <folder>: the pack's file there
hook() {   # hook <port folder> <the data folder, as the setup names it> [<a 7-Zip>]
    ( cd "$1" && HOOK=$H D=$2 SEVENZ=${3:-/no/7-zip} bash -c '
        GAMEDIR=.; S=./setup; GD=./gamedata; W=./gamedata/.setup
        fail() { echo "PATCH_FAIL_MSG:$1"; exit 1; }
        nowrite() { fail "Could not write $1 to the card"; }
        . "$HOOK" || fail "the hook ended with a status"' 2>&1 )
}
there() { cmp -s "$T/pack.dat" "$1/$N" || echo "the port's folder does not have the pack's file as it was"; }
said() { echo "$1" | grep -q "^the Character Pack: $2" || echo "no line \"the Character Pack: $2\" in: $1"; }

P=$(port steam); mkdir -p "$P/gamedata/Game_Data"; pack_in "$P/gamedata"
out=$(hook "$P" ./gamedata/Game_Data); rc=$?
t "the pack beside the data folder, as Steam installs it: its file is copied into the port's folder" \
  "$( [ "$rc" = 0 ] || echo "status $rc"; there "$P"; said "$out" "found in your copy"
      cmp -s "$T/pack.dat" "$P/gamedata/$N" || echo "the player's own file is gone or changed" )"

P=$(port archive); U="$P/gamedata/.setup/unpacked/Streets of Rogue"; mkdir -p "$U/Game_Data"; pack_in "$U"
out=$(hook "$P" "./gamedata/.setup/unpacked/Streets of Rogue/Game_Data"); rc=$?
t "the pack beside the data folder of an unpacked archive: copied before the setup deletes that folder" \
  "$( [ "$rc" = 0 ] || echo "status $rc"; there "$P"; said "$out" "found in your copy" )"

P=$(port none); mkdir -p "$P/gamedata/Game_Data"
out=$(hook "$P" ./gamedata/Game_Data); rc=$?
t "a copy of the game without the pack: nothing is made, and the setup goes on" \
  "$( [ "$rc" = 0 ] || echo "status $rc: $out"; [ ! -e "$P/Character Pack" ] || echo "the port's folder has a Character Pack"
      said "$out" "not in this copy of the game" )"

P=$(port byhand); mkdir -p "$P/gamedata/.setup/unpacked/data/noarch/game/Game_Data"; pack_in "$P/gamedata"
out=$(hook "$P" ./gamedata/.setup/unpacked/data/noarch/game/Game_Data); rc=$?
t "the pack's folder put into gamedata beside the game's installer: copied" \
  "$( [ "$rc" = 0 ] || echo "status $rc"; there "$P"; said "$out" "found in your copy" )"

P=$(port again); mkdir -p "$P/gamedata/Game_Data"; pack_in "$P"
out=$(hook "$P" ./gamedata/Game_Data); rc=$?
t "an earlier setup's pack and a new copy without it: the file stays" \
  "$( [ "$rc" = 0 ] || echo "status $rc"; there "$P"; said "$out" "kept from an earlier setup" )"

if [ "$(id -u)" != 0 ]; then
    P=$(port full); mkdir -p "$P/gamedata/Game_Data"; pack_in "$P/gamedata"; chmod a-w "$P"
    out=$(hook "$P" ./gamedata/Game_Data); rc=$?
    t "the file cannot be written: the setup stops and says so" \
      "$( [ "$rc" != 0 ] || echo "status 0"; echo "$out" | grep -q '^PATCH_FAIL_MSG:Could not write the Character Pack' || echo "the output: $out" )"
else
    echo "# the unwritable folder skipped: root writes anywhere"
fi

Z=$(command -v 7z || command -v 7zz || command -v 7za || true)
if [ -n "$Z" ] && command -v python3 >/dev/null; then
    # GOG's installers: a shell script with a zip behind it, the game's files under data/noarch/game
    gog() {   # gog <file> <the marker in its script> <a path in the zip> ...
        local out=$1 mark=$2; shift 2
        python3 - "$T/pack.dat" "$T/z.zip" "$@" <<'EOF'
import sys, zipfile
with zipfile.ZipFile(sys.argv[2], "w") as z:
    for name in sys.argv[3:]:
        z.write(sys.argv[1], name)
EOF
        { printf '#!/bin/sh\n# %s\nexit 0\n' "$mark"; cat "$T/z.zip"; } > "$out"
    }
    P=$(port gog); mkdir -p "$P/gamedata/.setup/unpacked/data/noarch/game/Game_Data"
    gog "$P/gamedata/game.sh" "MojoSetup" "data/noarch/game/Game_Data/level0"
    gog "$P/gamedata/pack.sh" "MojoSetup" "data/noarch/game/$N" "data/noarch/gameinfo"
    out=$(hook "$P" ./gamedata/.setup/unpacked/data/noarch/game/Game_Data "$Z"); rc=$?
    t "GOG's own installer of the pack beside the game's: the pack's file is read out of it, the script never run" \
      "$( [ "$rc" = 0 ] || echo "status $rc: $out"; there "$P"; said "$out" "found in your copy" )"

    P=$(port notgog); mkdir -p "$P/gamedata/Game_Data"
    gog "$P/gamedata/other.sh" "some other script" "x/$N"
    gog "$P/gamedata/elsewhere.sh" "MojoSetup" "data/noarch/game/Other Folder/CharacterPack.dat"
    out=$(hook "$P" ./gamedata/Game_Data "$Z"); rc=$?
    t "a script that is no installer, and a file of that name in another folder: neither is taken" \
      "$( [ "$rc" = 0 ] || echo "status $rc: $out"; [ ! -e "$P/Character Pack" ] || echo "the port's folder has a Character Pack"
          said "$out" "not in this copy of the game" )"
else
    echo "# GOG's installer of the pack skipped: no 7-Zip or no python3 here"
fi

G=$ROOT/port/streetsofrogue/setup/hooks/post_install
# (the hooks line is matched for this hook's own entry: the port has a second hook, at pre_convert)
t "the port's setup has the hook: port.toml names it, and the generated copy is the same file" \
  "$( grep -q '^hooks = {.*post_install = "hooks/character-pack.sh".*}$' "$ROOT/port/port.toml" || echo "port.toml's [files] hooks does not name it"
      cmp -s "$H" "$G" || echo "port/streetsofrogue/setup/hooks/post_install is not port/hooks/character-pack.sh (pmu port new)" )"

echo "1..$n"
exit $fail
