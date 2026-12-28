# Streets of Rogue for PortMaster

A port of [Streets of Rogue](http://streetsofrogue.com/) to ARM Linux handhelds that run
[PortMaster](https://portmaster.games/), made with
[portmaster-unity](https://github.com/wild1walker/portmaster-unity). The game is not here: players
bring their own Linux copy, GOG's installer or the Steam folder, and the port converts it on the
handheld.

## Install

A pre-release, for testing: `streetsofrogue.zip` under
[Releases](https://github.com/JuggyMcNutty/portmaster-streetsofrogue/releases), about 40 MB. No
file of the game is in it.

1. Unzip it into the handheld's ports folder, so that `Streets of Rogue.sh` and the folder
   `streetsofrogue` lie there side by side. On spruceOS that is `Roms/PORTS` on the card, on
   dArkOS `/roms/ports`: the two places this has been done. On other firmwares PortMaster's own
   way should do, the zip unopened in its autoinstall folder; that has not been tried here.
2. Copy your Linux copy of the game into `streetsofrogue/gamedata/`: GOG's installer (the `.sh`)
   or the game's folder from Steam.
3. Start Streets of Rogue from the Ports menu. The first start builds the game on the handheld
   from your copy: 4 to 6 minutes on a TrimUI Smart Pro, 10 on an R36H, with about 2 GB free on
   the card. Then the game starts.

Over an installed earlier release: unzip the new zip over it, copy the game into `gamedata/`
again and delete the file `streetsofrogue/.setup_done`. The next start then builds the game
again, and the saves stay. Without that the game runs as the earlier release built it.

It needs a 64-bit (aarch64) handheld with OpenGL ES 3 and two sticks, and a firmware whose glibc
is 2.30 or newer. The zip's own README has the rest
([`port/streetsofrogue/README.md`](port/streetsofrogue/README.md)): the Character Pack, the
controls, where the saves are, and what the port changes.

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
| `docs/UPSTREAM.md` | what portmaster-unity was told of this port: one pull request and ten issues (2026-12-26) |
| `deps.lock`, `tools/bootstrap.sh` | the pinned portmaster-unity checkout (`deps/portmaster-unity`) |
| `tools/env.sh` | the shell setup: `. tools/env.sh` |
| `tools/bin/docker` | podman behind Docker's name, for portmaster-unity's scripts |
| `tools/aspect-il.py` | the source of the 4:3 picture's bytes in `port/patch/assembly-csharp.sh` |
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
| `port/hooks/` | the setup's two hooks: the Character Pack's file, from the player's copy to where the game looks, and how Unity scales the first screens, by the handheld's GPU |
| `gamefiles/`, `goggamefiles/` | never committed: the game (the Steam folder, GOG's installer) |
| `donors/`, `deps/`, `build/` | never committed: Unity's player, the tools' checkout, work files |

## Build

As it is done on this machine (x86-64 Linux with podman; `tools/bin/docker` stands in for Docker).
The plan's Phase 3 and Tasks 4.1 and 4.2 have every step with what it should print.

```sh
. tools/env.sh
tools/bootstrap.sh                           # deps/portmaster-unity at the pinned commit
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
PortMaster's `7zzs.aarch64` in `build/portmaster/` and the .NET 8 SDK. The Mono has to be one
built with upstream's `thread-exit-2022.3.patch`, which the pin has had since 2026-12-26: one
built before that is built again with
`"$PMUNITY/tools/mono64/build-mono.sh" 2022.3.60f1 "$PMUNITY_MONO64_WORK"`. After a move of the
pin (`deps.lock`) that changes asmpatch's sources, build asmpatch again as well, with
`"$PMUNITY/tools/asmpatch/build.sh"`: `port package` only warns that it is older than its
sources, and packs it as it was. Two packages of the same tree are the same file, byte for byte.

## Status

A pre-release, run on two handhelds (`docs/PORTLOG.md`). The release `2026.12.27` was set up on
both from the Steam folder, by script, and nobody had played it by hand when it went out.

On a TrimUI Smart Pro under spruceOS 4.4.2 the port was set up from GOG's installer and from the
Steam folder. Title, menus, floors, the way back to the main menu and a second run work, and the
Character Pack loads where the player's copy has it. It runs at 15 to 19 frames a second with
the game's own lighting and at 30 with its Lighting Type set to None. Its owner played the first
build; the builds since were run by script, with nobody at the handheld.

On an R36H under dArkOS4Clone (640x480, 1 GB, Mali-G31) the setup from the Steam folder takes
ten minutes. The game's first screens are whole on its small panel, and its tutorial's level
runs at 23 frames a second, on 1.2 GB of memory of which nearly half lies in the firmware's
zram. The face buttons go by their printed letters there: the game's A is the button printed A,
where on the Smart Pro it is the bottom one, printed B. The port's README has both in its table.

Since 2026-12-28 the port fills a screen from 4:3 up to 16:9 (`port/patch/assembly-csharp.sh`),
where the game keeps a 16:9 strip between two bars. At 4:3 the level is a third bigger, and a
sixth of a PC's view is off the screen on each side; a file `keep-16x9` in the port's folder,
there before the setup, keeps the PC's picture. Seen on the R36H by script, and on the Smart
Pro, where nothing changes. No release has it yet.

The game draws its first screens at 1024x768, at every start until its tutorial is finished.
The setup chooses by the handheld's GPU how Unity brings them onto the screen
(`port/hooks/blit-by-gpu.sh`): `--blit auto` where PowerVR's kernel driver runs, as on the
Smart Pro, and `--blit always` everywhere else, as on the R36H, since Unity's own rule for Auto
leaves a Mali out. Both show those screens whole. On the R36H that cost 0.4 frames a second in
play, in one run each. The port asks for upstream's present thread (`UA_PRESENT_THREAD=full`),
which gave 22.3 frames a second for 19.9 in the tutorial's level on the R36H and does nothing
on the Smart Pro. The first release, `2026.12.26`, had neither: on the R36H its first screens
are cut off until a screen size is confirmed, and its README's table of buttons is the Smart
Pro's.

No other handheld and no other firmware has run it: reports are welcome as issues here, with
`ports/streetsofrogue/patchlog.txt` (the setup) and `ports/streetsofrogue/log.txt` (the game).

It is not in PortMaster. Open before a pull request to PortMaster-New: tests on its other
firmwares (`port/testing_thread.txt` is the post for its testing channel), and a cover.

`docs/UPSTREAM.md` has what portmaster-unity was told of this port: its
[pull request 58](https://github.com/wild1walker/portmaster-unity/pull/58), the patch without
which the game freezes on its way back to the main menu (merged there on 2026-12-26, and the
port's pin since), and its issues 59 to 68.

The plan the port was made by is in `.hermes/plans/`. `AGENTS.md` has the rules for working here.

## Licence

This repository's own files (the port's settings, hook and patch, the tools, the tests and the
docs) are under the MIT licence: `LICENSE`. The package carries other people's work under their
own licences, each text in its `licenses/` folder: portmaster-unity's runtime and setup tools,
Unity's Mono, and Unity's Android player inside the two donors. The game is not in it.
