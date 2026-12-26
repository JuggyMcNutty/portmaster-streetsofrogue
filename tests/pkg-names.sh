#!/bin/bash
# pkg-names.sh: tools/pkg-names.sh against zips made here, with stand-ins for `id` and `hostname`
# and a home folder of the test's own: the computer is "zedbox", its user "zed", at home in
# <scratch>/users/zed. No package and no game is needed.
set -u
ROOT=$(cd "$(dirname "$0")/.." && pwd)
S=$ROOT/tools/pkg-names.sh
W=$(mktemp -d) || exit 1
trap 'rm -rf "$W"' EXIT
fail=0; n=0
t() {   # t <what is checked> <findings: empty when it holds>
    n=$((n + 1))
    if [ -z "$2" ]; then echo "ok $n - $1"; else echo "not ok $n - $1:"; echo "$2" | sed 's/^/#   /'; fail=1; fi
}
mkdir -p "$W/bin" "$W/users/zed" "$W/tmp"
printf '#!/bin/sh\n[ "$1" = -un ] && echo "${FAKE_LOGIN:-zed}"\n' > "$W/bin/id"
printf '#!/bin/sh\necho zedbox\n' > "$W/bin/hostname"
chmod 755 "$W/bin/id" "$W/bin/hostname"
run() {   # run <zip> [word...]: the tool as "zed" on "zedbox"; its output in $W/out, its status in rc
    PATH="$W/bin:$PATH" HOME="$W/users/zed" TMPDIR="$W/tmp" "$S" "$@" > "$W/out" 2>&1; rc=$?
}
mk() {   # mk <name> <file in it> <the file's text>: $W/<name>.zip with that one file and a harmless one
    rm -rf "$W/src"; mkdir -p "$W/src/$(dirname "$2")"
    printf 'nothing to see\n' > "$W/src/README.md"; printf '%s\n' "$3" > "$W/src/$2"
    rm -f "$W/$1.zip"; (cd "$W/src" && zip -q -r "$W/$1.zip" .)
}

mk clean lib/a.so "built in /tmp/pmu-unity/Hub by nobody"
run "$W/clean.zip"
t "a zip that names nobody: status 0, and it says what it looked for" \
  "$([ "$rc" = 0 ] && grep -q 'names this computer' "$W/out" && grep -q 'zed' "$W/out" || { echo "rc=$rc"; cat "$W/out"; })"

mk home lib/a.so "x $W/users/zed/Unity/Hub/Editor/vm/Reflection.cpp(471) y"
run "$W/home.zip"
t "the home folder's path in a file: status 1, the file named" \
  "$([ "$rc" = 1 ] && grep -q 'lib/a.so' "$W/out" || { echo "rc=$rc"; cat "$W/out"; })"

mk login data/b.dll "made by Zed on a Tuesday"
run "$W/login.zip"
t "the login as a word of its own, in any case: status 1" \
  "$([ "$rc" = 1 ] && grep -q 'data/b.dll' "$W/out" || { echo "rc=$rc"; cat "$W/out"; })"

mk inword data/b.dll "a zedonk and a buzzed bee"
run "$W/inword.zip"
t "the login inside a longer word is not a hit: status 0" "$([ "$rc" = 0 ] || { echo "rc=$rc"; cat "$W/out"; })"

mk host c.txt "compiled on zedbox"
run "$W/host.zip"
t "the host's name: status 1" "$([ "$rc" = 1 ] && grep -q 'c.txt' "$W/out" || { echo "rc=$rc"; cat "$W/out"; })"

# an APK inside the zip, as a donor lies in a package
rm -rf "$W/apk"; mkdir -p "$W/apk/assets/bin"; printf '%s\n' "$W/users/zed/scratch/donor/Assembly-CSharp.pdb" > "$W/apk/assets/bin/A.dll"
(cd "$W/apk" && zip -q -r "$W/inner.apk" .)
rm -rf "$W/src"; mkdir -p "$W/src/donor"; cp "$W/inner.apk" "$W/src/donor/donor.apk"; printf 'fine\n' > "$W/src/port.json"
rm -f "$W/nested.zip"; (cd "$W/src" && zip -q -r "$W/nested.zip" .)
run "$W/nested.zip"
t "a file of an APK inside the zip: status 1, the APK and the file named" \
  "$([ "$rc" = 1 ] && grep -q 'donor/donor.apk: assets/bin/A.dll' "$W/out" || { echo "rc=$rc"; cat "$W/out"; })"

mk word note.txt "the handheld is at 192.168.7.7"
run "$W/word.zip"
t "a word nobody asked about is not looked for: status 0" "$([ "$rc" = 0 ] || { echo "rc=$rc"; cat "$W/out"; })"
run "$W/word.zip" 192.168.7.7
t "a word given on the command line: status 1" "$([ "$rc" = 1 ] && grep -q 'note.txt' "$W/out" || { echo "rc=$rc"; cat "$W/out"; })"

mk root note.txt "run as root in the container"
FAKE_LOGIN=root run "$W/root.zip"
t "a login too common to mean anyone (root) is not looked for: status 0" "$([ "$rc" = 0 ] || { echo "rc=$rc"; cat "$W/out"; })"

run "$W/none.zip"
t "no such zip: status 2" "$([ "$rc" = 2 ] || { echo "rc=$rc"; cat "$W/out"; })"
printf 'not a zip\n' > "$W/bad.zip"; run "$W/bad.zip"
t "a file that is no zip: status 2" "$([ "$rc" = 2 ] || { echo "rc=$rc"; cat "$W/out"; })"
t "nothing is left in the scratch folder" "$(ls -A "$W/tmp")"
echo "1..$n"
exit $fail
