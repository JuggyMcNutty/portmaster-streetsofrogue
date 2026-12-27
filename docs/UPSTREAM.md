# What portmaster-unity should hear from this port

Bugs and gaps found in wild1walker/portmaster-unity while porting. **Entries 1 to 23 were
reported on 2026-12-26**, at the owner's word each time (`AGENTS.md`, rule 6): one pull request
and eight issues for entries 1 to 19, and that evening, for what the second handheld showed,
two issues more and a comment on the port's report. Each was written from the entries below.
The table says which entry went where. An entry added after 23 has not been reported, and is
not until the owner says so.

Upstream is pinned at `1ca7998707acd4c19d72e6593578d90bf51d7c9c` (`deps.lock`), its merge of
pull request 58, since the evening of 2026-12-26. Entries 1 to 19 cite files and lines of
`1d69e78b9147b2483b8fb4393085bebdd6568af8`, the pin they were reported at (until 2026-12-26 it
was `aeb1439a7209`, where entries 1 to 17 were found); entries 20 on cite files the merge did
not touch, so their lines are the same at both. The logs named are under `build/device/`,
`build/scn/` and `build/r36h/`, which git ignores: they are on the porter's machine only, and
a report has to carry its lines itself.

Add an entry when something is found, not afterwards: the date, the log's own line, upstream's
file and line, what it does to a port, and what a report still needs.

| # | What | State |
|---|---|---|
| 1 | The learning run's stamp needs `cksum` and `stat`; spruceOS has neither | reported: issue 59 |
| 2 | `pmu diagnose` takes the patcher's `Killed` notice for an out-of-memory kill | reported: issue 60 |
| 3 | `UA_GL_ARENA=1` never opens with Unity 2022.3.60f1 on PowerVR | cause not known yet; told in issue 66 |
| 4 | No rows for Unity 2022.3.60f1 arm64: buffer pool, present point, code layout | a contribution, not a bug; told in issue 66 |
| 5 | The 2022.3 Mono has no `mono_unity_runtime_invoke_info` | a contribution, not a bug; told in issue 66 |
| 6 | The mono-arm64 route works on Unity 2022.3.60f1, a line `mono-arm64.md` does not name | sent: pull request 58 (the doc's line, the game's row) and issue 66 |
| 7 | `pmu-dev.sh` without a tool's name prints `pmu.sh`'s usage, not its tools | told in issue 66 |
| 8 | A message a game logs every frame fills the log; the runtime cannot thin it out | an idea; told in issue 66 |
| 9 | `plugins.md` says GOG builds catch Galaxy's failures; this one does not | a note for its docs; told in issue 66 |
| 10 | The Mono a port ships is built from a branch's head, not a pinned commit | a note; told in issue 66 |
| 11 | The frame steps on the Smart Pro are 16.8 ms, `ua_host` reads 63.05 Hz | not checked yet; told so in issue 66 |
| 12 | The 2022.3 Mono is built without the `thread-exit` patch: a thread that ends crashes the game | merged 2026-12-26: pull request 58, the patch with its `symptoms.toml` row and doc lines |
| 13 | `shot.req` at a render size on this handheld saves a quarter of the scaled picture | reported: issue 63; cause not read |
| 14 | Neither `UA_SWAP_INTERVAL=0` nor `UA_FB_FLIP=mailbox` lifts the wait for the display's step on the Smart Pro | a gap in the docs; told in issue 66 |
| 15 | A setup from a game folder leaves the files beside the data folder in `gamedata/` | reported: issue 62 |
| 16 | PortMaster's pmcheck ends with three errors a port of the mono-arm64 template cannot clear | upstream has cleared two since; `min_glibc` reported: issue 61 |
| 17 | `[hitch]` is written for nearly every frame where a game's usual frame is over 50 ms | a note; told in issue 66 |
| 18 | `pmu contribute` cannot pass its tests on an x86-64 computer | reported: issue 64 |
| 19 | A donor names the folder it was built in, and a package carries the donors | reported: issue 65 |
| 20 | A game that sets a size larger than the window is drawn at that size and cut off; `--blit auto` cures it on a PowerVR only, `always` on a Mali too | reported: issue 67, and the R36H's runs in two comments there |
| 21 | `UA_PRESENT_THREAD=full` at the panel's size on an R36H: 19.9 to 22.3 frames a second | a measurement; told in a comment on issue 66 |
| 22 | `porting.md` gives the R36S class no swap; dArkOS4Clone has 1 GiB of zram, and this game runs on it | a note; told in a comment on issue 66 |
| 23 | `input.md` has PortMaster's maps by position; on dArkOS4Clone the port gets a stock line by the printed letters | reported: issue 68 |
| 24 | A setup continued after its conversion asks no hook of the port's before it packs | read in the setup's script, 2026-12-27; not run, not reported |

Where they went, all on wild1walker/portmaster-unity:
[pull request 58](https://github.com/wild1walker/portmaster-unity/pull/58) (entry 12, with entry 6's
doc line and the game's row), the issues
[59](https://github.com/wild1walker/portmaster-unity/issues/59) (entry 1),
[60](https://github.com/wild1walker/portmaster-unity/issues/60) (2),
[61](https://github.com/wild1walker/portmaster-unity/issues/61) (16),
[62](https://github.com/wild1walker/portmaster-unity/issues/62) (15),
[63](https://github.com/wild1walker/portmaster-unity/issues/63) (13),
[64](https://github.com/wild1walker/portmaster-unity/issues/64) (18) and
[65](https://github.com/wild1walker/portmaster-unity/issues/65) (19), and the port's own
report, [issue 66](https://github.com/wild1walker/portmaster-unity/issues/66), which tells the
rest: entries 3 to 11, 14 and 17. Each was read back from GitHub after it was posted and is the
text it was posted from. An agent wrote them, and each says so: the issues at their end, the
pull request in its first comment (its body is `pmu contribute`'s own text).

## 1. The learning run's stamp needs `cksum` and `stat`

- **Seen** 2026-12-24, TrimUI Smart Pro, spruceOS 4.4.2, in the `log.txt` of each of three runs:
  `/mnt/SDCARD/Roms/PORTS/Streets of Rogue.sh: line 133: cksum: command not found`, twice.
  `data/learn.stamp` holds the bytes `20 20 0a`: three empty fields.
- **Upstream**: `setup-rs/templates/mono-arm64/launcher.sh:132`, and the same line at
  `il2cpp-arm64/launcher.sh:131` and `apk/launcher.sh:139` (2026-12-26, with this pin's launcher:
  `... Streets of Rogue.sh: line 132: cksum: command not found`, twice, as before):
  `learn_stamp="$(cksum < "$GAMEDIR/ua_host" | cut -d' ' -f1) $(cksum < "$0" | ...) $(stat -c %Y ...)"`.
- **Effect**: the stamp is the same at every start. The first learning run happens; a new
  `ua_host`, a new launcher or a second setup is never followed by one, so the list of compiled
  methods and the GPU programs stay those of the first build.
- **For the report**: spruceOS has no `cksum` and no `stat` as commands; its busybox 1.36.1 has
  both as applets (`busybox cksum`), and `md5sum` is a command there. A stamp with an empty field
  could also count as "not known" and be written only when all three are there.

## 2. `pmu diagnose` takes the patcher's `Killed` notice for an out-of-memory kill

- **Seen** 2026-12-24: `pmu diagnose build/device` printed `setup-oom-killed` for `log.txt:25`,
  `/mnt/SDCARD/Roms/PORTS/Streets of Rogue.sh: line 113: 15621 Killed                  $GPTOKEYB "$LOVE_GPTK"`.
  That is the shell's notice for the gptokeyb of PortMaster's own setup screen. PortMaster's
  `utils/patcher.txt` starts it (`$GPTOKEYB "$LOVE_GPTK" &`) and ends it with
  `pm_gptokeyb_finish` when the screen closes, in the launcher's shell, which sources that file.
  Nothing ran short: the setup finished, the handheld has 3 GB, and 1.5 GB were available with
  the game in play.
- **Upstream**: `docs/compat/symptoms.toml`, the symptom `setup-oom-killed`. Its signature's
  second half, `line \d+: +\d+ Killed +`, matches any job a shell reports as killed.
- **For the report**: the line above as a counter-example beside the row's own example,
  `./setup/patchscript: line 212:  4321 Killed                  "$PMU" convert`. Both name what
  was killed, so a signature that reads it could tell them apart.

## 3. `UA_GL_ARENA=1` never opens with Unity 2022.3.60f1 on PowerVR

- **Seen** 2026-12-24: the launcher exports `UA_GL_ARENA=1`; Unity's own extension list in
  `log.txt` has `GL_EXT_buffer_storage`; no line starting `[glarena]` was printed in three runs,
  neither the arena's opening line nor "the driver has no GL_EXT_buffer_storage: off".
- **Upstream**: `runtime/host/glarena.c`. `open_arena` (line 332) has one caller, `w_BufferData`
  at line 421: while the layer is on (`g_on`), for a `GL_ARRAY_BUFFER` (or, with `g_ib`, a
  `GL_ELEMENT_ARRAY_BUFFER`) sized with `GL_DYNAMIC_DRAW` or `GL_STREAM_DRAW`. So the layer was
  not on, or this player never sized a buffer that way.
- **Effect**: in play the render thread has Unity's `DataBufferGLES::Unmap` on its stack in 18 %
  of its samples, the driver's `glUnmapBuffer` under it, and spends 2.8 ms of a 52 ms frame
  under ua_host's `w_MapBufferRange` (the play recording, summarised in `build/device/prof/`).
  2026-12-25, with the game's Lighting Type None (`build/scn/prof-walk-none/`): the render
  thread is on a CPU for 21.3 ms of each 33.7 ms frame, and 49.9 % of those samples are in libc,
  27.5 % at four addresses of one loop (`libc-2.33.so+0x832b8` to `+0x832d4`, not resolved to a
  name here). A trace of a floor at None counts 377 KB of buffer uploads a frame
  (`build/scn/trace-none/`).
- **Still needed**: with which target and usage Unity 2022.3.60f1 sizes its dynamic buffers on
  this driver (a guess, not checked: through `GL_COPY_WRITE_BUFFER`).

## 4. No rows for Unity 2022.3.60f1 arm64

- **Seen** 2026-12-24, `log.txt`:
  `[unitypool] UA_GLES_POOL: this libunity.so is not one whose buffer pool was read (pmu-dev unityhooks); Unity's own pool is used`,
  `[unityhooks] UA_PRESENT_SYNC: this libunity.so is not one whose present sync point was read (pmu-dev unityhooks); left as the game has it`,
  `[relayout] libunity.so: no list for build id a01e11a972b1fe06b3799b2a5e8c964c3168c690 in ...: not laid out`.
- **Upstream**: the rows that tie a layer to one player are in 18 files under `runtime/host/`
  (`unityhooks.c`, `unitypool.c`, ...) and name four players, all arm64-v8a: 2017.4.27f1,
  2017.4.40f1, 6000.0.58f2 and 6000.0.61f1. `runtime/relayout/` has one list, `8936b587...txt`.
- **The player**: Unity's own `libunity.so` of 2022.3.60f1, il2cpp, arm64-v8a, 25,160,744 bytes,
  with the build id above. The editor ships its symbols
  (`Variations/il2cpp/Release/Symbols/arm64-v8a/libunity.sym.so`).
- **For a contribution**: the rows `pmu-dev unityhooks` prints for this library, each proven on
  the handheld, and a layout list made as `runtime/relayout/README.md` says.

## 5. The 2022.3 Mono has no `mono_unity_runtime_invoke_info`

- **Seen** 2026-12-24, `log.txt`:
  `[mono64] cached invoke: off (the runtime has no mono_unity_runtime_invoke_info)`.
- **Upstream**: `tools/mono64/build-mono.sh:137` says its `invoke-info` patch exists for "the
  lines that have one: 2017.4, 6000.0"; `runtime/mono64/il2cpp_mono.c:1573` looks the symbol up.
- **For a contribution**: that patch for the `unity-2022.3-mbe` line.

## 6. The mono-arm64 route works on Unity 2022.3.60f1

- **Upstream**: `docs/mono-arm64.md:35` says the route was "checked with 2017.4, 2019.4, 2020.3,
  2021.3 and 6000.0". `docs/compat/games.md` has games on 2022.3; which of them ran on this
  route was not read here, and the report should say so or settle it.
- **Here** 2026-12-24: Streets of Rogue v99i (Unity 2022.3.60f1, Mono) set up and played on a
  TrimUI Smart Pro (Allwinner A133 Plus, PowerVR GE8300 with driver 1.19@6345021, spruceOS
  4.4.2, the fbdev display path). The setup took 3 min 47 s. Picture, pad, sound and saves work. Frame
  rate: 9.9 a second at the title, 19.4 in play (`docs/PORTLOG.md`).
- **For the report**: the row for `docs/compat/`, with the Mono commits the port was built from
  (`unity-2022.3-mbe` at mono `867b7106f74f`, bdwgc `8167f758c8e8`, corefx `5b4edb9b0a72`).

## 7. `pmu-dev.sh` without a tool's name

- **Seen** 2026-12-24: `setup-rs/tools/pmu-dev.sh` run alone built `pmu-dev`, then printed
  `usage: pmu.sh <pmu command> [args...]` and ended with status 2.
- **Upstream**: its own header, lines 3 and 4, says "`pmu-dev.sh` alone lists them".

## 8. A message logged every frame

- **Seen** 2026-12-24: Streets of Rogue logs one exception with its stack in every frame: 6,338
  times in 6,210 frames, 57,696 lines and 6.5 MB of `log.txt` in 8 minutes, on the card.
- This port now leaves that one call out (`port/patch/galaxy-quiet.sh`). The idea for the
  runtime: a line equal to the one before it counted, not written ("repeated n times").

## 9. GOG Galaxy in `plugins.md`

- **Upstream**: `docs/plugins.md:170`, GOG Galaxy: "the SWIG glue's first call throws
  `DllNotFoundException` (GOG builds catch Galaxy failures; Cuphead's does)".
- **Here**: Streets of Rogue's `GalaxyManager` catches Galaxy's own error type in six places and
  everything in one, but its `Update` calls `GalaxyInstance.ProcessData()` in every frame with
  no catch. Unity logs a `TypeInitializationException` around the `DllNotFoundException` in
  every frame, and the game plays all the same.

## 10. The Mono a port ships comes from a branch's head

- **Seen** 2026-12-24: `pmu port package` built Mono for aarch64 from the head of Unity's
  `unity-2022.3-mbe` branch and wrote the commits it found into `SOURCE.txt`. Two packages made
  on different days can ship different Mono.
- **For the report**: a pin beside the branch's name, or the commits in the package's report.

## 11. The Smart Pro's refresh

- **Seen** 2026-12-24: `[fbdev] mode refresh 63.05 Hz (its timings)`, while the game's frame
  times sit at 50.4 ms and 101.0 ms, three and six steps of 16.8 ms (59.5 Hz).
- **Still needed**: the panel's real refresh, measured, and whether `ua_host` uses the 63.05
  anywhere it matters. Not a finding yet.

## 12. The 2022.3 Mono is built without the `thread-exit` patch

- **Seen** 2026-12-25, three times in three tries at the game's way back to its main menu:
  `build/scn/set-none/run.log` and `set-medium/run.log` (the Graphics menu closed after its
  Lighting Type was changed: the game goes back by itself) and `explore-quit/run.log` (the pause
  menu's Main Menu, then Yes). Each time the game logs `LoadLevel:QuitToMainMenuClearStuff()` and
  `SessionData:ClearData()`, and then, here from the first run,
  `E/CRASH(8572): signal 11 (SIGSEGV), code 1 (SEGV_MAPERR), fault addr --------`, pid 8427, tid
  8572, name UnityMain, in a thread's exit:

  ```
  #00 pc 00000000002baadc  libmonobdwgc-2.0.so
  #01 pc 00000000002c56fc  libmonobdwgc-2.0.so (GC_destroy_thread_local+68)
  #02 pc 00000000002c91cc  libmonobdwgc-2.0.so (GC_unregister_my_thread_inner+20)
  #03 pc 00000000002d1e60  libmonobdwgc-2.0.so (GC_thread_exit_proc+80)
  #04 pc 00000000002d37b8  libmonobdwgc-2.0.so (GC_inner_start_routine+208)
  ```

  x2, x4, x5 and x7 hold 0x1000, bdwgc's `HBLKSIZE`. The second run has the same five frames in
  a thread again named UnityMain (tid 26842 of pid 26703), the third in `Pathfinding Thr` (tid
  30708 of pid 30572). The process does not end, and the picture stands until the game is
  killed. All three logs have `[fj] up: Timeout while trying to pause the Unity Engine.`, the
  first two also `UnityMain did not exit within 4 s`. In the third run SIGTERM had not ended it
  after 7 s; SIGKILL did. The library's build id is `dda3246d42ff64adacc19a0c06c201ea28c8e5ef`.
- **Upstream** knows this crash on other lines. `docs/mono-arm64.md:1153-1167`: "a managed thread
  that ends crashed our 6000.0 runtime (... `GC_destroy_thread_local` in `return_single_freelist`,
  at the thread's exit)", "unregistered it a second time and walked the markers", and "The 2021.3
  line has the same thread-local lists ... `thread-exit-2021.3.patch` (the same hunk) fixed it".
  `tools/mono64/patches/` has the patch for 2017.4, 2021.3 and 6000.0.
  `tools/mono64/build-mono.sh:160` copies `thread-exit-$LINE.patch` only where that file exists,
  so `unity-2022.3-mbe` is built without it.
- **Effect**: every way back to the main menu that was tried ends the session with a picture
  that stands still. Upstream's own words are "any game that ends a `Thread` would".
- **For a contribution**: `thread-exit-2022.3.patch`, the same hunk. Upstream's 2021.3 patch fits
  the 2022.3 tree as it is (`patch -p1 --dry-run` on `external/bdwgc/pthread_support.c`, line
  1538, status 0). It is the one commit of the branch `thread-exit-2022.3` in this project's
  checkout (`6ea853f` on this pin, `24b96a9` on the one before: the 2021.3 file under the 2022.3
  name, not a byte changed).
  `build-mono.sh 2022.3.60f1` on that branch gives a `libmonobdwgc-2.0.so` of the same size with
  the build id `7b25ce323a3943e1d5bcf5ba257324c54e1c9d12`, whose `GC_thread_exit_proc` is 216
  bytes where it was 192, and a package with it set the game up in the rehearsal (the Steam
  folder, 297 s). Proven on the handheld on 2026-12-25, with the owner's yes to that build: the
  two ways back that crashed now work with no `E/CRASH` line, and the runs end by themselves
  with status 0 (`build/scn/fin-quit/`: the pause menu's Main Menu and Yes, the title's menu,
  then a second Quick-Start to a second floor; `build/scn/fin-set-medium3/`: Lighting Type
  changed from Full to Medium, after which the game shows its Settings menu over the title). The
  port is built on that branch until upstream has the patch (`tools/deps-fix.sh`). A
  contribution as `docs/llm-port.md`, step 9, wants it also needs the `symptoms.toml` row and
  its doc line.
- **Sent** 2026-12-26 as pull request 58, prepared and posted by upstream's own `pmu contribute`:
  the branch `contrib/mono64-thread-exit` of the owner's fork, one commit, five files. The patch
  file; `build-mono.sh`'s comment that names the lines with one; the row `mono64-thread-exit` in
  `docs/compat/symptoms.toml`, whose signature is frame 1 above; `docs/mono-arm64.md` in two
  places (the lines the route was checked with, and the crash's paragraph); the game's row in
  `docs/compat/games.md`. Upstream's tests passed before it was posted, in an image with Python
  (entry 18). The row's signature matches one line of `build/scn/explore-quit/run.log` and none
  of `build/scn/final-quit/run.log`, the same way back with the patch.
- **Merged** 2026-12-26, 23:37 UTC, as upstream's commit `1ca7998707ac`. The pin is that commit
  since: the patch file there is the branch's, byte for byte, and `tools/deps-fix.sh` is gone.
  A package at the new pin has the released zip's 48 files, of which one differs in content:
  `setup/pmu`, which carries upstream's table of symptoms and so the new row.

## 13. `shot.req` at a render size saves a quarter of the scaled picture

- **Seen** 2026-12-25, `build/scn/look2-rs640/` (`UA_RENDER_SIZE=640x360`). The log:
  `[fbdev] the EGL driver presents the whole screen itself (host flips before): the render size goes to the GPU scaler`
  and `[display] render size 640x360, scaled to 1280x720 by the GPU`. The panel shows the whole
  title screen, scaled up: a dump of `/dev/fb0` at its pan line, read with the game stopped.
  `shot-1.ppm` is 640x360 and is that dump's bottom-left quarter, pixel for pixel
  (`magick compare -metric AE -fuzz 6%`: 0 of 230,400 pixels differ; against the whole dump halved:
  38,335). It is not the game's frame.
- **Upstream**: `runtime/host/frames.c:150`, `screenshot_as`, reads
  `gl_ReadPixels(x0, y0, w, h, ...)` from framebuffer 0 with the rectangle `display_frame_rect`
  gives; the file's header (line 22) calls it "the back buffer being presented".
- **Effect**: a test that drives a game by its screenshots (`tools/device/drive.sh`) sees a
  quarter of the screen at a render size on this handheld.
- **Still needed**: where in the swap that read stands against the scaling on this path. Not read.
- **Not entry 20's doing** (looked at on 2026-12-26): that run's log has no
  `Hardware resolution scaling not supported` line, and its panel showed the whole picture. A
  game drawing a larger size into the frame would have cut the panel's picture as well.

## 14. Neither `UA_SWAP_INTERVAL=0` nor `UA_FB_FLIP=mailbox` lifts the wait for the display's step

- **Seen** 2026-12-25, a floor with the game's Lighting Type None, where the GPU and both threads
  each need 21 to 25 ms a frame (`docs/PORTLOG.md`). As the port is: `[fps] 29.7 fps, frame 33.7
  avg`, a frame at every second step of 16.8 ms. With `UA_SWAP_INTERVAL=0`
  (`build/scn/floor-none-si0/`): `[gl] swap interval 0: set`, and the same 29.7 fps with the same
  median, 33.7 ms. With `UA_FB_FLIP=mailbox` (`build/scn/mailbox-none/`):
  `[fbdev] 1280x720, 18 buffers (virtual 1280x12960), mailbox flips (tears: a measurement)`, then
  `[fbdev] the EGL driver presents the whole screen itself (mailbox flips before)`, and again
  29.7 fps.
- **Upstream**: `docs/runtime.md:100` gives `mailbox` as the measurement where "the frame rate is
  what the frames cost", and `docs/runtime.md:200` names it for a driver that "flips at the
  vblank whatever the interval". On this handheld's path neither does that.
- **Effect**: what a frame costs without the display's step cannot be measured on the Smart Pro
  with these two keys.
- **For a report**: the lines above. Whether it is the driver's limit is upstream's to say.

## 15. A setup from a game folder leaves the files beside the data folder in `gamedata/`

- **Seen** 2026-12-25, the second setup on the handheld, from the Steam folder's files copied
  into `gamedata/` as they lie in it. After `== 08:27:24 setup finished: 891 MB.` the folder
  still held `Character Pack` (512 KB), `StreetsOfRogueLinux.x86_64` (128 KB) and
  `UnityPlayer.so` (32,256 KB) beside the port's `PUT_GAME_FILES_HERE.txt`. Only
  `StreetsOfRogueLinux_Data` was gone.
- **Upstream**: `setup-rs/templates/mono-arm64/patchscript:423-425`, "the copy of the game the
  setup used up": it removes the one entry of `gamedata/` that holds the data folder
  (`rm -rf "${GD:?}/$top"`). With the data folder itself in `gamedata/` that entry is the data
  folder, and the Linux player beside it stays.
- **Effect**: 33 MB that nothing reads stay on a player's card when the player copies the
  folder's contents, not the folder. `tools/port/rehearse.sh:97` copies the folder itself, so
  its whole copy is that one entry: the rehearsal's `gamedata/` held the placeholder alone
  afterwards, and does not show this.
- **Also**, found 2026-12-26: a file the game reads from beside its data folder does not get to
  where the game then looks, in either layout. Streets of Rogue's DLC is one such file
  (`docs/PORTLOG.md`, "the Character Pack"); the port's `post_install` hook copies it. Reported
  with this entry.
- **For a report**: the lines above.

## 16. pmcheck's errors in a package of the mono-arm64 template

- **Seen** 2026-12-25, pmcheck 0.2.72 (PortsMaster/pmcheck at `f63d29d`) on
  `port/out/streetsofrogue.zip` and, with `--pr`, on `port/out/submission/streetsofrogue`, built
  at the pin of that day (`aeb1439a7209`): `4 errors, 2 warnings, 10 notes` and
  `4 errors, 2 warnings, 8 notes`, status 1 both times. One error is the port's own, the
  1280x720 screenshot. The other three:
  - `sh.home`, `Streets of Rogue.sh:141`: "Don't redirect `HOME/XDG_CONFIG_HOME` (PulseAudio
    symlink fails on FAT); use `bind_directories`."
  - `sh.sdl-driver`, `Streets of Rogue.sh:143`: "Never force `SDL_VIDEODRIVER/SDL_AUDIODRIVER`;
    the CFW selects the backend."
  - `port.json.min_glibc`: "`min_glibc` is empty but
    `streetsofrogue/setup/mono64/2022.3/libil2cpp.so` needs `GLIBC_2.30`."
- **Upstream has the first two since** `72cf989` (its pull request 57, merged on 2026-12-24): the
  learning run sets no `HOME` and no SDL driver, and `ua_host` moves `HOME` itself
  (`docs/porting.md:1907`). The port has them with the pin moved to `1d69e78b9147`
  (2026-12-26): pmcheck then says `1 errors, 2 warnings, 8 notes`, the error being the screenshot.
- **Still upstream's, the third**: `setup-rs/crates/port/src/text.rs:370` writes
  `"min_glibc" => Val::s("")`, and the route's hook (`new.rs:629`, `mono64_port_new`) does not
  set it, where `docs/porting.md:1816` says the route hooks set glibc (another route's does:
  `new.rs:565`, `"2.29"`). `readelf -V` on the package's files: `ua_host` and `libil2cpp.so` ask
  for GLIBC 2.30, `libmonobdwgc-2.0.so` and `libmono-native.so` for 2.29.
- **What the port does meanwhile**: `port.json` is the port's own (`port.toml`, `files.own`)
  with `"min_glibc": "2.30"`. A change to `port.toml` that `port.json` carries (the description,
  the instructions, genres, stores, `reqs`) has to be made in both until upstream's hook sets it.
- pmcheck's warning `sh.env-knobs` (`launcher.sh:95`, `UA_FPS`, and the learning run's
  switches) and its note `patcher.system-write` (`mono-arm64/patchscript:41`, muOS's idle
  inhibit) are the template's as well.
- **For a report**: the third error, with the lines above. PortMaster-New's own
  `tools/build_release.py --do-check` passes the same folder with status 0.

## 17. `[hitch]` lines for nearly every frame where the usual frame is over 50 ms

- **Seen** 2026-12-25, in `build/scn/ten-full/run.log`: 9,842 `[hitch]` lines in 9,923 frames,
  1.11 MB of the log's 1.28 MB in under twelve minutes. With the game's Lighting Type Full the
  Smart Pro's median frame in a floor is 59 to 63 ms. With None (`ten-none`, 33.7 ms): 1,225
  lines in 17,624 frames.
- **Upstream**: `runtime/host/frames.c:488`,
  `if (dt > 0.050) { hitch++; hitch_line(dt, t, g_presented); }`; `docs/runtime.md:181-182`
  (`UA_FPS`, `UA_HITCH_CAUSES`).
- **Effect**: on a handheld where a game runs under 20 frames a second the line no longer marks
  a hitch, and it is most of the player's `log.txt`: about 6 MB an hour written to the card.
- **For a report**: the lines above. An idea, not tried: hold a frame against the window's median
  instead of 50 ms.

## 18. `pmu contribute` cannot pass its tests on an x86-64 computer

- **Seen** 2026-12-26, an x86-64 Linux computer where the `ua-rust` image runs emulated
  (`linux/arm64` under qemu's user mode, podman 6.2.1). `pmu contribute --repo <worktree>` on a
  change to `docs/compat/symptoms.toml`: `== tests: cargo test -p pmu (setup-rs/tools/rs.sh)`,
  then `pmu contribute: tests failed: nothing prepared`. The test binary's own output, run by
  hand: `test cmd::devtest::tests::the_hold_line ... FAILED`, panicked at
  `pmu/src/cmd/devtest/mod.rs:768:13` with
  `/usr/bin/nohup: failed to run command 'python3': No such file or directory`;
  `67 passed; 1 failed`.
- **Upstream**: `setup-rs/pmu/src/cmd/devtest/mod.rs:762`,
  `if Command::new("python3").arg("-c").arg("1").output().is_ok() {`: the part of the test that
  needs Python is meant to be left out where there is none, and the image has none by design
  (`setup-rs/docker/Dockerfile:6`, "No Python"). Emulated, starting a program that is not there
  does not come back as an error: the guard is true and line 768 fails. (Not looked at closer:
  qemu's user mode runs `vfork` as `fork`, so the child's failed `exec` cannot reach the parent
  as an error; the child then ends with status 127, which `is_ok()` does not look at.)
- **Effect**: on an x86-64 computer `pmu contribute` prepares nothing unless it is told
  `--no-test`. What was done here: an image `ua-rust` with `python3-minimal` added, named by
  `RS_IMAGE`; all of `cargo test -p pmu` passes in it.
- **For a report**: the lines above. An idea: the guard could ask for the status too
  (`.map(|o| o.status.success()).unwrap_or(false)`).

## 19. A donor names the folder it was built in, and a package carries the donors

- **Seen** 2026-12-26, in the package `pmu port package --donors donors` had made, before its
  release. Two files held the home folder of whoever built the donors, and so a login name:
  - `donor/donor-2022.3.60f1-il2cpp-arm64.apk`, `lib/arm64-v8a/libil2cpp.so`: 22 strings that
    begin with the editor's own folder, each a source file of libil2cpp with a line number, such
    as `<home>/Unity/Hub/Editor/2022.3.60f1/Editor/Data/il2cpp/libil2cpp/vm/Reflection.cpp(471) :
    Unsupported internal call for IL2CPP:MemberInfo::get_MetadataToken`;
  - `donor/donor-2022.3.60f1-mono-armv7.apk`, `assets/bin/Data/Managed/Assembly-CSharp.dll`: the
    project's folder, in its PDB entry
    `<TMPDIR>/tmp.Htzkfek43V/donor/Library/Bee/artifacts/1300b0aP.dag/Assembly-CSharp.pdb`.
- **Upstream**: `tools/donor/build.sh:59` makes the editor's project under `$TMPDIR`
  (`P=$(mktemp -d)/donor`), and lines 61 and 67 run the editor from where it is installed. On
  Linux the Unity Hub installs editors under the home folder (`~/Unity/Hub/Editor`), and a
  `TMPDIR` can be there too (here it was). `setup-rs/crates/port/src/package.rs:888` ships a
  donor without its 32-bit player and otherwise as it is. `pmu contribute` refuses a diff that
  has the user's or the computer's name (`contribute.rs:362`, `id -un` and `hostname -s`);
  nothing looks at a package.
- **Effect**: the zip a porter publishes names the porter's login, where the editor or the
  temporary folder is under the home folder.
- **What was done here**: `tools/donors.sh` runs upstream's `build.sh` with the editor bound to
  `/tmp/pmu-unity` for the one command (`bwrap --dev-bind / / --bind ~/Unity /tmp/pmu-unity`; a
  program started from a bound path sees itself there) and `TMPDIR=/tmp/pmu-donor`. The 22
  strings then begin with `/tmp/pmu-unity/Hub/Editor/...`, and `tools/pkg-names.sh` finds
  nothing in the package. Against the first pair, each new donor differs in its signature, in
  the small game's own data (`boot.config`, `globalgamemanagers`, `level0`, `unity_app_guid`)
  and in the one file named above: Unity's player is the same, byte for byte.
  The setup rehearsed from both copies builds the same game file as before and installs the same
  files.
- **What does not do it**: the editor's `IL2CPP_ADDITIONAL_ARGS` with
  `--compiler-flags=-ffile-prefix-map=<editor>=/unity-editor`. With 2022.3.60f1 the argument is
  on one of Bee's 653 nodes, `IL2CPP_CodeGen` (`il2cpp --convert-to-cpp`); the compiler is called
  by the `C_Android_arm64` nodes, and `libil2cpp.so` had the 22 paths as before.
- **For a report**: the lines above. An idea: `port package` could look in the donors for the
  home folder and the login, as `pmu contribute` does in a diff, and say so.

## 20. A game that sets a size larger than the window is drawn at that size and cut off; `--blit auto` cures it on a PowerVR only, `always` on a Mali too

- **Seen** 2026-12-26 on an R36H (dArkOS4Clone 20261126, RK3326, Mali-G31, SDL's KMSDRM, a
  640x480 panel; `docs/PORTLOG.md`), `build/r36h/runs/trace1/` and `trace2/`. The game's own
  code sets 1024x768 at its first starts (`docs/GAMEFACTS.md`). With `ANDROID_SHIM_TRACE=1`:
  `[android-shim trace] eglDestroySurface(host surface): kept`,
  `[android-shim trace] ANativeWindow_setBuffersGeometry(1024, 768, format 875713089)`,
  `[android-shim trace] eglCreateWindowSurface attribs (host surface returned): 0x3086=12420`,
  `W/Unity(71100): Hardware resolution scaling not supported, falling back to software scaling (blit).`,
  `[android-shim trace] ANativeWindow_setBuffersGeometry(0, 0, format 875713089)`.
  With `UA_GL_TRACE=20` the frame before those lines ends
  `[gl]   fb0 640x480 clear=- draws 406 verts 21078 inval=start:- end:- gpu 18.47 ms`
  and each of the four traced frames after them with a line as
  `[gl]   fb0 1024x768 clear=- draws 421 verts 24840 inval=start:- end:- gpu 24.10 ms`:
  twelve passes as before, none more. The panel, read from KMS, and `shot.req` show the same:
  the bottom left 640x480 of a 1024x768 picture. A box the game centres begins at x=217 and
  runs off the right edge.
- **With the present thread** (`UA_PRESENT_THREAD=full`) nothing changes:
  `[present] Unity's context 0x55c47b47c0: framebuffer 0 is 3 frames of 640x480 of the host's`,
  and `wshot-1.ppm` is `shot-1.ppm` pixel for pixel.
- **On the fbdev path too** (the evening of 2026-12-26, the Smart Pro, the released package
  started on an empty data folder, `build/scn/first-fb/`):
  `[android-shim warn] ANativeWindow_setBuffersGeometry(1024, 768): 1024x720, the most the window holds`,
  `[fbdev] window 1024x720: the display engine scales it to 1280x720`,
  `W/Unity(24751): Hardware resolution scaling not supported, falling back to software scaling (blit).`,
  and each traced frame after them ends
  `[gl]   fb0 1024x768 clear=- draws 421 verts 24840 inval=start:- end:- gpu 57.39 ms`.
  `/dev/fb0` and `shot.req` have the picture at its own size from the bottom left corner: the
  box the game centres is 272x166 at 376,253, its middle at 512,336 of 1280x720. The top 48
  lines are off the screen and its right fifth is empty. Nothing scales here, whatever the
  second line says: the log's line 96 is
  `[fbdev] the EGL driver presents the whole screen itself (host flips before)`, and the
  display engine's layer (`/sys/class/disp/disp/attr/sys`) stood at
  `crop[   0,   0, 720,1280] frame[   0,   0, 720,1280]` with that box on the screen.
- **On the Smart Pro the blit type cures it** (found that evening). `pmu android-data` sets
  `PlayerSettings.androidBlitType` to 1, Never, unless it is told otherwise
  (`setup-rs/crates/androiddata/src/args.rs:379`, `docs/android-data.md:94`), and with Never
  Unity makes no blit, whatever its line says. With `args = ["--blit", "auto"]` under
  `[android_data]` in `port.toml` (the setup's log: `PlayerSettings.androidBlitType = 2`) the
  same start (`build/scn/first-blit/`, `first-de/`) logs the same three lines, and each traced
  frame after them ends
  `[gl]   fb14 1024x768 clear=- draws 421 verts 24840 inval=start:- end:DS gpu 57.01 ms`,
  `[gl]   fb0 1280x720 clear=CDS draws 1 verts 3 inval=start:- end:- gpu 4.23 ms`:
  a framebuffer of Unity's own at the game's size, and one draw of it over the window. The
  box is 340x156 at 470,282, its middle at 640,360, in `/dev/fb0` and in the display engine's
  own capture (`capture_dump`): turned upright, the capture is `/dev/fb0` pixel for pixel.
- **What `auto` costs there**: nothing while the game sets no size. At the title on saved
  data the frame ends
  `[gl]   fb0 1280x720 clear=- draws 422 verts 24510 inval=start:- end:- gpu 78.40 ms`
  (`build/scn/title-blit-trace/`), straight into the window as with Never, and the Home Base
  stands at 15.1 frames a second with either (`hb-base`, `hb-blit`). Once the game has set a
  size the blit stays for that start: after the first menu's Done, the window's own size set
  again (`[fbdev] window 1280x720: the whole screen`), the traced frames still end with one
  draw into `fb0 1280x720`, 4.5 to 4.9 ms of the GPU's time each (`first-blit-yes/`).
- **On the R36H `--blit auto` changes nothing** (the same night, the package with it set up
  there: `PlayerSettings.androidBlitType = 2`, the Smart Pro's game file byte for byte;
  `build/r36h/runs/cand-first-nopt/`, `cand-first-pt/`). The shim's five lines are the
  release's, and each traced frame after them still has twelve passes and ends
  `[gl]   fb0 1024x768 clear=- draws 421 verts 24840 inval=start:- end:- gpu 23.97 ms`
  (`UA_PRESENT_THREAD=0`), or with the present thread
  `[gl]   fb1 1024x768 clear=- draws 421 verts 24840 inval=start:- end:- gpu 25.25 ms`,
  a frame of the host's. `shot.req` has the dialog 264x166 at 376,13, off the right edge:
  the bottom left 640x480 of the 1024x768 picture, as released. The window's picture
  (`wshot-1`) and the panel read from KMS at a start of the port as installed are that
  screenshot pixel for pixel.
- **Why: Unity's player chooses by the GPU's name.** Read in the 2022.3.60f1 arm64 player's
  `libunity.so`, the donor's file byte for byte, with the names of the editor's
  `libunity.sym.so` (`build/unity-xref.py`; the listings are under `build/`, Unity's own code,
  never tracked). `ContextGLES`'s
  `OnPostCreateSurface` prints the fallback line when the surface's size is not the size
  asked for, and puts the window's buffers back to 0, 0. Whether a blit then follows is
  `CheckAutoBlitType()`: with Never none; with Auto, for a size of the game's own, only where
  `IsBlitRequiredDueToResolutionMismatch()` is true. That function reads three flags which
  `gles::InitCaps` sets from the renderer's string: the one for "PowerVR" or "Apple", or the
  two for "Mali" and for an OpenGL ES 2 only GPU together. Its message on that way is
  `Unable to use fast blit path on PowerVR-based devices.` (printed where ua_host's log does
  not get it: none of the Smart Pro's logs has it). So Auto blits on the Smart Pro's GE8300
  and not on the R36H's Mali-G31, where it counts on Android's scaler as Never does. The
  function sets its flag and never clears it: the blit that stays once a size was set.
- **Upstream**: `docs/runtime.md:141`, "Resize requests stay inside the window: ... an
  `ANativeWindow_setBuffersGeometry` larger than the window is cut to it".
  `runtime/android/native_window.c:183` cuts a request only where a largest size is set, and
  `android_window_set_max_size` is called in one place, `runtime/host/display.c:510`, in
  `use_fbdev()`. The SDL path (`display_init`, line 560) sets the window's size and no largest
  one. `runtime/android/egl_glue.c:589`, `host_eglQuerySurface`, answers the host's size: Unity
  finds 640x480 where it asked for 1024x768, says it falls back, and draws 1024x768 all the same.
  The `[fbdev] window` line is `runtime/host/fbdev.c:676`, in `set_crop`, which
  `fbdev_new_window` (line 687) calls where the driver presents as well, though line 992's
  comment says of that driver "its presents do not go through our pans". No doc and no row of
  `docs/compat/symptoms.toml` leads from a cut picture, or from Unity's line, to `--blit`.
- **Effect**: a desktop game that sets a size of its own shows a part of its picture where the
  window is smaller, on either display path. Here: the game's first screens, at every start
  until its tutorial is done.
- **`--blit always` cures it on the R36H** (later that night; the tracked port with that word
  changed, `PlayerSettings.androidBlitType = 0`, set up there by its own setup;
  `build/r36h/runs/always-setup/`, `always-tut/`). The first dialog stands whole in the
  middle of the panel, 170x104 at 235,188, 0.625 of its size, at 16.0 frames a second for the
  24.0 of the cut picture, since Unity now draws all of the 1024x768. Where the game sets no
  size, the tutorial's level, the blit goes on: 23.3 frames a second (windows 23.2 to 23.4;
  median frame 42.1 ms) for 23.7 with Auto (23.5 to 23.9; 41.5 ms), 100 s with no login each,
  the same share of throttled seconds, one run each.
- **What the port does since 2026-12-27**: a `pre_convert` hook of its own
  (`port/hooks/blit-by-gpu.sh`) sets the converter's `--blit` by the GPU: `auto` where
  PowerVR's kernel driver runs, found as `runtime/host/gltexgrad.c:45` to 76 finds it (its
  node, or a DRM device it drives: the Smart Pro under spruceOS has no node), `always`
  elsewhere. It can because the setup sources a hook in its own shell
  (`setup-rs/templates/mono-arm64/patchscript:48`, `hook()`) and gives
  `"${ANDROID_DATA_ARGS[@]}"` to `pm android-data` afterwards (line 380). Both handhelds'
  setups took the hook's word, from one zip: `PlayerSettings.androidBlitType = 2` on the
  Smart Pro and `PlayerSettings.androidBlitType = 0` on the R36H, each game file the one of
  the package that had that word fixed, byte for byte. On the R36H the panel at the first
  dialog is the experiment's of the night before, pixel for pixel
  (`build/r36h/runs/opt2-setup/`). A setup that is interrupted after its conversion does not
  ask the hook again: entry 24.
- **Not known**: `--blit always` on the Smart Pro (not run: its blit pass took 4.2 to 4.9 ms
  where Auto made it); other Unity versions' rule.
- **For a report**: the lines above. What would serve a port: the host standing in for
  Android's scaler (a frame of the size asked for as framebuffer 0, scaled onto the window:
  the present thread already holds Unity's frames); until then a row in `symptoms.toml` under
  Unity's line that names `--blit auto` for a PowerVR and `--blit always` elsewhere, with its
  price; and the `[fbdev] window` line only where something scales.
- **Reported** 2026-12-26 as issue 67, written before the R36H's run; that run and Unity's
  rule went into a comment there the same night, and what Always did into a second one.

## 21. `UA_PRESENT_THREAD=full` at the panel's size on an R36H: 19.9 to 22.3 frames a second

- **Seen** 2026-12-26, the same R36H, the game's tutorial level with nothing moving, 640x480,
  started through `sudo perfmax performance` as EmulationStation does (`build/r36h/runs/tut-base`,
  `explore`, `tut-pt2`, `tut-pt-rec`). As released 19.9 and 19.4 frames a second (median frame
  49.3 and 50.6 ms); with `UA_PRESENT_THREAD=full` 22.3 (43.7 ms); with that and `UA_GL_REC=auto`
  21.4 (45.5 ms; `[glrec] thread: the GL thread replays the frames and makes the swaps from here
  on`). Each from 120 s or more with no login. The SoC stood at 81 to 84 C in all of them, the
  CPU's clock at a median of 816 MHz of 1296.
- **Upstream**: `docs/runtime.md:111` has `full` as "opt-in, a measurement so far", with no clear
  gain in one game and 38 to 46 - 48 in another; `docs/porting.md:1103` names the two settings
  for this class at a render size.
- **Again** the same night, with the package that ships it (`build/r36h/runs/cand-tut`): 23.7
  (41.5 ms; windows 23.5 to 23.9) over 120 s with no login, the same scene by its last
  screenshot (123 of 307,200 pixels differ from `tut-pt2`'s), the clock at a median of
  1008 MHz. And where the game draws 1024x768, its first dialog: 24.0 with it (41.4 ms, 190 s;
  `cand-tut-void`) for 17.3 as released, and with the traces on 23.7 (`cand-first-pt`) for
  17.9 with `UA_PRESENT_THREAD=0` (55.3 ms; `cand-first-nopt`).
- **Effect**: an eighth more at the panel's size in this game (the afternoon's pair: the
  night's 23.7 came at a higher clock, with no run without the thread beside it), a third
  more at its first dialog, and nothing more from the GL thread on a handheld this hot.
- **For a report**: one game, one scene, one handheld, charging and hot. A figure for the doc's
  row, no bug.

## 22. `porting.md` gives the R36S class no swap; dArkOS4Clone has 1 GiB of zram

- **Seen** 2026-12-26, the same R36H: `MemTotal: 992104 kB`, `/dev/zram0 partition 1048572`,
  swappiness 100. The game holds up to 1,226 MB while its tutorial level loads and 1,175 to
  1,203 MB standing in it, 650 to 690 of them resident and 500 to 555 in zram. 39 MB were
  available at the least, and nothing was killed.
- **Upstream**: `docs/porting.md:1100`, "1 GB of which the kernel reports about 895 MB, and no
  swap", and lines 1116 and 1117, where a game over about 650 MB "is stopped by the kernel there".
- **Effect**: by that page this game could not run on the class. On this firmware it does.
- **For a report**: a note for the page: which firmware has zram, and that a game can live on it.

## 23. `input.md` has PortMaster's maps by position; on dArkOS4Clone the port gets one by letter

- **Seen** 2026-12-26, the same R36H. `/tmp/gamecontrollerdb.txt`, which PortMaster's
  `get_controls` writes and a launcher exports, is one line, the stock one for the pad:
  `190000004b4800000011000000010000,GO-Super Gamepad,a:b1,b:b0,` ... `x:b2,y:b3,platform:Linux,`.
  The device tree names the pad's codes `GPIO BTN-B` 304, `GPIO BTN-A` 305, `GPIO BTN-X` 307 and
  `GPIO BTN-Y` 308; the driver's `swap_ab` and `swap_xy` are 0. Pressed on the pad's own node
  with that map (`build/r36h/runs/btn-inst/`), 304 came as
  `[input] 46.256 f682: b down: key 97 -> 1` and 305 as `[input] 53.286 f805: a down: key 96 -> 1`.
  The first left the game's "Please select a controller" as it was, the second chose.
- **PortMaster** 2026.09.13-0343, `control.txt:160` to 162: `mapper.py` runs only
  `if [[ -f "${HOME}/.config/emulationstation/es_input.cfg" ]]`. dArkOS4Clone has
  `/etc/emulationstation/es_input.cfg` and no such file under `~/.config`.
- **Upstream**: `docs/input.md:54` and 55, "PortMaster's own maps are by position (its `mapper.py`
  turns EmulationStation's `b` into SDL's `a`)"; line 51, a prompts patch shows the Nintendo layout's
  letters unless `UA_PAD_LETTERS` is `xbox`; line 69, a launcher's check for muOS's Retro map,
  the one map by letter the page knows.
- **Effect**: on this firmware the game's own letters are the printed ones, as on muOS's Retro
  map. A README or a prompts patch that follows the page names every face button wrongly there.
  This port's README did in its first release: its table was written on the Smart Pro, whose
  map is by position.
- **Not known**: which other firmwares give a port a stock line by letter (ArkOS has the same
  branch of `control.txt`); that this R36H's shell prints the letters where its device tree has
  them (nobody looked).
- **For a report**: the lines above. What would serve a port: the launcher told the two kinds
  apart by the map it is given, not by the firmware's name.

## 24. A setup continued after its conversion asks no hook of the port's before it packs

- **Read** 2026-12-27 in `setup-rs/templates/mono-arm64/patchscript`, which the port's
  `setup/patchscript` is byte for byte, when the hook of entry 20 was written. Not run: no
  setup was interrupted to see it.
- **Upstream**: `hook()` (line 48) sources `setup/hooks/<name>` in the setup's own shell. A
  step of the setup is left out at the next launch once it is marked done
  (`if [ ! -f "$W/.step_convert" ]`, line 256; `mark convert`, line 280), and the hooks are
  asked inside the steps: `game` at line 192, `pre_convert` at 257, `post_convert` at 279.
  The packing is a step of its own (line 338), with
  `pm android-data "${args[@]}" "${ANDROID_DATA_ARGS[@]}"` at line 380 and `post_pack` after
  it, at 384. `docs/porting.md:499` names the five points and says the hooks are sourced; it
  does not say which of them a continued setup asks again.
- **Effect**: what a `pre_convert` hook sets for the packing (`ANDROID_DATA_ARGS` here) is
  lost when the setup is interrupted after `mark convert` and before the packing is done. The
  next launch packs with `setup.env`'s words, and no hook is asked before it. In this port
  that is `--blit always`, the word `port.toml` has for that reason: right on every GPU, and
  on a PowerVR a blit in every frame that Auto would spare (entry 20; what it costs on the
  Smart Pro is not measured). `tests/blit-by-gpu.sh` holds `port.toml` and `setup.env` to
  that word.
- **For a report**: the lines above, and a run: a setup ended during its packing on a
  handheld and started again, with `patchlog.txt`'s lines of both launches. What would serve
  a port: a point that every launch asks which still has to pack (a `pre_pack`), or the
  packing's options kept with the conversion's mark.
