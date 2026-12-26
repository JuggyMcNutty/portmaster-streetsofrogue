#!/bin/bash
# donors.sh: tools/donors.sh against stand-ins: a home folder with a file in the editor's place, a
# `bwrap` that writes down its options and runs the command, and in portmaster-unity's place a
# build.sh that writes down what it was given. Neither Unity's editor nor a container is needed.
# The script's two fixed folders, /tmp/pmu-unity and /tmp/pmu-donor, are made if they are missing.
set -u
ROOT=$(cd "$(dirname "$0")/.." && pwd)
S=$ROOT/tools/donors.sh
W=$(mktemp -d) || exit 1
trap 'rm -rf "$W"' EXIT
fail=0; n=0
t() {   # t <what is checked> <findings: empty when it holds>
    n=$((n + 1))
    if [ -z "$2" ]; then echo "ok $n - $1"; else echo "not ok $n - $1:"; echo "$2" | sed 's/^/#   /'; fail=1; fi
}
mkdir -p "$W/bin" "$W/me" "$W/pm/tools/donor" "$W/out"
cat > "$W/bin/bwrap" <<'EOF'
#!/bin/sh
# bwrap --dev-bind / / --bind <from> <to> <command...>: the options written down, the command run
echo "$1 $2 $3 $4 $5 $6" >> "$FAKE/bwrap.opts"
shift 6; exec "$@"
EOF
cat > "$W/pm/tools/donor/build.sh" <<'EOF'
#!/bin/sh
echo "editor=$1 what=$2 out=$3 TMPDIR=$TMPDIR SDK=$SDK JDK=$JDK NDK=$NDK LD=$LD_LIBRARY_PATH" >> "$FAKE/build.calls"
[ ! -e "$FAKE/fail" ] || exit 1
: > "$3/donor-$2.apk"
EOF
chmod 755 "$W/bin/bwrap" "$W/pm/tools/donor/build.sh"
run() {   # run [what...]: the script with the stand-ins; its output in $W/log, its status in rc
    rm -f "$W/bwrap.opts" "$W/build.calls"
    FAKE=$W PATH="$W/bin:$PATH" HOME="$W/me" PMUNITY="$W/pm" DONORS="$W/out" "$S" "$@" > "$W/log" 2>&1; rc=$?
}
E=/tmp/pmu-unity/Hub/Editor/2022.3.60f1/Editor

run
t "no editor under the home folder: status 1, nothing built" \
  "$([ "$rc" = 1 ] && [ ! -e "$W/build.calls" ] && grep -q 'no editor' "$W/log" || { echo "rc=$rc"; cat "$W/log"; })"

mkdir -p "$W/me/Unity/Hub/Editor/2022.3.60f1/Editor"; : > "$W/me/Unity/Hub/Editor/2022.3.60f1/Editor/Unity"
chmod 755 "$W/me/Unity/Hub/Editor/2022.3.60f1/Editor/Unity"
run
t "with no name given both donors are built, the Mono one first" \
  "$([ "$rc" = 0 ] && [ "$(sed 's/.* what=\([A-Za-z0-9]*\) .*/\1/' "$W/build.calls" | tr '\n' ' ')" = "MonoArmv7 Il2cppArm64 " ] || { echo "rc=$rc"; cat "$W/log" "$W/build.calls"; })"
t "the editor is bound from the home folder to /tmp/pmu-unity for each build" \
  "$([ "$(sort -u "$W/bwrap.opts")" = "--dev-bind / / --bind $W/me/Unity /tmp/pmu-unity" ] && [ "$(wc -l < "$W/bwrap.opts")" = 2 ] || cat "$W/bwrap.opts")"
t "build.sh gets the editor, its SDK, JDK and NDK at that path, and never the home folder's" \
  "$(grep -v "^editor=$E/Unity what=[A-Za-z0-9]* out=$W/out TMPDIR=/tmp/pmu-donor SDK=$E/Data/PlaybackEngines/AndroidPlayer/SDK JDK=$E/Data/PlaybackEngines/AndroidPlayer/OpenJDK NDK=$E/Data/PlaybackEngines/AndroidPlayer/NDK LD=$ROOT/build/unity-libs\$" "$W/build.calls")"
t "the donors are in the donors' folder" "$([ -e "$W/out/donor-MonoArmv7.apk" ] && [ -e "$W/out/donor-Il2cppArm64.apk" ] || ls "$W/out")"

run Il2cppArm64
t "one name given: that donor alone" "$([ "$rc" = 0 ] && [ "$(wc -l < "$W/build.calls")" = 1 ] && grep -q 'what=Il2cppArm64 ' "$W/build.calls" || { echo "rc=$rc"; cat "$W/build.calls"; })"

run Il2cppArmv7
t "a name that is no donor of this port: status 2, nothing built" "$([ "$rc" = 2 ] && [ ! -e "$W/build.calls" ] || { echo "rc=$rc"; cat "$W/log"; })"

: > "$W/fail"; run
t "a build that fails ends the script with its status, and the second donor is not tried" \
  "$([ "$rc" != 0 ] && [ "$(wc -l < "$W/build.calls")" = 1 ] || { echo "rc=$rc"; cat "$W/build.calls"; })"
echo "1..$n"
exit $fail
