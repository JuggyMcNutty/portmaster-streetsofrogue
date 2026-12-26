# shellcheck shell=bash
# The Character Pack, the game's DLC, where the player's copy has it (the setup sources this at
# post_install). The game takes the pack as installed when Character Pack/CharacterPack.dat lies
# in the folder it runs in: its own check, left as it is. On a computer that folder is the
# game's, here it is the port's. The file is the player's own and is copied as it is; a copy of
# the game without the pack has no such file, and the port makes none.
pack="Character Pack/CharacterPack.dat"
pack_src=
for pack_dir in "$(dirname "$D")" "$GD"; do      # beside the data folder, or put into gamedata
  [ -f "$pack_dir/$pack" ] && { pack_src="$pack_dir/$pack"; break; }
done
# GOG sells the pack as an installer of its own: read as a zip, as the game's is, never run
if [ -z "$pack_src" ] && [ -x "$SEVENZ" ]; then
  for pack_sh in "$GD"/*.sh; do
    [ -f "$pack_sh" ] || continue
    head -c 65536 "$pack_sh" | grep -aqE 'Makeself|MojoSetup' || continue
    rm -rf "$W/pack"
    "$SEVENZ" x -tzip -y -o"$W/pack" "$pack_sh" -ir'!CharacterPack.dat' >/dev/null 2>&1
    pack_f=$(find "$W/pack" -type f -name CharacterPack.dat 2>/dev/null | head -n 1)
    case "$pack_f" in */"$pack") pack_src=$pack_f; break;; esac
  done
fi
if [ -n "$pack_src" ]; then
  mkdir -p "$GAMEDIR/Character Pack" && cp -f "$pack_src" "$GAMEDIR/$pack" || nowrite "the Character Pack"
  echo "the Character Pack: found in your copy (${pack_src#"$GAMEDIR"/}); its file is now where the game looks for it"
elif [ -f "$GAMEDIR/$pack" ]; then
  echo "the Character Pack: kept from an earlier setup"
else
  echo "the Character Pack: not in this copy of the game"
fi
