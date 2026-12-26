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
| `docs/PORTLOG.md` | each run on the handheld: what was measured, what was changed |
| `docs/UPSTREAM.md` | what portmaster-unity should hear from this port (nothing sent yet) |
| `deps.lock`, `tools/bootstrap.sh` | the pinned portmaster-unity checkout (`deps/portmaster-unity`) |
| `tools/deps-fix.sh` | the one commit on top of the pin that the port is built with, until upstream has it |
| `tools/env.sh` | the shell setup: `. tools/env.sh` |
| `tools/bin/docker` | podman behind Docker's name, for portmaster-unity's scripts |
| `tools/donors.sh` | the two donors, built with Unity's editor so that nothing in them names the computer they were built on |
| `tools/pkg-names.sh` | whether a zip names the computer it was built on: run on a package before it goes anywhere |
| `tools/dev-ssh.sh`, `tools/tsp-facts.sh` | the handheld over SSH; its facts |
| `tools/tsp-launch.sh`, `tools/tsp-threads.sh` | start the port as the menu does; its threads and clocks |
| `tools/tsp-press-a.sh` | the A button for PortMaster's patcher, when a setup runs with nobody at the handheld |
| `tools/tsp-perf-clock.sh` | for one run, the clock of spruceOS's CPU mode Performance, where the Ports system is set to Overclock |
| `tools/tsp-scn.sh`, `tools/tsp-scn-device.sh`, `tools/fps-sum.sh` | a run without hands, and its frame rates |
| `tests/` | `run.sh` (every commit), `docker-shim.sh` (the container engine) |
| `port/` | the port itself, written by `pmu port new` from `port/port.toml` |
| `port/patch/` | the port's one patch of the game's code, applied by the setup on the handheld |
| `port/hooks/` | the setup's one hook: the Character Pack's file, from the player's copy to where the game looks |
| `gamefiles/`, `goggamefiles/` | never committed: the game (the Steam folder, GOG's installer) |
| `donors/`, `deps/`, `build/` | never committed: Unity's player, the tools' checkout, work files |

## Build

As it is done on this machine (x86-64 Linux with podman; `tools/bin/docker` stands in for Docker).
The plan's Phase 3 and Tasks 4.1 and 4.2 have every step with what it should print.

```sh
. tools/env.sh
tools/bootstrap.sh && tools/deps-fix.sh     # deps/portmaster-unity: the pin, and the one patch more
tools/donors.sh                              # donors/: Unity's Android player, by Unity's editor
"$PMUNITY/runtime/build.sh"                  # ua_host, in an arm64 container
pmu port new streetsofrogue --data gamefiles --out port
pmu port package port --donors donors --submission
tools/pkg-names.sh port/out/streetsofrogue.zip
tests/run.sh
```

`port package` builds what is still missing on its first run (Unity's Mono for aarch64 among it,
in an arm64 container, emulated here) and writes `port/out/streetsofrogue.zip` and
`port/out/submission/`. It needs the two donors in `donors/` (`tools/donors.sh`, which needs
Unity's editor 2022.3.60f1 with Android Build Support: `AGENTS.md`, "Unity's editor"),
PortMaster's `7zzs.aarch64` in `build/portmaster/` and the .NET 8 SDK. Run `tools/deps-fix.sh`
before the first package: a Mono built before it has to be built again, with
`"$PMUNITY/tools/mono64/build-mono.sh" 2022.3.60f1 "$PMUNITY_MONO64_WORK"`. After a move of the
pin (`deps.lock`), build asmpatch again as well, with `"$PMUNITY/tools/asmpatch/build.sh"`:
`port package` only warns that it is older than its sources, and packs it as it was. Two
packages of the same tree are the same file, byte for byte.

## Status

The port plays on the TrimUI Smart Pro under spruceOS, set up there from GOG's installer and
from the Steam folder (`docs/PORTLOG.md`): 15 to 19 frames a second with the game's own
lighting, 30 with its Lighting Type set to None. `pmu port package --submission` ends with two
lines, the 4:3 screenshot and the cover, and PortMaster-New's own check passes; PortMaster's
pmcheck has errors that are the template's (`docs/UPSTREAM.md`, 16). Nothing has been sent
anywhere. The owner's, and open: a licence for this repository's scripts, a release, the post
for PortMaster's testing channel (`port/testing_thread.txt`), a pull request, and the reports
to portmaster-unity. Not done: any other handheld or firmware.

The plan is in `.hermes/plans/`. `AGENTS.md` has the rules for working here.

## Licence

This repository's own files (the port's settings, hook and patch, the tools, the tests and the
docs) are under the MIT licence: `LICENSE`. The package carries other people's work under their
own licences, each text in its `licenses/` folder: portmaster-unity's runtime and setup tools,
Unity's Mono, and Unity's Android player inside the two donors. The game is not in it.
