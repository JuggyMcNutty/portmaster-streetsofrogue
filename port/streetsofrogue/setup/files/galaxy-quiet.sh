#!/bin/sh
# galaxy-quiet.sh <the game's Managed folder> <an empty folder>: the port's one patch of the game's
# code. The setup runs it on the handheld (port.toml, files.assembly_patches) and takes
# Assembly-CSharp.dll from the second folder.
#
# Streets of Rogue v99i asks GOG Galaxy's library for news in every frame: GalaxyManager.Update is
# one call, GalaxyInstance.ProcessData(). No Linux copy of the game ships that library, so the call
# can only throw (DllNotFoundException: GalaxyCSharpGlue), and Unity writes the exception into the
# log every frame: 6.5 MB in 8 minutes on a handheld. Here the five bytes of that call become
# no-ops. With the library absent the method did nothing else, so nothing of the game changes.
#
# The file is known by its checksum (GOG's and Steam's v99i are one file). Any other file is
# copied as it is: an update of the game is set up unpatched and plays as it did before.
set -u
m=${1:?the Managed folder}
o=${2:?the folder to write into}
f=Assembly-CSharp.dll
known=bcb33de56b5e84fb07d51d8afb8e8595
patched=bad479931808527c53b47180fc1acc80
at=785520       # the call's first byte: 28 1c 03 00 0a, and 2a (ret) after it
[ -f "$m/$f" ] || { echo "FAIL no $f in the Managed folder"; exit 1; }
cp "$m/$f" "$o/$f" || { echo "FAIL $f could not be copied"; exit 1; }
sum=$(md5sum < "$m/$f" 2>/dev/null | cut -d' ' -f1)
if [ "$sum" != "$known" ]; then
    echo "ok   $f: not the build this patch knows, left as it is"
    exit 0
fi
printf '\000\000\000\000\000' | dd of="$o/$f" bs=1 seek="$at" conv=notrunc 2>/dev/null
if [ "$(md5sum < "$o/$f" | cut -d' ' -f1)" = "$patched" ]; then
    echo "ok   GalaxyManager.Update: its call into GOG Galaxy's absent library left out (5 bytes)"
else
    cp "$m/$f" "$o/$f" || { echo "FAIL $f could not be copied"; exit 1; }
    echo "ok   $f: the patched file did not check, left as it is"
fi
