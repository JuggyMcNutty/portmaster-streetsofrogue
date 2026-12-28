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
at the pad, each run on its own copy of the player's data. The game had four cores at 2.0 GHz,
as this day's last entry found. Frames a second and the median frame:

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

Since the second setup the port has that Mono, with the owner's yes: the entry "both fixes on the
handheld".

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

The owner said yes on 2026-12-25, and the second setup applied it: the entry "both fixes on the
handheld".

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

## 2026-12-25: both fixes on the handheld

Not a problem: the proof the two entries before the last one were waiting for. Eleven runs
without hands followed the second setup. Each was ended by the game itself, with status 0 and no
`E/CRASH` line.

- **Back to the main menu.** `fin-quit`: Quick-Start, floor 1-1, the pause menu's Main Menu and
  Yes. Twenty seconds later the title's menu is on the screen, and a second Quick-Start from it
  stands in a second floor at 300 s. `fin-set-medium3`: the Graphics menu closed with Lighting
  Type changed from Full to Medium. The game loads its first scene again
  (`------- LOADED SCENE -------` a second time) and, 25 s after the close, shows its Settings
  menu over the title; it draws on for the 50 s to the run's end. Both ways crashed the game
  built at the bare pin.
- **The exception in every frame is gone.** One `DllNotFoundException: GalaxyCSharpGlue` is left
  in each run, from `GalaxyManager.Init` as the game starts: the game's own try, as on a PC
  without GOG Galaxy. A five-minute walk logs 3,311 lines and 268 KB where it logged 50,150
  lines and 5.6 MB.
- **The frame rates are the ones from before.** The Home Base with Full: 15.3 fps and a median
  frame of 67.1 ms (15.3 and 67.0 before). A walk in a floor with None: 29.7 fps and 33.7 ms
  (29.6 and 33.6).

## 2026-12-25: ten minutes in a floor, and the clock this day's runs had

Task 4.8 of the plan asks for ten minutes of play through several floors. Nobody was at the
handheld, so these are scripted: Quick-Start, then the character walks a square in the first
room of floor 1-1 from 170 s to the run's end at 700 s. Three runs on the charger, `ten-none`
and `ten-full2` within a minute of each other, `ten-full` a quarter of an hour before them.
From 160 s to the end:

| run | Lighting Type | frames a second | median frame | worst frame | the 10 s windows |
|---|---|---|---|---|---|
| `ten-full` | Full, as the game starts | 16.0 | 62.5 ms | 114.7 ms | 15.6 to 16.5 fps |
| `ten-none` | None | 29.7 | 33.7 ms | 65.8 ms | 29.5 to 29.7 fps |
| `ten-full2` | Full, another floor | 16.7 | 59.0 ms | 118.2 ms | 16.5 to 17.4 fps |

Twenty lines in a row of `ten-full2`, as the launcher asks for one every 10 seconds:

```
[fps] 16.7 fps, frame 59.8 avg / 78.1 p99 / 83.8 worst ms, late 168 hitch 153, gc 0 heap 256 MB (168 frames, 2066 total, 181 s) rss 1101 MB, p50 58.2 p90 72.2 ms
[fps] 16.7 fps, frame 60.0 avg / 78.6 p99 / 83.0 worst ms, late 167 hitch 151, gc 0 heap 256 MB (167 frames, 2233 total, 191 s) rss 1101 MB, p50 59.3 p90 71.1 ms
[fps] 16.7 fps, frame 60.0 avg / 81.4 p99 / 83.5 worst ms, late 167 hitch 161, gc 0 heap 256 MB (167 frames, 2400 total, 201 s) rss 1101 MB, p50 58.7 p90 70.3 ms
[fps] 16.7 fps, frame 59.8 avg / 75.9 p99 / 81.1 worst ms, late 168 hitch 154, gc 0 heap 256 MB (168 frames, 2568 total, 212 s) rss 1101 MB, p50 58.9 p90 68.8 ms
[fps] 16.7 fps, frame 59.9 avg / 79.3 p99 / 79.7 worst ms, late 167 hitch 157, gc 0 heap 256 MB (167 frames, 2735 total, 222 s) rss 1101 MB, p50 58.5 p90 69.7 ms
[fps] 16.7 fps, frame 60.0 avg / 80.9 p99 / 81.1 worst ms, late 167 hitch 157, gc 0 heap 256 MB (167 frames, 2902 total, 232 s) rss 1101 MB, p50 59.0 p90 70.4 ms
[fps] 16.7 fps, frame 59.9 avg / 79.3 p99 / 89.7 worst ms, late 168 hitch 154, gc 0 heap 256 MB (168 frames, 3070 total, 242 s) rss 1101 MB, p50 57.8 p90 71.6 ms
[fps] 16.7 fps, frame 59.9 avg / 78.5 p99 / 82.8 worst ms, late 167 hitch 157, gc 0 heap 256 MB (167 frames, 3237 total, 252 s) rss 1101 MB, p50 59.5 p90 69.1 ms
[fps] 16.7 fps, frame 59.9 avg / 87.3 p99 / 88.6 worst ms, late 167 hitch 159, gc 0 heap 256 MB (167 frames, 3404 total, 262 s) rss 1101 MB, p50 59.0 p90 68.5 ms
[fps] 16.7 fps, frame 60.0 avg / 76.5 p99 / 77.1 worst ms, late 167 hitch 159, gc 0 heap 256 MB (167 frames, 3571 total, 272 s) rss 1101 MB, p50 59.4 p90 69.7 ms
[fps] 16.6 fps, frame 60.1 avg / 82.7 p99 / 85.8 worst ms, late 167 hitch 160, gc 0 heap 256 MB (167 frames, 3738 total, 282 s) rss 1101 MB, p50 59.0 p90 68.9 ms
[fps] 16.7 fps, frame 59.9 avg / 78.0 p99 / 84.9 worst ms, late 168 hitch 160, gc 0 heap 256 MB (168 frames, 3906 total, 292 s) rss 1101 MB, p50 57.9 p90 71.1 ms
[fps] 16.7 fps, frame 59.8 avg / 80.9 p99 / 86.6 worst ms, late 168 hitch 146, gc 0 heap 256 MB (168 frames, 4074 total, 302 s) rss 1101 MB, p50 59.2 p90 71.7 ms
[fps] 16.6 fps, frame 60.2 avg / 78.6 p99 / 79.1 worst ms, late 167 hitch 157, gc 0 heap 256 MB (167 frames, 4241 total, 312 s) rss 1101 MB, p50 58.5 p90 72.0 ms
[fps] 16.7 fps, frame 60.1 avg / 76.6 p99 / 83.2 worst ms, late 167 hitch 164, gc 0 heap 256 MB (167 frames, 4408 total, 322 s) rss 1101 MB, p50 59.0 p90 68.0 ms
[fps] 16.7 fps, frame 59.8 avg / 78.5 p99 / 78.8 worst ms, late 168 hitch 161, gc 0 heap 256 MB (168 frames, 4576 total, 332 s) rss 1101 MB, p50 58.5 p90 68.3 ms
[fps] 16.6 fps, frame 60.2 avg / 78.5 p99 / 86.6 worst ms, late 167 hitch 162, gc 0 heap 256 MB (167 frames, 4743 total, 342 s) rss 1101 MB, p50 59.1 p90 69.7 ms
[fps] 17.4 fps, frame 57.4 avg / 76.2 p99 / 77.4 worst ms, late 175 hitch 141, gc 0 heap 256 MB (175 frames, 4918 total, 352 s) rss 1101 MB, p50 55.3 p90 71.0 ms
[fps] 16.7 fps, frame 60.0 avg / 80.1 p99 / 83.8 worst ms, late 167 hitch 156, gc 0 heap 256 MB (167 frames, 5085 total, 362 s) rss 1101 MB, p50 58.9 p90 71.2 ms
[fps] 16.7 fps, frame 60.0 avg / 77.4 p99 / 79.6 worst ms, late 167 hitch 163, gc 0 heap 256 MB (167 frames, 5252 total, 372 s) rss 1101 MB, p50 58.7 p90 69.0 ms
```

With None, 49 of the 52 lines read `29.7 fps`, two 29.6 and one 29.5.

- **Memory** does not grow in the floor: `rss 1092 MB`, `rss 1061 MB` and `rss 1101 MB` in every
  line of the three runs from 160 s on, `heap 256 MB`, and no collection of Mono's (`gc 0`).
  After the third run the handheld had `MemAvailable: 2784216 kB` and `SwapFree: 1047308 kB`.
- **Temperatures**, CPU, GPU and memory: 65.4, 66.2 and 66.2 C 42 s after `ten-none` ended.
  77.3, 72.3 and 74.2 C half a minute after `ten-full2`, the second session in a row, and just
  after the fetch of its log, which heats the CPU's sensor by itself (65.4 to 70.6 C the time
  before). The handheld throttles from 80 C; no window of a run shows a falling rate. The
  reading after `ten-full` was taken a quarter of an hour late and says nothing.
- **Versions**: TrimUI's firmware 1.1.1, spruceOS 4.4.2, PortMaster 2026.12.16-1557.
- Not done, because it takes someone playing: several floors, a busy floor, a fight.

**The CPU mode was Overclock, not Performance.** The probe, run again for this entry, printed
`"selected": "Overclock"` for the Ports system where the first probe had `Performance`. The
menu rewrote `Emu/PORTS/config.json` on 2026-12-24 at 12:08, a minute after the profiled session
of the entry "10 frames a second at the title, 19 in play" had ended. That entry's numbers are
therefore of four cores at 1.8 GHz, as it says, and everything measured after it, all of
2026-12-25, of four cores at 2.0 GHz: `cpu0: 2000000 kHz now, 408000 - 2000000, governor
performance` in a run of that evening (`tools/tsp-threads.sh`), and
`CPU Mode now locked to OVERCLOCK: 0123 @ 2000000` in spruceOS's log at each start. Nobody had
looked: the probe was not run again before the day's measurements, and
`tests/tsp-assumptions.sh` reads the last probe's output.

Measured again at the Performance mode's clock, spruceOS's own setting for ports: the same walk
for two minutes, with `scaling_max_freq` set to 1800000 once the game ran
(`tools/tsp-perf-clock.sh`). The menu's setting was left as it is.

| floor 1-1, walking | four cores at 2.0 GHz | at 1.8 GHz |
|---|---|---|
| Lighting Type None | 29.6, 29.7 and 29.7 fps in three floors; 33.6 to 33.7 ms | 29.7 fps, 33.6 ms |
| Lighting Type Full | 16.0, 16.7 and 17.1 fps in three floors; 57.8 to 62.5 ms | 18.8 fps, 51.8 ms |

The clock moves neither. With None the frame is shown at every second step of the display at
both clocks. With Full it waits for the GPU, and the floor decides: every Quick-Start makes
another.

What the port does about the frame rate: its two READMEs say what Lighting Type costs and where
the setting is. The port starts with the game's own setting, Full.

## 2026-12-26: the Character Pack

The Steam copy has the game's DLC, and the game on the handheld did not: every log had
`Checking folder for DLC: /mnt/SDCARD/Roms/ports/streetsofrogue/Character Pack/: False` and
`Character Pack DLC not found`. The pack is one file, `Character Pack/CharacterPack.dat`
(390,260 bytes), beside the data folder in the game's folder. The game looks for it in the
folder it runs in, which on the handheld is the port's, and the setup had left it where the
player put it, in `gamedata/` (`docs/UPSTREAM.md`, 15).

- **The cause, before any fix**: two runs of 150 s to the character screen, each on a new copy of
  the player's data (`build/scn/dlc-without`, `dlc-with`), the second with the file copied by hand
  into the port's folder. Its log: `Checking folder for DLC: ...: True` and
  `Loaded Character Pack DLC (Folder)`. The character screen has 26 characters without the file
  (three rows of eight and two) and 32 with it.
- **The fix** is the port's own step at the setup's end, `port/hooks/character-pack.sh`
  (`port.toml`, `files.hooks`, `post_install`). It copies the player's file to
  `Character Pack/` in the port's folder: from beside the data folder, from `gamedata/` itself,
  or out of GOG's installer of the pack, read as a zip and never run. A copy without the pack
  gets no file. The game's own check is as it was. `tests/character-pack.sh` runs the hook as
  the setup sources it, with stand-in files (nine cases, written first).
- **Not tried: GOG's own installer of the pack.** There is none here. The test's installer is
  made as GOG's are (a script with `MojoSetup` in it and a zip behind it, the file under
  `data/noarch/game/`); the READMEs say so, and what to do if the pack does not show.
- **Rehearsed** from both copies (`tools/port/rehearse.sh`, 301 s and 305 s): from the Steam
  folder the port's folder has the file, byte for byte; from GOG's installer of the game, which
  has no pack, no folder is made and the setup's log says `the Character Pack: not in this copy
  of the game`. The built game is the same file as in every rehearsal before
  (`StreetsofRogue.apk`, md5 `4bcf3fec...`).
- **On the handheld**, the third setup, from the Steam folder (6 min 17 s, the A button pressed
  by `tools/tsp-press-a.sh`): `the Character Pack: found in your copy (gamedata/Character
  Pack/CharacterPack.dat); its file is now where the game looks for it`. The game on the player's
  own data, left at its title and ended from outside: `Loaded Character Pack DLC (Folder)`, the
  three save files as they were. A run to the character screen (`build/scn/dlc-setup`): 32
  characters.

## 2026-12-26: upstream's newer launcher, and what pmcheck says now

Upstream's head (`1d69e78b9147`, 2026-12-24) has a launcher that sets no `HOME` and no SDL
driver for the learning run: two of the three errors of pmcheck that were the template's
(`docs/UPSTREAM.md`, 16). The pin moved there (`deps.lock`).

- **Built again**: `ua_host` (`runtime/build.sh`, 7 min in the emulated container), pmu (its
  script does that by itself) and asmpatch (`tools/asmpatch/build.sh`: `port package` only warns
  that it is older than its sources, and packs the old one). Unity's Mono is the one built on
  2026-12-25, with the thread-exit patch (`libmonobdwgc-2.0.so`, md5 `7ee9f903...`).
- **`port new` changed the launcher alone**, by upstream's own change. asmpatch's thirteen new
  patches are all opt-in: the setup's log has 26 more lines and nothing else new, each patch
  named twice as `asmpatch: skip ... (opt-in: ...)`.
- **`min_glibc`**, the third error, is still upstream's. `port.json` is now the port's own file
  with `"min_glibc": "2.30"`, what `ua_host` and the Mono bridge ask for.
- **The package**: `port/out/streetsofrogue.zip`, 40,060,373 bytes, 48 entries, sha256
  `06a197deb8156c772b09d084deb8d5f7cb45b0b3636315a9fa3af6a641a73bbd`. A second `port package` of
  the same tree gives the same file, byte for byte.
- **Rehearsed** from both copies (314 s and 308 s, the two at once): as before, and the built game
  is still the same file. The pin's move changed nothing in the game that is built.
- **On the handheld**, the fourth setup, from the Steam folder (6 min 14 s), then the game on the
  player's data at its title (10.0 fps, the pack loaded, the saves as they were), then a run of
  345 s on a copy of that data (`build/scn/final-quit`): a floor at 165 s, the pause menu's Main
  Menu and Yes, the title's menu at 232 s, a second floor at 335 s. It ended by itself with
  status 0 and no `E/CRASH` line.
- **pmcheck 0.2.72 now**: `1 errors, 2 warnings, 8 notes` on the zip and `1 errors, 2 warnings,
  6 notes` with `--pr`. The error is the screenshot: 1280x720, where PortMaster asks for 4:3,
  captured and neither scaled nor cropped. This handheld's panel is 16:9, so that picture has to
  come from another handheld. The warnings: the screenshot's 434 KB, and the launcher's
  `UA_FPS` and learning switches, which are the template's.

## 2026-12-26: the donors named the computer they were built on

Found by looking, before the first release: the zip of the entry above had this computer's home
folder, and with it a login name, in two files, one inside each donor (`docs/UPSTREAM.md`, 19).
Unity's editor writes its own folder into the arm64 donor's `libil2cpp.so`, 22 times, and its
project's folder into the Mono donor's `Assembly-CSharp.dll`. The donors of 2026-12-24 were built
with the editor under the home folder, where the Unity Hub puts it, and the project in a
temporary folder that was under it too. That zip went nowhere.

- **The donors were built again** with `tools/donors.sh`: upstream's own `build.sh`, the editor
  bound to `/tmp/pmu-unity` by `bwrap` for the one command, its project under `/tmp/pmu-donor`.
  33 s for the Mono donor and 53 s for the arm64 one; the editor took its licence with the
  Unity Hub closed. Against the first pair each donor has the same entries (30 and 116), and
  only its signature, four files of the small game's own data and the one file that held the
  path differ: Unity's player is the same, byte for byte.
- **`tools/pkg-names.sh`** unpacks a zip and the APKs in it and looks for the home folder, the
  login and the host's name. It names both donors in the zip of the entry above and nothing in
  the new one. Both scripts have their tests (`tests/donors.sh`, `tests/pkg-names.sh`), and
  `hygiene.sh` now refuses a tracked file with a home folder's path: the plan had eight, which
  read `$HOME` since the history was rewritten for it, once, before its first push.
- **The package**: `port/out/streetsofrogue.zip`, 40,061,643 bytes, 48 entries, sha256
  `6cec44583513ec780a19e0d5e1352b3ee38bd644548787b743821842ea62ce93`. Against the zip of the
  entry above only the two donors differ.
- **Rehearsed** from both copies (308 s and 302 s): as before. The built game is the same file
  (md5 `4bcf3fec...`), and what the setup installs is the same, file for file, as from the zip
  of the entry above (75 files; the two logs and the learning run's stamp aside).
- **On the handheld**, the fifth setup, with this zip and the Steam folder (6 min 17 s): the
  Character Pack found and put in place; then the game on the player's data at its title: the
  pack loaded, 10.0 fps, `CPU Mode now locked to PERFORMANCE: 0123 @ 1800000`, ended from outside
  with status 0, the three save files as they were. Every file the setup installed on the card
  is the rehearsal's; the card has its own logs besides, and GOG's `goggame-1602894919.info`
  since the first setup. No floor was run with this zip: what it installs is what the fourth
  setup installed, and `final-quit` ran on that.

## 2026-12-26: the first release, and what upstream was told

At the owner's word. Nothing here changes the port: the zip is the one of the entry above.

- **The repository** is public: github.com/JuggyMcNutty/portmaster-streetsofrogue, with `main`
  and one tag. Before the first push the history was rewritten once, for the plan's eight lines
  with a home folder's path. The history as it was stays in this checkout only, as
  `refs/backup/main-before-scrub`.
- **The release** `2026.12.26`, a pre-release: `streetsofrogue.zip`, 40,061,643 bytes, sha256
  `6cec44583513ec780a19e0d5e1352b3ee38bd644548787b743821842ea62ce93`. Downloaded again
  afterwards, with a login and without one: the zip the fifth setup ran, byte for byte.
  `tools/pkg-names.sh` finds nothing in it.
- **Upstream's pull request 58**: the thread-exit patch for the 2022.3 line with its symptom's
  row, its doc lines and the game's row (`docs/UPSTREAM.md`, 12), prepared and posted by
  upstream's `pmu contribute` after its tests had passed. Open and without a review as this is
  written.
- **Upstream's issues 59 to 66**: seven reports of one bug each, and the port's own report,
  which tells the rest (`docs/UPSTREAM.md` has the list). Before the last one went out its
  figures were held against this log and the pinned source, and two were corrected: the clock
  most of the frame rates were measured at (2.0 GHz, not 1.8), and one line of `port check`'s
  output that was not the tool's own. `port check` run again at the pin prints what it printed
  on 2026-12-24, less one progress line.
- **The setups' times**, read from the handheld's `patchlog.txt`, which keeps every setup's
  steps: 3 min 47 s from GOG's installer, then 5 min 52 s, 6 min 17 s, 6 min 14 s and 6 min 17 s
  from the Steam folder.
- **Left for the owner**: the post in PortMaster's testing channel (`port/testing_thread.txt`,
  with the release's link in the place of its placeholder), and a play of this build by hand:
  the buttons against the README's table, several floors, a fight. Before a pull request to
  PortMaster-New, the screenshot and a cover. For the screenshot upstream's `docs/porting.md`
  wants a capture that is neither scaled nor cropped, so one from a 4:3 screen; PortMaster's
  pmcheck asks for 640x480 and under 100 KB, which a centred 4:3 cut of this handheld's capture,
  scaled down, would also be. Which of the two is the owner's to say.

## 2026-12-26: the release on an R36H under dArkOS: 640x480, 1 GB, a Mali

The second handheld, and three things the first one could not show: a 640x480 panel, 1 GB of
memory, and a Mali drawn through SDL's KMSDRM instead of the framebuffer. The zip is the
release's. Everything was run over SSH with the menu stopped, nobody at the handheld: the panel
was seen through its captures only, nobody heard it, and nobody played. The runs' logs are under
`build/r36h/runs/`, on this computer only.

- **The handheld**: GameConsole R36H, dArkOS4Clone 20261126 (Debian 13, glibc 2.41, kernel
  5.10.252). RK3326: four Cortex-A35, 1296 MHz at most. 992,104 kB of memory and 1 GiB of zram
  swap. Mali-G31 with ARM's own driver through GBM, a DSI panel of 640x480 at 77 Hz. PortMaster
  2026.09.13-0343, which calls the device G350.
- **Installed as a tester would**: `harbourmaster install "<the release's link>"`. The 48 files
  on the card are the zip's, but for the line PortMaster writes into a launcher and the two keys
  it adds to `port.json`. Its one warning: `Port streetsofrogue.zip has
  streetsofrogue/setup/files/galaxy-quiet.sh inside, this can cause issues.` It warns of any
  `.sh` below a port's folder.
- **What that command did besides.** It was PortMaster's first start on this card: it unpacked
  its Python libraries and fetched its lists. And it took the other port in the ports folder
  for its own: a `# PORTMASTER:` line into `Deus Ex.sh`, the keys `status` and `files` into
  `deusex/port.json`. Those files are another project's, under test there that afternoon. The
  end of the copy of the game's data over Wi-Fi and some logins fell into its runs as well: its
  menu was stopped at 15:26:38 and 15:29:36, the copy ran until 15:26:47 and the logins until
  15:30:02. Seen only afterwards. The two files were not put back; that project's own deploys
  have written both again since, and neither carries the line or the keys now.
- **The setup**, from the Steam folder (199 files, 391 MB, copied in 112 s). Started as
  EmulationStation starts a port, `sudo perfmax performance <launcher>; nice -n -19 <launcher>;
  sudo perfnorm` with no terminal, and A pressed three times on the pad's own node while
  PortMaster's patcher was in front. 10 min 17 s (16:41:57 to 16:52:14), `setup finished: 390 MB`,
  the Character Pack found. At least 272 MB of memory stayed available, 53 MB more went to
  swap, the SoC reached 85.0 C. The game file it built is the Smart Pro's byte for byte; of the
  69 files both handhelds have after a setup, 65 are the same and the other four are three logs
  and `port.json`.
- **The learning run** came once, 90 s long, and not at the next start of the port as
  installed: dArkOS has `cksum` and `stat` (`docs/UPSTREAM.md`, 1). While it ran the panel
  showed the game's first screen.
- **The display path**: `[display] auto: sdl (libEGL supports window systems
  (EGL_*_platform_gbm))`, `[display] SDL KMSDRM: EGL 1.5 Bifrost-"g29p1-12eac0" (ARM), Mali-G31,
  OpenGL ES 3.2 ...`, `[display] fullscreen 640x480, 77 Hz, swap interval 1`. The kernel's log of
  the afternoon has no line from the GPU's driver, no oops and no out-of-memory kill. Between
  SDL's two lines every log has `ERROR: Could not restore CRTC` once, and the launcher's output
  has it three times before the game starts and three times after it has ended. The picture
  came every time; the menu was stopped for every run, and the line's cause was not looked for.
- **The first screens are cut off.** The game's Linux build sets 1024x768 before it asks for a
  controller, at every start until its tutorial is finished (`docs/GAMEFACTS.md`). On this
  display path Unity then draws 1024x768 into the 640x480 window, and the panel shows the
  bottom left part of that picture (`docs/UPSTREAM.md`, 20). "Please select a controller" stands
  at the right edge with both its buttons in sight; the menu after it shows its five entries,
  their values cut off. A (Gamepad), down to Done, A: the game draws 640x480 and asks "Does this
  look OK? Reverting in 10 seconds." with No selected, so left and A. From there the picture is
  whole: the game's 16:9 with a bar above and below, its texts small and readable. With no
  answer the game goes back to 1024x768. What the Smart Pro's first screens showed on
  2026-12-24 was not captured; its panel is 720 lines high, fewer than 768.
- **Frame rates.** The level's lines are each from two minutes or more with no login, the SoC
  at 81 to 84 C and the CPU's clock held down by it (median 816 MHz of 1296). The first line is
  from 70 s of the port as installed, the second from 110 s with logins in between:

  | | frames a second | median frame |
  |---|---|---|
  | the first screens, 1024x768 cut to the panel | 17.3 | 56.8 ms |
  | the story's pages, 640x480 | 21.2 | 44.5 ms |
  | the tutorial's level, standing, as released (two runs) | 19.9 and 19.4 | 49.3 and 50.6 ms |
  | the same with `UA_PRESENT_THREAD=full` | 22.3 | 43.7 ms |
  | the same with that and `UA_GL_REC=auto` | 21.4 | 45.5 ms |

  Lighting Type was the game's own, Full, and all the level's runs had the sticks left out of
  the pad's mapping (below). With the present thread the window's picture is the game's frame,
  pixel for pixel. No floor, no fight and no Lighting Type None was measured.
- **Memory.** At its first screens the game holds 1,017 to 1,035 MB, 660 to 720 of them
  resident and the rest in zram; up to 1,226 MB while the tutorial's level loads; standing in
  the level 1,175 to 1,203 MB, 650 to 690 resident and 500 to 555 in zram. The least memory
  available was 39 MB, while the level loaded, and 71 MB in the measured stretches. Nothing was
  killed. That is more than the handheld has: the game runs there on this firmware's zram.
- **Heat.** 85 C in the setup, 81 to 85 C standing in the level and 86.5 C at the highest, the
  handheld on its charger the whole time. The kernel holds the clock down from there: 816 MHz
  in the middle of the level's samples, 408 at the lowest. With the menu in front the SoC took
  four minutes to fall from 72 to 66 C, so no run began cool.
- **This R36H's sticks read as pushed**, with the menu in front as well: at rest the left stick
  0.97 right and all the way up, the right one all the way right and 0.71 up (`EVIOCGABS`:
  1753, -1800, 1800 and -1270 of 1800). Its pad's driver holds 2397, 763, 819 and 2686 as the
  sticks' middles and reads 1756, 1774, 1746 and 1810 now; the journal's sudo lines since the
  start at 15:06 have no write to that driver but the menu's own two (`swap_ab`, `swap_xy`).
  The game is given those values (`[input] ... pad 0 axes: left 0.97 -1.00 right 1.00 -0.71`),
  and in its menus the cursor then stays on the top entry: one script of presses reached Done
  with the sticks left out of the pad's mapping and stayed on Gamepad Setup with them, and a
  second run with them never left that menu. So the measured runs left the sticks out (a line
  in the run's `port.env`), and as this handheld stands nobody gets past the first menu by
  hand. The driver was not touched: that is the owner's.
- **The pad's own buttons.** A run's presses are `ua_host`'s script's: they pass neither the
  pad's driver nor SDL's map. So two short runs pressed on the pad's own node. With the map
  as PortMaster gives it, 304 came as the game's B (`[input] 46.256 f682: b down: key 97 -> 1`)
  and left "Please select a controller" as it was; 305 came as its A (`a down: key 96`) and
  chose Gamepad. With the sticks left out of that map, 305 again, then 545 four times (`dpdown down: d-pad`) took the cursor from
  Gamepad Setup to Done, 305 there brought the question, and 546 (`dpleft`) moved it from No to
  Yes. The Yes itself came after the ten seconds, the stepping's fault. Not pressed: X, Y, the
  shoulders and triggers, up and right, and the sticks.
- **Here A is the button printed A.** The device tree names 305 `BTN-A`, 304 `BTN-B`, 307
  `BTN-X` and 308 `BTN-Y`, the driver's `swap_ab` and `swap_xy` are 0, and PortMaster gives the
  port its stock line for this pad, `a:b1,b:b0,x:b2,y:b3`. Its `mapper.py`, which makes a map by
  position, runs only where `~/.config/emulationstation/es_input.cfg` is; dArkOS keeps that
  file in `/etc/emulationstation`. So the game's A, B, X and Y are the buttons that carry those
  letters, and the game's own prompts are right. On the Smart Pro the map is by position: the
  bottom button, printed B, is the game's A. The port's README has its table from there (B
  interacts, A cancels, Y the inventory, X the missions), and on the R36H each of the four is
  the other letter (`docs/UPSTREAM.md`, 23). That this shell prints the letters where the
  device tree has them is the firmware's word, whose menu takes 305 as A; nobody looked.
- **Ending it.** Select and Start on the pad's own node end the game at once, with status 137.
  SIGTERM ends it with status 0. The menu came back after every run, its governors with it.
- **Left on the card**: the port and its game, set up, its saves as a first start leaves them.
  Nothing of the runs: their data folders and what they left in `/tmp` are gone, and
  EmulationStation's list has no line of them.
- **Left for the owner**: the sticks (a restart with the sticks let go, or the driver's
  `adc_cal`), then a play by hand. For the port: a way through the cut first screens (words in
  its README, or the game's 1024x768 patched to the screen's own size), its README's table of
  buttons, which is right only where the map is by position, `UA_PRESENT_THREAD` once the
  Smart Pro has shown it does nothing there, and the patch's file without `.sh`. Each makes a
  new package. For the screenshot the R36H gives 640x480 captures now.
- **Not run**: muOS. The RG40XX-H named with this test (muOS Funky Jacaranda, the R36H's GPU,
  no framebuffer device) is a tester's handheld, not the owner's: nothing was run on it. What
  the R36H can say for it is the display path, which here was SDL's KMSDRM and not the
  framebuffer.

## 2026-12-26, the evening: why the first screens are cut, and a next package

After the R36H's run the owner said yes to a next package (words for the cut first screens, a
table of buttons right on both kinds of map, `UA_PRESENT_THREAD=full` once the Smart Pro has
shown that it does nothing there), to the reports upstream if a second look does not refute
them, and to a push. The second look found the cause of the cut, so the package has the cure
as well as the words.

- **The pin** is upstream's merge of its pull request 58, `1ca7998707ac` (`docs/UPSTREAM.md`,
  12): `tools/deps-fix.sh` and its test are gone. A package at the new pin has the released
  zip's 48 files, of which one differs in content, `setup/pmu`.
- **`UA_PRESENT_THREAD=full` does nothing on the Smart Pro**, and its log says so:
  `[present] UA_PRESENT_THREAD=full: not on the SDL display path here: no present thread, no wrappers`.
  The Home Base, standing, from 110 s on: 15.1 frames a second without it (`build/scn/hb-base`,
  908 frames in 60.2 s, median 67.3 ms) and 15.1 with it (`hb-pt`, 910 frames, 67.2 ms). The
  handheld's facts were read first: its Ports system is in Performance mode.
- **The first screens on the Smart Pro, as released** (`build/scn/first-fb`, a start on an empty
  data folder): the game sets 1024x768 there as well, and is drawn at that size from the
  screen's bottom left corner, 48 lines off its top and its right fifth empty. `/dev/fb0` and
  the game's own screenshot agree, and the display engine's layer had the whole buffer. The
  dialog and the first menu lie inside what is shown, and the owner's first launch went through
  them. On the R36H's 640x480 the same drawing loses the right 384 columns and the top 288
  lines.
- **The cause is the blit type** (`docs/UPSTREAM.md`, 20). portmaster-unity converts a game
  with `PlayerSettings.androidBlitType` Never unless the port says otherwise, and Unity then
  cannot scale a size the window does not have. With `args = ["--blit", "auto"]` under
  `[android_data]` it draws the game's 1024x768 into a framebuffer of its own and that over the
  whole window.
- **A package with that one line more** (`build/cand-blit`) was rehearsed from the Steam folder
  (312 s; `PlayerSettings.androidBlitType = 2` in the setup's log) and set up on the Smart Pro
  from the Steam folder, its sixth setup: 6 min 16 s by the setup's own log, the Character Pack
  found, the title at 10 frames a second as before.
  - The first dialog is whole: 340x156 with its middle at 640,360, where the released game has
    it 272x166 with its middle at 512,336 (`first-blit`). The display engine's own capture of
    what it sends to the panel is `/dev/fb0` pixel for pixel (`first-de`).
  - It costs nothing where the game sets no size: the title's frame still ends with a pass
    straight into the window (`title-blit-trace`), and the Home Base stands at 15.1 frames a
    second (`hb-blit`, 759 frames in 50.1 s).
  - The way through by script (`first-blit-yes`, an empty data folder): `75:a 80:down 83:down
    86:down 89:down 93:a 97:left 100:a` is Gamepad, down to Done, Done, and Yes. The story's
    first page stood at 130 s, at 1280x720. In such a start the blit stays after the game has
    set the screen's own size: 4.5 to 4.9 ms of the GPU's time a frame.
- **The next package** is `port/` at this commit: `--blit auto`, `UA_PRESENT_THREAD=full`, a
  table of buttons that names both kinds of map, and the first start's screens in both READMEs.
  `pmu port new` changes nothing, `tools/pkg-names.sh` finds nothing in the zip
  (`build/cand-b/streetsofrogue.zip`, 40,062,639 bytes, sha256 `90adddf902a5...`), and both
  rehearsals pass: the Steam folder in 307 s, GOG's installer in 309 s. The game they build is
  the sixth setup's, byte for byte.
- **Not run, and so not released**: this package on the R36H. Another project was using that
  handheld in the evening (its menu was stopped at 19:54, and not by this port). So nobody
  has seen `--blit auto` on the SDL path, where the cut is worst, nor the present thread a
  second time. On the Smart Pro no setup was made with this very zip: the card has the sixth
  setup's game, and this package's `port.env` and README beside it. Left so, it went through
  a first start by the same script once more (`cand-first`): the present thread's line as
  above, the first screens through the blit, the story's first page at 130 s, and an end by
  itself with status 0.
- **Upstream was told**, at the owner's word and after the second look: issue 67 for the cut
  picture and its cause, issue 68 for the map by letter, and a comment on the port's report
  (issue 66) with the present thread's figure and the zram. Each was read back from GitHub.
- **On the Smart Pro afterwards**: the start that followed the sixth setup stood at the title
  on the player's own data. It left three of Unity's archived analytics events (12 files) and
  a rewritten preferences file there; no save changed (293 files before, 305 after). The runs'
  lines are off the activity log again (423 lines), and their data folders off the card.

## 2026-12-26, the night: the next package on the R36H

The owner said at 21:31 that the R36H was free. Its menu was up, and it had not been restarted
since 15:06: the sticks still read as pushed, so every scripted run left them out of the pad's
map again.

- **Installed by hand**, as the README tells a player: the evening's zip
  (`build/cand-b/streetsofrogue.zip`) unzipped over the port in `/roms/ports`, the Steam folder
  into `gamedata` again (116 s) and the setup's marker removed. The unzip takes harbourmaster's
  line off the launcher and its keys off `port.json`.
- **The setup**: 10 min 16 s by its own log (21:38:18 to 21:48:34), three presses of A on the
  pad's node, `PlayerSettings.androidBlitType = 2`, the Character Pack found,
  `setup finished: 438 MB`. 268 MB were available at the least, 47 MB went to swap, the SoC
  reached 80.8 C. The game file is the Smart Pro's and both rehearsals', byte for byte. The
  learning run came again (90 s: "once after each update").
- **The first screens are cut off as before.** The start after the setup, as installed: the
  panel, read from KMS, has the first dialog 264x166 at 376,13, off the right edge, the bottom
  left 640x480 of the game's 1024x768. `--blit auto` does nothing on this handheld. Unity's
  player makes that blit by the GPU's name, for a PowerVR and not for this Mali-G31
  (`docs/UPSTREAM.md`, 20, has the traces and where that was read). So the cure of the evening
  is the Smart Pro's only, and both READMEs say now what each of the two shows and the way
  through on the R36H.
- **The present thread holds.** `[present] UA_PRESENT_THREAD: Unity's 640x480 frames shown by a
  present thread`. The first dialog, untouched, 190 s: 24.0 frames a second (median frame
  41.4 ms; `cand-tut-void`), for 17.3 as released (`start2`). With the shim's and the GL's
  traces on, 40 s of it: 23.7 (`cand-first-pt`), for 17.9 with `UA_PRESENT_THREAD=0` (55.3 ms;
  `cand-first-nopt`). The tutorial's level, standing, 120 s with no login: 23.7
  (windows 23.5 to 23.9; median 41.5 ms, p90 45.9, worst 83; `cand-tut`), for 19.9 and 19.4
  as released and 22.3 in the afternoon's one run with it. The same scene by its last
  screenshot (123 of 307,200 pixels differ from that run's), Mono's heap 240 MB. The clock
  stood at a median of 1008 MHz (816 in the afternoon), the SoC at 81.2 to 84.2 C; 110 MB
  were available at the least, and the game held 1,192 MB at most, up to 548 of them in zram.
- **A run was lost to this computer, not to the handheld.** At 22:03:27 `~/.ssh/known_hosts`
  here was emptied, 15 s into the run. Not found by what: no script of this project writes
  the file, ssh's own rewriting leaves a `known_hosts.old` and there was none, and the folder
  itself changed 6 s later. `sshpass` then ends with status 6 and no word, the run's stepping
  could not log in, and the game stood at its first dialog until it was ended from here
  (`cand-tut-void`). Both handhelds' keys were taken again after a look at who answered: the
  R36H by its MAC and its time of start, the Smart Pro by the four checksums left on its card.
- **`--blit always` cures it here**, at a small price. An experiment's package, never to be
  released: the tracked port with that one word changed (`build/make-always.sh`; only
  `setup/setup.env` differs from the zip set up before), rehearsed here first
  (`PlayerSettings.androidBlitType = 0`). Its setup on the R36H ran without hands
  (`build/r36h/setup-go.sh`: the deploy, A at the patcher's three stops, each after a look at
  the setup's log): 10 min 13 s (22:53:50 to 23:04:03), `setup finished: 438 MB`. The start
  after it, as installed: the first dialog whole and in the middle, 170x104 at 235,188, which
  is 0.625 of its size, at 16.0 frames a second (three windows of 10 s), for 24.0 cut off:
  Unity now draws all of the 1024x768 and scales it. In the tutorial's level, standing, with
  no login (`always-tut`, started as `cand-tut` was, the SoC under 64 C): 23.3 frames a second
  over 10 windows (23.2 to 23.4; median frame 42.1 ms, p90 46.3, worst 71), for 23.7 with
  Auto over the same length (23.5 to 23.9; 41.5 ms, 45.7, 83). The clock was at 816 MHz or
  under in 12 or 13 of 25 samples in both, the SoC at 81.5 to 84.2 C, and the last
  screenshots show one scene (659 of 307,200 pixels differ). So the blit costs 0.4 frames a
  second, 0.6 ms a frame, on this Mali at 640x480: one run each. On the Smart Pro the same
  pass took 4.2 to 4.9 ms at 1280x720, of frames of 66 ms and of 33.
- **The package of the tracked port** has `--blit auto` still, and READMEs that say what each
  handheld shows at the first start and the way through on the R36H:
  `port/out/streetsofrogue.zip`, 40,062,784 bytes, sha256 `58998cc8b0c8...`, of which
  `README.md` alone differs from the zip set up here first. Both rehearsals passed with those
  READMEs' first wording (`build/rehearse-cand-c.sum`), and `tools/pkg-names.sh` finds
  nothing in it.
- **Upstream**: two comments on issue 67, each read back: this handheld's traces with Unity's
  rule, then what Always did. The second was edited once, minutes after it went out: its
  first wording called it a correction that Auto's blit stays once a size was set, which the
  report itself had said in its next sentence. It is now what it adds: why it stays.
- **Left on the card**: the experiment's package, set up: the game with Always (file
  `9ebae33d...`), the tracked `port.env`, the README of the commit before this one, which
  says "scaled to the handheld's screen" and is right of that package. The runs' folders and
  what they left in `/tmp` are gone. The player's data has 236 files, for 211 before the
  night's first setup. The tracked package goes back on with
  `build/r36h/setup-go.sh port/out/streetsofrogue.zip <name>`, 18 minutes.
- **Open, the owner's choice**: what the next package does about the first screens where the
  GPU is no PowerVR. (1) As tracked: Auto and the README's words. (2) Always where no PowerVR
  driver runs, Auto where one does: a `pre_convert` hook of the port's can set the
  converter's option, since the setup sources it in its own shell; it would not be asked
  again by a setup that was interrupted after the conversion and continued. (3) A second
  assembly patch that leaves out the game's two calls for 1024x768. (4) Upstream's runtime
  standing in for Android's scaler, when it does. And still the owner's: a restart with the
  sticks let go, then a play by hand.

## 2026-12-27: the setup chooses the blit by the GPU

The owner chose the second of the night's four ways for the first screens, and had the night's
commit pushed.

- **The push needed GitHub's keys first.** `git push` ended `Host key verification failed`:
  the loss of `~/.ssh/known_hosts` in the night had taken github.com's lines with the
  handhelds'. GitHub's three keys were taken from its API over HTTPS (`gh api meta`), their
  fingerprints held against what port 22 offered (the same three), and the API's lines put
  into the file. `56792ef` then went out and was read back from GitHub.
- **The hook**, `port/hooks/blit-by-gpu.sh`, which the setup sources at `pre_convert`: it sets
  the word after the converter's `--blit` to `auto` where PowerVR's kernel driver runs and to
  `always` everywhere else, and says which in the setup's log. The driver is looked for as
  upstream's `ua_host` looks for it (`runtime/host/gltexgrad.c`): `/dev/pvrsrvkm`, or a device
  in `/sys/class/drm` whose `device/driver` link ends in `pvrsrvkm`. The Smart Pro under
  spruceOS has no such node and three such devices; the R36H has two devices of
  `rockchip-drm`. `port.toml`'s own word is now `always`.
- **Written test first** (`tests/blit-by-gpu.sh`, ten checks): the two handhelds' GPUs as
  stand-in folders, PowerVR's own node, the converter's other options left alone, a missing
  `--blit` added, and the generated setup giving the converter the hook's word
  (`patchscript`'s own `hook()`, its `setup.env` and its copy of the hook in one shell). Nine
  were seen to fail before the code that passes them. The tenth, drivers whose names only
  hold PowerVR's, came afterwards and passed at once; two mutants hold it. Fourteen mutants of
  the hook, one thing broken in each, were all caught (`build/mutate-blit.sh`, on this
  computer). `tests/run.sh`: 105 checks.
- **What it cannot do** (`docs/UPSTREAM.md`, 24): the setup asks `pre_convert` inside its
  conversion step only. A setup that is interrupted after the conversion and continued packs
  with `setup.env`'s word and asks no hook. That word is `always`, so the first screens are
  whole then on any GPU, and a PowerVR blits in every frame. Read in the setup's script, not
  run.
- **The package**: `port/out/streetsofrogue.zip`, 40,064,079 bytes, sha256
  `4c837a0e7a499ccd8b09126358677062c5f2d328029fc504d03a648b8bcea49c`. Against the night's it
  has one file more, `setup/hooks/pre_convert`, and `README.md` and `setup/setup.env`
  changed. `tools/pkg-names.sh` finds nothing in it. Both rehearsals passed
  (`build/rehearse-cand-e.sum`): the Steam folder in 359 s, GOG's installer in 320 s. This
  computer has no PowerVR, so both say `no PowerVR GPU here` and
  `PlayerSettings.androidBlitType = 0`, and both built the night's experiment's game file,
  `9ebae33d...`.
- **The Smart Pro's seventh setup**, with that zip and without hands
  (`build/tsp-setup-go.sh`: the deploy, the start as the menu makes it, A at the patcher's
  three stops, each after a look at the setup's log, the start after it, the panel, the end):
  the Steam folder in 268 s, the setup in 6 min 16 s by its log. Its lines:
  `the first screens: a PowerVR GPU (/sys/class/drm/card0), Unity scales them by its own rule (--blit auto)`,
  `PlayerSettings.androidBlitType = 2`, `setup finished: 484 MB`. The game file is the sixth
  setup's, `0dd91e29...`, byte for byte: the one whose first screens were read whole from the
  panel on 2026-12-26. The start after it came to the title on the player's own data, which
  are past the tutorial, so the first screens did not come: the panel whole at 1280x720,
  10.0 frames a second, `Loaded Character Pack DLC (Folder)`, ended from here with
  `game exited (0)`. It wrote what any start writes, the prefs file and twelve files of
  Unity's analytics (305 files before, 317 after). The tracker's four lines were cut again
  (423 lines, `532fbf90...`; `gtt.json` `8c6c10a7...`).
- **The R36H's fourth setup**, with the same zip and without hands
  (`build/r36h/setup-go.sh`). Before it: the menu up, no game running, and in the journal no
  login but this look's own and no stop of the menu since the night; the owner's word that
  it was free was the night's. The Steam folder in 296 s, the setup in 10 min 20 s (10:36:36
  to 10:46:56):
  `the first screens: no PowerVR GPU here, Unity scales every frame itself (--blit always)`,
  `PlayerSettings.androidBlitType = 0`, `setup finished: 438 MB`; 264 MB available at the
  least, 43 MB in swap, the SoC at 85.4 C at the most. The game file is the experiment's,
  byte for byte. The start after it, as installed: the first dialog whole in the middle,
  170x104 at 235,188, the panel the experiment's of the night pixel for pixel (0 of 307,200
  differ), at 16.0 frames a second once it stood, with the present thread's lines and
  Unity's `falling back to software scaling (blit)` in the log.
- **Left on the cards**: this commit's package, set up, on both: its README
  (`5ab0e44f...`), the tracked `port.env`. The R36H's data has 248 files (236 before), its
  runs' folders are gone and its menu is up.
- **Not done**: nobody has played it. The walk through the first screens was not made again
  on the R36H (the night's was with this game file). `--blit always` has still not run on the
  Smart Pro, which is what a setup interrupted there after its conversion would pack. No
  release: that is the owner's word, after a play by hand.

## 2026-12-27: the second release

At the owner's word, as his play on the R36H began. Nothing here changes the port: the zip is
the one of the entry above, set up on both handhelds.

- **Before it**: `pmu port new` changes nothing. Of the zip's 49 files the 14 that are tracked
  are the tracked files, byte for byte; the other 35 are built or brought by the packaging
  (the runtime, Unity's Mono, the donors, the licences). `tools/pkg-names.sh` finds nothing in
  it. Both rehearsals and both handhelds' setups had run with this zip.
- **pmcheck 0.2.72** (its clone here is upstream's head still): `1 errors, 2 warnings, 8 notes`,
  the first release's count. The error is the screenshot, 1280x720 where 640x480 is asked; the
  warnings are its 434 KB and the launcher's switches, which are the template's. The new hook
  brings nothing.
- **The release** `2026.12.27`, a pre-release like the first: an annotated tag on `3cacda8`,
  whose README says what the release is, and `streetsofrogue.zip`, 40,064,079 bytes, sha256
  `4c837a0e7a499ccd8b09126358677062c5f2d328029fc504d03a648b8bcea49c`, which is the digest
  GitHub shows for the file too. Downloaded again afterwards, without a login and with one:
  the zip that was set up, byte for byte. Its notes say what ran with this zip, what with the
  game files it builds and what only with the first release's build, how the game is set up
  again over an installed release (the game copied in again, `.setup_done` deleted), and the
  two things known: the interrupted setup (`docs/UPSTREAM.md`, 24) and pmcheck's one error.
- **A pre-release still**: the port is not submitted to PortMaster, and nobody had played this
  package by hand when it went out. `gh release edit 2026.12.27 --prerelease=false` makes it
  a full release when the owner says so.
- **The post for PortMaster's testing channel** is a draft on this computer,
  `build/testing-thread-post-2026.12.27.txt`: two messages under Discord's 2000 characters,
  the second `port/testing_thread.txt` with the release's link, and a shorter one in case the
  thread has the first release's post already. PortMaster's rules for it were read again
  (its `AGENTS.md` and `CONTRIBUTING.md`): a thread with the testing zip, a legitimate source
  named, no setup listed as tested that the port did not run on, and what an AI wrote said.
  No box of its lists is ticked, and two places are left for the owner's own words: his play
  on the R36H, and how much of the agent's work he has read.
- **Left for the owner**: that play, the post, and a 640x480 screenshot from the R36H for
  pmcheck's error.

## 2026-12-28: a 4:3 screen filled

The owner's wish, and his decisions: a closer view that fills the height, the HUD at the screen's
edges, on by default on such screens (`AGENTS.md`, rule 3, has the exception). What the game does by
itself is in `docs/GAMEFACTS.md`, "The picture on a screen narrower than 16:9"; the plan is
`plans/aspect-4x3.md`.

- **The patch** is `port/patch/assembly-csharp.sh` (it was `galaxy-quiet.sh`): four places more of
  `Assembly-CSharp.dll`, each in the room the game's own code has, known by the file's checksum
  before and after. The camera's limit is 1.3; `MenuGUI.SetResolutionAspect` is written again
  (`tools/aspect-il.py`); `BuffDisplay.RealStart` puts nothing back; the item tooltip waits deeper
  on a taller screen. `keep-16x9` in the port's folder leaves the four out.
- **The plan's second constant did not do**: canvases 1440 wide cut the health bar, the map and
  the toolbar off, since every part is placed from the middle. So the canvases stay 1920 wide,
  the bars go, the backgrounds are drawn twice as high, and what stands at the top or the
  bottom is held by that edge.
- **Looked at first on this computer**, unseen (`Xvfb`, no network, a home of its own), as shipped
  and patched side by side at 1024x768 and 1280x720. Four faults showed there and are mended:
  the money and weapon icons put back to their old place, the inventory opening apart from the
  toolbar, those icons 27 lines too high where a first start goes from 1024x768 to 1280x720, and
  no picture at all of the patch after a change of scene, which was the test's own argument
  `-screen-fullscreen 0`.
- **A rehearsal caught a fifth**: in upstream's container, under emulation, busybox's `tr` ended
  with `-d: applet not found`, the result did not check, and the setup went on with the game
  unpatched, as it should. The script now needs `cp`, `dd`, `md5sum` and `cut` alone, and its
  test holds it to them.
- **The R36H showed two more**, with a pad where the computer's runs had a keyboard: the tooltip,
  parked where the bar had hidden it, and a second nugget counter beside the pause menu's own.
- **The package**: sha256 `d36b90f7cb5bdafc1d470b47ddc7c3c55870d4e352969b739a1c0224676b3f21`,
  40,066,139 bytes. Both rehearsals passed (Steam's folder 377 s, GOG's installer 293 s) with one
  built game, `3cdee441b9660666ad0308007e2aba85`, and so did the R36H's own setup.
- **On the R36H, by script** (screenshots): the first screens, the story, the tutorial's level,
  title, Home Base, a floor 1-1 with its map, inventory, stats and pause menu. No bars, the level
  and its lights to all four edges, everything of the HUD whole. The player's saved game and
  settings are the files they were.
- **The frame rate, one run each**, standing in the Home Base: 15.1 frames a second before
  (387 to 482 s after the launch), 18.1 after (215 to 310 s, from a cooler start). The SoC was at
  82 to 84 C and the clock at 816 MHz in both. That says no loss and proves no gain.
- **At 1280x720 on this computer** the minimap, the toolbar and the version text are the same
  pixels as shipped, after a first start at 1024x768; the health bar and the icons differ by what
  shines through them (the characters are drawn by lot).
- **Left as it is**: the status and trait lists stay 180 of the canvas's units lower than the
  rest at 4:3; the small version text stays at its old height on the R36H until a size is set in
  the game; the controls on the ground of floor 1-1 are cut on the left.
- **The screenshot** is the R36H's Home Base, 640x480 (the owner's choice), which ends pmcheck's
  error for a picture that is not 4:3. The package with it is sha256
  `14499862e94d0493218b9c3bb32eacfc8bde98d614c431ff28e9f6d5ed0ae163`; no other file in it differs.
- **On the Smart Pro nothing changed** (that package, set up there from the Steam folder; runs by
  script, the released package's the same morning): the Home Base at 15.0 frames a second for
  15.1, the title at 9.9 for 10.0. The title's pictures differ in the selected row alone, whose
  highlight pulses. A floor with its inventory and stats, and a first start on empty data into the
  tutorial, have the HUD in its places, the money and the weapon too. Saved game and settings are
  the files they were, and the menu's tracker has its state from before the runs.
- **Not seen**: a shop, a status effect, play with two or more players beyond their choice of
  characters, 3:2 and 16:10 screens, `keep-16x9` in a setup on a handheld, any play by hand.
