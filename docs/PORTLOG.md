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
