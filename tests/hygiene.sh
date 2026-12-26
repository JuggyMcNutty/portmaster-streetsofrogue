#!/bin/sh
# hygiene.sh: this repository's own rules, checked on the tracked files. Nothing of the game, of
# Unity or of a tool's output is tracked; the scripts pass shellcheck (our own at warning level,
# the port's generated ones at error level, which is PortMaster's bar) and have LF line ends.
set -u
ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT" || exit 1
fail=0; n=0
t() {   # t <what is checked> <findings: empty when it holds>
    n=$((n + 1))
    if [ -z "$2" ]; then echo "ok $n - $1"; else echo "not ok $n - $1:"; echo "$2" | sed 's/^/#   /'; fail=1; fi
}
cr=$(printf '\r')
t "no game, Unity, donor or IDA file is tracked" \
  "$(git ls-files | grep -i -E '^(gamefiles|goggamefiles|donors|deps|build|work)/|\.(apk|obb|assets|resS|resource|dll|so|i64|idb|id0|id1|id2|nam|til)$|(^|/)(UnityPlayer|libunity|libil2cpp|libmain)\.')"
t "shellcheck, our scripts (warnings and errors)" \
  "$(git ls-files -z -- tools tests | grep -z -E '(\.sh|^tools/bin/[^/]+)$' | xargs -0 -r shellcheck -S warning 2>&1)"
t "shellcheck, the port's scripts (errors)" \
  "$(git ls-files -z -- port | grep -z -E '\.sh$' | xargs -0 -r shellcheck -S error 2>&1)"
t "LF line ends in scripts and settings" \
  "$(git ls-files -z | grep -z -E '(\.(sh|ini|toml|txt|lua|env)|^tools/bin/[^/]+)$' | xargs -0 -r grep -l -- "$cr" 2>/dev/null)"
t "no symlink is tracked (PortMaster ships none)" "$(git ls-files -s | awk '$1 == 120000 { print $4 }')"
t "no tracked file has a home folder's path (it names a login: write \$HOME)" \
  "$(git grep -I -n -E '/home/[A-Za-z0-9._-]+' -- . | cut -c1-150)"
echo "1..$n"
exit $fail
