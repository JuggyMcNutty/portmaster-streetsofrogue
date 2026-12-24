# shellcheck shell=bash
# env.sh: the shell setup for this project. Source it from any folder: . tools/env.sh
#   docker       tools/bin/docker (podman behind Docker's name), first on PATH
#   pmu          portmaster-unity's tool from the pinned checkout (deps/portmaster-unity)
#   PMUNITY, DONORS, PM_7ZZ, PMUNITY_MONO64_WORK, DOTNET   where portmaster-unity's scripts look
# It names no handheld: tools/dev-ssh.sh takes the login per command.
SOR_ROOT=$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")/.." && pwd)
export SOR_ROOT
export PMUNITY="$SOR_ROOT/deps/portmaster-unity"
export DONORS="$SOR_ROOT/donors"
export PM_7ZZ="$SOR_ROOT/build/portmaster/7zzs.aarch64"
export PMUNITY_MONO64_WORK="$SOR_ROOT/build/mono64"
case ":$PATH:" in
    *":$SOR_ROOT/tools/bin:"*) ;;
    *) PATH="$SOR_ROOT/tools/bin:$PATH" ;;
esac
export PATH
if [ -x "$HOME/.dotnet/dotnet" ]; then export DOTNET="$HOME/.dotnet/dotnet"; fi
pmu() { "$PMUNITY/setup-rs/tools/pmu.sh" "$@"; }
