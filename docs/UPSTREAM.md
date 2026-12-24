# What portmaster-unity should hear from this port

Bugs and gaps found in wild1walker/portmaster-unity while porting, kept here until the port is
done. **Nothing in this file has been reported.** Sending a report or a pull request is the
owner's (`AGENTS.md`, rule 6).

Upstream is pinned at `aeb1439a7209b8cff6427bd15dc6b49b517ec58b` (`deps.lock`); every file and
line below is of that commit. The logs named are under `build/device/`, which git ignores: they
are on the porter's machine only, and a report has to carry its lines itself.

Add an entry when something is found, not afterwards: the date, the log's own line, upstream's
file and line, what it does to a port, and what a report still needs.

| # | What | State |
|---|---|---|
| 1 | The learning run's stamp needs `cksum` and `stat`; spruceOS has neither | ready to report |
| 2 | `pmu diagnose` takes the patcher's `Killed` notice for an out-of-memory kill | ready to report |
| 3 | `UA_GL_ARENA=1` never opens with Unity 2022.3.60f1 on PowerVR | cause not known yet |
| 4 | No rows for Unity 2022.3.60f1 arm64: buffer pool, present point, code layout | a contribution, not a bug |
| 5 | The 2022.3 Mono has no `mono_unity_runtime_invoke_info` | a contribution, not a bug |
| 6 | The mono-arm64 route works on Unity 2022.3.60f1, a line `mono-arm64.md` does not name | a result to send |
| 7 | `pmu-dev.sh` without a tool's name prints `pmu.sh`'s usage, not its tools | ready to report |
| 8 | A message a game logs every frame fills the log; the runtime cannot thin it out | an idea |
| 9 | `plugins.md` says GOG builds catch Galaxy's failures; this one does not | a note for its docs |
| 10 | The Mono a port ships is built from a branch's head, not a pinned commit | a note |
| 11 | The frame steps on the Smart Pro are 16.8 ms, `ua_host` reads 63.05 Hz | to be checked first |

## 1. The learning run's stamp needs `cksum` and `stat`

- **Seen** 2026-12-24, TrimUI Smart Pro, spruceOS 4.4.2, in the `log.txt` of each of three runs:
  `/mnt/SDCARD/Roms/PORTS/Streets of Rogue.sh: line 133: cksum: command not found`, twice.
  `data/learn.stamp` holds the bytes `20 20 0a`: three empty fields.
- **Upstream**: `setup-rs/templates/mono-arm64/launcher.sh:133`, and the same line at
  `il2cpp-arm64/launcher.sh:132` and `apk/launcher.sh:140`:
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
- **Still needed**: with which target and usage Unity 2022.3.60f1 sizes its dynamic buffers on
  this driver (a guess, not checked: through `GL_COPY_WRITE_BUFFER`).

## 4. No rows for Unity 2022.3.60f1 arm64

- **Seen** 2026-12-24, `log.txt`:
  `[unitypool] UA_GLES_POOL: this libunity.so is not one whose buffer pool was read (pmu-dev unityhooks); Unity's own pool is used`,
  `[unityhooks] UA_PRESENT_SYNC: this libunity.so is not one whose present sync point was read (pmu-dev unityhooks); left as the game has it`,
  `[relayout] libunity.so: no list for build id a01e11a972b1fe06b3799b2a5e8c964c3168c690 in ...: not laid out`.
- **Upstream**: the rows that tie a layer to one player are in 17 files under `runtime/host/`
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
