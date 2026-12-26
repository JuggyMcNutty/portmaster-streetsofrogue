#!/bin/bash
# donors.sh [MonoArmv7|Il2cppArm64]...: the port's donors, built by portmaster-unity's own
# tools/donor/build.sh into donors/ so that nothing in them names this computer. With no name,
# both. A donor is a small game built with Unity's editor; a package carries the two, and Unity's
# editor writes two of its paths into them:
#   - its own folder: the compiler is given libil2cpp's sources by their full paths and writes
#     them into libil2cpp.so wherever a source uses __FILE__ (22 strings in the arm64 donor);
#   - its project's folder: Assembly-CSharp.dll names its .pdb by its full path.
# The Unity Hub installs editors under the home folder, and build.sh makes the project under
# $TMPDIR. So here the editor runs from /tmp/pmu-unity, where bwrap shows it ~/Unity for the one
# command (a program started from a bound path sees itself there), and its project is made under
# /tmp/pmu-donor. Check a package afterwards: tools/pkg-names.sh port/out/streetsofrogue.zip.
# The editor's IL2CPP_ADDITIONAL_ARGS with --compiler-flags=-ffile-prefix-map=... does not do
# it: with 2022.3 those arguments reach il2cpp's code generator only.
# What the editor needs besides is AGENTS.md's, "Unity's editor": the licence, libxml2.so.2 in
# build/unity-libs, and no adb server of another SDK (build.sh stops at one; ADB_KILL_OK=1).
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
PMUNITY=${PMUNITY:-$ROOT/deps/portmaster-unity}
DONORS=${DONORS:-$ROOT/donors}
V=2022.3.60f1                   # the game's Unity (docs/GAMEFACTS.md)
AT=/tmp/pmu-unity               # where the editor sees itself while it builds
[ $# -gt 0 ] || set -- MonoArmv7 Il2cppArm64
for what in "$@"; do
    case $what in MonoArmv7|Il2cppArm64) ;; *) echo "donors: $what is no donor of this port (MonoArmv7, Il2cppArm64)" >&2; exit 2 ;; esac
done
[ -x "$HOME/Unity/Hub/Editor/$V/Editor/Unity" ] || { echo "donors: no editor $V under ~/Unity/Hub/Editor" >&2; exit 1; }
command -v bwrap >/dev/null || { echo "donors: bwrap (bubblewrap) is needed" >&2; exit 1; }
mkdir -p "$AT" /tmp/pmu-donor "$DONORS"
U=$AT/Hub/Editor/$V/Editor; A=$U/Data/PlaybackEngines/AndroidPlayer
for what in "$@"; do
    TMPDIR=/tmp/pmu-donor LD_LIBRARY_PATH="$ROOT/build/unity-libs" SDK="$A/SDK" JDK="$A/OpenJDK" NDK="$A/NDK" \
        bwrap --dev-bind / / --bind "$HOME/Unity" "$AT" "$PMUNITY/tools/donor/build.sh" "$U/Unity" "$what" "$DONORS"
done
