# shellcheck shell=bash
# How Unity brings a picture to the screen that the game draws at another size than the screen's
# (the setup sources this at pre_convert, before the game is converted and packed). Streets of
# Rogue draws its first screens at 1024x768, at every start until its tutorial is finished. On
# Android the system's scaler fits such a picture to the screen. Here nothing does, and it is cut
# off unless Unity scales it itself: its blit, the converter's --blit.
#   auto    Unity blits once the game has set a size, and only where its own rule says so: for a
#           GPU named PowerVR, not for a Mali (Unity 2022.3). On a PowerVR that is enough.
#   always  Unity blits in every frame of every start, on any GPU. On an R36H (Mali-G31, 640x480)
#           the first screens are whole with it, and play ran at 23.3 frames a second for 23.7.
# So: auto where PowerVR's kernel driver runs, always everywhere else. The driver is looked for as
# portmaster-unity's ua_host looks for it (runtime/host/gltexgrad.c): its own node, or a DRM
# device that it drives (a TrimUI Smart Pro under spruceOS has no node).
# setup.env's own word is always (port.toml, [android_data] args): a setup that is interrupted
# after its conversion goes on without this hook, and packs with that word on every handheld.
# Nothing of the game's play changes: this is how the finished picture reaches the screen.
# The two variables are for tests/blit-by-gpu.sh, which puts stand-ins there.
blit_node=${BLIT_PVR_NODE:-/dev/pvrsrvkm}
blit_drm=${BLIT_DRM_CLASS:-/sys/class/drm}
blit_pvr=
if [ -e "$blit_node" ]; then
  blit_pvr=$blit_node
else
  for blit_d in "$blit_drm"/*/device/driver; do          # a link to the driver's folder
    blit_t=$(cd -P "$blit_d" 2>/dev/null && pwd -P) || continue
    if [ "${blit_t##*/}" = pvrsrvkm ]; then blit_pvr=${blit_d%/device/driver}; break; fi
  done
fi
if [ -n "$blit_pvr" ]; then blit_type=auto; else blit_type=always; fi
blit_set=
for ((blit_i = 0; blit_i + 1 < ${#ANDROID_DATA_ARGS[@]}; blit_i++)); do
  if [ "${ANDROID_DATA_ARGS[blit_i]}" = --blit ]; then ANDROID_DATA_ARGS[blit_i + 1]=$blit_type; blit_set=1; fi
done
if [ -z "$blit_set" ]; then ANDROID_DATA_ARGS+=(--blit "$blit_type"); fi
if [ -n "$blit_pvr" ]; then
  echo "the first screens: a PowerVR GPU ($blit_pvr), Unity scales them by its own rule (--blit auto)"
else
  echo "the first screens: no PowerVR GPU here, Unity scales every frame itself (--blit always)"
fi
