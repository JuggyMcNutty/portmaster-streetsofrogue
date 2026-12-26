# Port log

One entry per problem met on the way, newest last: the date, what was seen (the log's own line),
the cause, the fix (a `port.toml` key, a hook, an upstream change) and how it was proven.

## 2026-12-24: the first launch on the TrimUI Smart Pro, from GOG's installer

Not a problem: the record of the first run. The handheld's clock is its own.

- The setup: `== 01:28:03 unpacking streets_of_rogue_v99i_83702.sh` to
  `== 01:31:50 setup finished: 365 MB.`, 3 min 47 s. The packing took 3 min 17 s of it.
- `learning run: done after 90 s (log: learn.log)`.
- `[display] auto: fbdev (/dev/fb0 and an fbdev-only libEGL)`.
- `[input] pad 0: "Xbox Wireless Controller" (SDL "Xbox 360 Controller", 045e:028e)`.
- `[Steamworks.NET] SteamAPI_Init() failed.`, as on a PC without Steam, and the game goes on.
  Neither log has a call into Epic's SDK. The only library the game misses is GOG Galaxy's
  (`DllNotFoundException: GalaxyCSharpGlue`), which neither copy ships.
- The owner saw the setup's progress, the game running once by itself, then the game. The
  picture was whole, upright and in the right colours. The pad moved through the menus and the
  bottom face button confirmed. The sound was clean. In play the left stick moved and the right
  stick aimed. spruceOS's menu came back after Quit. To the eye it was "playable but not smooth".

## 2026-12-24: 10 frames a second at the title, 19 in play

Seen with nobody touching the pad at the first screen, for four minutes on end:
`[fps] 9.9 fps, frame 101.0 avg / 114.0 p99 / 114.0 worst ms`. In a floor:
`[fps] 19.4 fps, frame 51.5 avg / 78.8 p99 / 82.7 worst ms`. The game had four cores at 1.8 GHz
(`performance`); the handheld was at 61 C at the title and 73 C in play.

How it was measured: portmaster-unity's sampling profiler (`UA_PROF=250`), one recording of 20 s
at the title and one in a floor, read with `pmu-dev profsum`, and the CPU time of every thread
over 5 s (`tools/tsp-threads.sh`). `AGENTS.md`, "Measuring on the handheld", has the steps.

What the recordings show:

- **At the title the frame waits for the GPU.** The whole game uses 0.7 of one core. UnityMain is
  blocked for 76 % of the time, waiting for the render thread to present the frame before
  (`GfxDeviceClient::WaitForPendingPresent`). The render thread is blocked for 67 % of the time
  in an `ioctl` of PowerVR's driver, waiting for a fence.
- **In play two threads are full.** Of each 52 ms, UnityMain is on a CPU for 44 ms and the render
  thread for 45 ms. Neither has one large item. By the code the samples fell in:

  | UnityMain, 44 ms | | The render thread, 45 ms | |
  |---|---|---|---|
  | Unity's drawing code: render loops, materials, culling | 10 ms | PowerVR's driver, in user space | 16 ms |
  | the game's and Unity's C# | 7 ms | the driver's kernel calls | 7 ms |
  | Mono's runtime | 4 ms | copying memory | 7 ms |
  | UI canvases | 3 ms | Unity's own OpenGL ES code | 6 ms |
  | transforms and game objects | 3 ms | the rest | 9 ms |
  | input, 2D physics, animation and audio | 5 ms | | |
  | calling the scripts | 2 ms | | |
  | the rest | 10 ms | | |

  By OpenGL ES call, the render thread's largest are the draws (10 ms), the changes of render
  target (7 ms), mapping buffers (3 ms) and clearing (2 ms). Unmapping buffers is on the stack
  in 18 % of its samples.
- **The frame time moves in steps.** The medians are 101.0 ms and 50.4 ms, six and three steps of
  16.8 ms: the game runs with `vSyncCount 1`. A frame that needs 45 ms is shown after 50.
- **The exception in every frame is not the cause.** `GalaxyManager.Update` throws
  `DllNotFoundException: GalaxyCSharpGlue` each frame (6,338 times in 6,210 frames). Throwing and
  logging it is on the stack in at most 3.3 % of UnityMain's samples, under 1.5 ms a frame. It
  does fill the log: 6.5 MB in 8 minutes.
- **Five of portmaster-unity's speed layers did not take effect** on this player, by the log's
  own lines: `UA_GLES_POOL` and `UA_PRESENT_SYNC` ("this libunity.so is not one whose ... was
  read"), the code layout ("no list for build id a01e11a9..."), Mono's
  `cached invoke: off (the runtime has no mono_unity_runtime_invoke_info)`, and `UA_GL_ARENA`:
  the launcher sets it and the driver has `GL_EXT_buffer_storage`, but no `[glarena]` line was
  ever printed. Its code opens the arena at the first `glBufferData` with a dynamic or stream
  usage on the vertex or index target. Why that never came is not known yet.

The cause is therefore not one thing: the title is limited by the GPU, play by two threads that
each need about 45 ms. No fix is made. Open, in the order of their cost:

1. The game's own Settings, Graphics: it has a lighting and a VSync choice. What they change on
   this handheld is not measured.
2. Why the arena did not open, and the missing rows for Unity 2022.3.60f1: both are changes to
   portmaster-unity.

## 2026-12-24: `cksum: command not found`, so the learning run never comes again

Seen at the top of every `log.txt`:
`/mnt/SDCARD/Roms/PORTS/Streets of Rogue.sh: line 133: cksum: command not found`, twice.

The launcher decides on a learning run by a stamp: the checksums of `ua_host` and of itself, and
the time of the setup's marker. spruceOS 4.4.2 has neither `cksum` nor `stat` as a command (its
busybox has both as applets), so `data/learn.stamp` holds three empty fields, the same at every
start. The first learning run happens; none follows a new `ua_host`, a new launcher or a second
setup.

No fix here: the launcher is generated, and the stamp is portmaster-unity's. `md5sum` is on this
firmware. Task 4.9 of the plan expects a learning run after the second setup: on this handheld
there will be none.

## 2026-12-24: what `pmu diagnose` said of the first logs

- `stack-trace-every-log`, with the fix
  `[convert.settings] stack_trace_types = [1, 1, 0, 0, 1, 1]`. Not made yet: it needs the setup
  again, and the profile puts all of the logging under 1.5 ms a frame.
- `setup-oom-killed`, at `line 113: 15621 Killed  $GPTOKEYB "$LOVE_GPTK"`. A false match: that is
  the shell's notice for the setup screen's own gptokeyb, ended when the setup closes. The
  handheld had 1.5 GB of memory available in play.

## 2026-12-25: the game's own Lighting Type decides the frame rate

Measured in runs without hands (`tools/tsp-scn.sh`): the installed game, on the charger, nobody
at the pad, each run on its own copy of the player's data. Frames a second and the median frame:

| | Lighting Type Full, as the game starts | Medium | None | Full, drawn at 640x360 |
|---|---|---|---|---|
| the title, untouched | 9.9, 100.9 ms | 10.0, 100.5 ms | 9.9, 100.9 ms | 25.9, 33.9 ms |
| the Home Base, standing still | 15.3, 67.0 ms | 17.4, 52.8 ms | 29.7, 33.7 ms | 19.4, 50.8 ms |
| Quick-Start's character screen | 12.4, 82.3 ms | | 20.0, 50.4 ms | |
| floor 1-1, standing still | 19.1, 50.6 ms | | 29.7, 33.6 ms | |
| floor 1-1, walking in a square | 17.1, 57.8 ms | | 29.6, 33.6 ms | |

Every Quick-Start makes a new floor, so the two floors of a column are not the same one. The
log's own lines, standing in a floor: `[fps] 19.1 fps, frame 52.4 avg / 74.8 p99 / 80.4 worst ms`
with Full, `[fps] 29.7 fps, frame 33.7 avg / 39.4 p99 / 40.2 worst ms` with None. Each of the two
walks at None, of two minutes, had one frame of 0.36 to 0.38 s.

Where the time goes, by portmaster-unity's trace of one frame (`UA_GL_TRACE`, with `glFinish`
after each pass) and its profiler:

- **With Full the frame is the GPU's.** The Home Base is drawn in 12 passes, and the GPU needs
  67.2 to 67.6 ms for them: the frame's own 67.1 ms. The pass with the scene's 107 to 118 draws
  takes 13.7 ms and the last one, to the screen, 7.4 to 7.8 ms. The other ten take 46 ms: one of
  10 draws into a texture of 392x308 takes 19.0 to 19.2 ms, three over the whole screen 19.4 to
  19.7 ms together, six small ones 7 ms.
- **With None the frame is one pass**, straight to the screen: 109 draws in a floor, 21.4 to
  21.9 ms of the GPU. The two threads need as long: UnityMain is on a CPU for 24.5 ms of each
  frame and the render thread for 21.3 ms, half of that in libc (a recording of 20 s while
  walking). All three are over one step of 16.8 ms and under two, so a frame is shown at every
  second step: 29.7 a second.
- **The title is slow at every setting.** Its last pass has 424 to 442 draws and takes 78.7 to
  100.9 ms of the GPU. At a quarter of the pixels (`UA_RENDER_SIZE=640x360`, scaled up by the
  GPU) it runs at 25.9 fps. The Home Base with Full gains less there: 19.4 for 15.3.
- **Nothing else moved it.** The game's own VSync set to Off (the host's line at the next start
  still reads `vSyncCount 1`), `UA_SWAP_INTERVAL=0` (`[gl] swap interval 0: set`) and
  `UA_FB_FLIP=mailbox` (`[fbdev] the EGL driver presents the whole screen itself (mailbox flips
  before)`) each left the floor at None at 29.7: a frame at every second step.
- A screenshot asked for through `shot.req` at a render size is a quarter of the scaled picture
  (`docs/UPSTREAM.md`, 13). What the panel showed was read from `/dev/fb0`: the whole picture.

No fix is made. The setting is the game's own (Settings, Graphics, Lighting Type; saved at once,
used from the next start), and changing it runs into the crash of the next entry. Whether the
port should start with None on this handheld is not decided. Not measured: a busy floor at None,
which takes someone playing. Sixty frames a second are out of reach here: at None the GPU and
both threads each need more than one step.

## 2026-12-25: back to the main menu, and the picture stands still

Seen three times in three tries, in runs without hands: twice when the Graphics menu was closed
with a new Lighting Type, where the game goes back to its main menu by itself, and once through
the pause menu's Main Menu and Yes. The third run's log: `LoadLevel:QuitToMainMenuClearStuff()`,
`SessionData:ClearData()`, then
`E/CRASH(30708): signal 11 (SIGSEGV), code 1 (SEGV_MAPERR), fault addr --------` in the thread
`Pathfinding Thr`, with `GC_thread_exit_proc+80`, `GC_unregister_my_thread_inner+20` and
`GC_destroy_thread_local+68` of `libmonobdwgc-2.0.so` on its stack. The game does not end. Its
last picture stays on the screen; SIGTERM had not ended it after 7 s, and SIGKILL did.

The cause: a thread of the game ends, and Mono's collector, as portmaster-unity builds it for the
2022.3 line, unregisters that thread a second time. Upstream met the same crash on its 6000.0 and
2021.3 lines and has a patch for each, and none for 2022.3 (`docs/UPSTREAM.md`, 12).

The new Lighting Type is saved before the crash: the next start has it.

No fix in the port: the library is portmaster-unity's, and the plan keeps fixes out of `deps/`.
Prepared for upstream and not sent: the branch `thread-exit-2022.3` of the checkout, one commit,
upstream's 2021.3 patch under the 2022.3 name. Mono built from that branch, and a package with
it, passed the setup's rehearsal. Neither has run on the handheld, so that the patch ends this
crash here is not proven. Until a fixed Mono is in the port, going back to the main menu ends the
session: the game has to be ended from outside (the exit hotkey; not tried in this state) and
started again.

## 2026-12-25: the exception in every frame, and a patch that leaves its call out

`GalaxyManager.Update` calls `GalaxyInstance.ProcessData()` and nothing else. GOG Galaxy's
library is in neither copy of the game, so the call throws `DllNotFoundException:
GalaxyCSharpGlue` in every frame: 5,852 times in the 5,679 frames of a five-minute run, where
35,120 of the log's 50,150 lines name Galaxy.

`port/patch/galaxy-quiet.sh`, an `assembly_patches` row in `port.toml`, turns the five bytes of
that call into `nop` while the setup converts the game. It changes only the
`Assembly-CSharp.dll` it knows by its checksum and passes any other through as it is.
`tests/galaxy-quiet.sh` proves the bytes. In the rehearsal with GOG's installer the setup's log
says `assembly patch Assembly-CSharp.dll: ok   GalaxyManager.Update: its call into GOG Galaxy's
absent library left out (5 bytes)`, the built game's `Update` is five `nop` and a `ret`, and the
IL listings of the games built with and without the patch differ in that method only. The
rehearsal with the Steam folder has the same line, and its built game is byte for byte the one
from GOG's installer (it ran with a package that also carried the Mono of the entry above).

It is a patch of the game's code, which the plan leaves to the owner. It is not on the handheld:
the game installed there is the one of 2026-12-24, without the patch. Without the row in
`port.toml` the port is as before.

## 2026-12-25: the second setup on the Smart Pro, from the Steam folder

Not a problem: the record of the second copy (Task 4.9 of the plan), with the owner's yes to the
patch of the entry above and to a Mono with upstream's thread-exit patch.

- GOG's installer, 2026-12-24: `== 01:28:03 unpacking streets_of_rogue_v99i_83702.sh` to
  `== 01:31:50 setup finished: 365 MB.` (the first entry).
- The Steam folder, 2026-12-25, set up over the first as upstream describes: the release
  unpacked over the port's folder, the folder's 199 files into `gamedata/` (154 s over Wi-Fi,
  every file's md5 the one here), the marker deleted, the port started as the menu starts it.
  `== 08:21:32 Unity's Android player 2022.3.60f1, from the port's donors` to
  `== 08:27:24 setup finished: 891 MB.`, 5 min 52 s; the packing took 5 min 39 s of it.
  `the game's data: gamedata/StreetsOfRogueLinux_Data`, no unpacking line, `Unity 2022.3.60f1`.
  The 891 MB count the runs' data folders under `.scn/` (414 MB).
- The package: built with `deps/portmaster-unity` on the branch `thread-exit-2022.3`
  (`tools/deps-fix.sh`), 39,598,303 bytes. The setup's log has
  `assembly patch Assembly-CSharp.dll: ok   GalaxyManager.Update: its call into GOG Galaxy's
  absent library left out (5 bytes)`.
- The built game on the card is byte for byte the one both rehearsals built:
  `StreetsofRogue.apk`, 337,969,041 bytes, md5 `4bcf3fec9e2cd305f5ce21b6d402d135`.
- No learning run followed, as the entry on `cksum` says.
- Nobody was at the handheld. PortMaster's patcher waits for A three times: after its greeting,
  at "Press A to start the patching process", and at "Press A to proceed to Streets of Rogue".
  The presses went to the pad's input node over SSH (`tools/tsp-press-a.sh` has the three
  writes that worked; the file itself has run against stand-ins only).
- Checked without eyes: the first screen is whole, upright and in its colours (a screenshot);
  the title's menu moves, and the bottom face button opens Start Game (presses through
  `input.req`); the left stick walks the character (a scripted run). While the title showed, the
  sound device had a stream running at 48 kHz with its pointer moving
  (`/proc/asound/card0/pcm0p/sub0/status`). Not checked: what it sounds like, the pad's own
  buttons, the right stick. `ua_host` and the launcher are the files of the first run, where
  the owner judged all three.
- The saves: the three files of `data/external/CloudData` (`GameSettings.dat`,
  `GameUnlocks.dat`, `SavedGame.dat`) have the same checksums before and after. Elsewhere in
  `data/`, the game's copy of `Assembly-CSharp.dll` is now the patched one, the PlayerPrefs
  file changed, and Unity's analytics added 12 files.
- The Character Pack: `Checking folder for DLC: /mnt/SDCARD/Roms/ports/streetsofrogue/Character
  Pack/: False`, then `Character Pack DLC not found`. The game looks for a folder
  `Character Pack` in the port's folder. The Steam folder's own stayed in `gamedata/`, with the
  Linux player's two files (`docs/UPSTREAM.md`, 15). Nothing was moved.
