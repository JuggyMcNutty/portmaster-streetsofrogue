#!/bin/sh
# tsp-assumptions.sh <tsp-facts.txt>: what the port relies on about the handheld, checked against
# the output of tools/tsp-facts.sh. A failing line names what is different on this device: read
# the matching part of TSPHARDWAREFACTS.md, correct it, and see what the difference means for the
# port before going on.
set -u
F=${1:?usage: tsp-assumptions.sh <output of tools/tsp-facts.sh>}
if [ ! -s "$F" ]; then
    echo "not ok 1 - $F is missing or empty (tools/dev-ssh.sh tools/tsp-facts.sh > $F)"
    echo "1..1"
    exit 1
fi
fail=0; n=0
has() {   # has <what the port needs> <extended regex that one line of the probe matches>
    n=$((n + 1))
    if grep -q -E -- "$2" "$F"; then echo "ok $n - $1"; else echo "not ok $n - $1 (no line matches: $2)"; fail=1; fi
}
has "an Allwinner A133 (the Smart Pro's SoC)" '^/proc/device-tree/compatible: allwinner,a133 '
has "an aarch64 Linux 4.9 kernel" '^Linux [^ ]+ 4\.9\.[0-9]+ .* aarch64 '
has "4 KiB pages (ua_host's loader has no 16 KiB-page support)" '^CONFIG_ARM64_4K_PAGES=y$'
has "glibc 2.31 or newer (ua_host and Unity's Mono are built against 2.31)" '^glibc max: GLIBC_2\.(3[1-9]|[4-9][0-9])$'
has "no 32-bit userland (the port is aarch64 only)" '^armhf userland: $'
has "OpenGL ES 3 (the converted shaders are GLSL ES 3.00)" '^GLES: OpenGL ES 3\.[0-9]'
has "PowerVR's kernel driver (ua_host's UA_GL_TEXGRAD default follows it)" '^pvrsrvkm '
has "PowerVR's fbdev window system (ua_host's display path here)" '^/usr/lib/libpvrNULL_WSEGL\.so '
has "a 1280x720 framebuffer" '^/sys/class/graphics/fb0/modes: U:1280x720p'
has "no KMS connector (the DRM card is the GPU's alone)" '^drm: card0 controlD64 renderD128 version $'
has "the firmware's SDL2" '^/usr/trimui/lib: .*libSDL2-2\.0\.so\.0 '
has "an ALSA card" '^ 0 \[audiocodec'
has "no sound server holding the card" '^sound servers: pipewire= pulseaudio=$'
has "the built-in pad as an Xbox 360 pad" '^N: Name="TRIMUI Player1"$'
has "two analog sticks" '^ANALOG_STICKS="2"$'
has "PortMaster's funcs.txt 4 or newer (pm_show_error's options)" '^funcs: export PM_FUNCS_VERSION=([4-9]|[1-9][0-9])$'
has "PortMaster's patcher (the first-launch setup's screen)" '^utils: .*patcher\.txt '
has "the patcher's LOVE runtime" '^runtimes: .*love_11\.5'
has "PortMaster's 7-Zip (the setup unpacks with it)" '^tools: 7zzs\.aarch64 '
has "an exFAT card (case-blind: Roms/ports is Roms/PORTS)" '^/dev/mmcblk1p1 on /mnt/SDCARD type exfat '
has "ports start in Performance mode, 1.8 GHz (Overclock from 2026-12-24 to 2026-12-26: those days' frame rates were measured in it)" '"selected": "Performance"'
echo "1..$n"
exit $fail
