#!/bin/sh
# bootstrap.sh: deps/portmaster-unity at the commit deps.lock pins, with its libhybris submodule.
# Run it again after changing deps.lock; it downloads only what is missing.
set -eu
ROOT=$(cd "$(dirname "$0")/.." && pwd)
# shellcheck source=/dev/null
. "$ROOT/deps.lock"
D=$ROOT/deps/portmaster-unity
[ -d "$D/.git" ] || git clone --quiet "$PMUNITY_URL" "$D"
git -C "$D" cat-file -e "$PMUNITY_COMMIT^{commit}" 2>/dev/null || git -C "$D" fetch --quiet origin
git -C "$D" checkout --quiet --detach "$PMUNITY_COMMIT"
git -C "$D" submodule update --quiet --init --recursive
[ -f "$D/runtime/thirdparty/libhybris/hybris/common/hooks.c" ] || { echo "bootstrap: the libhybris submodule is missing" >&2; exit 1; }
echo "portmaster-unity $(git -C "$D" rev-parse HEAD) ($(git -C "$D" log -1 --format=%cI))"
