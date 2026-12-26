# TrimUI Smart Pro: hardware and firmware facts

The handheld this port is developed and tested on. Everything under a "Measured" heading was read
from the device on 2026-12-24 with `tools/tsp-facts.sh`, which changes nothing there.
`tests/tsp-assumptions.sh` checks the facts the port relies on. Measure again after an update of
the firmware, spruceOS or PortMaster, and correct this file from the new output. It was read again
on 2026-12-25: the Ports system's CPU mode had been changed in the menu (below), and the ports
folder now holds this port. And on 2026-12-26, after that mode was set back.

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
  1.8 GHz (`CPU_PERF_MAX_FREQ=1800000`), Overclock 2.0 GHz, Smart from 1008 MHz. On this
  handheld the two differ in that clock only (`set_performance` and `set_overclock` in
  `spruce/scripts/platform/device_functions/utils/cpu_control_functions.sh`).
- The Ports system is set to **Performance** (`Emu/PORTS/config.json`), as at the first probe.
  From 2026-12-24 to 2026-12-26 it was Overclock: the menu rewrote the file on 2026-12-24 at
  12:08, a minute after a session of the game had ended, and every start of a port from then on
  has the line `CPU Mode now locked to OVERCLOCK: 0123 @ 2000000` in `Saves/spruce/spruce.log`.
  On 2026-12-26 at 09:23 the owner had it set back (the file's one word, over SSH, with the menu
  in front); every start since has `CPU Mode now locked to PERFORMANCE: 0123 @ 1800000`.

A program started over SSH therefore runs on two slow cores, and one started from the menu on four
at the clock of its system's CPU mode: for a port 1.8 GHz, and 2.0 GHz in those two days. Frame
rates are only measured in runs started as the menu starts them (`tools/tsp-launch.sh`). The mode
is a setting of the menu's and can change between two days of work: run the probe before a
series of measurements.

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

Writing to the card over Wi-Fi and SSH (2026-12-24, `cat` into a file there): 39.6 MB in 15 s,
and 164.9 MB in 60 s with its `md5sum` on the handheld included. That is about 2.7 MB a second.

## Display (measured)

- `/sys/class/graphics/fb0`: mode `U:1280x720p-63`, 32 bits a pixel, stride 5120 bytes, virtual
  size 1280x13107 (room for 18 screens). `/dev/fb0` is root-only.
- `/sys/class/drm` has `card0`, `controlD64` and `renderD128`: the GPU's own device
  (`platform-gpu`), with no connector. Nothing here does KMS; `/dev/dri/renderD128` is open to all.
- `/sys/class/disp/disp`: Allwinner's display engine. No `/sys/class/backlight`.
- PortMaster reports 1280x720, 60 Hz, orientation 0.
- `ua_host` reads 63.05 Hz from the mode's timings. The game's frames reach the panel in steps of
  about 16.8 ms (medians of 50.4 and 101.0 ms for three and six steps, 2026-12-24), which is
  59.5 Hz. That is derived from frame times, not measured at the panel.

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
- Unity's player lists over a hundred OpenGL ES extensions on this driver (its start in
  `log.txt`), among them `GL_KHR_texture_compression_astc_ldr`,
  `GL_IMG_texture_compression_pvrtc` and `pvrtc2`, `GL_OES_compressed_ETC1_RGB8_texture`,
  `GL_EXT_shader_framebuffer_fetch` and `GL_EXT_buffer_storage`. ETC2 is part of OpenGL ES 3.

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

`cpu_thermal_zone` 48.8 C, `gpu_thermal_zone` 48.7 C, `ddr_thermal_zone` 48.3 C,
`axp2202-battery` 35.4 C. Battery full, on USB power.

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
  port follows from those two; `tools/tsp-launch.sh` writes it, and started the port that way on
  2026-12-24: the game then has cores 0 to 3 at 1.8 GHz with `performance` (at 2.0 GHz while the
  Ports system was set to Overclock), and the menu's mode is back about a minute after the game
  ends.
- Tools on the SSH `PATH`: bash, python3, busybox 1.36.1, unzip, tar, gzip, xz, 7zr, rsync, curl,
  wget, md5sum, hexdump. Not there: zstd, strace, gdb, gdbserver, readelf, taskset, `cksum` and
  `stat` (busybox has both as applets). A port's script that calls `cksum` gets
  `command not found`.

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
- **Measuring:** from the menu's launch only, in the Ports system's CPU mode: Performance, and
  Overclock from 2026-12-24 to 2026-12-26. Where it is Overclock, `tools/tsp-perf-clock.sh`
  gives one run the Performance mode's clock.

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

## Streets of Rogue on it (measured 2026-12-24)

From the first launches, started as the menu starts a port. `docs/PORTLOG.md` has the profile.

- The first-launch setup takes 3 min 47 s from GOG's installer. The port's folder is 443 MB
  afterwards.
- Frame rate: 9.9 a second at the game's first screen, untouched; 19.2 to 19.5 in a floor
  (`[fps]` lines of 10 s each, over two minutes).
- The game's process holds 1.1 GB in play (`rss 1091 MB` to `1131 MB`); 1.5 GB of the 2,985 MB
  are still available.
- Temperature: 61 C at the first screen three minutes after the start, 73 C after seven minutes
  with a floor in play, 50 C back in the menu.

## Not measured yet

| What | How | Why it matters |
|---|---|---|
| The largest texture | portmaster-unity's `egltest` (`runtime/host/egltest.c`, built with the runtime), run on the device | the setup's log names no texture conversion for this game |
| Whether every converted shader compiles on this driver | its `shadercheck` (`runtime/host/shadercheck.c`) | magenta or missing objects |
| Vulkan's device properties | not needed for this port (the player runs on OpenGL ES) | none today |
| Frame rate, memory and temperature over a ten-minute session through several floors | the `[fps]` lines of `log.txt` | the Smart Pro's result for the port |
