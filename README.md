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
| `tools/dev-ssh.sh`, `tools/tsp-facts.sh` | the handheld over SSH; its facts |
| `tools/tsp-launch.sh`, `tools/tsp-threads.sh` | start the port as the menu does; its threads and clocks |
| `tools/tsp-press-a.sh` | the A button for PortMaster's patcher, when a setup runs with nobody at the handheld |
| `tools/tsp-perf-clock.sh` | for one run, the clock of spruceOS's CPU mode Performance, where the Ports system is set to Overclock |
| `tools/tsp-scn.sh`, `tools/tsp-scn-device.sh`, `tools/fps-sum.sh` | a run without hands, and its frame rates |
| `tests/` | `run.sh` (every commit), `docker-shim.sh` (the container engine) |
| `port/` | the port itself, written by `pmu port new` from `port/port.toml` |
| `port/patch/` | the port's one patch of the game's code, applied by the setup on the handheld |
| `gamefiles/`, `goggamefiles/` | never committed: the game (the Steam folder, GOG's installer) |
| `donors/`, `deps/`, `build/` | never committed: Unity's player, the tools' checkout, work files |

## Status

See the plan in `.hermes/plans/`. `AGENTS.md` has the rules for working here.
