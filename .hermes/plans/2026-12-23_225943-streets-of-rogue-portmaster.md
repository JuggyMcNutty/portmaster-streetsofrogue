# Streets of Rogue on PortMaster (aarch64 Linux handhelds)

> **Status: revised after the first review, for a second look.** Phases 0 to 2 carry code that
> was built and tested in a scratch copy (2026-12-23, and again on 2026-12-24 after this
> revision) and is embedded here byte for byte; their "Expected" blocks are real output of those
> runs. Phases 3 to 5 use portmaster-unity's own commands, which plan mode did not allow to run:
> their "Expected" blocks quote upstream's documentation and say *not run yet*.

## Review 1 (2026-12-24): what changed

| Your comment | What the plan says now | Where |
|---|---|---|
| 1. "we have gog installer in ./goggamefiles" | The installer was read as a zip, never run: it holds the Steam copy's build, file for file. Both copies are targets, and GOG's goes on the handheld first. `goggamefiles/` is ignored by git and checked like `gamefiles/` | "Checked while planning"; Tasks 0.1, 1.4, 4.3 to 4.5, 4.9; `docs/GAMEFACTS.md` |
| 2. Unity: "yes i will create an account and etc" | Task 3.4 is agreed. It depends on nothing before it and can start at once | "Read this first"; Task 3.4 |
| 3. "PR at the users discretion" | The port is built to PortMaster's rules so that a pull request stays possible. Whether and when one is opened is yours; the plan prepares it and sends nothing | "Decided in review 1"; Task 5.3 |
| 4. The porter's name (approved) | `JuggyMcNutty` | Task 4.1 |
| 5. A GOG copy to test (approved) | As in 1. GOG is named first in `store`; a store stays named only once its copy has run on the handheld | Tasks 4.1, 4.9, 5.1 |
| 6. "we will do other device testing later" | The plan ends with the Smart Pro. Other handhelds, the 4:3 screenshot and upstream's bar on the G350 are a later round | "Decided in review 1"; Tasks 4.8, 5.1, 5.3 |
| 7. Upstream pull requests (approved) | Prepared and shown to you; sent only on your yes | Task 4.7, step 6 |
| 8. The licence: "we will have to decide together" | Still open, and now a step of its own before anything is published, with the facts for it collected | Task 5.3, step 1; "Open questions" |

Reading the installer and upstream's launcher for this revision also changed four things you
did not ask about:

- **The launcher's learning run.** After a setup the game runs by itself, silently, for about a
  minute and a half before it starts for play, and spruceOS hides the notice of it. Tasks 4.5 and
  4.6 now say so; the first version would have left you watching what looked like a hang.
- **The Character Pack.** The first version said the game asks Steam about it. Its strings name
  more ways than that (GOG, Microsoft's UWP and GDK, Steam, a folder), and its file lies outside
  what the setup packs (`docs/GAMEFACTS.md`; Risks, 5).
- **Setting a game up again** is now the exact procedure from upstream's documentation (Task 4.7,
  step 4) instead of a pointer to it.
- **`AGENTS.md`, rule 2** said GOG answers through a stub. It has none: its library is absent.

## Read this first

- **What gets built.** A git repository in this folder with the port's settings, the test
  handheld's facts and the tooling; then `streetsofrogue.zip`, made by
  [portmaster-unity](https://github.com/wild1walker/portmaster-unity)'s tools.
- **No game engine is written.** The engine is Unity's own arm64 Android player, run natively on the
  handheld. "Architecture" below says what is compiled and what is not.
- **Three things need the owner:**
  1. a Unity account with a Personal licence, and the 2022.3.60f1 editor, a 4.1 GB download
     (Task 3.4). Agreed in review: the owner makes the account and installs both. Nothing before
     Task 3.4 is needed for it, so it can start today; until it is done the work stops at the gate
     that ends Phase 3;
  2. eyes and hands on the handheld for the launches (Tasks 4.5, 4.6 and 4.9);
  3. everything that leaves this machine: a release, a pull request, a post on Discord. Each is
     the owner's to decide when it comes up (Task 5.3).
- **The gate** is the end of Phase 3: `pmu port check` offers the route and both donors exist.
  Phases 0 to 2 are worth doing either way: they deliver `TSPHARDWAREFACTS.md` and the IDA server.
- **What the review decided, and the one question still open** (the licence), are at the end.
  Nothing open blocks the work before Task 5.3.

## Goal

Produce `streetsofrogue.zip`, a PortMaster port that runs the player's own Linux copy of Streets
of Rogue (GOG's installer or the Steam folder) on aarch64 handhelds, proven on the TrimUI Smart
Pro under spruceOS, with that handheld's facts written down in `TSPHARDWAREFACTS.md` and IDA Pro's
MCP server registered in Hermes.

## Current context / assumptions

### Checked while planning (2026-12-23 and 2026-12-24)

- **Workspace.** `$HOME/Documents/projects/streetsofrogue` holds
  `gamefiles/` (the Steam copy: 435 MB, 199 files), `goggamefiles/` (GOG's Linux installer: one
  file, 165 MB) and this plan. It is not a git repository.
- **The game.** Unity 2022.3.60f1 (changeset `5f63fdee6d95`), Mono scripting with the .NET 4.x
  class libraries, a Linux x86-64 build. Rewired for input; Steamworks.NET, Epic Online Services
  and GOG Galaxy bindings; Unity's own sound (no FMOD, no Wwise). Detail: `docs/GAMEFACTS.md`
  (Task 1.4).
- **The two copies are one build.** GOG's installer
  (`goggamefiles/streets_of_rogue_v99i_83702.sh`: version v99i, build 83702) is a shell script
  with a zip after it. Read as a zip and never run, its game folder has the 198 files that the
  Steam folder also has, each the same byte for byte. The Steam folder has the Character Pack's
  one file besides; GOG's has its own two `goggame-*` files. So one set of donors and one port
  serve both. And GOG's copies are sold without DRM: this very code starts on a PC that has
  neither Steam nor GOG Galaxy, the best sign so far that it starts on the handheld (Task 4.6
  is the proof).
- **PortMaster's "What can be ported" page.** A Unity game's scripts are Mono bytecode (the page's
  "Bytecode VM" group), but the engine under them is closed native code, and both copies have
  it for x86-64 only: the page's blocker "a closed-source engine with no ARM target". Unity's ARM
  build of the same engine exists for Android, and portmaster-unity runs that one. The page's
  other warnings map to tasks here: DRM (the Steam check, Task 4.6; GOG's copy has none), native
  plugins (Steam and Epic get stubs, `docs/GAMEFACTS.md`), performance (Task 4.8).
- **PortMaster's catalogue** (`ports.json` of its latest release): no port is named
  `streetsofrogue`, as a folder or as a script.
- **The handheld.** TrimUI Smart Pro, spruceOS 4.4.2, PortMaster 2026.12.16-1557, an aarch64-only
  userland, glibc 2.33, PowerVR OpenGL ES 3.2 on the framebuffer, 1280x720, 2.9 GiB of RAM on this
  unit, an exFAT card with 218 GB free. Detail: `TSPHARDWAREFACTS.md` (Task 1.3). The 21 things
  the port relies on all hold (Task 1.2). Looked at again on 2026-12-24, read-only: it answers,
  nothing named like the port is on its card, and `md5sum`, `tar`, busybox's `unzip` and
  PortMaster's `7zzs.aarch64` are there.
- **portmaster-unity.** Commit `aeb1439a7209b8cff6427bd15dc6b49b517ec58b` of 2026-12-24, pinned in
  `deps.lock`. The `pmu` of its Hollow Knight release, run here under QEMU, answers `2022.3.60f1
  (supported)` for this game's data. Its mono-arm64 route names 2022.3.62f3 among the Unity lines
  tested. Its notes have Hollow Knight on a TrimUI Smart Pro under muOS (a tester's log: the 32-bit
  build gave a black screen there and the 64-bit route was the way out) and frame rates measured
  on a Smart Pro; `ua_host` has a PowerVR default that names the Smart Pro (`UA_GL_TEXGRAD`). Its
  setup takes GOG's Linux installer as it is: it reads the zip with PortMaster's 7-Zip and
  deletes the installer when the game is built (read in the route's `patchscript`). That 7-Zip
  was tried on this installer: the `7zzs.aarch64` of PortMaster's release 2026.12.16-1557, which
  has the md5 of the handheld's own file, unpacked it here under QEMU with exit status 0, into
  the same 277 files as the host's 7-Zip.
- **This machine.** x86-64, 16 cores, 23 GB of RAM, 1.3 TB free. Hermes runs in the `aibox`
  distrobox (Arch) on a Bazzite host. There is no Docker: containers are the host's rootless
  podman 6.2.1, reached with `distrobox-host-exec`. QEMU's aarch64 binfmt is on. SELinux is
  enforcing on the host. Present: git 2.56.1, gh (logged in as JuggyMcNutty), uv, sshpass, jq,
  shellcheck, unzip, 7z, curl, python3, ImageMagick (`magick`). Absent: `dotnet`, Unity Hub, a
  Unity editor, a Unity licence file. No global git identity is set.
- **IDA.** IDA Pro 9.4 in `~/ida-pro-9.4`; Hex-Rays' `ida-mcp` plugin 20261028.0.3 in
  `~/.idapro/plugins/ida-mcp`; Hermes has no `mcp_servers` entry. The server works when it is
  started from the plugin's own lock file: it opened the game's launcher and counted 18 functions.
  PyPI's newer `ida-mcp` (20261222.0.1, what `uvx ida-mcp` starts) fails against this plugin:
  `open_database` ends with "idat worker ... exited with status 0".

### Not verified yet

Each of these is a task with a stop condition, not something to build on:

1. That `pmu port check` offers the mono-arm64 route for this game (Task 3.3). The released `pmu`
   at hand answers `route: only --env is ported`.
2. That portmaster-unity's builds run through the podman stand-in (Task 3.2). The stand-in passes
   its 15 tests, which use a small Alpine image and not the real build images.
3. That the donors can be built on this Linux machine (Tasks 3.4 and 3.5). Upstream documents
   Linux in one paragraph; its own donors were built on a Mac.
4. How long the arm64 builds take under QEMU here (`ua_host`, Unity's Mono). Upstream's figures:
   5 minutes for Mono natively on 8 cores, and "two hours or more" for `pmu` under QEMU, which is
   why `pmu` itself is cross-compiled on x86-64 instead.
5. That the game starts without Steam, and plays while Epic's stub gives it no platform (Task 4.6).
   GOG's copy being these same files speaks for the first; nothing on the handheld has shown
   either.
6. That Unity's player draws on this firmware's display path (Task 4.6). Upstream's Smart Pro
   results are under muOS, not spruceOS.
7. `tools/tsp-launch.sh` past its first guard (Task 4.5): nothing was installed to launch.
8. The `hermes mcp add` command line, and the IDA server under the reduced environment Hermes gives
   a stdio server (Task 2.2).
9. That the setup runs through from this GOG installer: in the rehearsal first (Task 4.3), then
   on the handheld (Task 4.5). Its first step is checked (PortMaster's own 7-Zip unpacks the
   installer, see "Checked while planning"); the steps after it have not seen this game.

### Decided in review 1

- **Unity.** The owner makes the account and installs the Hub and editor 2022.3.60f1 with Android
  Build Support (Task 3.4).
- **What is built.** A release of our own, to PortMaster's rules, so that a pull request to
  PortMaster-New stays possible. Whether and when one is opened is the owner's decision; the plan
  prepares it and sends nothing (Task 5.3).
- **The porter's name** in `port.json`: `JuggyMcNutty`.
- **Both copies are targets.** GOG's installer goes on the handheld first, the Steam folder
  second (Task 4.9). `port.json` names GOG first, the store without DRM, and keeps a store named
  only once its copy has run on the handheld.
- **Other handhelds come later,** outside this plan: the Brick Pro, the firmwares on PortMaster's
  list, upstream's bar on the BattleXP G350. This plan ends with the Smart Pro's result.
- **Fixes for portmaster-unity** may be prepared as pull requests. Each is shown to the owner and
  sent only on a yes.

### Still assumed

- Commits here use `JuggyMcNutty <11588877+JuggyMcNutty@users.noreply.github.com>`, the address
  GitHub gives that account for commits.

### Still open

- The licence of this repository's own scripts. The owner and the implementer decide it together
  before anything is published (Task 5.3, step 1).

## Architecture / proposed approach

The port uses portmaster-unity's `mono-arm64` route. On the handheld `ua_host`, a native aarch64
Linux program, loads Unity 2022.3.60f1's own arm64 Android player (`libunity.so`) and gives it
what Android would: a linker for Android libraries, a stand-in for Java's side, EGL on the
framebuffer, ALSA sound, the pad. That player expects IL2CPP-compiled game code, so in place of
`libil2cpp.so` goes a small bridge that offers the same interface on top of Unity's Mono runtime
built for aarch64 Linux: the game's own .NET assemblies then run under Mono, as they do on a PC.
At the first launch a setup on the handheld (`pmu`, a static aarch64 program that PortMaster's
patcher runs) turns the player's copy into what the Android player reads: GOG's installer is
unpacked first, then shaders go from OpenGL Core to OpenGL ES 3, textures the GPU cannot read to
ASTC, and the data is packed as an APK and an OBB.

**"Do we have to build an aarch64 game engine to load the assets?"** No. The engine is Unity's
own, taken from two "donor" APKs: a one-scene game of pong that portmaster-unity ships as source
and that we build with exactly Unity 2022.3.60f1 (Tasks 3.4 and 3.5). What is compiled from source
is the loader (`ua_host`), Unity's Mono (MIT-licensed, from `Unity-Technologies/mono`) and the
setup tool, all by portmaster-unity's scripts. This repository adds only the port's settings
(`port/port.toml`), the test handheld's facts, and the tooling to build and test from this machine.

```text
this machine                                          the handheld
------------                                          ------------
the game: GOG's installer (goggamefiles/)
  or the Steam folder (gamefiles/)  -- the player copies -->  ports/streetsofrogue/gamedata/
port/port.toml  -- pmu port new -->  launcher, setup            |
donors/*.apk (Unity's player)  --+                              v  first launch: the setup
ua_host, Mono, pmu (built here) -+-- pmu port package -->  streetsofrogue.zip
                                                                |  unpacks an installer, converts
                                                                v  shaders and textures, packs an APK and an OBB
                                     every launch: ua_host + libunity.so + Mono + the game's assemblies
```

Routes considered:

| Route | What it is | Verdict |
|---|---|---|
| mono-arm64 (portmaster-unity) | the above | chosen: the game's code runs natively on a 64-bit-only handheld, and nothing is compiled there |
| il2cpp-arm64 (portmaster-unity) | the setup downloads Unity's IL2CPP tools to the handheld and compiles the game's assemblies there (upstream gives one to a few hours and about 1.6 GB for that compile) | the fallback if the check refuses mono-arm64; it needs a plan of its own |
| apk (portmaster-unity) | runs a game's own Android build | not open to us: both copies at hand are the Linux build |
| box64 | the x86-64 Linux player translated instruction by instruction, with desktop OpenGL translated to OpenGL ES | PortMaster's own page calls it a last resort; four Cortex-A53 cores leave no room for it |
| a rebuilt or reimplemented engine | none exists for Unity | not possible |

The repository when the plan is done:

```text
.gitignore  AGENTS.md  README.md  TSPHARDWAREFACTS.md  deps.lock
docs/    GAMEFACTS.md  PORTLOG.md
tools/   bootstrap.sh  env.sh  dev-ssh.sh  tsp-facts.sh  tsp-launch.sh  bin/docker
tests/   run.sh  hygiene.sh  tsp-assumptions.sh  docker-shim.sh
port/    port.toml, and what pmu port new generates from it
never committed:  gamefiles/  goggamefiles/  donors/  deps/portmaster-unity/  build/
```

## Step-by-step tasks

How to read the tasks:

- Run every command in bash from the repository's root:
  `cd $HOME/Documents/projects/streetsofrogue`
- "Create" means: write the file exactly as the block under its name, then give it the mode named
  there (`chmod 755 <file>` for mode 755).
- Stage the paths a task names. Never `git add -A` or `git add .` here: this folder holds the game.
- A result that differs from "Expected" is a stop. Find out why before the next step.
- `<repo>` in an output stands for the repository's path.

### Phase 0: project bootstrap

#### Task 0.1: a git repository that cannot take the game in

Files: `tests/hygiene.sh`, `tests/run.sh`, `.gitignore`.

1. Make the repository. The identity is set for this repository only:

   ```sh
   cd $HOME/Documents/projects/streetsofrogue
   git init -b main
   git config user.name "JuggyMcNutty"
   git config user.email "11588877+JuggyMcNutty@users.noreply.github.com"
   ```

   Expected: `Initialized empty Git repository in <repo>/.git/`

2. Write the test first. Create:

**`tests/hygiene.sh`** (new file, mode 755):

<!-- file: tests/hygiene.sh mode=755 -->
```sh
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
echo "1..$n"
exit $fail
```

**`tests/run.sh`** (new file, mode 755):

<!-- file: tests/run.sh mode=755 -->
```sh
#!/bin/sh
# run.sh: every check that needs neither the handheld nor a container engine. Run it before each
# commit. (tests/docker-shim.sh needs podman and the network; run it when tools/bin/docker changes.)
set -u
HERE=$(cd "$(dirname "$0")" && pwd)
FACTS=$HERE/../build/tsp-facts.txt
rc=0
"$HERE/hygiene.sh" || rc=1
if [ -s "$FACTS" ]; then
    "$HERE/tsp-assumptions.sh" "$FACTS" || rc=1
else
    echo "# tsp-assumptions.sh skipped: no build/tsp-facts.txt (tools/dev-ssh.sh tools/tsp-facts.sh > build/tsp-facts.txt)"
fi
exit $rc
```

3. See it fail on a file of the kind the game is made of, and on any file in the folder that
   holds GOG's installer, then take the two probes away (the installer itself is not touched):

   ```sh
   chmod 755 tests/hygiene.sh tests/run.sh
   printf x > probe.dll
   printf x > goggamefiles/probe.txt
   git add -f probe.dll goggamefiles/probe.txt tests
   tests/hygiene.sh; echo "rc=$?"
   git rm -q --cached probe.dll goggamefiles/probe.txt; rm probe.dll goggamefiles/probe.txt
   ```

   Expected:

   ```text
   not ok 1 - no game, Unity, donor or IDA file is tracked:
   #   goggamefiles/probe.txt
   #   probe.dll
   ok 2 - shellcheck, our scripts (warnings and errors)
   ok 3 - shellcheck, the port's scripts (errors)
   ok 4 - LF line ends in scripts and settings
   ok 5 - no symlink is tracked (PortMaster ships none)
   1..5
   rc=1
   ```

4. Create:

**`.gitignore`** (new file, mode 644):

<!-- file: .gitignore mode=644 -->
```gitignore
# Nothing of the game, of Unity or of what is built from them ever enters this repository.
/gamefiles/
/goggamefiles/
/donors/
/deps/
/build/
/work/
*.apk
*.obb
*.assets
*.resS
*.resource
*.dll
*.so
# IDA databases hold the code of the binaries they were made from.
*.i64
*.idb
*.id0
*.id1
*.id2
*.nam
*.til
```

5. See it pass, see that git ignores the game, commit:

   ```sh
   git add .gitignore tests
   tests/run.sh; echo "rc=$?"
   git status --short --ignored
   git commit -q -m "Add the repository's hygiene checks"
   ```

   Expected (`?? .hermes/` is this plan, which Task 0.5 commits):

   ```text
   ok 1 - no game, Unity, donor or IDA file is tracked
   ok 2 - shellcheck, our scripts (warnings and errors)
   ok 3 - shellcheck, the port's scripts (errors)
   ok 4 - LF line ends in scripts and settings
   ok 5 - no symlink is tracked (PortMaster ships none)
   1..5
   # tsp-assumptions.sh skipped: no build/tsp-facts.txt (tools/dev-ssh.sh tools/tsp-facts.sh > build/tsp-facts.txt)
   rc=0
   A  .gitignore
   A  tests/hygiene.sh
   A  tests/run.sh
   ?? .hermes/
   !! gamefiles/
   !! goggamefiles/
   ```

#### Task 0.2: pin portmaster-unity

Files: `deps.lock`, `tools/bootstrap.sh`. No test file: the script checks its own result (the
pinned commit is checked out, the libhybris submodule's file is there) and prints it.

1. Create:

**`deps.lock`** (new file, mode 644):

<!-- file: deps.lock mode=644 -->
```sh
# The portmaster-unity commit this port is built and tested with (tools/bootstrap.sh checks it out
# into deps/portmaster-unity). To move it: put the new commit here, run tools/bootstrap.sh, build
# again (README.md, "Build"), run tests/run.sh and the rehearsal, then commit this file.
PMUNITY_URL=https://github.com/wild1walker/portmaster-unity.git
PMUNITY_COMMIT=aeb1439a7209b8cff6427bd15dc6b49b517ec58b
```

**`tools/bootstrap.sh`** (new file, mode 755):

<!-- file: tools/bootstrap.sh mode=755 -->
```sh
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
```

2. Run it (it downloads about 12 MB; a second run downloads nothing), check, commit:

   ```sh
   chmod 755 tools/bootstrap.sh
   tools/bootstrap.sh; echo "rc=$?"
   git -C deps/portmaster-unity rev-parse HEAD
   git add deps.lock tools/bootstrap.sh
   tests/run.sh >/dev/null; echo "run rc=$?"
   git commit -q -m "Pin portmaster-unity"
   git status --short
   ```

   Expected, and then nothing from `git status` but `?? .hermes/` (`deps/` is ignored):

   ```text
   portmaster-unity aeb1439a7209b8cff6427bd15dc6b49b517ec58b (2026-12-24T03:09:12Z)
   rc=0
   aeb1439a7209b8cff6427bd15dc6b49b517ec58b
   run rc=0
   ```

#### Task 0.3: podman behind Docker's name

portmaster-unity's scripts call `docker`. This machine has the host's rootless podman. The
stand-in makes their calls work unchanged; its header says what differs from Docker and why.

Files: `tests/docker-shim.sh`, `tools/bin/docker`.

1. Write the test first. Create:

**`tests/docker-shim.sh`** (new file, mode 755):

<!-- file: tests/docker-shim.sh mode=755 -->
```sh
#!/bin/sh
# docker-shim.sh: tools/bin/docker (the host's rootless podman behind the name docker) does what
# portmaster-unity's scripts need of Docker. The first run pulls alpine for linux/arm64 into the
# shim's own store (two images, about 8 MB); nothing touches the main podman store.
#   tests/docker-shim.sh        TAP lines; exit status 1 when a check fails
set -u
HERE=$(cd "$(dirname "$0")" && pwd)
PATH=$HERE/../tools/bin:$PATH
IMG=alpine:3.25
ME=$(id -u)
T=$(mktemp -d "${TMPDIR:-/tmp}/shimtest.XXXXXX")
trap 'rm -rf "$T"' EXIT
fail=0; n=0
t() {
    n=$((n + 1))
    if [ "$2" = "$3" ]; then echo "ok $n - $1"; else echo "not ok $n - $1: got '$2', want '$3'"; fail=1; fi
}
arm() { docker run --rm --platform linux/arm64 "$@" 2>/dev/null; }

t "the shim is the docker on PATH" "$(command -v docker)" "$HERE/../tools/bin/docker"
t "a store of its own" "$(docker info --format '{{.Store.GraphRoot}}' 2>/dev/null)" "${PMU_PODMAN_ROOT:-$HOME/.local/share/pmu-podman}/storage"
t "an arm64 container runs (QEMU user emulation)" "$(arm $IMG uname -m)" aarch64
t "--user with --init and --pull=never: the uid inside" \
  "$(arm --pull=never --init --user "$ME:$(id -g)" -v "$T:$T" -w "$T" $IMG sh -c 'touch a && id -u')" "$ME"
t "--user: its file on the bind mount is mine" "$(stat -c %u "$T/a" 2>/dev/null)" "$ME"
arm -v "$T:/w" $IMG touch /w/b
t "root in the container: its file on the bind mount is mine" "$(stat -c %u "$T/b" 2>/dev/null)" "$ME"
t "-e NAME takes this shell's value" "$(SHIM_T=v1 arm -e SHIM_T $IMG sh -c 'echo "$SHIM_T"')" v1
t "-e NAME=value stays" "$(arm -e SHIM_T=v2 $IMG sh -c 'echo "$SHIM_T"')" v2
t "-e NAME of an unset variable stays unset" "$(arm -e SHIM_UNSET $IMG sh -c 'echo "${SHIM_UNSET-unset}"')" unset
t "--cpuset-cpus as a quota of that many cores, --memory, --shm-size, --network none" \
  "$(arm --network none --cpuset-cpus=0-1 --shm-size=64m --memory=512m $IMG cat /sys/fs/cgroup/cpu.max /sys/fs/cgroup/memory.max | tr '\n' ' ')" \
  "200000 100000 536870912 "
t "image inspect fails for a missing image" \
  "$(if docker image inspect no-such-image-xyz >/dev/null 2>&1; then echo found; else echo missing; fi)" missing
t "stdout is binary-safe (1 MiB)" \
  "$(arm $IMG head -c 1048576 /dev/zero | sha256sum | cut -d' ' -f1)" \
  "$(head -c 1048576 /dev/zero | sha256sum | cut -d' ' -f1)"
mkdir -p "$T/ctx"
printf 'FROM %s\nRUN uname -m > /arch\n' "$IMG" > "$T/ctx/Dockerfile"
docker build -q --platform linux/arm64 -t shimtest-img "$T/ctx" >/dev/null 2>&1
t "build with RUN under emulation, then FROM a local name" "$(arm shimtest-img cat /arch)" aarch64
docker image rm shimtest-img >/dev/null 2>&1
docker volume create shimtest-vol >/dev/null 2>&1
t "a named volume" "$(arm -v shimtest-vol:/b $IMG sh -c 'touch /b/x && ls /b')" x
docker volume rm shimtest-vol >/dev/null 2>&1
t "an unqualified name resolves at docker.io without a prompt" "$(arm arm64v8/alpine:3.20 uname -m < /dev/null)" aarch64
echo "1..$n"
exit $fail
```

2. See it fail without the stand-in:

   ```sh
   chmod 755 tests/docker-shim.sh
   tests/docker-shim.sh 2>&1 | sed -n '1,4p;$p'; echo "rc=${PIPESTATUS[0]}"
   ```

   Expected (the paths after "want" are this repository's and the store's):

   ```text
   not ok 1 - the shim is the docker on PATH: got '', want '<repo>/tests/../tools/bin/docker'
   not ok 2 - a store of its own: got '', want '$HOME/.local/share/pmu-podman/storage'
   not ok 3 - an arm64 container runs (QEMU user emulation): got '', want 'aarch64'
   not ok 4 - --user with --init and --pull=never: the uid inside: got '', want '1000'
   1..15
   rc=1
   ```

3. Create:

**`tools/bin/docker`** (new file, mode 755):

<!-- file: tools/bin/docker mode=755 -->
```sh
#!/bin/sh
# docker: portmaster-unity's scripts call `docker`; this machine has only the host's rootless
# podman, reached from the aibox distrobox through distrobox-host-exec. Put this folder first on
# PATH (tools/env.sh does) and their `docker run/build/image/volume/kill` calls work unchanged.
#
# What differs from Docker here, and what this does about it (tests/docker-shim.sh checks each):
# - An image store of its own ($PMU_PODMAN_ROOT). The scripts pull linux/arm64 images of tags that
#   other projects on this machine use (debian:bookworm-slim); in the shared store a tag moves to
#   whichever architecture was pulled last.
# - SELinux is enforcing on the host: a container cannot touch a bind-mounted folder of the home
#   directory unless labels are off for it (--security-opt label=disable on run and create).
# - `--user <uid>:<gid>` (setup-rs/tools/pmu.sh) gets --userns=keep-id: without it rootless podman
#   maps that uid to a sub-uid that cannot write the bind mounts.
# - `-e NAME` without a value is filled in here: distrobox-host-exec passes no environment on.
# - `--cpuset-cpus=<list>` becomes `--cpus=<count>`: the cpuset controller is not delegated to
#   rootless podman on this host. The container is held to that many cores' time, but still sees
#   every core (nproc), unlike on Docker.
# - Unqualified image names resolve at docker.io only: no registry prompt without a terminal.
set -eu
ROOT=${PMU_PODMAN_ROOT:-$HOME/.local/share/pmu-podman}
RUN=${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/pmu-podman
CONF=$ROOT/registries.conf
mkdir -p "$ROOT/storage"
[ -f "$CONF" ] || printf 'unqualified-search-registries = ["docker.io"]\nshort-name-mode = "permissive"\n' > "$CONF"

count_cpus() {   # 0-3 -> 4, 0,2 -> 2, 0-1,4 -> 3
    c=0; rest=$1
    while [ -n "$rest" ]; do
        part=${rest%%,*}
        case $rest in *,*) rest=${rest#*,} ;; *) rest= ;; esac
        case $part in
            *-*) c=$((c + ${part#*-} - ${part%-*} + 1)) ;;
            *) c=$((c + 1)) ;;
        esac
    done
    echo "$c"
}

[ $# -gt 0 ] || { echo "usage: docker <podman command> [args...]" >&2; exit 2; }
sub=$1; shift
keep=; prev=; s=; v=; n=$#
while [ "$n" -gt 0 ]; do
    a=$1; shift; n=$((n - 1))
    case $a in
        --user|--user=*|-u) keep=1 ;;
        --cpuset-cpus=*) a=--cpus=$(count_cpus "${a#--cpuset-cpus=}") ;;
    esac
    case $prev in
        -e|--env)
            case $a in
                *=*|''|[0-9]*|*[!A-Za-z0-9_]*) ;;
                *) eval "s=\${$a+set}; v=\${$a-}"; [ -z "$s" ] || a="$a=$v" ;;
            esac ;;
    esac
    set -- "$@" "$a"
    prev=$a
done
case $sub in
    run|create)
        [ -z "$keep" ] || set -- --userns=keep-id "$@"
        set -- --security-opt label=disable "$@" ;;
esac

host=
command -v distrobox-host-exec >/dev/null 2>&1 && [ -e /run/.containerenv ] && host=distrobox-host-exec
exec $host env CONTAINERS_REGISTRIES_CONF="$CONF" podman --root "$ROOT/storage" --runroot "$RUN" "$sub" "$@"
```

4. See it pass, commit. The first run pulls two small Alpine images for arm64 from docker.io
   (about 8 MB) into the stand-in's own image store, `~/.local/share/pmu-podman`; that store later
   holds portmaster-unity's build images, several GB. The test removes the image and the volume
   it makes. After the first pull the 15 tests took 10 seconds here.

   ```sh
   chmod 755 tools/bin/docker
   tests/docker-shim.sh; echo "rc=$?"
   git add tests/docker-shim.sh tools/bin/docker
   tests/run.sh >/dev/null; echo "run rc=$?"
   git commit -q -m "Add a docker command that runs the host's podman"
   ```

   Expected:

   ```text
   ok 1 - the shim is the docker on PATH
   ok 2 - a store of its own
   ok 3 - an arm64 container runs (QEMU user emulation)
   ok 4 - --user with --init and --pull=never: the uid inside
   ok 5 - --user: its file on the bind mount is mine
   ok 6 - root in the container: its file on the bind mount is mine
   ok 7 - -e NAME takes this shell's value
   ok 8 - -e NAME=value stays
   ok 9 - -e NAME of an unset variable stays unset
   ok 10 - --cpuset-cpus as a quota of that many cores, --memory, --shm-size, --network none
   ok 11 - image inspect fails for a missing image
   ok 12 - stdout is binary-safe (1 MiB)
   ok 13 - build with RUN under emulation, then FROM a local name
   ok 14 - a named volume
   ok 15 - an unqualified name resolves at docker.io without a prompt
   1..15
   rc=0
   run rc=0
   ```

   A failing line here means this machine's podman differs from the one the plan was tested on.
   Fix `tools/bin/docker` until the test passes; do not weaken the test.

#### Task 0.4: the shell setup

File: `tools/env.sh` (mode 644: it is sourced, never run).

1. Create:

**`tools/env.sh`** (new file, mode 644):

<!-- file: tools/env.sh mode=644 -->
```sh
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
```

2. Check it from another folder, commit:

   ```sh
   (cd /tmp && . "$OLDPWD/tools/env.sh" && echo "SOR_ROOT=$SOR_ROOT" && command -v docker \
      && type pmu | head -1 && echo "PMUNITY=$PMUNITY" && echo "DONORS=$DONORS" \
      && echo "PM_7ZZ=$PM_7ZZ" && echo "PMUNITY_MONO64_WORK=$PMUNITY_MONO64_WORK" \
      && echo "DOTNET=${DOTNET-unset}")
   git add tools/env.sh
   tests/run.sh >/dev/null; echo "rc=$?"
   git commit -q -m "Add the shell setup"
   ```

   Expected (`DOTNET` stays unset until Task 3.1 installs .NET), then `rc=0`:

   ```text
   SOR_ROOT=<repo>
   <repo>/tools/bin/docker
   pmu is a function
   PMUNITY=<repo>/deps/portmaster-unity
   DONORS=<repo>/donors
   PM_7ZZ=<repo>/build/portmaster/7zzs.aarch64
   PMUNITY_MONO64_WORK=<repo>/build/mono64
   DOTNET=unset
   ```

#### Task 0.5: the guides

Files: `AGENTS.md` (the rules for whoever works here), `README.md`.

1. Create:

**`AGENTS.md`** (new file, mode 644):

<!-- file: AGENTS.md mode=644 -->
````markdown
# Streets of Rogue for PortMaster: rules for agents

## What this is

A PortMaster port of Streets of Rogue (Unity 2022.3.60f1, Mono) made with
[portmaster-unity](https://github.com/wild1walker/portmaster-unity): Unity's own arm64 Android
player run natively by `ua_host`, and the player's own Linux copy of the game (GOG's installer or
the Steam folder: one build) converted on the handheld at the first launch. No engine is written
here.

Read first: `README.md` (layout, commands), `TSPHARDWAREFACTS.md` (the test handheld),
`docs/GAMEFACTS.md` (the game), and `deps/portmaster-unity/docs/llm-port.md`, the porting sequence
this project follows step by step.

## Rules

1. Nothing of the game, of Unity or of a donor is committed, uploaded, attached or pasted anywhere:
   not `gamefiles/`, not `goggamefiles/`, not `donors/`, not a converted file, not an IDA
   database. `tests/hygiene.sh` checks the tracked files; run `tests/run.sh` before every commit.
2. No DRM or ownership check is removed or bypassed. Steam and Epic answer "not running" through
   portmaster-unity's stubs, and GOG Galaxy's library is simply absent. If the game then refuses
   to start, stop and tell the user.
3. Game play never changes: no change to timing, logic, difficulty, controls or saves.
4. Files that `pmu port new` generates under `port/` are never edited by hand. Change
   `port/port.toml` or a hook it names, then run `pmu port new` again.
5. `deps/portmaster-unity` stays at the commit `deps.lock` pins. A fix to it is a branch in that
   checkout and a pull request upstream, sent only after the user has said yes to that request.
6. Sending anything out is the user's: a release, a pull request, a Discord post, a push. Prepare
   it and show it; do not send it.
7. GOG's installer (`goggamefiles/*.sh`) is never run, here or on the handheld. It is read as a
   zip (`7z x -tzip`), which is also how the port's setup reads it.

## The handheld (TrimUI Smart Pro, spruceOS)

- Reach it through `tools/dev-ssh.sh` only. Never export `DEVICE`, `DEVICE_USER` or `DEVICE_PASS`.
- Never put it to sleep and never run `save_poweroff.sh`. Never inject button presses while the
  menu is in front: A or B there starts whatever is selected.
- Start the port as the menu does (`tools/tsp-launch.sh`), never by running `ua_host` in the SSH
  shell: that shell runs on two cores at the menu's clock, the menu's launch on four at 1.8 GHz.
- Its shell is busybox: no `find -quit`, no `stat`, no `timeout`, no `nohup`.
- Tell the user before a run that the screen will show the game, and what you changed on the card.

## IDA Pro

The `ida` MCP server (Hex-Rays' official one) is registered in Hermes. Open copies under
`build/ida/` only, never a file inside `gamefiles/`: IDA writes its database beside the file it
opens. A database holds the code of its binary and is never committed.

## Commands

```sh
. tools/env.sh                 # docker (podman), pmu, PMUNITY, DONORS, PM_7ZZ, DOTNET
tests/run.sh                   # the checks that need no handheld and no container engine
tests/docker-shim.sh           # after a change to tools/bin/docker
tools/bootstrap.sh             # deps/portmaster-unity at the pinned commit
tools/dev-ssh.sh tools/tsp-facts.sh > build/tsp-facts.txt    # the handheld's facts
```
````

**`README.md`** (new file, mode 644):

<!-- file: README.md mode=644 -->
```markdown
# Streets of Rogue for PortMaster

A port of [Streets of Rogue](http://streetsofrogue.com/) to ARM Linux handhelds that run
[PortMaster](https://portmaster.games/), made with
[portmaster-unity](https://github.com/wild1walker/portmaster-unity). The game is not here: players
bring their own Linux copy, GOG's installer or the Steam folder, and the port converts it on the
handheld.

## How it runs

Streets of Rogue is a Unity 2022.3.60f1 game with Mono scripting. Unity makes an arm64 build of
the same engine for Android. portmaster-unity's `ua_host` loads that Android player on the
handheld's Linux, runs the game's own .NET assemblies on Unity's Mono built for aarch64, and its
setup turns the Linux data into what that player reads (OpenGL Core shaders to OpenGL ES, textures
the GPU cannot read to ASTC). Nothing is emulated and no engine is reimplemented.

## Layout

| Path | What |
|---|---|
| `TSPHARDWAREFACTS.md` | the TrimUI Smart Pro this is tested on |
| `docs/GAMEFACTS.md` | what the game's build is and needs |
| `deps.lock`, `tools/bootstrap.sh` | the pinned portmaster-unity checkout (`deps/portmaster-unity`) |
| `tools/env.sh` | the shell setup: `. tools/env.sh` |
| `tools/bin/docker` | podman behind Docker's name, for portmaster-unity's scripts |
| `tools/dev-ssh.sh`, `tools/tsp-facts.sh` | the handheld over SSH; its facts |
| `tests/` | `run.sh` (every commit), `docker-shim.sh` (the container engine) |
| `port/` | the port itself, written by `pmu port new` from `port/port.toml` |
| `gamefiles/`, `goggamefiles/` | never committed: the game (the Steam folder, GOG's installer) |
| `donors/`, `deps/`, `build/` | never committed: Unity's player, the tools' checkout, work files |

## Status

See the plan in `.hermes/plans/`. `AGENTS.md` has the rules for working here.
```

2. Check, commit, this plan with them:

   ```sh
   git add AGENTS.md README.md .hermes/plans
   tests/run.sh >/dev/null; echo "rc=$?"
   git commit -q -m "Add the agent guide and the README"
   git log --oneline | wc -l
   ```

   Expected: `rc=0`, then `5`.

### Phase 1: facts

#### Task 1.1: what the port relies on about the handheld, as a test

File: `tests/tsp-assumptions.sh`. It reads the probe's output (Task 1.2), so it can be written and
seen to fail before the probe exists.

1. Create:

**`tests/tsp-assumptions.sh`** (new file, mode 755):

<!-- file: tests/tsp-assumptions.sh mode=755 -->
```sh
#!/bin/sh
# tsp-assumptions.sh <tsp-facts.txt>: what the port relies on about the handheld, checked against
# the output of tools/tsp-facts.sh. A failing line names what is different on this device: read
# the matching part of TSPHARDWAREFACTS.md, correct it, and see what the difference means for the
# port before going on.
set -u
F=${1:?usage: tsp-assumptions.sh <output of tools/tsp-facts.sh>}
if [ ! -s "$F" ]; then
    echo "not ok 1 - $F is missing or empty (tools/dev-ssh.sh tools/tsp-facts.sh > $F)"
    echo "1..1"
    exit 1
fi
fail=0; n=0
has() {   # has <what the port needs> <extended regex that one line of the probe matches>
    n=$((n + 1))
    if grep -q -E -- "$2" "$F"; then echo "ok $n - $1"; else echo "not ok $n - $1 (no line matches: $2)"; fail=1; fi
}
has "an Allwinner A133 (the Smart Pro's SoC)" '^/proc/device-tree/compatible: allwinner,a133 '
has "an aarch64 Linux 4.9 kernel" '^Linux [^ ]+ 4\.9\.[0-9]+ .* aarch64 '
has "4 KiB pages (ua_host's loader has no 16 KiB-page support)" '^CONFIG_ARM64_4K_PAGES=y$'
has "glibc 2.31 or newer (ua_host and Unity's Mono are built against 2.31)" '^glibc max: GLIBC_2\.(3[1-9]|[4-9][0-9])$'
has "no 32-bit userland (the port is aarch64 only)" '^armhf userland: $'
has "OpenGL ES 3 (the converted shaders are GLSL ES 3.00)" '^GLES: OpenGL ES 3\.[0-9]'
has "PowerVR's kernel driver (ua_host's UA_GL_TEXGRAD default follows it)" '^pvrsrvkm '
has "PowerVR's fbdev window system (ua_host's display path here)" '^/usr/lib/libpvrNULL_WSEGL\.so '
has "a 1280x720 framebuffer" '^/sys/class/graphics/fb0/modes: U:1280x720p'
has "no KMS connector (the DRM card is the GPU's alone)" '^drm: card0 controlD64 renderD128 version $'
has "the firmware's SDL2" '^/usr/trimui/lib: .*libSDL2-2\.0\.so\.0 '
has "an ALSA card" '^ 0 \[audiocodec'
has "no sound server holding the card" '^sound servers: pipewire= pulseaudio=$'
has "the built-in pad as an Xbox 360 pad" '^N: Name="TRIMUI Player1"$'
has "two analog sticks" '^ANALOG_STICKS="2"$'
has "PortMaster's funcs.txt 4 or newer (pm_show_error's options)" '^funcs: export PM_FUNCS_VERSION=([4-9]|[1-9][0-9])$'
has "PortMaster's patcher (the first-launch setup's screen)" '^utils: .*patcher\.txt '
has "the patcher's LOVE runtime" '^runtimes: .*love_11\.5'
has "PortMaster's 7-Zip (the setup unpacks with it)" '^tools: 7zzs\.aarch64 '
has "an exFAT card (case-blind: Roms/ports is Roms/PORTS)" '^/dev/mmcblk1p1 on /mnt/SDCARD type exfat '
has "ports start in Performance mode (what the frame rates are measured in)" '"selected": "Performance"'
echo "1..$n"
exit $fail
```

2. See it fail:

   ```sh
   chmod 755 tests/tsp-assumptions.sh
   tests/tsp-assumptions.sh build/tsp-facts.txt; echo "rc=$?"
   ```

   Expected:

   ```text
   not ok 1 - build/tsp-facts.txt is missing or empty (tools/dev-ssh.sh tools/tsp-facts.sh > build/tsp-facts.txt)
   1..1
   rc=1
   ```

#### Task 1.2: the probe

Files: `tools/dev-ssh.sh`, `tools/tsp-facts.sh`.

`tools/dev-ssh.sh` runs a local script, or one command, on the handheld. Its defaults are this
Smart Pro's address and spruceOS's stock login, as the owner gave them. `tools/tsp-facts.sh` only
reads: it writes nothing on the handheld and starts nothing there.

1. Create:

**`tools/dev-ssh.sh`** (new file, mode 755):

<!-- file: tools/dev-ssh.sh mode=755 -->
```sh
#!/bin/sh
# dev-ssh.sh: runs a local script, or one command, on the handheld over SSH.
#   tools/dev-ssh.sh tools/tsp-facts.sh > build/tsp-facts.txt      the script goes to `sh -s`
#   tools/dev-ssh.sh -c 'tail -20 /mnt/SDCARD/Roms/PORTS/streetsofrogue/log.txt'
#   tar -cf - -C build/pkg . | tools/dev-ssh.sh -c 'tar -xf - -C /mnt/SDCARD/Roms/PORTS'
# The login belongs to one command: DEVICE=<ip> DEVICE_USER=<user> DEVICE_PASS=<password> on its
# command line, never exported (an exported login is the next device's too). The defaults are the
# TrimUI Smart Pro of TSPHARDWAREFACTS.md with spruceOS's stock login.
set -eu
DEVICE=${DEVICE:-192.168.1.191}
DEVICE_USER=${DEVICE_USER:-spruce}
DEVICE_PASS=${DEVICE_PASS:-happygaming}
on_device() {
    SSHPASS=$DEVICE_PASS sshpass -e ssh -o ConnectTimeout=12 -o PubkeyAuthentication=no \
        -o PreferredAuthentications=password "$DEVICE_USER@$DEVICE" "$@"
}
case ${1:-} in
    -c) shift; [ $# -gt 0 ] || { echo "dev-ssh.sh -c '<command>'" >&2; exit 2; }; on_device "$@" ;;
    '') echo "usage: dev-ssh.sh <local script> | -c '<command>'" >&2; exit 2 ;;
    *) [ -r "$1" ] || { echo "dev-ssh.sh: no script $1" >&2; exit 2; }; on_device 'sh -s' < "$1" ;;
esac
```

**`tools/tsp-facts.sh`** (new file, mode 755):

<!-- file: tools/tsp-facts.sh mode=755 -->
```sh
#!/bin/sh
# tsp-facts.sh: read-only hardware and firmware facts of a TrimUI Smart Pro (spruceOS), the input
# of TSPHARDWAREFACTS.md. It changes nothing on the device.
#   tools/dev-ssh.sh tools/tsp-facts.sh > build/tsp-facts.txt
# busybox ash: no bashisms, no GNU-only options (the device's sort has no -k, its /proc no smaps).
# A file that is not there prints nothing, which is a fact too.
sec() { echo; echo "## $*"; }
show() { for f in "$@"; do [ -r "$f" ] && echo "$f: $(tr '\0' ' ' < "$f" 2>/dev/null | head -c 600)"; done; }
vmax() { awk -F. -v p="$1" '{ if ($NF + 0 > m) m = $NF + 0 } END { if (NR) print p m }'; }
SD=/mnt/SDCARD
CF=$SD/Persistent/portmaster/PortMaster

sec identity
show /proc/device-tree/model /proc/device-tree/compatible /etc/version
uname -a
echo "spruce: $(head -1 $SD/spruce/spruce 2>/dev/null)"
grep -E '^export (BRAND|TARGET_FW_VERSION|DISPLAY_WIDTH|DISPLAY_HEIGHT|DEVICE_MAX_CORES_ONLINE|CPU_PERF_MAX_FREQ|CPU_OVERCLOCK_MAX_FREQ|DEVICE_NUM_ANALOG_STICKS)=' \
    "$SD/spruce/scripts/platform/SmartPro.cfg" 2>/dev/null

sec cpu
grep -E '^(CPU implementer|CPU architecture|CPU variant|CPU part|CPU revision|Features)' /proc/cpuinfo | sort | uniq -c
C=/sys/devices/system/cpu
show $C/present $C/online
for p in $C/cpufreq/policy*; do
    [ -d "$p" ] || continue
    show "$p/affected_cpus" "$p/scaling_governor" "$p/scaling_available_governors" \
         "$p/scaling_min_freq" "$p/scaling_max_freq" "$p/cpuinfo_min_freq" "$p/cpuinfo_max_freq" \
         "$p/scaling_available_frequencies"
done

sec memory
grep -E '^(MemTotal|MemFree|MemAvailable|SwapTotal|SwapFree|CmaTotal|CmaFree)' /proc/meminfo
cat /proc/swaps 2>/dev/null
show /sys/block/zram0/disksize /sys/block/zram0/comp_algorithm /proc/sys/vm/swappiness /proc/sys/vm/overcommit_memory
echo "stack (address-space width): $(grep '\[stack\]' /proc/self/maps)"

sec kernel
if [ -r /proc/config.gz ]; then
    zcat /proc/config.gz | grep -E '^CONFIG_(ARM64_VA_BITS|ARM64_4K_PAGES|ARM64_16K_PAGES|ARM64_64K_PAGES|COMPAT|BINFMT_MISC|USER_NS|INPUT_UINPUT|DRM|FB|ZRAM|SQUASHFS|SQUASHFS_XZ|SQUASHFS_ZSTD|OVERLAY_FS|FUSE_FS|BLK_DEV_LOOP|ANDROID_BINDER_IPC|ASHMEM|SECCOMP|TRANSPARENT_HUGEPAGE|HZ|PREEMPT|PROC_PAGE_MONITOR)='
else
    echo "no /proc/config.gz"
fi
echo "filesystems: $(awk '{print $NF}' /proc/filesystems | tr '\n' ' ')"

sec storage
df -h 2>/dev/null | grep -E '^(Filesystem|/dev/root|tmpfs +[0-9.]+[MG] .* /tmp$|overlayfs:/overlay .* /$|/dev/by-name/UDISK|/dev/mmcblk1p1 .* /mnt/SDCARD$)'
mount | grep -E ' (/mnt/SDCARD|/tmp|/tmp/shm|/dev/shm) '

sec display
G=/sys/class/graphics/fb0
show $G/modes $G/bits_per_pixel $G/virtual_size $G/stride $G/pan
echo "drm: $(ls /sys/class/drm 2>/dev/null | tr '\n' ' ')"
for c in /sys/class/drm/card*-*; do [ -e "$c" ] && show "$c/status" "$c/modes"; done
echo "disp: $(ls /sys/class/disp 2>/dev/null | tr '\n' ' ') backlight: $(ls /sys/class/backlight 2>/dev/null | tr '\n' ' ')"
ls -l /dev/fb0 /dev/dri/card0 /dev/dri/renderD128 2>/dev/null | awk '{print $1, $3, $4, $NF}'

sec gpu
show /sys/kernel/debug/pvr/version
lsmod 2>/dev/null | grep -i -E '^(pvrsrvkm|dc_sunxi|mali|panfrost)'
for l in libEGL.so libGLESv2.so libGLES_CM.so libIMGegl.so libsrv_um.so libusc.so libglslcompiler.so \
         libpvrNULL_WSEGL.so libVK_IMG.so.1 libvulkan.so.1 libPVROCL.so.1; do
    [ -e "/usr/lib/$l" ] && echo "/usr/lib/$l $(wc -c < "/usr/lib/$l") bytes"
done
ls -d /usr/share/vulkan /etc/vulkan 2>/dev/null
echo "GLES: $(strings /usr/lib/libGLESv2.so 2>/dev/null | grep -m1 -E '^OpenGL ES [0-9.]+ build')"
echo "EGL: $(strings /usr/lib/libIMGegl.so 2>/dev/null | grep -m1 -E '^[0-9.]+ build')"

sec libraries
ls -l /lib/libc.so.6 /lib/ld-linux-aarch64.so.1 2>/dev/null | awk '{print $9, $10, $11}'
echo "glibc max: $(strings /lib/libc.so.6 2>/dev/null | grep -E '^GLIBC_2\.[0-9]+$' | vmax GLIBC_2.)"
echo "libstdc++ max: $(strings /usr/lib/libstdc++.so.6 2>/dev/null | grep -E '^GLIBCXX_3\.4\.[0-9]+$' | vmax GLIBCXX_3.4.)"
echo "armhf userland: $(ls -d /lib/ld-linux-armhf.so.3 /lib32 /usr/lib32 2>/dev/null | tr '\n' ' ')"
# shellcheck disable=SC2010
echo "/usr/trimui/lib: $(ls /usr/trimui/lib 2>/dev/null | grep -E '\.so\.[0-9]+$' | tr '\n' ' ')"
# shellcheck disable=SC2010
echo "/usr/lib (media): $(ls /usr/lib 2>/dev/null | grep -E '^lib(SDL|openal|asound|pulse|pipewire|udev|drm|gbm|wayland|X11|xcb|freetype|png|jpeg|curl|ssl|crypto|z|vorbis|ogg|mpg123|FLAC|sndfile|avcodec)[^ ]*\.so\.[0-9]+$' | tr '\n' ' ')"

sec audio
cat /proc/asound/cards /proc/asound/pcm 2>/dev/null
echo "sound servers: pipewire=$(pidof pipewire) pulseaudio=$(pidof pulseaudio)"
grep -c . /etc/asound.conf 2>/dev/null | sed 's/^/\/etc\/asound.conf lines: /'
grep -E '^pcm\.|type (dmix|softvol|plug|asym)' /etc/asound.conf 2>/dev/null | tr -s ' ' | tr '\n' ';'; echo

sec input
grep -E '^(I:|N:|H:|B: (EV|KEY|ABS|FF)=)' /proc/bus/input/devices 2>/dev/null
ls -l /dev/uinput 2>/dev/null | awk '{print $1, $NF}'

sec thermal and power
for z in /sys/class/thermal/thermal_zone*; do
    [ -d "$z" ] && echo "$(basename "$z"): $(cat "$z/type" 2>/dev/null) $(cat "$z/temp" 2>/dev/null)"
done
for s in /sys/class/power_supply/*; do
    [ -d "$s" ] && echo "$(basename "$s"): $(cat "$s/type" 2>/dev/null) $(cat "$s/status" 2>/dev/null) $(cat "$s/capacity" 2>/dev/null)"
done

sec portmaster
echo "controlfolder: $CF"
echo "version: $(cat "$CF/version" 2>/dev/null)"
echo "funcs: $(grep -m1 -E '^export PM_FUNCS_VERSION=' "$CF/funcs.txt" 2>/dev/null)"
echo "utils: $(ls "$CF/utils" 2>/dev/null | tr '\n' ' ')"
echo "runtimes: $(ls "$CF/runtimes" 2>/dev/null | tr '\n' ' ')"
echo "libs: $(ls "$CF/libs" 2>/dev/null | tr '\n' ' ')"
echo "tools: $(cd "$CF" 2>/dev/null && ls 7zzs.aarch64 astcenc.aarch64 xdelta3 gptokeyb2 innoextract.aarch64 2>/dev/null | tr '\n' ' ')"
for f in "$CF"/device_info_*.env; do [ -r "$f" ] && { echo "$f:"; cat "$f"; }; done
echo "ports folder ($SD/Roms/PORTS): $(ls "$SD/Roms/PORTS" 2>/dev/null | head -60 | tr '\n' '|')"
grep -A8 '"Governor"' "$SD/Emu/PORTS/config.json" 2>/dev/null | grep -E '"selected"'

sec tools
for t in bash python3 busybox unzip tar gzip xz zstd 7zr rsync curl wget strace gdb gdbserver readelf taskset; do
    p=$(command -v "$t" 2>/dev/null); [ -n "$p" ] && echo "$t: $p"
done
echo "PATH=$PATH"
busybox 2>&1 | head -1
exit 0
```

2. Probe, see the test pass, commit:

   ```sh
   chmod 755 tools/dev-ssh.sh tools/tsp-facts.sh
   ping -c 1 -W 2 192.168.1.191 >/dev/null && echo "the handheld answers"
   mkdir -p build
   tools/dev-ssh.sh tools/tsp-facts.sh > build/tsp-facts.txt; echo "rc=$?"
   wc -l < build/tsp-facts.txt; head -4 build/tsp-facts.txt
   tests/tsp-assumptions.sh build/tsp-facts.txt; echo "rc=$?"
   git add tests/tsp-assumptions.sh tools/dev-ssh.sh tools/tsp-facts.sh
   tests/run.sh >/dev/null; echo "run rc=$?"
   git commit -q -m "Add the handheld's probe and the checks of what the port relies on"
   ```

   Expected: `the handheld answers`, `rc=0`, then the block below (the line count moves by a few
   with the handheld's state), and `run rc=0` last:

   ```text
   218

   ## identity
   /proc/device-tree/model: sun50iw10 
   /proc/device-tree/compatible: allwinner,a133 arm,sun50iw10p1 
   ok 1 - an Allwinner A133 (the Smart Pro's SoC)
   ok 2 - an aarch64 Linux 4.9 kernel
   ok 3 - 4 KiB pages (ua_host's loader has no 16 KiB-page support)
   ok 4 - glibc 2.31 or newer (ua_host and Unity's Mono are built against 2.31)
   ok 5 - no 32-bit userland (the port is aarch64 only)
   ok 6 - OpenGL ES 3 (the converted shaders are GLSL ES 3.00)
   ok 7 - PowerVR's kernel driver (ua_host's UA_GL_TEXGRAD default follows it)
   ok 8 - PowerVR's fbdev window system (ua_host's display path here)
   ok 9 - a 1280x720 framebuffer
   ok 10 - no KMS connector (the DRM card is the GPU's alone)
   ok 11 - the firmware's SDL2
   ok 12 - an ALSA card
   ok 13 - no sound server holding the card
   ok 14 - the built-in pad as an Xbox 360 pad
   ok 15 - two analog sticks
   ok 16 - PortMaster's funcs.txt 4 or newer (pm_show_error's options)
   ok 17 - PortMaster's patcher (the first-launch setup's screen)
   ok 18 - the patcher's LOVE runtime
   ok 19 - PortMaster's 7-Zip (the setup unpacks with it)
   ok 20 - an exFAT card (case-blind: Roms/ports is Roms/PORTS)
   ok 21 - ports start in Performance mode (what the frame rates are measured in)
   1..21
   rc=0
   ```

   - No answer to the ping: the handheld is off, asleep, or has another address. Ask the owner
     whether it is on. If its address moved (DHCP), find it as the `spruceos-device-testing` skill
     says (`scripts/lanscan.sh 192.168.1`) and pass `DEVICE=<ip>` on each command's own line.
   - A `not ok` line: the handheld differs from the one this plan was written against (a firmware
     or PortMaster update). Read what the line names in `build/tsp-facts.txt`, decide what it
     means for the port, and write the new value into `TSPHARDWAREFACTS.md` in Task 1.3. Never
     edit the test to make it pass.

#### Task 1.3: `TSPHARDWAREFACTS.md`

File: `TSPHARDWAREFACTS.md`. Its "measured" sections come from the probe. "Known quirks" comes
from earlier projects on this handheld and was not measured again. "Not measured yet" lists the
gaps and how Task 4.6 closes them.

1. Create:

**`TSPHARDWAREFACTS.md`** (new file, mode 644):

<!-- file: TSPHARDWAREFACTS.md mode=644 -->
````markdown
# TrimUI Smart Pro: hardware and firmware facts

The handheld this port is developed and tested on. Everything under a "Measured" heading was read
from the device on 2026-12-23 with `tools/tsp-facts.sh`, which changes nothing there.
`tests/tsp-assumptions.sh` checks the facts the port relies on. Measure again after an update of
the firmware, spruceOS or PortMaster, and correct this file from the new output:

```sh
tools/dev-ssh.sh tools/tsp-facts.sh > build/tsp-facts.txt
tests/tsp-assumptions.sh build/tsp-facts.txt
```

It answers at `spruce@192.168.1.191` (spruceOS's stock login, dropbear 2025.88, port 22). The
session is root with `HOME=/mnt/SDCARD`. Use `tools/dev-ssh.sh`; the address can change with DHCP.

## At a glance (measured)

| | |
|---|---|
| Device | TrimUI Smart Pro: spruceOS platform `SmartPro`, `BRAND="TrimUI"`, device-tree model `sun50iw10` |
| SoC | Allwinner A133 Plus (`allwinner,a133`; PortMaster `DEVICE_CPU="a133plus"`) |
| CPU | 4 x Cortex-A53 (implementer 0x41, part 0xd03, r0p4), 408 MHz to 2.0 GHz |
| RAM | 3,057,568 kB (2.9 GiB), plus 1 GiB of zram swap. See "Memory" before relying on it |
| GPU | PowerVR Rogue, BVNC 22.102.54.38 (GE8300 by the A133's data sheet), driver 1.19@6345021: OpenGL ES 3.2, EGL 1.4 |
| Panel | 1280x720, 16:9, on `/dev/fb0` (32 bpp). No KMS connector |
| Firmware | TrimUI 1.1.1 (TinaLinux), kernel 4.9.191 #899 of 2025-11-28, aarch64 userland only |
| C library | glibc 2.33; libstdc++ up to GLIBCXX_3.4.28 |
| Custom firmware | spruceOS 4.4.2, on the SD card |
| PortMaster | 2026.12.16-1557, `funcs.txt` version 6, in `/mnt/SDCARD/Persistent/portmaster/PortMaster` |
| Card | 238.3 GB exFAT at `/mnt/SDCARD`, 218.7 GB free |

## CPU (measured)

- `/proc/cpuinfo` features: `fp asimd aes pmull sha1 sha2 crc32` (ARMv8.0-A; no SVE, no LSE atomics).
- One cpufreq policy for all four cores. Frequencies: 408, 600, 816, 1008, 1200, 1416, 1608, 1800
  and 2000 MHz. Governors: interactive, conservative, userspace, powersave, ondemand, performance,
  schedutil.
- In the menu, and so in every SSH session: cores 0 and 3 online, `conservative`, 408 to 1488 MHz.
- spruceOS's CPU modes (`spruce/scripts/platform/SmartPro.cfg`): Performance is four cores at
  1.8 GHz (`CPU_PERF_MAX_FREQ=1800000`), Overclock 2.0 GHz, Smart from 1008 MHz. The Ports system
  is set to **Performance** (`Emu/PORTS/config.json`).

A program started over SSH therefore runs on two slow cores, and one started from the menu on four
at 1.8 GHz. Frame rates are only measured in runs started as the menu starts them
(`tools/tsp-launch.sh`).

## Memory (measured)

- `MemTotal` 3,057,568 kB; about 2.7 GB available with the menu running. `CmaTotal` 65,536 kB.
- Swap: `/dev/zram0`, 1 GiB, lzo, swappiness 60.
- `/tmp` is a tmpfs of 1.5 GB. `/tmp/shm` is a tmpfs of 64 MiB (see "Known quirks").
- 39-bit virtual addresses (`CONFIG_ARM64_VA_BITS=39`; the stack sits at `0x7f...`), 4 KiB pages.

**This unit has more memory than the Smart Pro is known for.** PortMaster ports written for the
Smart Pro treat it as a 1 GB handheld (Broforce's setup has a 1 GB profile named for it). A port
that fits here can still fail on another Smart Pro: size textures, audio and the managed heap for
1 GB, and read `grep MemTotal /proc/meminfo` on any other unit before trusting a result from this
one.

## Kernel (measured)

- `Linux TinaLinux 4.9.191 #899 SMP PREEMPT`, `CONFIG_HZ=250`.
- Set: `COMPAT`, `INPUT_UINPUT`, `BLK_DEV_LOOP`, `FUSE_FS`, `OVERLAY_FS`, `SQUASHFS` (xz and zstd),
  `DRM`, `FB`.
- No line in `/proc/config.gz` for: `BINFMT_MISC`, `USER_NS`, `ANDROID_BINDER_IPC`, `ASHMEM`,
  `SECCOMP`, `TRANSPARENT_HUGEPAGE`, `PROC_PAGE_MONITOR` (and there is no `/proc/<pid>/smaps`).
  `ZRAM` has no line either although `/dev/zram0` exists, so a missing line is a hint, not proof.
  The port needs none of them: `ua_host` is a loader in user space, not an Android container.
- File systems: ext2/3/4, squashfs, vfat, exfat, ntfs, fuse, overlay, pstore. debugfs is mounted.

## Storage (measured)

| Mount | What | Size |
|---|---|---|
| `/rom` | the firmware image (`/dev/root`), 85 % full | 525 MB |
| `/` | overlay over it (`rootfs_data`) | 1.9 GB |
| `/mnt/UDISK` | internal storage, nearly empty | 4.5 GB |
| `/mnt/SDCARD` | the card (`/dev/mmcblk1p1`), exFAT, `fmask=0022` | 238.3 GB, 218.7 GB free |

exFAT keeps no Unix permissions and ignores letter case: every file is executable, and
`Roms/ports` is `Roms/PORTS`.

## Display (measured)

- `/sys/class/graphics/fb0`: mode `U:1280x720p-63`, 32 bits a pixel, stride 5120 bytes, virtual
  size 1280x13107 (room for 18 screens). `/dev/fb0` is root-only.
- `/sys/class/drm` has `card0`, `controlD64` and `renderD128`: the GPU's own device
  (`platform-gpu`), with no connector. Nothing here does KMS; `/dev/dri/renderD128` is open to all.
- `/sys/class/disp/disp`: Allwinner's display engine. No `/sys/class/backlight`.
- PortMaster reports 1280x720, 60 Hz, orientation 0.

## GPU and graphics libraries (measured)

- Kernel modules `pvrsrvkm` and `dc_sunxi`. `/sys/kernel/debug/pvr/version`: `Rogue_DDK_Linux
  rogueddk 1.19@6345021 (release) sunxi_linux`, BVNC 22.102.54.38.
- `/usr/lib`: `libEGL.so`, `libGLESv2.so` ("OpenGL ES 3.2 build 1.19@6345021"), `libGLES_CM.so`,
  `libIMGegl.so` ("1.4 build 1.19@6345021"), `libsrv_um.so`, `libusc.so`, `libglslcompiler.so`,
  `libpvrNULL_WSEGL.so`, `libVK_IMG.so.1`, `libvulkan.so.1` (24,616 bytes), `libPVROCL.so.1`.
- The window system is PowerVR's NULL one (`libpvrNULL_WSEGL.so`): EGL draws straight to the
  framebuffer and presents the whole screen itself. There is no X11, Wayland or GBM.
- Vulkan: the two libraries are there and PortMaster lists `vulkan` among the device's
  capabilities; there is no ICD folder (`/usr/share/vulkan`, `/etc/vulkan`).

## System libraries (measured)

- `/lib/libc.so.6 -> libc-2.33.so`. No `/lib/ld-linux-armhf.so.3`, `/lib32` or `/usr/lib32`.
- `/usr/trimui/lib` (the vendor's SDL): `libSDL2-2.0.so.0`, `libSDL2_image`, `libSDL2_mixer`,
  `libSDL2_ttf`, SDL 1.2 and its add-ons, `libmpg123`, `libmpeg2`, `libfreeimage`, `libfftw3`.
- `/usr/lib`: `libasound.so.2`, `libopenal.so.1`, `libavcodec.so.60`, `libudev.so.1`,
  `libcurl.so.4`, `libfreetype.so.6`, `libpng`, `libjpeg.so.9`, `libvorbis*`, `libogg`, `libFLAC`,
  `libsndfile`, `libz.so.1`. No PulseAudio, PipeWire, X11, Wayland, libdrm or GBM libraries.

## Audio (measured)

One ALSA card, `audiocodec` (`SUNXI-CODEC sun50iw10codec`), one playback and one capture device.
`/etc/asound.conf` (171 lines) routes the default device through `plug`, a soft volume control and
`dmix`. No sound server runs.

## Input (measured)

| Node | Name | What |
|---|---|---|
| `event3`, `js0` | `TRIMUI Player1` | the built-in pad as an Xbox 360 pad (USB 045e:028e), a virtual device; axes X, Y, Z, RX, RY, RZ and the hat |
| `event0` | `sunxi-keyboard` | the two volume keys |
| `event1` | `axp2202-pek` | the power key |
| `event2` | `audiocodec sunxi Audio Jack` | headphone detection |

`/dev/uinput` is there. PortMaster's reading: `ANALOG_STICKS="2"`, `ANALOG_TRIGGERS="N"`,
`DEVICE_HAS_RUMBLE="Y"`, `DEVICE_TOUCH="N"`.

## Thermal and power (measured, idle in the menu)

`cpu_thermal_zone` 48.8 C, `gpu_thermal_zone` 48.8 C, `ddr_thermal_zone` 49.3 C,
`axp2202-battery` 35.8 C. Battery full, on USB power.

## spruceOS and PortMaster (measured)

- Ports live in `/mnt/SDCARD/Roms/PORTS`. Today it holds `Deus Ex.sh`, `DeusEx`, `Imgs` and
  `autoinstall`: nothing named like this port.
- A port's script gets `directory=mnt/SDCARD/Roms`, so `GAMEDIR="/$directory/ports/<name>"` is
  `/mnt/SDCARD/Roms/ports/<name>`, which the case-blind card resolves.
- PortMaster's folder has `utils/patcher.txt` and `runtimes/love_11.5` (the first-launch setup's
  screen), `7zzs.aarch64`, `astcenc.aarch64`, `xdelta3`, `gptokeyb2`, `innoextract.aarch64`. Its
  `libs` folder is empty: no runtime image is installed.
- `mod_spruce.txt` sends `pm_message` to `/dev/null`: a message a launcher prints that way never
  shows on screen.
- `device_info_spruce_sun50iw10.env`: `CFW_NAME="spruce"`, `CFW_VERSION="4.4.2"`,
  `CFW_GLIBC="233"`, `DEVICE_NAME="sun50iw10"`, `GPU_DRIVER="powervr"`, `DEVICE_RAM="3"`,
  `DEVICE_HAS_ARMHF="N"`, `DEVICE_CAPABILITIES="1280x720 16:9 1gb 2gb aarch64 analog_0 analog_1
  analog_2 hires power restore rumble vulkan wide"`.
- The menu starts a game by writing one line to `/tmp/cmd_to_run.sh` and ending `MainUI`;
  `spruce/scripts/principal.sh` checks the line's syntax, runs it, and starts the menu again
  afterwards. spruceOS's own scripts write lines of the form
  `"/mnt/SDCARD/Emu/<SYSTEM>/../../spruce/scripts/emu/standard_launch.sh" "<the game's file>"`, and
  `standard_launch.sh` has a `PORTS` branch that runs a port's script (`run_port`). The line for a
  port follows from those two; `tools/tsp-launch.sh` writes it, and it has not been run yet.
- Tools on the SSH `PATH`: bash, python3, busybox 1.36.1, unzip, tar, gzip, xz, 7zr, rsync, curl,
  wget. Not there: zstd, strace, gdb, gdbserver, readelf, taskset.

## What this means for the port

- **aarch64 only.** No 32-bit libraries: the port runs Unity's 64-bit player.
- **Display:** fb0 with PowerVR's fbdev EGL. `ua_host` should pick `fbdev` by itself
  (`[display] auto: ...` in `log.txt`); the driver flips its own buffers, so the frame rate tops
  out at the panel's 60.
- **Shaders:** GLSL ES 3.00 runs (OpenGL ES 3.2).
- **Textures:** PowerVR reads no BC/DXT textures. What it does read (ASTC, ETC2) is not measured
  yet: see below.
- **Sound:** ALSA through `dmix`. Nothing has to be piped to a sound server.
- **Setup screen:** PortMaster's patcher and its LOVE runtime are installed.
- **Messages:** `pm_message` is invisible here; only the patcher's screen and PortMaster's error
  card can tell the player something.
- **Space:** the card has more than 200 GB free; a setup needs about three times the game's 435 MB.
- **Measuring:** from the menu's launch only, in Performance mode.

## Known quirks (from earlier projects on this handheld, not measured again here)

- Its EGL flips between fb0's first two pages 16.6 ms apart whatever the swap interval, and
  `FBIO_WAITFORVSYNC` returns at once: a game without vsync never passes 60 frames a second and
  still tears; with vsync and two buffers a game that misses 60 drops to 30.
- `eglGetProcAddress` returns NULL for core OpenGL ES functions on this driver; they have to be
  taken with `dlsym` from `libGLESv2.so.2`.
- It throttles from 80 C.
- The firmware links `/dev/shm` to `/tmp/shm`, which holds 64 MiB: a bigger shared-memory file
  maps, then faults with SIGBUS at the first page past the limit. Big memory files belong in
  `/tmp` itself.
- Firmware 1.1.1's kernel has two lock-ups: `zs_page_migrate` in zsmalloc (memory compaction while
  zram holds pages) and an interrupt storm on CPU 0 during an I2C read of the battery. A locked-up
  unit answers pings while SSH closes at once; only its owner can restart it. Afterwards the last
  oops is in `/sys/fs/pstore/dmesg-pstore_blk-*`.
- Sleep takes Wi-Fi down and its wake alarm powers the unit off: never trigger it over SSH.
- spruceOS's shutdown ends a port's game with SIGKILL: what a game saves only on a clean exit is
  lost.

## Not measured yet

| What | How | Why it matters |
|---|---|---|
| OpenGL ES extensions (ASTC, ETC2, framebuffer fetch), the largest texture | portmaster-unity's `egltest` (`runtime/host/egltest.c`, built with the runtime), run on the device | which texture format the setup converts to |
| Whether every converted shader compiles on this driver | its `shadercheck` (`runtime/host/shadercheck.c`) | magenta or missing objects |
| Vulkan's device properties | not needed for this port (the player runs on OpenGL ES) | none today |
| The port's frame rate, memory and temperature in play | `UA_FPS=5` in `log.txt` | the port's settings |
````

2. Hold it against the probe:

   ```sh
   grep -E '^(MemTotal|glibc max|GLES:|CFW_VERSION|CFW_GLIBC|DEVICE_RAM|DEVICE_HAS_ARMHF)' build/tsp-facts.txt
   ```

   Expected, each agreeing with the file's "At a glance" table. Where a value differs, correct the
   file's line and the date in its first paragraph before the commit:

   ```text
   MemTotal:        3057568 kB
   GLES: OpenGL ES 3.2 build 1.19@6345021
   glibc max: GLIBC_2.33
   CFW_VERSION="4.4.2"
   CFW_GLIBC="233"
   DEVICE_RAM="3"
   DEVICE_RAM_MB="3072"
   DEVICE_HAS_ARMHF="N"
   ```

3. Commit:

   ```sh
   git add TSPHARDWAREFACTS.md
   tests/run.sh >/dev/null; echo "rc=$?"
   git commit -q -m "Add TSPHARDWAREFACTS.md"
   ```

   Expected: `rc=0`.

#### Task 1.4: `docs/GAMEFACTS.md`

File: `docs/GAMEFACTS.md`: what the build is and what it needs, read from the Steam folder and
from GOG's installer without running anything of the game. Task 3.3 adds `pmu port check`'s
report to its end.

1. Create:

**`docs/GAMEFACTS.md`** (new file, mode 644):

<!-- file: docs/GAMEFACTS.md mode=644 -->
````markdown
# Streets of Rogue: what the Linux build is

Read on 2026-12-23 and 2026-12-24 from the two copies at hand, neither of them ever committed:
`gamefiles/`, the Steam Linux install of app 512900, and
`goggamefiles/streets_of_rogue_v99i_83702.sh`, GOG's Linux installer of product 1602894919. They
hold one build (see "Two copies, one build"), so what follows is true of both unless it says
otherwise. The report of `pmu port check` goes at the end of this file once the tools are built.

## The build

| | |
|---|---|
| Unity | 2022.3.60f1, changeset `5f63fdee6d95` (`globalgamemanagers`' header, `UnityPlayer.so`'s strings; `pmu version`: `2022.3.60f1 (supported)`) |
| Platform | Linux x86-64: `StreetsOfRogueLinux.x86_64` (Unity's launcher, 14,720 bytes) and `UnityPlayer.so` (32,920,480 bytes, not stripped) |
| Scripting | Mono: `StreetsOfRogueLinux_Data/Managed/` holds 145 assemblies, `MonoBleedingEdge/x86_64/` the runtime. The class libraries are the 4.x ones (`mscorlib.dll` 4.6 MB, `netstandard.dll`) |
| Size | 435 MB (the Steam folder: 435,416,006 bytes in 199 files; `du -sh` shows 391M on a disk that compresses). Textures: `sharedassets0.assets.resS` 113.8 MB. Sound: `sharedassets0.resource` 108.7 MB. `sharedassets0.assets` 34.3 MB, `sharedassets1.assets` 14.9 MB, `level0` 7.3 MB |
| Scenes | `level0` to `level3` |
| StreamingAssets | two small files (`SaveIcon.png`, `UnityServicesProjectConfiguration.json`): no video, no bundles |
| DLC | the Character Pack: `Character Pack/CharacterPack.dat` (390,260 bytes) beside the data folder, in the Steam copy only. GOG sells it as an installer of its own (product 1138017190), which is not at hand |
| Store data | developer Matt Dabrowski, publisher tinyBuild. Steam: released 2019-07-12, `https://store.steampowered.com/app/512900/Streets_of_Rogue/`. GOG: released 2019-09-27, `https://www.gog.com/en/game/streets_of_rogue`. The game's site: `http://streetsofrogue.com/` |

## Two copies, one build

| | Steam | GOG |
|---|---|---|
| At hand | the installed folder, `gamefiles/` | the installer, `goggamefiles/streets_of_rogue_v99i_83702.sh`: 164,875,296 bytes, md5 `86e0a9f01b9ec470a8c62d6ff183842a` |
| Form | a folder | a shell script (Makeself 2.2.0, MojoSetup) with a zip after it: 277 files, 436,448,245 bytes unpacked. The game is the zip's `data/noarch/game/` |
| Version | not in the folder | `data/noarch/gameinfo`: `v99i`, build `83702`; its files are dated 2025-07-19. GOG's product data named `v99i` as its Linux version on 2026-12-24 |
| The game's folder | 199 files, 435,416,006 bytes | 200 files, 435,033,201 bytes |
| `boot.config` | `build-guid=68ba8c32814c4378a8f613a7eb97b989` | the same |

The 198 files that both have are the same byte for byte (`diff -rq`). The Steam folder alone has
`Character Pack/CharacterPack.dat`. GOG's alone has `goggame-1602894919.info` and
`goggame-1602894919.hashdb`, GOG's own two files, which no string in `Assembly-CSharp.dll` names.

What that means for the port:

- One set of donors (Unity 2022.3.60f1) and one port serve both copies.
- The files do not tell the store: GOG's copy carries Steam's library, and Steam's copy carries
  GOG's bindings. portmaster-unity's setup builds the handheld's game from the data folder
  (`--src` in its `patchscript`), and the two data folders are the same.
- GOG's copies are sold without DRM, and this one is these files: the same code starts on a GOG
  player's PC that has no Steam, and with no GOG Galaxy library either (neither copy ships one).
  That is the best sign so far that it starts on the handheld. The first run there is the proof.
- A player puts either into the port's `gamedata/`: the Steam folder, or GOG's installer as it
  is. The setup reads the installer's zip with PortMaster's 7-Zip (the script is never run) and
  removes the installer once the game is built.

## What is in `Managed/`

- The game: `Assembly-CSharp.dll` (8.5 MB; it also holds the Epic Online Services SDK's C#
  bindings) and `Assembly-CSharp-firstpass.dll`.
- Input: Rewired (`Rewired_Core.dll`, `Rewired_Linux.dll`), `cInput.dll`, `XInputDotNetPure.dll`.
- Network play: Mirror (`Mirror.dll`, its components, transports and authenticators, `kcp2k.dll`,
  `Telepathy.dll`, `SimpleWebTransport.dll`, `Mirror.BouncyCastle.Cryptography.dll`).
- Stores and services: `com.rlabrecque.steamworks.net.dll` (Steamworks.NET 20.2.0 for Steamworks
  SDK 1.57), `GalaxyCSharp.dll` (GOG Galaxy), Unity Services (Core, Analytics), Unity Purchasing,
  Unity Ads, `TwitchChatter.dll`.
- User interface and text: Unity UI, TextMeshPro. Path finding: `AstarPathfindingProject.dll`.
- Left over from other platforms: `SonyPS4SavedGames.dll`, `AlienFXManagedWrapper3.5.dll`.

## Native code the game's assemblies call (P/Invoke)

Counted from the `ImplMap` tables of every assembly that is not Unity's or the class libraries'.

| Assembly | Library named in `DllImport` | Imports | In the build | On the handheld |
|---|---|---|---|---|
| `com.rlabrecque.steamworks.net.dll` | `steam_api` | 944 | `Plugins/libsteam_api.so` (x86-64) | portmaster-unity's Steam stub: Steam answers as not running |
| the same | `sdkencryptedappticket` | 11 | not shipped | reached only after a Steam start that succeeds |
| `Assembly-CSharp.dll` | `libEOSSDK-Linux-Shipping` | 628 | `Plugins/libEOSSDK-Linux-Shipping.so` (x86-64) | portmaster-unity's Epic stub: no platform is created |
| `GalaxyCSharp.dll` | `GalaxyCSharpGlue` | 1231 | not shipped, by GOG's copy either | none: the first call throws, as on a Linux PC |
| `Rewired_Linux.dll` | `libudev`, `SDL2`, `libc.so.6`, `libsteam_api` | 85, 55, 18, 1 | the system's | asmpatch's `rewired-android`: Rewired reads the pad through Unity |
| `XInputDotNetPure.dll`, `AlienFXManagedWrapper3.5.dll`, `SonyPS4SavedGames.dll` | `XInputInterface`, `LightFX.dll`, `SavedGames` | 2, 13, 17 | not shipped | none: they fail on a Linux PC too |

Two files in `Plugins/` are called by nothing:

- `libRakNet.so` (x86-64, 1,858 SWIG `CSharp_*` entry points): no assembly imports a RakNet
  library. Nothing has to be done about it.
- `libEOSSDK-LinuxArm64-Shipping.so`: Epic's SDK built for aarch64 glibc Linux, shipped by the game
  itself. The assemblies name only the x86-64 library, so it is unused; it is what a later attempt
  at online play on the handheld would start from.

## What follows for the port

- A Mono build of Unity 2022.3: portmaster-unity's `mono-arm64` route, with donors built with
  exactly 2022.3.60f1.
- No FMOD and no Wwise: the sound is Unity's own.
- Without Steam the game must still start. `Assembly-CSharp.dll` carries Steamworks.NET's usual
  messages ("SteamAPI_Init() failed", "Shutting down because RestartAppIfNecessary returned
  true"). portmaster-unity's stub answers `RestartAppIfNecessary` and every `Init` with false
  (`runtime/host/steamstub.c`), so the game should log the first message and go on, as GOG's copy
  of these files has to on a PC without Steam: GOG sells it without DRM. The first run on the
  handheld is what proves it.
- What only a store's service gives is not there on the handheld: achievements, the Workshop, the
  stores' match lists.
- The Character Pack is uncertain. The game's strings name the ways it looks for the pack: GOG,
  Microsoft's UWP and GDK, Steam ("Attempting to load DLC by checking Steam", and the same for
  each of the others), and a folder ("Checking folder for DLC: ", "Loaded Character Pack DLC
  (Folder)"). Its file lies beside the data folder, which is all the setup packs, so as things
  stand it does not reach the handheld's game.
- Online play through Epic or Steam is out of reach of the stubs. Play on one handheld, alone or
  shared, needs neither.

## How this was read

```sh
head -c 64 gamefiles/StreetsOfRogueLinux_Data/globalgamemanagers | strings -n 4   # 2022.3.60f1
file gamefiles/StreetsOfRogueLinux.x86_64 gamefiles/UnityPlayer.so
ls gamefiles/StreetsOfRogueLinux_Data/Managed | wc -l                              # 145
cat gamefiles/StreetsOfRogueLinux_Data/Plugins/Steamworks.NET.txt
nm -D --defined-only gamefiles/StreetsOfRogueLinux_Data/Plugins/libRakNet.so | grep -c CSharp_   # 1858
# the P/Invoke table: dnfile's ImplMap rows of each assembly (ImportScope.row.Name), counted
# the game's messages: strings -e l gamefiles/StreetsOfRogueLinux_Data/Managed/Assembly-CSharp.dll

# GOG's installer is read as a zip and never run:
head -c 65536 goggamefiles/streets_of_rogue_v99i_83702.sh | grep -a -c -E 'Makeself|MojoSetup'
mkdir -p build/gog && 7z x -tzip -y -obuild/gog goggamefiles/streets_of_rogue_v99i_83702.sh
cat build/gog/data/noarch/gameinfo
diff -rq gamefiles build/gog/data/noarch/game
# GOG's own data on the product, no login: https://api.gog.com/products/1602894919?expand=downloads
```

## `pmu port check`

Not run yet.
````

2. Check three of its facts against the Steam folder:

   ```sh
   head -c 64 gamefiles/StreetsOfRogueLinux_Data/globalgamemanagers | strings -n 4
   find gamefiles -type f | wc -l; du -sb gamefiles | cut -f1
   ```

   Expected:

   ```text
   2022.3.60f1
   199
   435416006
   ```

3. Check that GOG's installer holds the same build. It is read as a zip and never run
   (`AGENTS.md`, rule 7). `build/gog/` takes 436 MB, is ignored by git, and serves only this
   check:

   ```sh
   md5sum goggamefiles/streets_of_rogue_v99i_83702.sh
   mkdir -p build/gog
   7z x -tzip -y -obuild/gog goggamefiles/streets_of_rogue_v99i_83702.sh > build/gog-unpack.log; echo "rc=$?"
   sed -n '1,3p' build/gog/data/noarch/gameinfo
   diff -rq gamefiles build/gog/data/noarch/game; echo "rc=$?"
   ```

   Expected. `diff` compares every file byte by byte; its `rc=1` only says that the two folders
   are not the same set of files, and its three lines say how:

   ```text
   86e0a9f01b9ec470a8c62d6ff183842a  goggamefiles/streets_of_rogue_v99i_83702.sh
   rc=0
   Streets of Rogue
   v99i
   83702
   Only in gamefiles: 'Character Pack'
   Only in build/gog/data/noarch/game: goggame-1602894919.hashdb
   Only in build/gog/data/noarch/game: goggame-1602894919.info
   rc=1
   ```

   - A line that ends in `differ`, or other `Only in` lines: the two copies are no longer one
     build. Stop, read the Unity version of GOG's data folder (step 2's first command, on
     `build/gog/data/noarch/game/StreetsOfRogueLinux_Data/globalgamemanagers`) and tell the owner:
     donors are made per Unity version.
   - Another md5 with the same three lines: a newer download that packs the same build. Correct
     the sum in `docs/GAMEFACTS.md` and in Task 4.4, and go on.

4. Commit:

   ```sh
   git add docs/GAMEFACTS.md
   tests/run.sh | grep -c '^ok'; tests/run.sh >/dev/null; echo "rc=$?"
   git commit -q -m "Add the game's facts"
   ```

   Expected: `26` (5 hygiene checks and 21 about the handheld), then `rc=0`.

### Phase 2: IDA Pro MCP server

IDA Pro 9.4 and Hex-Rays' `ida-mcp` plugin are installed. What is missing is Hermes's entry for
the server. It has not been made: plan mode allows no change to Hermes's configuration.

What IDA is for in this port, and what it is not for:

- It is not on the expected path. The game's own code is .NET bytecode; portmaster-unity's survey
  reads it (Task 3.3), and IDA is not the tool for it.
- It earns its place when native code fails: a crash whose address in `log.txt` lies inside
  `libunity.so` (the donor's arm64 player, stripped) or `libmonobdwgc-2.0.so`. The game's own
  `UnityPlayer.so` is the same engine version for x86-64 and is not stripped, so it names what the
  arm64 library does at the matching place.
- Open copies under `build/ida/` only, never a file inside `gamefiles/`: IDA writes its database
  beside the file it opens. `.gitignore` already keeps `build/` and `*.i64` out.

#### Task 2.1: the server's own environment

The server must be the plugin's version. `uv run --project` takes the plugin's own `pyproject.toml`
and `uv.lock` (ida-mcp 20261028.0.3, ida-nexus 0.14.2, ida-domain 0.5.1, idapro 0.0.10);
`--frozen` uses that lock as it is; `--no-dev` leaves out its test tools;
`UV_PROJECT_ENVIRONMENT` puts the Python environment outside the plugin's folder. Never register
`uvx ida-mcp`: it starts PyPI's newest server, which cannot open a database with this plugin.

1. Make the environment and see the server start:

   ```sh
   mkdir -p "$HOME/.cache/ida-mcp"
   UV_PROJECT_ENVIRONMENT="$HOME/.cache/ida-mcp/venv" uv run --frozen --no-dev \
     --project "$HOME/.idapro/plugins/ida-mcp" ida-mcp --help
   ```

   Expected (the first run also prints uv's lines about the environment it makes):

   ```text
   usage: ida-mcp [-h] COMMAND ...

   Official Hex-Rays IDA MCP Server

   positional arguments:
     COMMAND
       stdio      run the MCP server over standard input and output
       http       run the MCP server over Streamable HTTP
       dashboard  inspect MCP session logs
       logs       export MCP session logs to a ZIP archive
       hook       attach agent transcript metadata to a tool call

   options:
     -h, --help   show this help message and exit
   ```

#### Task 2.2: register it in Hermes

1. Add the server. `--args` takes the rest of the line, so it comes last:

   ```sh
   hermes mcp add ida --command uv \
     --env UV_PROJECT_ENVIRONMENT="$HOME/.cache/ida-mcp/venv" \
     --args run --frozen --no-dev --project "$HOME/.idapro/plugins/ida-mcp" ida-mcp stdio
   hermes mcp get ida
   hermes mcp test ida
   ```

   Not run yet. `get` must show the command `uv`, these seven arguments and the one variable; `test`
   must connect and name six tools: `open_database`, `execute_python`, `reference`,
   `list_databases`, `save_database`, `close_database`.

2. If `get` shows anything else, `hermes mcp remove ida` and write the entry by hand in
   `~/.hermes/config.yaml`, then run `hermes mcp test ida` again. The entry must read:

   ```yaml
   mcp_servers:
     ida:
       command: uv
       args: [run, --frozen, --no-dev, --project, $HOME/.idapro/plugins/ida-mcp, ida-mcp, stdio]
       env:
         UV_PROJECT_ENVIRONMENT: $HOME/.cache/ida-mcp/venv
   ```

3. If `test` cannot find IDA: Hermes gives a stdio server only `PATH`, `HOME`, `USER`, `LANG`,
   `LC_ALL`, `TERM`, `SHELL`, `TMPDIR` and the `XDG_*` variables, while the planning test ran with
   the whole environment. IDA's folder is recorded in `~/.idapro/ida-config.json`, which needs
   only `HOME`; if that is not enough, add `IDADIR: $HOME/ida-pro-9.4`
   under `env`.

4. The tools are named `mcp_ida_<tool>` (`mcp_ida_open_database`, ...). A session that was
   running before the entry was made may not have them: start a new one.

#### Task 2.3: prove it through Hermes

1. Give IDA a copy of the smallest binary of the game:

   ```sh
   mkdir -p build/ida && cp gamefiles/StreetsOfRogueLinux.x86_64 build/ida/
   ```

2. Call, in this order:

   - `mcp_ida_open_database` with `{"path": "$HOME/Documents/projects/streetsofrogue/build/ida/StreetsOfRogueLinux.x86_64"}`
   - `mcp_ida_execute_python` with this code:

     ```python
     import idautils, ida_ida, ida_kernwin
     print('ida', ida_kernwin.get_kernel_version(), 'proc', ida_ida.inf_get_procname(), 'functions', len(list(idautils.Functions())))
     ```

   - `mcp_ida_close_database` with `{}`

   Expected output of the second call, as the same server command gave it while planning:

   ```text
   ida 9.4 proc metapc functions 18
   ```

3. Check that nothing of it can be committed:

   ```sh
   ls build/ida; git status --short
   ```

   Expected: the launcher and its `.i64` database in `build/ida`, and nothing from `git status`.
   There is no commit in this phase: Hermes's configuration is not part of this repository.

When a library the size of `UnityPlayer.so` (33 MB) is first opened, IDA's analysis outlasts
Hermes's default of 120 seconds for one tool call: add `timeout: 3600` to the `ida` entry then.

### Phase 3: the tools, the route, the donors, and the gate

From here the commands are portmaster-unity's. Its own step list is
`deps/portmaster-unity/docs/llm-port.md`; this phase is that page's "Setup" and its steps 1 and 3,
fitted to this machine. Its one-command path (`pmu port auto`) is not used: it ends with a device
step for three other handhelds, and each step deserves a look the first time on a new machine.

- When a step fails, run `pmu diagnose <the log or its folder>` first: it matches the output
  against upstream's table of known failures and names the fix.
- Several steps compile arm64 code under QEMU and can run for a long time; how long is not known
  for this machine. Start each as a background job that reports when it ends, one at a time, and
  do not poll it.
- Nothing in this phase is run yet. "Expected" says so each time and gives upstream's own words.

#### Task 3.1: two tools upstream expects on the computer

1. The .NET 8 SDK. portmaster-unity's `asmpatch` is built with it: it reads the game's pad
   bindings and makes Rewired read the pad through Unity on Android. No container image has the
   SDK. Into the home folder, without a system change:

   ```sh
   mkdir -p build
   curl -fsSL https://dot.net/v1/dotnet-install.sh -o build/dotnet-install.sh
   bash build/dotnet-install.sh --channel 8.0 --install-dir "$HOME/.dotnet"
   "$HOME/.dotnet/dotnet" --version
   ```

   Expected (not run yet): a version that starts with `8.0.`. `tools/env.sh` then sets `DOTNET`.

2. PortMaster's own 7-Zip for aarch64, from the release the handheld has installed:

   ```sh
   mkdir -p build/portmaster
   gh release download 2026.12.16-1557 -R PortsMaster/PortMaster-GUI -p PortMaster.zip -D build/portmaster
   unzip -j -o build/portmaster/PortMaster.zip PortMaster/7zzs.aarch64 -d build/portmaster
   file build/portmaster/7zzs.aarch64
   ```

   Expected (not run yet; the zip's listing was read: 24,690,096 bytes with
   `PortMaster/7zzs.aarch64` in it): `ELF 64-bit LSB executable, ARM aarch64`, statically linked.

Nothing to commit: `build/` is ignored.

#### Task 3.2: portmaster-unity's images, its runtime, and `pmu`

1. The images, in this order (each later one is built on an earlier one). These are the commands
   in the first lines of `setup-rs/docker/Dockerfile` and `Dockerfile.cross`. `ua-rust`'s recipe
   copies one file that is not in the repository, `7zzs.aarch64`: hence the folder made for it.

   ```sh
   . tools/env.sh
   cd "$PMUNITY"
   docker build --platform linux/arm64 -t ua-port-rehearse tools/port/rehearse
   mkdir -p "$SOR_ROOT/build/ua-rust-ctx" && cp "$PM_7ZZ" "$SOR_ROOT/build/ua-rust-ctx/7zzs.aarch64"
   docker build --platform linux/arm64 -t ua-rust -f setup-rs/docker/Dockerfile "$SOR_ROOT/build/ua-rust-ctx"
   docker build --platform linux/arm64 -t ua-rust -f setup-rs/docker/Dockerfile.gcc10 setup-rs/docker
   docker build -t ua-rust-cross -f setup-rs/docker/Dockerfile.cross setup-rs/docker
   docker image inspect ua-rust ua-rust-cross --format '{{.Architecture}}'
   cd "$SOR_ROOT"
   ```

   Expected (not run yet): `arm64`, then `amd64`.

2. The runtime. It makes its own build image (`ua-build-arm64`, Ubuntu 20.04 for arm64) and
   compiles in it under QEMU:

   ```sh
   "$PMUNITY/runtime/build.sh"
   file "$PMUNITY/runtime/host/out/arm64/ua_host"
   ```

   Expected (the script's own last line; not run yet): `runtime built: host/out/arm64/ua_host`,
   then `ELF 64-bit LSB` ... `ARM aarch64`.

3. `pmu`. Its first use cross-compiles it in `ua-rust-cross` (about 10 minutes by upstream's
   figure; nothing emulated), then runs it in the arm64 image:

   ```sh
   pmu port routes; echo "rc=$?"
   ```

   Expected (upstream's "done"; not run yet): `rc=0` and a list with `mono-arm64` and
   `il2cpp-arm64`, each with `templates`.

4. When a build script fails inside `docker` at something Docker would accept (an option podman
   reads differently, a permission on a mounted folder): write it as one more case in
   `tests/docker-shim.sh`, see it fail, fix `tools/bin/docker`, see every case pass, commit, run
   the step again. Never edit a file under `deps/`. A scan of upstream's scripts found these
   `docker` uses the test does not exercise yet: `--memory-swap`, `--ulimit`, `--name` with
   `docker kill`, and `docker ps`.

#### Task 3.3: check the game (the first half of the gate)

1. Run the check and keep its report:

   ```sh
   . tools/env.sh
   pmu port check gamefiles 2>&1 | tee build/port-check.txt; echo "rc=${PIPESTATUS[0]}"
   ```

   Expected by upstream's description (not run yet): `rc=0`, and a report that names Unity
   2022.3.60f1 as inside the converter's range, the Mono backend with the .NET 4.x runtime, a
   Linux x86-64 build, its graphics APIs, Rewired as the input stack, Steamworks, Epic Online
   Services and GOG Galaxy among the services, the routes that fit and the one it recommends, and
   the donors to build: `donor-2022.3.60f1-il2cpp-arm64.apk` and `donor-2022.3.60f1-mono-armv7.apk`.
   The check reads `gamefiles/`, the Steam folder. GOG's copy has the same data folder (Task
   1.4), so the report holds for both.

2. Decide:

   - `mono-arm64` is among the routes that fit, recommended or not: go on. Task 4.1 names the
     route itself.
   - It is not among them, or `rc=1` (no route fits): **stop.** Show the owner the report's
     reason. `il2cpp-arm64` is the fallback and needs a plan of its own.

3. Put the report at the end of `docs/GAMEFACTS.md`, in place of its last line:

````sh
[ "$(tail -n 1 docs/GAMEFACTS.md)" = "Not run yet." ] && {
  {
    sed '$d' docs/GAMEFACTS.md
    printf 'Run on %s with portmaster-unity %s:\n\n```text\n' \
      "$(date +%F)" "$(git -C deps/portmaster-unity rev-parse --short=12 HEAD)"
    sed "s|$PWD|<repo>|g; s|$HOME|~|g" build/port-check.txt
    printf '```\n'
  } > build/GAMEFACTS.new
  mv build/GAMEFACTS.new docs/GAMEFACTS.md
}
tail -n +"$(grep -n '^## `pmu port check`' docs/GAMEFACTS.md | cut -d: -f1)" docs/GAMEFACTS.md | head -6
````

   Expected, as the same lines gave it in the scratch copy with a two-line stand-in for the report
   (the date is the day they run; a second run changes nothing):

   ````text
   ## `pmu port check`

   Run on 2026-12-24 with portmaster-unity aeb1439a7209:

   ```text
   Unity 2022.3.60f1 (a stand-in line; the game is in <repo>/gamefiles)
   ````

4. Hold the report against the document's own tables (plugins, services, input). Where they
   disagree, find out which is right and correct the document. Note what it says of the game's
   file reads (`dataPath`, the working directory): the game looks for the Character Pack in a
   folder, and that is where the question "can the pack reach the handheld" starts. Read the
   added text once for anything that names this machine or its owner. Then:

   ```sh
   git add docs/GAMEFACTS.md
   tests/run.sh >/dev/null; echo "rc=$?"
   git commit -q -m "Record pmu port check's report"
   ```

#### Task 3.4 (the owner's): Unity's editor and a licence

Agreed in review: the owner makes the Unity account and installs the Hub and the editor. It is
the owner's because a Unity licence belongs to a person and is made by signing in;
portmaster-unity's tools never sign in. Nothing before this task is needed for it, so it can run
beside Phases 0 to 2. What the owner does, inside the `aibox` distrobox, so that the editor, its
licence and the build share one home folder:

1. Install Unity Hub (on Arch: the AUR package `unityhub`) and sign in. The Hub makes a Unity
   Personal licence.
2. Install editor **2022.3.60f1**, exactly that one: in Unity's download archive the version's
   "Install" button hands `unityhub://2022.3.60f1/5f63fdee6d95` to the Hub. Tick the module
   "Android Build Support" with both its parts, "OpenJDK" and "Android SDK & NDK Tools". Unity's
   own list gives the editor as 4.1 GB to download and 7.5 GB installed, and Android Build Support
   as 0.7 GB and 1.4 GB; the SDK, the NDK and the JDK come on top.

Then check:

```sh
U="$HOME/Unity/Hub/Editor/2022.3.60f1/Editor"
A="$U/Data/PlaybackEngines/AndroidPlayer"
ls -d "$U/Unity" "$A/SDK/platform-tools" "$A/NDK" "$A/OpenJDK" "$HOME/.local/share/unity3d/Unity/Unity_lic.ulf"
```

Expected (not run yet): the five paths and no error. These are the Hub's usual places on Linux,
not something measured here: where one is missing, look for it
(`find "$HOME/Unity" -maxdepth 8 -name platform-tools`) before concluding it was not installed.

#### Task 3.5: build the two donors

```sh
. tools/env.sh
U="$HOME/Unity/Hub/Editor/2022.3.60f1/Editor"; A="$U/Data/PlaybackEngines/AndroidPlayer"
SDK="$A/SDK" JDK="$A/OpenJDK" NDK="$A/NDK" "$PMUNITY/tools/donor/build.sh" "$U/Unity" MonoArmv7 "$DONORS"
SDK="$A/SDK" JDK="$A/OpenJDK" NDK="$A/NDK" "$PMUNITY/tools/donor/build.sh" "$U/Unity" Il2cppArm64 "$DONORS"
ls -la donors
tests/run.sh >/dev/null; echo "rc=$?"; git status --short
```

Expected by upstream's description (not run yet): `donors/donor-2022.3.60f1-mono-armv7.apk` and
`donors/donor-2022.3.60f1-il2cpp-arm64.apk` (13 to 23 MB a donor in upstream's releases), `rc=0`,
and nothing from `git status`: donors are never committed.

- The script runs the editor without a window (`-batchmode -nographics`) on the pong game in
  `deps/portmaster-unity/tools/donor/Assets`. The editor's project lives in `$TMPDIR` while it
  builds (0.8 to 1.4 GB) and is removed at the end.
- On a failure it prints the last 40 lines of the editor's log and the project's folder, which
  holds the whole `build.log`. A licence message there sends you back to Task 3.4.
- A donor named for another version means another editor was used: the setup would refuse it.

#### The gate

Go on to Phase 4 only when both hold:

- Task 3.3: exit status 0, and `mono-arm64` among the routes that fit;
- Task 3.5: both donor files exist.

Otherwise stop and tell the owner what was run, what it printed, and which of the routes in
"Architecture" is still open.

### Phase 4: the port (the mono-arm64 route)

Steps 2, 4, 5 and 6 of upstream's page. Nothing here is run yet. Every problem met in this phase
goes through the loop of Task 4.7. GOG's copy goes on the handheld first (Tasks 4.4 to 4.8); the
Steam folder follows in Task 4.9.

#### Task 4.1: the port folder

1. Generate it. `--data` is the Steam folder; GOG's copy has the same data folder (Task 1.4), so
   what `port new` reads there holds for both:

   ```sh
   . tools/env.sh
   pmu port new streetsofrogue --data gamefiles --out port --route mono-arm64 --title "Streets of Rogue"; echo "rc=$?"
   ls -a port port/streetsofrogue
   ```

   Expected by upstream's description (not run yet): `rc=0`, output that names the two donors, and
   in `port/`: `port.toml`, `port.build.json`, `Streets of Rogue.sh`, `README.md`, `package.sh`,
   `.gitignore`, `testing_thread.txt` and `streetsofrogue/` with `setup/`, `setup.txt`, `port.env`,
   `port.json`, `gameinfo.xml`, `README.md`, `streetsofrogue.ini` and
   `gamedata/PUT_GAME_FILES_HERE.txt`.

2. Edit `port/port.toml`, and only that file: the next `port new` writes everything else under
   `port/` again. Set these keys in the tables the file already has (replace the line of the same
   key, or add the line where the table lacks it):

   ```toml
   [port]
   porter = ["JuggyMcNutty"]
   desc = "Fight, sneak, hack or talk your way through randomly generated city floors in this rogue-lite."
   genres = ["action", "rpg", "adventure"]
   store = [
     {name = "GOG", gameurl = "https://www.gog.com/en/game/streets_of_rogue", developerurl = "http://streetsofrogue.com/"},
     {name = "Steam", gameurl = "https://store.steampowered.com/app/512900/Streets_of_Rogue/", developerurl = "http://streetsofrogue.com/"}
   ]
   availability = "paid"
   thanks = "Thanks to Matt Dabrowski for [Streets of Rogue](http://streetsofrogue.com/), where every floor can be solved by fighting, sneaking, hacking or talking."

   [game]
   developer = "Matt Dabrowski"
   publisher = "tinyBuild"
   release_date = "2019-07-12"
   ```

   `store` names both stores, GOG first: the one without DRM, as PortMaster prefers. That is the
   intended end state; Task 5.1 takes out a store whose copy has not run on the handheld by then.

   Leave what `port new` found as it is: `name`, `title`, `route`, `inst`, the rest of `[game]`,
   `[player]`, `[convert]`, `[android_data]`, `[runtime]`. Its `[game] what`, the words the
   READMEs and messages use for what goes into `gamedata/`, already covers both copies: for a
   Linux build `port new` writes "its folder, the archive it came in (.zip, .7z, .tar.gz) or GOG's
   installer (.sh)". `[controls]`, the screenshot and the cover are Task 5.1's. What each key
   means: `deps/portmaster-unity/docs/porting.md`, "port.toml".

3. Generate again, check, commit:

   ```sh
   pmu port new streetsofrogue --data gamefiles --out port; echo "rc=$?"
   grep -rl -F -e "$HOME" -e "$USER" port; echo "grep rc=$? (1: no file names this machine)"
   tests/run.sh >/dev/null; echo "rc=$?"
   git add port
   git status --short
   git commit -q -m "Add the port folder (pmu port new, mono-arm64)"
   ```

   Expected (not run yet): `rc=0`; `grep rc=1`; `rc=0`; then only files under `port/` as added.

   - The second `port new` lists what its check suggests that `port.toml` lacks, such as
     `[runtime] UA_PAD_NAME = ...: used, not in port.toml (add it there)`. Add each key it names
     and generate again, until it lists nothing.
   - A file the `grep` lists carries this machine's paths: take it out of the commit
     (`git reset -q -- <file>`) and tell the owner. It is generated, and `port new` makes it again.
   - `tests/run.sh` holds the generated scripts to `shellcheck -S error`, PortMaster's own bar.

#### Task 4.2: the package

```sh
. tools/env.sh
pmu port package port --donors donors 2>&1 | tee build/package.log; echo "rc=${PIPESTATUS[0]}"
unzip -Z1 port/out/streetsofrogue.zip | grep -E '^(Streets of Rogue\.sh|streetsofrogue/(port\.json|ua_host|setup/pmu|setup/mono64/[^/]+/[^/]+|donor/[^/]+))$'
git status --short
```

Expected in upstream's words (not run yet): `rc=0` with the lines
`aarch64 only: no armhf file in the release` and
`built <repo>/port/out/streetsofrogue.zip (<n> MB): unzip it into the handheld's ports folder`.
From the listing: the launcher, `port.json`, `ua_host`, `setup/pmu`, the two donors under
`donor/`, and under `setup/mono64/2022.3/` the bridge `libil2cpp.so` with `libmonobdwgc-2.0.so`,
`libMonoPosixHelper.so` and `libmono-native.so`. Nothing from `git status`: `port/out/` is ignored
by the `.gitignore` that `port new` wrote.

- The first run builds what is missing: Unity's Mono for aarch64 in an arm64 container (5 minutes
  natively by upstream's figure; under QEMU here, much longer), the bridge, `asmpatch` (with Task
  3.1's .NET) and `pmu`.
- A `warning: ... is older than ...` line: a build in the checkout is stale. Run the command the
  line names, then package again.
- The list of what a PortMaster submission still lacks does not stop the build. It is Phase 5's.

#### Task 4.3: rehearse the setup on this machine, once for each copy

A rehearsal unpacks the zip as PortMaster would, puts the game into `gamedata/`, and runs the
port's own launcher in an arm64 container with 1 GB of memory and no network: the same setup the
handheld will run. Upstream's examples took 9 to 32 minutes natively; here each runs under QEMU.
One at a time.

1. GOG's installer, given as it is. This one gates Task 4.4:

   ```sh
   . tools/env.sh
   REHEARSE_AARCH64_ONLY=1 REHEARSE_NET=none "$PMUNITY/tools/port/rehearse.sh" \
     port/out/streetsofrogue.zip goggamefiles/streets_of_rogue_v99i_83702.sh build/rehearse-gog 2>&1 \
     | tee build/rehearse-gog.log; echo "rc=${PIPESTATUS[0]}"
   L=build/rehearse-gog/roms/ports/streetsofrogue/patchlog.txt
   grep -c PATCH_FAIL_MSG "$L"
   grep -E 'unpacking streets_of_rogue|^the game.s data: |^Unity |^removing ' "$L"
   ```

   Expected (not run yet; the first two in upstream's words, the four lines in the words of the
   setup's own script): `rc=0` with a line `setup: <n> s; launcher log: ...`; then `0`; then

   ```text
   == <time> unpacking streets_of_rogue_v99i_83702.sh
   the game's data: <a path that ends in data/noarch/game/StreetsOfRogueLinux_Data>
   Unity 2022.3.60f1
   removing streets_of_rogue_v99i_83702.sh: not needed to play (keep_installers=1 in setup.txt keeps it)
   ```

2. The Steam folder. It gates Task 4.9 only, so it can run while Tasks 4.4 to 4.8 go on:

   ```sh
   . tools/env.sh
   REHEARSE_AARCH64_ONLY=1 REHEARSE_NET=none "$PMUNITY/tools/port/rehearse.sh" \
     port/out/streetsofrogue.zip gamefiles build/rehearse-steam 2>&1 \
     | tee build/rehearse-steam.log; echo "rc=${PIPESTATUS[0]}"
   L=build/rehearse-steam/roms/ports/streetsofrogue/patchlog.txt
   grep -c PATCH_FAIL_MSG "$L"
   grep -E '^the game.s data: |^Unity ' "$L"
   ```

   Expected (not run yet): `rc=0` with the `setup:` line; then `0`; then the data line, ending in
   `StreetsOfRogueLinux_Data`, and `Unity 2022.3.60f1`. Nothing is unpacked and nothing removed.

For both:

- The launcher's own try at starting the game ends with `libSDL2-2.0.so.0` missing (exit 127):
  that is expected in the container.
- There is no fourth argument, so the emulated run of the game (QEMU and a software renderer) is
  left out. The handheld is at hand and is the real test.
- The container shows this machine's memory, not the handheld's. If the port asks questions that
  it sizes by memory, answer them for a small handheld with `ANSWERS="ID=value ..."`.
- A rehearsal copies what it is given: `gamefiles/` and `goggamefiles/` stay as they are.
- On a failure: `pmu diagnose build/rehearse-gog` (or `build/rehearse-steam`).

#### Task 4.4: put it on the Smart Pro

Tell the owner first what will be written on the card (one script and one folder in
`Roms/PORTS`) and what the screen will show (Task 4.5, step 2). The setup deletes the installer's
copy on the card when the game is built; the one in `goggamefiles/` is not touched.

1. Nothing of the port's name may be there yet. The card ignores letter case, and PortMaster's
   uninstall deletes a port's folder whole:

   ```sh
   tools/dev-ssh.sh -c 'ls /mnt/SDCARD/Roms/PORTS | grep -i streets; df -h /mnt/SDCARD | tail -n 1'
   ```

   Expected: no name from `grep` (while planning the folder held `Deus Ex.sh`, `DeusEx`, `Imgs`
   and `autoinstall`), then the card's line with its free space (218.7G then).

2. The zip, unpacked on the handheld. This firmware's `/usr/bin/unzip` does not run; busybox's
   does. spruceOS's PortMaster runs no autoinstall folder, so the zip is unpacked by hand:

   ```sh
   tools/dev-ssh.sh -c 'cat > /mnt/SDCARD/Roms/PORTS/streetsofrogue.zip' < port/out/streetsofrogue.zip
   tools/dev-ssh.sh -c 'cd /mnt/SDCARD/Roms/PORTS && busybox unzip -q -o streetsofrogue.zip && rm streetsofrogue.zip && ls -d "Streets of Rogue.sh" streetsofrogue'
   ```

   Expected (not run yet): the two names.

3. The game, as a GOG player copies it: the installer alone, as it is, into `gamedata/`. Handheld
   Wi-Fi moved 15 to 20 MB a minute in the owner's earlier ports, so its 165 MB take 8 to 11
   minutes: start it as a background job and go on when it reports.

   ```sh
   tools/dev-ssh.sh -c 'cat > /mnt/SDCARD/Roms/PORTS/streetsofrogue/gamedata/streets_of_rogue_v99i_83702.sh' \
     < goggamefiles/streets_of_rogue_v99i_83702.sh
   tools/dev-ssh.sh -c 'md5sum /mnt/SDCARD/Roms/PORTS/streetsofrogue/gamedata/streets_of_rogue_v99i_83702.sh'
   ```

   Expected (not run yet; the sum is the installer's, measured on this machine):
   `86e0a9f01b9ec470a8c62d6ff183842a`, then the file's path. Another sum means the copy broke
   off: send it again.

#### Task 4.5: the first launch, with the owner watching

File: `tools/tsp-launch.sh`. It starts the port the way spruceOS's menu does: one line in
`/tmp/cmd_to_run.sh`, then the menu ends, spruceOS runs the line with the Ports system's CPU mode
(four cores at 1.8 GHz) and brings the menu back afterwards. Started from the SSH shell instead,
`ua_host` would run on two slow cores.

It was run once on the handheld while planning, with nothing installed: it stopped at its first
check (`tsp-launch: no /mnt/SDCARD/Roms/PORTS/Streets of Rogue.sh (install the port first)`, exit
status 1) and changed nothing. The launch itself is untested.

1. Create:

**`tools/tsp-launch.sh`** (new file, mode 755):

<!-- file: tools/tsp-launch.sh mode=755 -->
```sh
#!/bin/sh
# tsp-launch.sh: starts the port on the TrimUI Smart Pro as spruceOS's menu starts it, so the game
# gets the Ports system's CPU mode (four cores, 1.8 GHz) and the menu comes back when it ends.
# It runs ON the handheld:   tools/dev-ssh.sh tools/tsp-launch.sh
# The menu's way: one line in /tmp/cmd_to_run.sh, then MainUI ends and spruce's principal.sh runs
# the line. Stop the game with Select + Start on the handheld, or:
#   tools/dev-ssh.sh -c 'kill $(pidof ua_host)'
P="/mnt/SDCARD/Roms/PORTS/Streets of Rogue.sh"
L="/mnt/SDCARD/Emu/PORTS/../../spruce/scripts/emu/standard_launch.sh"
[ -f "$P" ] || { echo "tsp-launch: no $P (install the port first)"; exit 1; }
[ -f "$L" ] || { echo "tsp-launch: no $L (not spruceOS?)"; exit 1; }
if [ -e /tmp/cmd_to_run.sh ]; then
    echo "tsp-launch: something is running already: $(cat /tmp/cmd_to_run.sh)"
    exit 1
fi
pidof MainUI >/dev/null || { echo "tsp-launch: the menu (MainUI) is not in front"; exit 1; }
printf '"%s" "%s"\n' "$L" "$P" > /tmp/cmd_to_run.sh
killall MainUI
echo "tsp-launch: started $P"
```

   ```sh
   chmod 755 tools/tsp-launch.sh
   git add tools/tsp-launch.sh
   tests/run.sh >/dev/null; echo "rc=$?"
   git commit -q -m "Add the menu's way of starting the port on the Smart Pro"
   ```

2. Tell the owner what the screen will show, in this order, before anything is started. The
   middle part looks like a fault to someone who has not been told:

   1. PortMaster's patcher with the setup's progress (the installer unpacked, Unity's player,
      the conversion, the packing), and its questions if the port has any: the owner takes the
      defaults.
   2. Then the game runs by itself, without sound, for about a minute and a half, and ends (90
      seconds by the launcher's setting; it is stopped after 150 at the latest). This is the
      launcher's learning run: it notes which code and which GPU programs the game uses,
      in a throwaway data folder, so that play starts faster afterwards. The launcher announces
      it with a `pm_message`, which spruceOS does not show. The pad is best left alone meanwhile.
   3. Then the game starts again, with sound. This is the one to play.

   With the owner at the handheld and its menu in front:

   ```sh
   tools/dev-ssh.sh tools/tsp-launch.sh
   ```

   Expected (not run yet): `tsp-launch: started /mnt/SDCARD/Roms/PORTS/Streets of Rogue.sh`.

3. Wait without loading the handheld: ask at most once a minute.

   ```sh
   tools/dev-ssh.sh -c 'cd /mnt/SDCARD/Roms/PORTS/streetsofrogue && ls .setup_done 2>&1; tail -n 3 patchlog.txt; grep "^learning run" log.txt'
   ```

   Expected at the end (not run yet; the texts are the setup's and the launcher's own):
   `.setup_done`, the marker of a finished setup; a line `== <time> setup finished: <n> MB.` at
   the end of `patchlog.txt`; and, about two minutes after those,
   `learning run: done after <n> s (log: learn.log)`.

   - `learning run: ended (...)` or `learning run: still running after <n> s: stopped` instead:
     play goes on all the same, but the game's very first start went wrong. `learn.log` is then
     the first thing to read in Task 4.6.
   - The setup stopped with a message on the screen: fetch the logs (Task 4.6, step 1) and run
     `pmu diagnose build/device`.
   - The handheld answers pings but SSH closes at once: its kernel has locked up
     (`TSPHARDWAREFACTS.md`, "Known quirks"). Only the owner can restart it. Afterwards read
     `/sys/fs/pstore/dmesg-pstore_blk-*` first.

#### Task 4.6: the first run: read the log, ask the owner

1. Fetch the logs and pick out what matters. `learn.log` is the learning run's, which is the
   game's first start; `log.txt` is the launch that followed it:

   ```sh
   mkdir -p build/device
   for f in log.txt learn.log patchlog.txt; do tools/dev-ssh.sh -c "cat /mnt/SDCARD/Roms/PORTS/streetsofrogue/$f" > "build/device/$f"; done
   head -n 1 build/device/log.txt
   grep -n -E '^\[display\]|^\[plugins\]|^\[fps\]|^learning run|Steam|EOS_|Galaxy|DLC|DllNotFound|Exception' \
     build/device/learn.log build/device/log.txt | head -n 80
   ```

   What to find (not run yet):

   - the launcher's first line, by the values the probe read:
     `Streets of Rogue: spruce on sun50iw10 (aarch64), 1280x720, RAM 2985 MB`;
   - a `[display]` line that names the path `ua_host` chose: on this handheld the framebuffer one
     (`TSPHARDWAREFACTS.md`, "Display");
   - `[plugins] Epic Online Services: EOS_Initialize -> EOS_Success; EOS_Platform_Create will give
     no platform`, the stub's own line;
   - Steam's start failing as on a PC without Steam. The game carries Steamworks.NET's message for
     it, `SteamAPI_Init() failed`;
   - `[fps]` lines once frames are drawn;
   - no `DllNotFoundException` other than for `GalaxyCSharpGlue` (GOG's library, which the Steam
     build never had).

2. Ask the owner what only eyes can judge, one question at a time:

   1. Did the setup show its progress and end by itself, and did the game then run once by itself
      and start again?
   2. Is the game's first screen whole on the panel, upright, in the right colours?
   3. Does the pad move through the menu, and does the bottom face button confirm?
   4. Is there sound?
   5. In a run: does the left stick move and the right stick aim?
   6. After quitting from the game's own menu: is spruceOS's menu back?

3. Rule 2 of `AGENTS.md` applies here. If the game will not go on without Steam, stop and tell the
   owner. Nothing that checks ownership is patched or bypassed.

4. Write into `TSPHARDWAREFACTS.md` what the logs now answer of its "Not measured yet" table (the
   renderer lines `ua_host` prints, the texture format the setup chose in `patchlog.txt`), moving
   each answered row into the measured sections. The tools that table names are upstream's: read
   their source before running one on the handheld, because a program that opens the display
   while the menu is in front draws over it. Commit with `tests/run.sh` passing.

#### Task 4.7: the loop for every problem

One problem at a time, in this order:

1. `pmu diagnose build/device` (or the failing step's log). A matching row names the cause and the
   fix: a `port.toml` key, a switch, a command.
2. No row: find the cause before changing anything (the `systematic-debugging` skill). The logs
   come first; IDA only for a crash in native code (Phase 2).
3. Make the fix where it belongs: a key in `port/port.toml`, or a hook that its `[files] hooks`
   names. Never a generated file, never a file under `deps/`, never a change to how the game
   plays, never a store's or an ownership check.
4. Generate, package, send, start: Task 4.1 step 3's first line, Task 4.2, Task 4.4 step 2 (the
   unzip overwrites; saves in `streetsofrogue/data/` stay), Task 4.5 step 2. For a fix in
   `[runtime]` that is all: the launcher of a set-up game removes the setup's files that a
   release brings again, and starts the game. A learning run follows again whenever `ua_host`,
   the launcher or the setup's marker has changed.

   A fix that changes what the setup builds (`[convert]`, `[android_data]`, a hook) needs the
   setup again. Upstream's way (its `docs/porting.md`, "A game set up by an earlier release"):
   after the unzip, put the game back into `gamedata/` (Task 4.4 step 3: the setup deleted the
   installer's copy there), delete the marker, then start:

   ```sh
   tools/dev-ssh.sh -c 'rm /mnt/SDCARD/Roms/PORTS/streetsofrogue/.setup_done'
   ```

   Delete nothing else on the card by hand.
5. Write it down, then commit the fix and the entry together. The first entry creates:

**`docs/PORTLOG.md`** (new file, mode 644):

<!-- file: docs/PORTLOG.md mode=644 -->
```markdown
# Port log

One entry per problem met on the way, newest last: the date, what was seen (the log's own line),
the cause, the fix (a `port.toml` key, a hook, an upstream change) and how it was proven.
```

6. A fix upstream does not know (no row matched) is worth a pull request to portmaster-unity.
   Prepare it as `docs/llm-port.md`, step 9, says; show the owner its title, its text and its file
   list; send nothing without a yes.

Where to look first for what the game's files let us expect:

| What may show | Where to look | Then |
|---|---|---|
| the game quits or waits at its start | `learn.log` first, then `log.txt`, around Steam's lines | rule 2: stop if it needs a store's client |
| an exception in every frame after `EOS_Platform_Create` | `log.txt` | see whether play goes on and note it; a patch to the game's code is the owner's decision |
| the pad does nothing in the menus | `port new`'s notes on `[runtime]` (`UA_PAD_NAME`), upstream's `docs/input.md` | the key it names |
| a text field wants a keyboard | `docs/input.md`, "The on-screen keyboard" | `UA_OSK` |
| pink or missing objects | the converter's lines in `patchlog.txt`, `docs/shaders.md` | what the matching row says |
| no sound | the sound lines of `log.txt`; this handheld has ALSA and no sound server | `docs/runtime.md` |
| a save is gone after a restart | `streetsofrogue/data/external/` and `shared_prefs/` on the card | `docs/android-data.md`, "Saves" |

#### Task 4.8: measure

When the game plays: one session of ten minutes through several floors, started with
`tools/tsp-launch.sh` and never from the SSH shell. Then:

```sh
tools/dev-ssh.sh -c 'cat /mnt/SDCARD/Roms/PORTS/streetsofrogue/log.txt' > build/device/log-play.txt
grep -c '^\[fps\]' build/device/log-play.txt
tools/dev-ssh.sh -c 'cat /sys/class/thermal/thermal_zone*/temp; grep -E "MemAvailable|SwapFree" /proc/meminfo'
```

Put into `docs/PORTLOG.md` (made as Task 4.7, step 5, shows, if it is not there yet): twenty
`[fps]` lines in a row from play (the launcher asks for one every 10 seconds), the temperatures
and the memory after the session, the firmware's and PortMaster's versions, and the CPU mode
(Performance). Commit it with `tests/run.sh` passing. That is the Smart Pro's result, whatever it
is, and it holds for both copies: they are one build. Upstream's bar for publishing a port
(60 fps with no frame over 50 ms on a BattleXP G350, a 1 GB RK3326 handheld) is not measured in
this plan: other handhelds come in a later round (decided in review).

#### Task 4.9: the Steam folder on the handheld

Only when the game plays from GOG's copy (Tasks 4.5 to 4.7) and the Steam folder's rehearsal has
passed (Task 4.3, step 2). The game is set up a second time over the first, upstream's way (Task
4.7, step 4): nothing on the card is deleted but the marker, and the saves made so far stay.

1. Tell the owner: the screen will show the setup again, the learning run again, then the game.

2. The release again, then the Steam folder into `gamedata/`. Its 435 MB take 20 to 30 minutes
   over the handheld's Wi-Fi: a background job.

   ```sh
   tools/dev-ssh.sh -c 'cat > /mnt/SDCARD/Roms/PORTS/streetsofrogue.zip' < port/out/streetsofrogue.zip
   tools/dev-ssh.sh -c 'cd /mnt/SDCARD/Roms/PORTS && busybox unzip -q -o streetsofrogue.zip && rm streetsofrogue.zip && ls streetsofrogue/setup/patchscript'
   tar -cf - -C gamefiles . | tools/dev-ssh.sh -c 'tar -xf - -C /mnt/SDCARD/Roms/PORTS/streetsofrogue/gamedata'
   tools/dev-ssh.sh -c 'cd /mnt/SDCARD/Roms/PORTS/streetsofrogue/gamedata && find . -name StreetsOfRogueLinux_Data; find . -type f | wc -l'
   ```

   Expected (not run yet): `streetsofrogue/setup/patchscript`; then `./StreetsOfRogueLinux_Data`
   and `200`, the game's 199 files and the placeholder the port ships there. A higher count means
   the first setup left something in `gamedata/`: list it and find out what it is before going
   on.

3. Delete the marker and start, with the owner watching:

   ```sh
   tools/dev-ssh.sh -c 'rm /mnt/SDCARD/Roms/PORTS/streetsofrogue/.setup_done'
   tools/dev-ssh.sh tools/tsp-launch.sh
   ```

   Then wait as in Task 4.5, step 3. Expected (not run yet): the same three signs as there.

4. Fetch the logs under names of their own, and read them as in Task 4.6:

   ```sh
   for f in log.txt learn.log patchlog.txt; do tools/dev-ssh.sh -c "cat /mnt/SDCARD/Roms/PORTS/streetsofrogue/$f" > "build/device/steam-$f"; done
   grep -E 'unpacking|^the game.s data: |^Unity ' build/device/steam-patchlog.txt
   grep -n -i -E 'DLC|Character Pack' build/device/steam-learn.log build/device/steam-log.txt | head -n 20
   ```

   Expected (not run yet): the data line, ending in `StreetsOfRogueLinux_Data`, with no
   `unpacking` line, and `Unity 2022.3.60f1`. What the last command prints is not known: the game
   has a message for each way it looks for the Character Pack (`docs/GAMEFACTS.md`). Write down
   what it says, or that it says nothing.

5. The owner answers questions 2 to 5 of Task 4.6 again. They should come out as with GOG's copy:
   it is the same build.

6. Write both runs into `docs/PORTLOG.md` (the date, the copy, the first and the last `== <time>`
   line of each `patchlog.txt`, what the owner saw), and commit:

   ```sh
   git add docs/PORTLOG.md
   tests/run.sh >/dev/null; echo "rc=$?"
   git commit -q -m "Record the runs of both copies on the Smart Pro"
   ```

Nothing is changed for the Character Pack in this plan. Whether it can reach the handheld's game
is a question for afterwards (Risks, 5).

### Phase 5: PortMaster's package and checks

Only once the game plays on the Smart Pro. The port is built to PortMaster's rules whether or not
a pull request follows: that is the owner's call (decided in review). PortMaster-New's rules
change, so read them again before this phase: its `AGENTS.md` and
`.github/PULL_REQUEST_TEMPLATE.md`
(`https://raw.githubusercontent.com/PortsMaster/PortMaster-New/main/AGENTS.md`), and upstream's
`docs/porting.md`, "Submitting to PortMaster". Its reviewers reject ports made with an AI that are
wordier than the ports around them: every line that goes out must be one the owner can explain.

#### Task 5.1: what a submission still lacks

`pmu port package` ends with that list (it is in `build/package.log`). Clear it through
`port/port.toml`:

- `[controls]`: one row per button the game binds, read from the game's own controls screen on
  the handheld (the owner reads it out, or a frame is taken as shown below). Name the buttons as
  the handheld labels them. The buttons work by position; only the names differ.
- `reqs`: if the game cannot be played without the right stick, add `reqs = ["analog_2"]` to
  `[port]`, a value PortMaster's catalogue uses. If `port new` refuses it, leave it out and tell
  the owner.
- `store`: both stores are there since Task 4.1. Take out a store whose copy has not run on the
  handheld: GOG's ran in Tasks 4.5 and 4.6, Steam's in Task 4.9.
- `screenshot`: a real frame of the port running, never a made, scaled or cropped picture.
  `ua_host` saves the next frame when it finds a file named `shot.req` in the port's folder. With
  the game showing a scene worth keeping:

  ```sh
  tools/dev-ssh.sh -c 'cd /mnt/SDCARD/Roms/PORTS/streetsofrogue && touch shot.req && sleep 3 && ls shot-*.ppm'
  tools/dev-ssh.sh -c 'cat /mnt/SDCARD/Roms/PORTS/streetsofrogue/shot-1.ppm' > build/device/shot-1.ppm
  tools/dev-ssh.sh -c 'rm /mnt/SDCARD/Roms/PORTS/streetsofrogue/shot-1.ppm'
  magick build/device/shot-1.ppm port/screenshot.png
  file -b port/screenshot.png
  ```

  Expected (the capture is not run yet; the last two commands were tried here on a made-up frame
  of the panel's size): `shot-1.ppm`, then `PNG image data, 1280 x 720` and the colour depth. A
  second request in the same run of the game gives `shot-2.ppm`: take the newest. Look at the
  picture before keeping it. It is the one picture of the game this repository holds, and it is
  there because PortMaster's layout asks for it.

  PortMaster wants 4:3, 640x480, under 100 KB. The Smart Pro's panel is 16:9, so this frame
  stands in for our own release, and `package` will go on saying that the screenshot is 1280x720
  where PortMaster asks for 4:3. The 4:3 frame is taken on a 4:3 handheld in the later round
  (decided in review).
- `cover`: none until the owner chooses a picture. `package` says there is no cover; it is
  optional.
- The plain texts `desc` and `inst`: no Markdown and no long dash.

Then generate, package for a submission, and read the list again:

```sh
. tools/env.sh
pmu port new streetsofrogue --data gamefiles --out port; echo "rc=$?"
pmu port package port --donors donors --submission 2>&1 | tee build/package.log; echo "rc=${PIPESTATUS[0]}"
ls port/out/submission/streetsofrogue
tests/run.sh >/dev/null; echo "rc=$?"
git add port
git commit -q -m "Fill in what a PortMaster submission asks for"
```

Expected by upstream's description (not run yet): every `rc=0`; the list down to its two lines
about the screenshot's shape and the missing cover, which wait for the later round; and in the
submission folder `port.json`, `README.md`, `gameinfo.xml`, `screenshot.png`,
`Streets of Rogue.sh` and `streetsofrogue/`.

#### Task 5.2: PortMaster-New's own checks

PortMaster-New's tools check a port's names, files and `port.json`. Run them on the submission
folder in a tree of their own, as the `portmaster-porting` skill describes it ("Check before
calling it done"):

```sh
mkdir -p build/pmnew && cd build/pmnew
git clone --depth 1 --filter=blob:none --sparse https://github.com/PortsMaster/PortMaster-New.git .
git sparse-checkout set tools
mkdir -p releases runtimes ports
gh release download -R PortsMaster/PortMaster-New -p manifest.json -p ports_status.json -D releases
cp -r ../../port/out/submission/streetsofrogue ports/
python3 tools/build_release.py --do-check; echo "rc=$?"
cd ../..
```

Expected by the skill's description (not run for this port): `rc=0`. 255 is an error and 127 a
warning: clear both, through `port/port.toml`, then repeat Task 5.1's commands. A complaint about
the screenshot's size is the known one, and waits for the later round.

#### Task 5.3 (the owner's): what goes out

Nothing here is sent by the implementer. Each item is prepared and shown; whether and when it
goes out is the owner's decision (decided in review).

1. **First the licence, decided together.** Nothing is published before this repository's own
   scripts have one. What bears on it, looked up on 2026-12-24:

   - portmaster-unity, which the port is made with, is MIT;
   - PortMaster-New, where a pull request would go, is MIT;
   - its author's two ports that were looked at (Hollow Knight, Cuphead) are MIT;
   - the README that `pmu port new` writes for players says "The port's code is MIT", and the
     package ships upstream's licence in `licenses/`.

   A suggestion to start from, not a decision: MIT, because everything around this repository
   uses it and the port's generated files already say it. The owner and the implementer settle
   it in conversation; then `LICENSE` goes in by a commit of its own, with `tests/run.sh`
   passing.
2. A release with the zip. The zip holds the donors, and with them Unity's player: whether and
   where it is published is the owner's decision (Risks, 2).
3. `port/testing_thread.txt`, the post for PortMaster's Discord testing channel.
4. A pull request to PortMaster-New, at the owner's discretion. It would follow the later round
   on other handhelds: PortMaster's template asks for tests on its list of firmwares and for the
   4:3 screenshot, and the Smart Pro under spruceOS is one handheld. Nothing else may be called
   tested.
5. Before such a pull request, one question for PortMaster's crew. Streets of Rogue is sold today
   by an active publisher, and the crew decides whether such a port belongs in PortMaster-New or
   in PortMaster-MV-New.

## Tests / validation

| When | Check | Passing means |
|---|---|---|
| before every commit | `tests/run.sh` | exit status 0: 5 lines `ok` (nothing of the game, of Unity or of IDA is tracked, `goggamefiles/` included; the scripts pass shellcheck; LF line ends; no symlink) and, once the probe has run, 21 lines `ok` about the handheld |
| after a change to `tools/bin/docker` | `tests/docker-shim.sh` | 15 lines `ok` |
| after an update of the firmware, spruceOS or PortMaster | the probe, then `tests/tsp-assumptions.sh` | 21 lines `ok`; otherwise `TSPHARDWAREFACTS.md` is corrected first |
| Phase 1, and whenever a copy of the game is replaced | Task 1.4, step 3 | `diff -rq` prints its three `Only in` lines and nothing else: the two copies are one build |
| Phase 2 | `hermes mcp test ida`, then Task 2.3 | six tools; `ida 9.4 proc metapc functions 18` |
| Phase 3 | `pmu port routes`, `pmu port check` | exit status 0; `mono-arm64` fits |
| Phase 4, this machine | `pmu port package`; `rehearse.sh` once for each copy | Task 4.2's two lines; for each copy `setup: <n> s` and no `PATCH_FAIL_MSG` |
| Phase 4, the handheld | GOG's copy: the log's lines (Task 4.6) and the owner's six answers. Then the Steam folder (Task 4.9) | six times yes; then four times yes |
| Phase 5 | `pmu port package --submission`, PortMaster-New's `build_release.py --do-check` | the list down to the screenshot's shape and the cover; exit status 0 |

How the code in this plan was tested. Each file of Phases 0 and 1 was written in a scratch copy,
its test seen to fail and then to pass. The tasks were then replayed in their order in a second,
empty copy, which gave the outputs shown under "Expected". After the first review the five
changed files (`.gitignore`, `tests/hygiene.sh`, `AGENTS.md`, `README.md`, `docs/GAMEFACTS.md`)
went through the same again: the new rule for `goggamefiles/` was seen to fail on a tracked
stand-in file there and to pass without it, and the replay was run once more from an empty copy.
Task 1.4's check of GOG's installer ran on the real installer and the real Steam folder, in a
scratch folder, and PortMaster's own 7-Zip was run on the installer under QEMU. The file blocks
here were written from the tested tree by a script and afterwards read back out of this file:
all 17 are byte-identical to the tested files. The stand-in's 15 tests ran against the
host's real podman. The probe and `tools/tsp-launch.sh`'s first check ran on the real handheld.

What "done" means, in order:

1. The repository exists, `tests/run.sh` passes, and `TSPHARDWAREFACTS.md` and
   `docs/GAMEFACTS.md` are committed (Phases 0 and 1).
2. IDA's six tools answer in Hermes (Phase 2).
3. The gate is passed (Phase 3).
4. The setup ends on the Smart Pro from GOG's installer, and the game's first screen shows (Tasks
   4.5 and 4.6).
5. A run plays with the pad and with sound, and a save survives a restart (Tasks 4.6 and 4.7).
6. The frame rate is measured and written down (Task 4.8).
7. The same game comes out of the Steam folder (Task 4.9).
8. The submission's list is down to the two lines that wait for the later round, PortMaster-New's
   check passes, and the licence is decided (Phase 5).

Not in this plan, by the review's decisions: other handhelds, the 4:3 screenshot, upstream's bar
on the G350, and sending anything out.

## Risks, tradeoffs, and open questions

### Risks

1. **The donors.** They need the owner's Unity account (agreed in review), a 4.1 GB editor that
   has never run in this distrobox, and upstream's script on Linux, which upstream documents in
   one paragraph. If the editor will not run here, the fallback is another machine with Unity
   (upstream uses a Mac) and copying the two APKs into `donors/`.
2. **Shipping Unity's player.** A release's zip holds the donors, and with them Unity's Android
   player, as "Made with Unity" applications. That reading of Unity's terms is upstream's. Whether
   to publish such a zip is the owner's decision (Task 5.3). Nothing of the game is ever in it.
3. **A store's client.** If the game will not start without one, nothing is patched (`AGENTS.md`,
   rule 2) and the work stops. Since the review this is unlikely rather than unknown: GOG's
   DRM-free copy is these same files, so this code starts on a PC without Steam, and the game
   carries Steamworks.NET's usual start code, which goes on after a failed start. It stays
   unproven on the handheld until Task 4.6.
4. **Epic's and GOG's code paths.** With no platform from Epic's stub, the game's own code may
   throw, and what it does then is unknown. The missing GOG Galaxy library is the lesser worry:
   a PC with GOG's copy has none either.
5. **What the port cannot have:** online play (the stores' and Epic's services), achievements,
   the Workshop. The Character Pack is uncertain: the game's strings name the ways it looks for
   the pack (the stores, Steam and GOG among them, and a folder), and the pack's file lies beside
   the data folder, which is all the setup packs. Task 4.9 writes down what the game says of it;
   making the pack available is not part of this plan. The port is for play on one handheld.
6. **Speed.** Four Cortex-A53 cores at 1.8 GHz run the game's scripts under Mono's JIT. Whether
   that holds the panel's 60 frames a second on a busy floor is unknown until Task 4.8.
7. **Builds under QEMU.** `ua_host`, Mono and the two rehearsals run emulated on this x86-64
   machine. The stand-in's tests build and run arm64 containers, so they should work; they may
   take hours. The fallback is an arm64 machine for those builds.
8. **The podman stand-in** covers what its 15 tests cover. Upstream's scripts may use Docker in
   ways not met yet (Task 3.2, step 4).
9. **The firmware.** Upstream's Smart Pro results are under muOS. spruceOS hides `pm_message`
   texts (the launcher's notice of its learning run among them), runs no autoinstall folder and
   ends a port with SIGKILL at shutdown. This unit's kernel has two known lock-ups, one of them
   under memory pressure with zram, which a setup that converts textures can cause.
10. **portmaster-unity changes daily.** The pin keeps a tested state; moving it is a task of its
    own (`deps.lock` says how).
11. **This unit is not the usual Smart Pro.** It reports 2.9 GiB of RAM, where ports written for
    the Smart Pro treat it as a 1 GB handheld. What fits here can fail on another unit.
12. **The stores can replace their builds.** The port takes copies built with Unity 2022.3.60f1,
    and its setup says so of any other. A later build of the game on another Unity needs new
    donors and a new release. Task 1.4, step 3, tells whether GOG's installer is still this
    build.

### Tradeoffs taken

- **`port/` inside this repository.** Upstream keeps one repository per port, with `port new`'s
  output at its top. Nesting keeps the tooling, the tests and the fact files beside the port; if
  the port is published the upstream way, `git subtree split --prefix=port` gives that layout.
- **An image store of its own for the stand-in.** It costs disk for images other projects also
  have; in return it cannot move the tags those projects use to another architecture.
- **Step by step instead of `pmu port auto`.** Slower, but each step is seen once on a kind of
  machine upstream does not describe.
- **No package checker of our own.** `pmu port package` and PortMaster-New's `build_release.py`
  already check it.
- **GOG's copy first on the handheld.** It is the smaller transfer (165 MB against 435 MB), the
  source PortMaster wants named first, and the one whose setup has a step more, the unpacking.
  The Steam folder follows as a second setup over the first (Task 4.9), not as a fresh install:
  that keeps the saves and deletes nothing on the card but the marker, at the price of not being
  a player's very first install.
- **Two rehearsals,** although the two data folders are the same: the setup's first step
  differs, and a failure costs less here than on the handheld.
- **Both stores in `port.toml` from the start,** with the check in Task 5.1, instead of adding
  each when its copy has run: one edit, and the end state is in view.
- **`tools/dev-ssh.sh` carries the handheld's address and spruceOS's stock login** as its
  defaults, as the owner gave them, so that every command works without a setup step.

### Open questions

1. **The licence for this repository's own scripts.** To be decided together, before anything is
   published. Task 5.3, step 1, holds the facts collected for it and a suggestion to start from.

The first version's other six questions were answered in review 1: see "Review 1: what changed"
at the top and "Decided in review 1" under "Current context".

### Undo

Nothing in this plan removes or changes `gamefiles/` or `goggamefiles/`.

- **This folder:** the plan makes `.git`, the files that "The repository when the plan is done"
  lists, and the ignored folders `deps/`, `build/` and `donors/`.
- **The stand-in's image store:** `distrobox-host-exec podman unshare rm -rf "$HOME/.local/share/pmu-podman"`.
  Its files belong to podman's sub-uids; this is how the planning store was removed.
- **IDA's entry:** `hermes mcp remove ida`. Its Python environment is `~/.cache/ida-mcp`.
- **.NET:** `~/.dotnet`, if Task 3.1 made it.
- **Unity (the owner's):** the Hub's own uninstall. The editor is `~/Unity/Hub/Editor/2022.3.60f1`.
- **The handheld:** the port is `Roms/PORTS/Streets of Rogue.sh` and `Roms/PORTS/streetsofrogue/`
  and nothing else. Saves are in `streetsofrogue/data/`: copy them off first if they matter.

### What planning itself left behind

- **In this folder:** this file only. `gamefiles/` and `goggamefiles/` are as they were: the same
  files and sizes, and the same md5 of the installer, before and after they were read.
- **On the handheld:** nothing. Read-only probes over SSH, the last on 2026-12-24, and one run of
  `tools/tsp-launch.sh`, which stopped at its first check because no port was installed.
- **On this machine, outside the scratch folder:** four `__pycache__` files in
  `~/.idapro/plugins/ida-mcp/ida_mcp/` and IDA's own log and session files under `~/.idapro/`,
  from the test runs of the IDA server. The host's podman had an image store of its own for the
  stand-in's tests, under the scratch folder; it is deleted, and podman's main store was the same
  before and after (32 images, 8 running containers).
- **The scratch copies** (`~/.hermes/cache/scratch/sor-plan/`), a 436 MB unpacking of GOG's
  installer now among them, are pruned by Hermes after a day without use. Nothing in this plan
  depends on them.
