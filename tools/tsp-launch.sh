#!/bin/sh
# tsp-launch.sh: starts the port on the TrimUI Smart Pro as spruceOS's menu starts it, so the game
# gets the Ports system's CPU mode (four cores at its clock) and the menu comes back when it ends.
# It runs ON the handheld:   tools/dev-ssh.sh tools/tsp-launch.sh
# The menu's way: one line in /tmp/cmd_to_run.sh, then MainUI ends and spruce's principal.sh runs
# the line. Stop the game with Select + Start on the handheld, or:
#   tools/dev-ssh.sh -c 'kill $(pidof ua_host)'
P="/mnt/SDCARD/Roms/PORTS/Streets of Rogue.sh"
L="/mnt/SDCARD/Emu/PORTS/../../spruce/scripts/emu/standard_launch.sh"
[ -f "$P" ] || { echo "tsp-launch: no $P (install the port first)"; exit 1; }
[ -f "$L" ] || { echo "tsp-launch: no $L (not spruceOS?)"; exit 1; }
if [ -e /tmp/cmd_to_run.sh ]; then
    echo "tsp-launch: something is running already: $(cat /tmp/cmd_to_run.sh)"
    exit 1
fi
pidof MainUI >/dev/null || { echo "tsp-launch: the menu (MainUI) is not in front"; exit 1; }
printf '"%s" "%s"\n' "$L" "$P" > /tmp/cmd_to_run.sh
killall MainUI
echo "tsp-launch: started $P"
