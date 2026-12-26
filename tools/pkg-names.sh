#!/bin/sh
# pkg-names.sh <zip> [<word>...]: does a package name the computer it was built on? It unpacks
# the zip, and each archive inside it (a donor's APK), and looks in every file for this
# computer's home folder (the path), its login and its host name (as words of their own, in any
# case) and each <word> given. It prints the files that have one and ends with status 1; with
# status 0 when none has, 2 when the zip cannot be read.
# Run it on a zip before it goes anywhere. Unity's editor writes its own folder into a donor's
# libil2cpp.so and its project's folder into the donor's Assembly-CSharp.dll: tools/donors.sh
# builds the donors where those two paths name nobody.
# A login too common to mean anyone is not looked for: root, user, admin, runner, ubuntu, build,
# docker; nor a host called localhost.
set -u
Z=${1:?usage: pkg-names.sh <zip> [<word>...]}; shift
[ -f "$Z" ] || { echo "pkg-names: no file $Z" >&2; exit 2; }
T=$(mktemp -d) || exit 2
trap 'rm -rf "$T"' EXIT
unzip -q -o "$Z" -d "$T/zip" 2>/dev/null || { echo "pkg-names: $Z does not unpack" >&2; exit 2; }
find "$T/zip" -type f \( -name '*.apk' -o -name '*.zip' -o -name '*.jar' \) > "$T/inner"
while IFS= read -r a; do
    mkdir "$a.d" && unzip -q -o "$a" -d "$a.d" 2>/dev/null || { echo "pkg-names: ${a#"$T/zip/"} does not unpack" >&2; exit 2; }
done < "$T/inner"
# show <what was found>: the hits read from stdin, a file of an inner archive as "<archive>: <file>"
show() { sed -E -e "s#^$T/zip/##" -e 's#\.(apk|zip|jar)\.d/#.\1: #' -e "s#^#$1: #"; }
looked="the home folder"
: > "$T/hits"
case ${HOME:-} in ''|/) ;; *) grep -r -a -l -F -- "$HOME" "$T/zip" | show "the home folder" >> "$T/hits" ;; esac
for w in "$(id -un 2>/dev/null)" "$(hostname 2>/dev/null)" "$@"; do
    case $w in ''|root|user|admin|runner|ubuntu|build|docker|localhost) continue ;; esac
    looked="$looked, $w"
    grep -r -a -l -i -w -F -- "$w" "$T/zip" | show "$w" >> "$T/hits"
done
if [ -s "$T/hits" ]; then
    echo "pkg-names: $Z names this computer:"
    sort -u "$T/hits" | sed 's/^/  /'
    exit 1
fi
echo "pkg-names: nothing in $Z names this computer (looked for: $looked)"
