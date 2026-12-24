#!/bin/sh
# tsp-facts.sh: read-only hardware and firmware facts of a TrimUI Smart Pro (spruceOS), the input
# of TSPHARDWAREFACTS.md. It changes nothing on the device.
#   tools/dev-ssh.sh tools/tsp-facts.sh > build/tsp-facts.txt
# busybox ash: no bashisms, no GNU-only options (the device's sort has no -k, its /proc no smaps).
# A file that is not there prints nothing, which is a fact too.
sec() { echo; echo "## $*"; }
show() { for f in "$@"; do [ -r "$f" ] && echo "$f: $(tr '\0' ' ' < "$f" 2>/dev/null | head -c 600)"; done; }
vmax() { awk -F. -v p="$1" '{ if ($NF + 0 > m) m = $NF + 0 } END { if (NR) print p m }'; }
SD=/mnt/SDCARD
CF=$SD/Persistent/portmaster/PortMaster

sec identity
show /proc/device-tree/model /proc/device-tree/compatible /etc/version
uname -a
echo "spruce: $(head -1 $SD/spruce/spruce 2>/dev/null)"
grep -E '^export (BRAND|TARGET_FW_VERSION|DISPLAY_WIDTH|DISPLAY_HEIGHT|DEVICE_MAX_CORES_ONLINE|CPU_PERF_MAX_FREQ|CPU_OVERCLOCK_MAX_FREQ|DEVICE_NUM_ANALOG_STICKS)=' \
    "$SD/spruce/scripts/platform/SmartPro.cfg" 2>/dev/null

sec cpu
grep -E '^(CPU implementer|CPU architecture|CPU variant|CPU part|CPU revision|Features)' /proc/cpuinfo | sort | uniq -c
C=/sys/devices/system/cpu
show $C/present $C/online
for p in $C/cpufreq/policy*; do
    [ -d "$p" ] || continue
    show "$p/affected_cpus" "$p/scaling_governor" "$p/scaling_available_governors" \
         "$p/scaling_min_freq" "$p/scaling_max_freq" "$p/cpuinfo_min_freq" "$p/cpuinfo_max_freq" \
         "$p/scaling_available_frequencies"
done

sec memory
grep -E '^(MemTotal|MemFree|MemAvailable|SwapTotal|SwapFree|CmaTotal|CmaFree)' /proc/meminfo
cat /proc/swaps 2>/dev/null
show /sys/block/zram0/disksize /sys/block/zram0/comp_algorithm /proc/sys/vm/swappiness /proc/sys/vm/overcommit_memory
echo "stack (address-space width): $(grep '\[stack\]' /proc/self/maps)"

sec kernel
if [ -r /proc/config.gz ]; then
    zcat /proc/config.gz | grep -E '^CONFIG_(ARM64_VA_BITS|ARM64_4K_PAGES|ARM64_16K_PAGES|ARM64_64K_PAGES|COMPAT|BINFMT_MISC|USER_NS|INPUT_UINPUT|DRM|FB|ZRAM|SQUASHFS|SQUASHFS_XZ|SQUASHFS_ZSTD|OVERLAY_FS|FUSE_FS|BLK_DEV_LOOP|ANDROID_BINDER_IPC|ASHMEM|SECCOMP|TRANSPARENT_HUGEPAGE|HZ|PREEMPT|PROC_PAGE_MONITOR)='
else
    echo "no /proc/config.gz"
fi
echo "filesystems: $(awk '{print $NF}' /proc/filesystems | tr '\n' ' ')"

sec storage
df -h 2>/dev/null | grep -E '^(Filesystem|/dev/root|tmpfs +[0-9.]+[MG] .* /tmp$|overlayfs:/overlay .* /$|/dev/by-name/UDISK|/dev/mmcblk1p1 .* /mnt/SDCARD$)'
mount | grep -E ' (/mnt/SDCARD|/tmp|/tmp/shm|/dev/shm) '

sec display
G=/sys/class/graphics/fb0
show $G/modes $G/bits_per_pixel $G/virtual_size $G/stride $G/pan
echo "drm: $(ls /sys/class/drm 2>/dev/null | tr '\n' ' ')"
for c in /sys/class/drm/card*-*; do [ -e "$c" ] && show "$c/status" "$c/modes"; done
echo "disp: $(ls /sys/class/disp 2>/dev/null | tr '\n' ' ') backlight: $(ls /sys/class/backlight 2>/dev/null | tr '\n' ' ')"
ls -l /dev/fb0 /dev/dri/card0 /dev/dri/renderD128 2>/dev/null | awk '{print $1, $3, $4, $NF}'

sec gpu
show /sys/kernel/debug/pvr/version
lsmod 2>/dev/null | grep -i -E '^(pvrsrvkm|dc_sunxi|mali|panfrost)'
for l in libEGL.so libGLESv2.so libGLES_CM.so libIMGegl.so libsrv_um.so libusc.so libglslcompiler.so \
         libpvrNULL_WSEGL.so libVK_IMG.so.1 libvulkan.so.1 libPVROCL.so.1; do
    [ -e "/usr/lib/$l" ] && echo "/usr/lib/$l $(wc -c < "/usr/lib/$l") bytes"
done
ls -d /usr/share/vulkan /etc/vulkan 2>/dev/null
echo "GLES: $(strings /usr/lib/libGLESv2.so 2>/dev/null | grep -m1 -E '^OpenGL ES [0-9.]+ build')"
echo "EGL: $(strings /usr/lib/libIMGegl.so 2>/dev/null | grep -m1 -E '^[0-9.]+ build')"

sec libraries
ls -l /lib/libc.so.6 /lib/ld-linux-aarch64.so.1 2>/dev/null | awk '{print $9, $10, $11}'
echo "glibc max: $(strings /lib/libc.so.6 2>/dev/null | grep -E '^GLIBC_2\.[0-9]+$' | vmax GLIBC_2.)"
echo "libstdc++ max: $(strings /usr/lib/libstdc++.so.6 2>/dev/null | grep -E '^GLIBCXX_3\.4\.[0-9]+$' | vmax GLIBCXX_3.4.)"
echo "armhf userland: $(ls -d /lib/ld-linux-armhf.so.3 /lib32 /usr/lib32 2>/dev/null | tr '\n' ' ')"
# shellcheck disable=SC2010
echo "/usr/trimui/lib: $(ls /usr/trimui/lib 2>/dev/null | grep -E '\.so\.[0-9]+$' | tr '\n' ' ')"
# shellcheck disable=SC2010
echo "/usr/lib (media): $(ls /usr/lib 2>/dev/null | grep -E '^lib(SDL|openal|asound|pulse|pipewire|udev|drm|gbm|wayland|X11|xcb|freetype|png|jpeg|curl|ssl|crypto|z|vorbis|ogg|mpg123|FLAC|sndfile|avcodec)[^ ]*\.so\.[0-9]+$' | tr '\n' ' ')"

sec audio
cat /proc/asound/cards /proc/asound/pcm 2>/dev/null
echo "sound servers: pipewire=$(pidof pipewire) pulseaudio=$(pidof pulseaudio)"
grep -c . /etc/asound.conf 2>/dev/null | sed 's/^/\/etc\/asound.conf lines: /'
grep -E '^pcm\.|type (dmix|softvol|plug|asym)' /etc/asound.conf 2>/dev/null | tr -s ' ' | tr '\n' ';'; echo

sec input
grep -E '^(I:|N:|H:|B: (EV|KEY|ABS|FF)=)' /proc/bus/input/devices 2>/dev/null
ls -l /dev/uinput 2>/dev/null | awk '{print $1, $NF}'

sec thermal and power
for z in /sys/class/thermal/thermal_zone*; do
    [ -d "$z" ] && echo "$(basename "$z"): $(cat "$z/type" 2>/dev/null) $(cat "$z/temp" 2>/dev/null)"
done
for s in /sys/class/power_supply/*; do
    [ -d "$s" ] && echo "$(basename "$s"): $(cat "$s/type" 2>/dev/null) $(cat "$s/status" 2>/dev/null) $(cat "$s/capacity" 2>/dev/null)"
done

sec portmaster
echo "controlfolder: $CF"
echo "version: $(cat "$CF/version" 2>/dev/null)"
echo "funcs: $(grep -m1 -E '^export PM_FUNCS_VERSION=' "$CF/funcs.txt" 2>/dev/null)"
echo "utils: $(ls "$CF/utils" 2>/dev/null | tr '\n' ' ')"
echo "runtimes: $(ls "$CF/runtimes" 2>/dev/null | tr '\n' ' ')"
echo "libs: $(ls "$CF/libs" 2>/dev/null | tr '\n' ' ')"
echo "tools: $(cd "$CF" 2>/dev/null && ls 7zzs.aarch64 astcenc.aarch64 xdelta3 gptokeyb2 innoextract.aarch64 2>/dev/null | tr '\n' ' ')"
for f in "$CF"/device_info_*.env; do [ -r "$f" ] && { echo "$f:"; cat "$f"; }; done
echo "ports folder ($SD/Roms/PORTS): $(ls "$SD/Roms/PORTS" 2>/dev/null | head -60 | tr '\n' '|')"
grep -A8 '"Governor"' "$SD/Emu/PORTS/config.json" 2>/dev/null | grep -E '"selected"'

sec tools
for t in bash python3 busybox unzip tar gzip xz zstd 7zr rsync curl wget strace gdb gdbserver readelf taskset; do
    p=$(command -v "$t" 2>/dev/null); [ -n "$p" ] && echo "$t: $p"
done
echo "PATH=$PATH"
busybox 2>&1 | head -1
exit 0
