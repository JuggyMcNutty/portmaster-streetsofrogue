#!/bin/sh
# deps-fix.sh: deps/portmaster-unity on the branch thread-exit-2022.3: the commit deps.lock pins
# and one more, which adds upstream's thread-exit-2021.3.patch under the 2022.3 name. Mono built
# without it crashes when a thread of the game ends (docs/UPSTREAM.md, 12). Run it after
# tools/bootstrap.sh and before the package is built; tools/bootstrap.sh goes back to the pin.
set -eu
ROOT=$(cd "$(dirname "$0")/.." && pwd)
# shellcheck source=/dev/null
. "${DEPS_LOCK:-$ROOT/deps.lock}"
D=${DEPS_DIR:-$ROOT/deps/portmaster-unity}
B=thread-exit-2022.3
OLD=tools/mono64/patches/thread-exit-2021.3.patch
NEW=tools/mono64/patches/thread-exit-2022.3.patch
die() { echo "deps-fix: $*" >&2; exit 1; }
[ -e "$D/.git" ] || die "no checkout at $D (tools/bootstrap.sh first)"
if git -C "$D" cat-file -e "$PMUNITY_COMMIT:$NEW" 2>/dev/null; then
    echo "deps-fix: the pinned commit has $NEW itself: nothing to do"
    exit 0
fi
[ -z "$(git -C "$D" status --porcelain)" ] || die "the checkout has changes of its own: nothing done"
if git -C "$D" rev-parse -q --verify "refs/heads/$B" >/dev/null; then
    [ "$(git -C "$D" rev-parse "$B~1")" = "$PMUNITY_COMMIT" ] &&
        [ "$(git -C "$D" diff --name-status "$PMUNITY_COMMIT" "$B")" = "A	$NEW" ] &&
        [ "$(git -C "$D" rev-parse "$B:$NEW")" = "$(git -C "$D" rev-parse "$PMUNITY_COMMIT:$OLD")" ] ||
        die "the branch $B is not the pinned commit and that one file: nothing done"
    git -C "$D" checkout --quiet "$B"
else
    git -C "$D" checkout --quiet -b "$B" "$PMUNITY_COMMIT"
    cp "$D/$OLD" "$D/$NEW"
    git -C "$D" add "$NEW"
    git -C "$D" -c user.name="$(git -C "$ROOT" config user.name)" -c user.email="$(git -C "$ROOT" config user.email)" \
        commit --quiet -m "mono64: the thread-exit patch for the 2022.3 line (the 2021.3 hunk as it is)"
fi
echo "portmaster-unity $(git -C "$D" rev-parse HEAD) (the branch $B: the pin and $NEW)"
