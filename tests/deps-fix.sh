#!/bin/bash
# deps-fix.sh: tools/deps-fix.sh against stand-in checkouts made here: a git repository with
# upstream's 2021.3 patch file and a lock that pins its commit. Nothing of portmaster-unity and no
# network is needed.
set -u
ROOT=$(cd "$(dirname "$0")/.." && pwd)
S=$ROOT/tools/deps-fix.sh
W=$(mktemp -d) || exit 1
trap 'rm -rf "$W"' EXIT
fail=0; n=0
t() {   # t <what is checked> <findings: empty when it holds>
    n=$((n + 1))
    if [ -z "$2" ]; then echo "ok $n - $1"; else echo "not ok $n - $1:"; echo "$2" | sed 's/^/#   /'; fail=1; fi
}
OLD=tools/mono64/patches/thread-exit-2021.3.patch
NEW=tools/mono64/patches/thread-exit-2022.3.patch
B=thread-exit-2022.3
g() { git -C "$D" -c user.name=t -c user.email=t@example.invalid "$@"; }
mk() {   # mk <name>: a stand-in checkout, detached at the commit its lock pins; sets D, LOCK, PIN
    D=$W/$1; LOCK=$W/$1.lock
    mkdir -p "$D/tools/mono64/patches"; g init -q
    printf 'the hunk\nof the 2021.3 line\n' > "$D/$OLD"; echo other > "$D/README"
    g add .; g commit -q -m base
    PIN=$(g rev-parse HEAD); g checkout -q --detach
    printf 'PMUNITY_URL=nowhere\nPMUNITY_COMMIT=%s\n' "$PIN" > "$LOCK"
}
run() { DEPS_DIR=$D DEPS_LOCK=$LOCK sh "$S" 2>&1; }

mk fresh; out=$(run); rc=$?
t "a checkout at the pin: the branch is made and checked out, one commit on the pin, adding the 2022.3 file with the 2021.3 file's bytes" \
  "$( [ "$rc" = 0 ] || echo "status $rc: $out"
      [ "$(g rev-parse --abbrev-ref HEAD)" = "$B" ] || echo "HEAD is $(g rev-parse --abbrev-ref HEAD)"
      [ "$(g rev-parse "HEAD~1" 2>/dev/null)" = "$PIN" ] || echo "the commit before HEAD is not the pin"
      [ "$(g diff --name-status "$PIN" HEAD)" = "A	$NEW" ] || echo "changed against the pin: $(g diff --name-status "$PIN" HEAD)"
      cmp -s "$D/$OLD" "$D/$NEW" || echo "the new file is not the 2021.3 file"
      [ -z "$(g status --porcelain)" ] || echo "the checkout is left with changes" )"

head1=$(g rev-parse HEAD); g checkout -q --detach "$PIN"; out=$(run); rc=$?
t "the branch is there already: checked out again as it is, no second commit" \
  "$( [ "$rc" = 0 ] || echo "status $rc: $out"
      [ "$(g rev-parse --abbrev-ref HEAD)" = "$B" ] || echo "HEAD is $(g rev-parse --abbrev-ref HEAD)"
      [ "$(g rev-parse HEAD)" = "$head1" ] || echo "the branch moved" )"

mk other; g checkout -q -b "$B"; echo more >> "$D/README"; g commit -q -a -m "something else"; g checkout -q --detach "$PIN"
head1=$(g rev-parse "$B"); out=$(run); rc=$?
t "a branch of that name that is not the pin and that one file: refused, and left as it is" \
  "$( [ "$rc" != 0 ] || echo "status 0: $out"
      echo "$out" | grep -F "is not the pinned commit and that one file" >/dev/null || echo "the output: $out"
      [ "$(g rev-parse "$B")" = "$head1" ] || echo "the branch moved"
      [ "$(g rev-parse HEAD)" = "$PIN" ] || echo "HEAD left the pin" )"

mk dirty; echo edited >> "$D/README"; out=$(run); rc=$?
t "a checkout with changes of its own: refused, no branch made, the change still there" \
  "$( [ "$rc" != 0 ] || echo "status 0: $out"
      echo "$out" | grep -F "has changes of its own" >/dev/null || echo "the output: $out"
      ! g rev-parse -q --verify "refs/heads/$B" >/dev/null || echo "the branch was made"
      [ "$(g status --porcelain)" = " M README" ] || echo "status now: $(g status --porcelain)" )"

mk merged; cp "$D/$OLD" "$D/$NEW"; g add .; g commit -q -m "upstream's own 2022.3 patch"
PIN=$(g rev-parse HEAD); g checkout -q --detach; printf 'PMUNITY_URL=nowhere\nPMUNITY_COMMIT=%s\n' "$PIN" > "$LOCK"
out=$(run); rc=$?
t "a pin that has the 2022.3 patch itself: said so, status 0, no branch, the checkout stays at the pin" \
  "$( [ "$rc" = 0 ] || echo "status $rc: $out"
      echo "$out" | grep -F "nothing to do" >/dev/null || echo "the output: $out"
      ! g rev-parse -q --verify "refs/heads/$B" >/dev/null || echo "the branch was made"
      [ "$(g rev-parse HEAD)" = "$PIN" ] || echo "HEAD left the pin" )"

mkdir "$W/none"; D=$W/none; out=$(run); rc=$?
t "no checkout there: said so, with a status that is not 0" \
  "$( [ "$rc" != 0 ] || echo "status 0"; echo "$out" | grep -F "tools/bootstrap.sh first" >/dev/null || echo "the output: $out" )"

echo "1..$n"
exit $fail
