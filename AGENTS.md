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
   database. `tests/hygiene.sh` checks the tracked files; run `tests/run.sh` before every commit,
   with the new files staged (`git add` first): a file git does not track yet is not checked.
2. No DRM or ownership check is removed or bypassed. Steam and Epic answer "not running" through
   portmaster-unity's stubs, and GOG Galaxy's library is simply absent. If the game then refuses
   to start, stop and tell the user.
3. Game play never changes: no change to timing, logic, difficulty, controls or saves.
   One exception, by the owner's word (2026-12-28): on a screen from 4:3 up to 16:9 the level fills
   the height, so that a sixth of a PC's view is off the screen on each side at 4:3
   (`port/patch/assembly-csharp.sh`). It is the default there, and `keep-16x9` turns it off. At
   16:9 and wider nothing of the picture may change.
4. Files that `pmu port new` generates under `port/` are never edited by hand. Change
   `port/port.toml` or a hook it names, then run `pmu port new` again. The port's own files are
   those `port.toml` lists under `files.own`: the two READMEs, and since 2026-12-26
   `port/streetsofrogue/port.json`, for its `min_glibc`, which upstream's hook leaves empty
   (`docs/UPSTREAM.md`, 16). What `port.json` repeats of `port.toml` (the description, the
   instructions, genres, stores, `reqs`) is then changed in both.
5. `deps/portmaster-unity` stays at the commit `deps.lock` pins. A fix to it is a branch in that
   checkout and a pull request upstream, sent only after the user has said yes to that request.
6. Sending anything out is the user's: a release, a pull request, a Discord post, a push. Prepare
   it and show it; do not send it.
7. GOG's installer (`goggamefiles/*.sh`) is never run, here or on the handheld. It is read as a
   zip (`7z x -tzip`), which is also how the port's setup reads it.

## What upstream should hear

A bug or a gap found in portmaster-unity goes into `docs/UPSTREAM.md` when it is found, not
afterwards: the date, the log's own line, upstream's file and line at the pinned commit, what it
does to a port, and what a report still needs. Check every line cited there against its source
before it is committed. Nothing in that file is reported until the owner says so (rule 6).
Entries 1 to 23 were, on 2026-12-26: upstream's pull request 58, its issues 59 to 68 and a
comment on issue 66 (the file's table says which entry went where). A later entry waits for
the owner's word again. A report is written from its entry, carries its own log lines (the logs
are on this computer only), says that an agent wrote it, and is read back from GitHub after it
is posted.

A fix prepared for upstream is a branch in the checkout, named in its entry. No build from such
a branch goes onto the handheld before the owner has said yes to that build. The one so far,
entry 12's thread-exit patch for the 2022.3 line, is upstream's own since it merged its pull
request 58 (2026-12-26): the pin is that merge, and the port is built from the pin alone.

## The handheld (TrimUI Smart Pro, spruceOS)

- Reach it through `tools/dev-ssh.sh` only. Never export `DEVICE`, `DEVICE_USER` or `DEVICE_PASS`.
- Never put it to sleep and never run `save_poweroff.sh`. Never inject button presses while the
  menu is in front: A or B there starts whatever is selected.
- Start the port as the menu does (`tools/tsp-launch.sh`), never by running `ua_host` in the SSH
  shell: that shell runs on two cores at the menu's clock, the menu's launch on four at the clock
  of the Ports system's CPU mode (1.8 GHz in Performance; 2.0 GHz from 2026-12-24 to 2026-12-26,
  while the menu's setting was Overclock).
- Its shell is busybox: no `find -quit`, no `stat`, no `timeout`, no `nohup`.
- Tell the user before a run that the screen will show the game, and what you changed on the card.
- `tools/dev-ssh.sh` ending with status 6 and no word is `sshpass` meeting ssh's question about
  a host's key: `~/.ssh/known_hosts` has lost the handheld's line (it was found emptied in
  the middle of a run, 2026-12-26, by nothing of this project). See who answers first: the MAC
  (`ip neigh show <address>`) against an earlier scan, and after the login what only this
  handheld has (its time of start, the port's checksums). Take the key again with one login
  that has `-o StrictHostKeyChecking=accept-new`. A run in progress ends by its own watcher.
  A push that ends `Host key verification failed` is the same loss (2026-12-27): GitHub's
  keys are `gh api meta --jq '.ssh_keys[]'`, over HTTPS. Hold their fingerprints against what
  port 22 offers (`ssh-keyscan github.com`) before they go into the file as `github.com <key>`.

## IDA Pro

The `ida` MCP server (Hex-Rays' official one) is registered in Hermes. Open copies under
`build/ida/` only, never a file inside `gamefiles/`: IDA writes its database beside the file it
opens. A database holds the code of its binary and is never committed.

The server's entry in `~/.hermes/config.yaml` (`mcp_servers.ida`) carries two variables under
`env`, and needs both:

- `UV_PROJECT_ENVIRONMENT`: the server's own Python environment, kept outside the plugin's folder.
- `IDAPYTHON_VENV_EXECUTABLE`: IDA's own Python on this machine is the venv `~/.idapro/venv`,
  where the plugin's `ida_nexus` is installed. The login profile exports the variable, but Hermes
  starts an MCP server with a filtered environment that leaves it out. Without it,
  `open_database` fails with `No module named 'ida_nexus'`.

In a Hermes session the tools are named `mcp__ida__<tool>` (`mcp__ida__open_database`, ...).

## Unity's editor (the donors)

`donors/` holds the two donors, built with editor 2022.3.60f1 by `tools/donors.sh` on
2026-12-26. Build them with that script only: the pair of 2026-12-24, built by the plan's lines,
had this computer's home folder in two files, and a package carries the donors
(`docs/PORTLOG.md`, 2026-12-26). Run `tools/pkg-names.sh` on every package before it goes
anywhere. The owner installed the editor through Unity Hub 4.0.4 inside the `aibox` distrobox, at
`~/Unity/Hub/Editor/2022.3.60f1`. Three things were not as the plan's Tasks 3.4 and 3.5 say:

- **The licence** is `~/.config/unity3d/Unity/licenses/UnityEntitlementLicense.xml` (Unity
  Personal). Hub 4.0.4 wrote no `Unity_lic.ulf`, so the plan's check does not find its fifth
  path. The editor took the licence while the Hub was open, and on 2026-12-26 with the Hub
  closed as well.
- **`libxml2.so.2`.** The editor does not start on today's Arch: `error while loading shared
  libraries: libxml2.so.2`. Arch's `libxml2` 2.15 has `libxml2.so.16` only; the older file is in
  `extra/libxml2-legacy`. Here that package is unpacked under `build/unity-libs`, not installed:

  ```sh
  mkdir -p build/unity-libs/pkg
  P=build/unity-libs/pkg/libxml2-legacy.pkg.tar.zst
  curl -fsSL -o "$P" "$(pacman -Sp libxml2-legacy)"
  bsdtar -xOf /var/lib/pacman/sync/extra.db 'libxml2-legacy-*/desc' | grep -A1 '^%SHA256SUM%$' | tail -n 1
  sha256sum "$P"
  bsdtar -xf "$P" -C build/unity-libs --strip-components 2 'usr/lib/libxml2.so.2*'
  LD_LIBRARY_PATH="$PWD/build/unity-libs" "$HOME/Unity/Hub/Editor/2022.3.60f1/Editor/Unity" -version
  ```

  Run the last two lines only when the two sums printed are the same. The last line prints
  `2022.3.60f1`. Task 3.5's two build lines then begin with
  `LD_LIBRARY_PATH="$SOR_ROOT/build/unity-libs"`; `tools/donors.sh` sets it.
- **adb.** The editor ends every running adb server that is not its own SDK's, and
  `tools/donor/build.sh` stops with status 2 while one runs. Find out what that server has
  attached before deciding (here it was asked over its port, `host:devices-l` on 127.0.0.1:5037,
  and had nothing). With nothing attached, `ADB_KILL_OK=1` in front of the build lines builds;
  otherwise ask the user first. Afterwards no adb server runs, and the next adb command starts
  one. `tools/donors.sh` passes `ADB_KILL_OK` on as it is given.

A donor took under a minute to build. The builds make `~/.gradle` (364 MB) and
`~/.android/debug.keystore`, and write Unity's package cache and preferences into
`~/.config/unity3d`.

## Measuring on the handheld

`docs/PORTLOG.md` has the first measurements (2026-12-24). What they needed:

- **A steady scene.** The game's first screen, untouched, keeps one frame time for minutes: it
  needs no hands. For a floor the owner plays and says when.
- **The profiler's settings go in through `port.env`**, which the launcher reads at every start.
  Generate it from a scratch copy of `port/`, never in the tracked one:

  ```sh
  mkdir build/port-prof && git archive HEAD port | tar -x -C build/port-prof --strip-components=1
  # then, under [runtime] in build/port-prof/port.toml:
  #   UA_PROF = "250"   UA_PROF_START = "75"   UA_PROF_SECS = "20"
  #   UA_PROF_THREADS = "UnityMain,UnityGfxDeviceW,ua_glthread,Job.Worker*,FMOD*"
  pmu port new streetsofrogue --data gamefiles --out build/port-prof
  ```

  Send `build/port-prof/streetsofrogue/port.env` as the port's `port.env`, and the tracked one
  back afterwards; compare `md5sum` both times. One recording starts 75 s after the first frame.
  `echo 20 > /mnt/SDCARD/Roms/PORTS/streetsofrogue/prof.req` starts another. They are
  `prof-<n>.txt` in the port's folder: fetch them, then remove them there.
- **Reading a recording**, with Unity's own symbols from the editor:

  ```sh
  S=~/Unity/Hub/Editor/2022.3.60f1/Editor/Data/PlaybackEngines/AndroidPlayer
  "$PMUNITY/setup-rs/tools/pmu-dev.sh" profsum prof-1.txt --areas \
    --syms "$S/Variations/il2cpp/Release/Symbols/arm64-v8a"
  ```

  The first use builds `pmu-dev` under emulation: 25 minutes here. Run with no tool's name it
  prints `usage: pmu.sh` and ends with status 2, built all the same.
- **Threads and clocks**: `tools/dev-ssh.sh tools/tsp-threads.sh` while the game runs.
- **The CPU mode is the menu's setting, and it changes.** The Ports system went from Performance
  (1.8 GHz) to Overclock (2.0 GHz) on 2026-12-24, and a day of runs was measured before anyone
  looked (`docs/PORTLOG.md`, 2026-12-25); it is Performance again since 2026-12-26, at the
  owner's word. Run the probe before a series of measurements
  (`tools/dev-ssh.sh tools/tsp-facts.sh > build/tsp-facts.txt`, then `tests/run.sh`).
  `Saves/spruce/spruce.log` on the card has a line `CPU Mode now locked to ...` for every start.
  For a run at the Performance mode's clock with the setting left alone:
  `tools/dev-ssh.sh tools/tsp-perf-clock.sh`, once the game runs and before the stretch that is
  measured. The menu's own mode is back about a minute after the game ends.
- No SSH command while a recording runs: upstream measured one login at 0.57 CPU-seconds on
  another handheld.
- spruceOS has no `cksum`, so the launcher's learning run happens once and never again
  (`docs/PORTLOG.md`). The plan's Task 4.9 expects one after the second setup: there is none.

## Runs without hands (`tools/tsp-scn.sh`)

A run that needs nobody at the handheld: started as the menu starts it, ended by the game itself
after a set time, measured with no login in between.

```sh
tools/tsp-scn.sh run title-90 90 --data base --shots "80"     # make, start, wait, fetch
tools/fps-sum.sh build/scn/title-90/run.log 30 80             # the frame rate between two times
tools/tsp-scn.sh clean                                        # the runs' data folders off the card
```

- **The player's saves and settings are never written.** A run plays in its own data folder on the
  card, `streetsofrogue/.scn/<name>`, a copy of the player's made at the first run of that name
  (`UA_DATA_DIR`). It is kept, so a later run finds what an earlier one set in the game's menus.
  For a first start, make the folder on the card before the run (`mkdir` it, empty): the run
  then copies nothing into it.
- **The run's settings** go in through a generated `port.env`, as for the profiler above; the
  handheld's side (`tools/tsp-scn-device.sh`) refuses unless the card's `port.env` is the tracked
  one, and a watcher left there puts it back when the game ends, connection or not. After a
  commit that changes `port/streetsofrogue/port.env` the card still has the one before: send
  the package, or that file, first.
- **Buttons** are `--presses`, in `UA_INPUT_SCRIPT`'s syntax: they reach only the game, never the
  menu. **Screenshots** are `--shots`: each costs a frame, so keep them out of the seconds measured.
- **The end** is `UA_LEARN_SECS`: the game quits as on SIGTERM, status 0. `/tmp/scn.done` on the
  handheld says `self`, `early` (it ended before its time: a crash, a quit or a kill), `stopped`
  (it had to be ended) or `no-start`.
- `tests/tsp-scn.sh` proves both sides against a fake card, and the handheld's side has run under
  spruceOS's busybox since 2026-12-24 (`docs/PORTLOG.md`).
- **Times.** The first frame comes 23 s after the start, and both a run's presses and its
  screenshots count from the start. The title takes the bottom face button from 47 s on but not
  the d-pad at 45 s: send the first press at 60 s or later, and prove a new script with a
  screenshot. A 90 s run has 60 s of frame-rate lines.
- **The game's menus**, by `a` (bottom face button), `b` and the d-pad. Title: Resume Save, Start
  Game (where the cursor starts), Settings, Credits, Give Feedback, Quit. Start Game: Quick-Start,
  Home Base, Online, Daily Run, Custom Content; Home Base asks for 1 to 4 players and loads in
  under 25 s. Settings: Gameplay, Control Setup, Graphics, Audio, Languages, Done. Graphics: Screen
  Resolution (1280x720 only), Full Screen Mode, Monitor Select, Lighting Type (Full, Medium, None;
  after a restart), VSync (On, Off), Hardware Cursor, Reset Defaults, Done.
- **A steady scene with no hands**: the Home Base, standing still. From the title it is Start
  Game, Home Base, 1 Player: `--presses "86:a 89:down 92:a 95:a"`, measured from 110 to 180 s.
  It keeps one frame time for minutes. `docs/PORTLOG.md` has the rates (2026-12-25).
- **A floor with no hands**: `--presses "86:a 89:a 92:a 140:a"` is Start Game, Quick-Start,
  1 Player and, at the character screen, Accept Choice. Floor 1-1, a new one in every run, stands
  from 150 s on (160 s with Lighting Type Full). `170@8:lleft~2 172@8:lup~2 174@8:lright~2
  176@8:ldown~2` then walks the character in a square with the left stick.
- **A first start with no hands**, on an empty data folder: `--presses "75:a 80:down 83:down
  86:down 89:down 93:a 97:left 100:a"` is Gamepad at the game's first dialog, down to Done in
  its first menu, Done, and Yes to the size. The story's first page stood at 130 s (one run,
  2026-12-26, each step on a screenshot).
- **In a level** `start` opens the pause menu: Resume Game, End Run, Main Menu, Settings, Give
  Feedback, Quit. Main Menu asks Yes or No, with the cursor on No.
- **The way back to the main menu** works since the port's Mono has upstream's thread-exit patch
  for the 2022.3 line. A Mono built without it crashes there (`docs/PORTLOG.md`, 2026-12-25):
  such a run ends `stopped`, with status 137. Closing the Graphics menu after a
  change of Lighting Type is such a way back: the game loads its first scene again and shows its
  Settings menu over the title 25 s later.
- **Lighting Type by script.** `60:down 63:a 67:down 70:down 73:a 77:down 80:down 83:down
  86:right 95:b` sets Medium (proved in a run of 170 s), on a data folder made for it
  (`--fresh`); the game uses the setting from its next start. With 2 s between the presses a
  second `right` set None, and `down` and `right` more turned VSync off. At that pace one run in
  five lost a press, opened Control Setup instead and changed Trackpad Mode there: keep 3 s
  between presses and 4 s after one that opens a menu, and have a screenshot show the menu
  before the run is trusted.
- **A setup without hands.** PortMaster's patcher waits for A three times: after its greeting, at
  "Press A to start the patching process", and at "Press A to proceed" when the setup is done.
  `tools/dev-ssh.sh tools/tsp-press-a.sh` presses it, and only while the patcher runs. Read the
  panel before and after each press: the patcher's picture stands, so `/dev/fb0` at its pan line
  needs no stopping. The setup from the Steam folder took 5 min 52 s. A start with
  `tools/tsp-launch.sh` then leaves the game at its title on the player's own data: press
  nothing that saves, and end it with `tools/dev-ssh.sh -c 'kill $(pidof ua_host)'`.
  `build/tsp-setup-go.sh <zip> <name>`, a draft on this computer only, is all of that: the
  deploy, each press after a look at the setup's log, the start, the panel and the end, in 14
  minutes (2026-12-27). The menu's tracker has that start afterwards: take its four lines off
  `Saves/spruce/activity.jsonl` and put `gtt.json`'s entry back (`build/device/activity/`).
- **A screenshot is the game's frame, not the panel's picture.** At a render size
  (`UA_RENDER_SIZE`) it is a cut-out of the scaled picture, at 640x360 its bottom left quarter
  (`docs/UPSTREAM.md`, 13). Read the panel from `/dev/fb0` at its pan line instead, with the game
  stopped for the read (`kill -STOP`, then `-CONT`), and never while a run is measured:

  ```sh
  tools/dev-ssh.sh -c 'F=/sys/class/graphics/fb0; p=$(cat $F/pan); dd if=/dev/fb0 bs=$(cat $F/stride) skip=${p#*,} count=720 2>/dev/null | gzip -1' > build/panel.raw.gz
  gzip -dc build/panel.raw.gz | magick -size 1280x720 -depth 8 bgra:- -alpha off build/panel.png
  ```

  What the display engine sends to the panel is its own capture, 720x1280 as the panel is
  mounted: `echo /tmp/de.bmp > /sys/class/disp/disp/attr/capture_dump` on the handheld, then
  `magick de.bmp -alpha off -rotate 90`. On 2026-12-26 it was `/dev/fb0` pixel for pixel, with
  the game's 1024x768 on the screen too: this handheld's driver presents the whole screen and
  nothing scales after it, whatever the log's `[fbdev] window` line says (`docs/UPSTREAM.md`, 20).
- To map a menu, step through a long run with a press and a screenshot at a time (upstream's
  `tools/device/drive.sh` shows how: `input.req`, then `shot.req`). Every step is a login, so
  never while measuring.

## The game on this computer, unseen

A change of the game's code can be looked at here first, with no window, sound, save or network of
the desktop's: `build/aspect/pc.sh` (a draft on this computer only) runs a copy of `gamefiles/`
under `Xvfb` with its own `HOME` and no network, and `both.sh` and `two.sh` give two copies, as
shipped and patched, the same keys and clicks and put their pictures side by side
(`docs/PORTLOG.md`, 2026-12-28). Focus the window first (`xdotool windowfocus`), since no window
manager does. Give the game no `-screen-fullscreen` (`docs/GAMEFACTS.md`). A patch written by
bytes is read back as C# with `build/dotnet-tools/ilspycmd` (`DOTNET_ROOT=$HOME/.dotnet
DOTNET_ROLL_FORWARD=Major`), and the IL of the whole file is compared: only the methods meant
may differ. Walk through a change of scene as well: the first level alone hid two faults.

## The second handheld (R36H, dArkOS4Clone)

`docs/PORTLOG.md` (2026-12-26) has what it showed: RK3326, 1 GB with zram, a Mali through SDL's
KMSDRM, 640x480. Its runner is a draft on this computer only, `build/r36h/scn.sh` (its usage is
its first lines; `build/r36h/dry.sh` proves it against a stand-in). What working there needs:

- **Its login goes on the command's own line** and into no tracked file:
  `DEVICE=<its address> DEVICE_USER=ark DEVICE_PASS=<dArkOS's stock password> tools/dev-ssh.sh ...`.
  SSH is off there until the owner turns on Enable Remote Services, which lasts until a restart.
- **It is shared.** Another project tests on it, from this computer. Before the first command
  that changes anything: `systemctl is-active emulationstation`, the journal's
  `systemctl stop emulationstation` and `Accepted password` lines, and the owner's word that it
  is free. A copy over Wi-Fi or a login spoils a measurement running there.
- **`harbourmaster` changes the card whatever it is asked**, `--help` included: PortMaster's
  first start, and a `# PORTMASTER:` line and two `port.json` keys for every port in the ports
  folder, other projects' too. Say so first. Never pipe it into `head`.
- **Start the port as its menu does**: EmulationStation stopped, since it holds the display,
  then `sudo perfmax performance "<launcher>"; nice -n -19 "<launcher>"; sudo perfnorm` with no
  terminal and the menu's environment, detached, the menu started again whatever happens.
  `scn.sh setup` and `scn.sh run` do that. From a shell alone the clocks are the idle ones.
  Never a GBM or EGL program of one's own on this Mali: upstream saw the kernel fail on one.
- **Buttons.** The pad is `/dev/input/event2`: A 305, B 304, X 307, Y 308, the d-pad 544 to
  547 (up, down, left, right), Select 704, Start 705. `scn.sh press-a` presses A only while
  PortMaster's patcher runs, `scn.sh press` only while the game does; nothing is pressed while
  the menu is up. `--presses` and `scn.sh step` are `ua_host`'s script presses
  (`UA_INPUT_SCRIPT`'s syntax): they move the game and prove nothing of the pad. What the pad
  does is proven on its node (`build/r36h/btn.sh`), by the log's `a down: key 96` lines.
- **The map is by the printed letters there**: the game's A is the button printed A, where the
  Smart Pro's is the bottom one, printed B (`docs/PORTLOG.md`). Say which handheld a letter is
  of.
- **The panel** is `scn.sh panel <name>`, read from KMS whoever draws. The game's own
  screenshot is the same picture there.
- **Read the sticks before a run is trusted**: `build/r36h/absinfo.py` on the handheld. On
  2026-12-26 they read as pushed, and the game's menu cursor stayed on its top entry. A run can
  leave them out: `"SDL_GAMECONTROLLERCONFIG=$(cat build/r36h/mask-sticks.map)"`, one more line
  of its `port.env`. Say so with its results.
- **The game's first screens** come at every start until the tutorial is finished, at
  1024x768. The port's setup packs the game by the GPU (`port/hooks/blit-by-gpu.sh`, its
  `pre_convert` hook): `--blit auto` where PowerVR's driver runs, which scales them on the
  Smart Pro, and `--blit always` everywhere else, which scales them here, where Unity's Auto
  does nothing (`docs/UPSTREAM.md`, 20 and 24). The card has that package, set up, since
  2026-12-27: they are whole here, at 0.625 of their size. By script: `a`, four `down`, `a`,
  `left`, `a`, each proven by a screenshot, since a press can be lost: `build/r36h/tut.sh`
  goes that way into the tutorial's level and leaves 130 s there with no login.
- **A package through its setup without hands**: `build/r36h/setup-go.sh <zip> <name>` is the
  deploy, A at the patcher's three stops (each after a look at the setup's log) and the start
  after the setup, left at the game's first screen for a read of the panel: 18 minutes.
  `build/r36h/cool-tut.sh <name>` waits for the SoC to be under 64 C, then runs `tut.sh`:
  the same start for runs that are compared.
- **With the tutorial finished** (the owner's data since 2026-12-28) a copy of the player's data
  starts at the title and `tut.sh` does not get through. `build/r36h/floor.sh <name>` is a new
  floor 1-1 with its map, inventory, stats and pause menu; the Home Base is `100:a 106:up 112:up
  118:up 124:up 130:a 138:a`, standing from 215 s on. `up` and not `down`: a first `down` moves the
  cursor two rows there. For the first screens make an empty folder `.scn/<name>` on the card and
  leave `--fresh` out. Have a screenshot at the end of every measured run: one figure of that
  day was a menu's.
- **Heat and memory belong to every figure.** The SoC stands at 81 to 85 C in play and the
  kernel holds the clock down; nearly half of the game lies in zram. `scn.sh` writes both every 5 s
  (`scn-mem.log`), and `build/r36h/runsum.py <run> <from s> <to s>` sums a stretch up.
- A run's data folders and files in `/tmp` go with `scn.sh clean`. The present thread leaves
  `wshot-<n>.ppm` beside the screenshots: `scn.sh fetch` takes them too.

## The public repository and its releases

`origin` is github.com/JuggyMcNutty/portmaster-streetsofrogue, public since 2026-12-26. A push
and a release are the owner's word each time (rule 6).

- **Before a push**: `tests/run.sh` with the new files staged. Its hygiene check refuses a home
  folder's path in a tracked file: write `$HOME`.
- **`refs/backup/main-before-scrub`** is this checkout's history from before the first push; its
  plan has this computer's home folder in eight lines. It is never pushed: push `main` and a
  tag by name, never with `--mirror`.
- **A release** has the first one's shape (`2026.12.26`): an annotated tag by date on `main`'s
  head, marked pre-release, `port/out/streetsofrogue.zip` as its one file, and notes with the
  zip's sha256, what was run with it and what was not. Before it: `pmu port new` changes
  nothing, `tools/pkg-names.sh` on the zip, both rehearsals, and a setup on the handheld with
  that very zip. Afterwards download the file without a login and compare its sha256.
- **Around a release** (as on 2026-12-27): the README's Status and Install say what the release
  is, in the commit the tag goes on. The notes follow the last release's
  (`gh release view <tag> --json body`), a paragraph a line, and say how the game is set up again
  over an installed release: the game copied in again and `.setup_done` deleted, since the
  launcher runs the setup only without that file. Run pmcheck on the zip (`build/pmcheck/.venv`).
  The post for PortMaster's testing channel is a draft for the owner
  (`build/testing-thread-post-<tag>.txt`: what ran where, then `port/testing_thread.txt` with
  the release's link), written under PortMaster-New's `AGENTS.md` and `CONTRIBUTING.md` as they
  read that day. No box of its lists is ticked for him.
- `tools/dev-ssh.sh` and the plan carry the handheld's address on the owner's network and
  spruceOS's stock login, as the plan decided. Any other password stays out of tracked files:
  it goes on the command's own line.

## Commands

```sh
. tools/env.sh                 # docker (podman), pmu, PMUNITY, DONORS, PM_7ZZ, DOTNET
tests/run.sh                   # the checks that need no handheld and no container engine
tests/docker-shim.sh           # after a change to tools/bin/docker
tools/bootstrap.sh             # deps/portmaster-unity at the pinned commit
tools/aspect-il.py             # the 4:3 picture's bytes, as port/patch/assembly-csharp.sh carries them
tools/donors.sh                # donors/, by Unity's editor, at paths that name nobody
tools/pkg-names.sh port/out/streetsofrogue.zip    # before a zip goes anywhere: does it name this computer?
tools/dev-ssh.sh tools/tsp-facts.sh > build/tsp-facts.txt    # the handheld's facts
```
