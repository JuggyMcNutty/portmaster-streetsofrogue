#!/bin/sh
# assembly-csharp.sh <the game's Managed folder> <an empty folder> [<the port's folder>]: the port's
# patches of the game's code. The setup runs it on the handheld (port.toml, files.assembly_patches)
# and takes Assembly-CSharp.dll from the second folder.
#
# 1. GOG Galaxy. Streets of Rogue v99i asks Galaxy's library for news in every frame:
#    GalaxyManager.Update is one call, GalaxyInstance.ProcessData(). No Linux copy of the game ships
#    that library, so the call can only throw (DllNotFoundException: GalaxyCSharpGlue), and Unity
#    writes the exception into the log every frame: 6.5 MB in 8 minutes on a handheld. Here the five
#    bytes of that call become no-ops. With the library absent the method did nothing else.
#
# 2. The 4:3 picture. On a screen narrower than 16:9 the game keeps a 16:9 strip between two bars.
#    From 4:3 up to 16:9 (1.3 to 1.7) the level now fills the screen by its height, a third bigger
#    at 4:3, and a sixth of a PC's view is off the screen on each side. That is a change of what a
#    player sees, made by the port's owner's decision. At 16:9 and wider nothing changes.
#    - tk2dCamera.GetScaleForOverride: the aspect below which it fits the width is 1.3, not the
#      camera's own 1920/1080.
#    - MenuGUI.SetResolutionAspect, written again: the bars go, the menus' backgrounds cover the
#      screen, and the HUD stands at the screen's edges (tools/aspect-il.py is its source).
#    - BuffDisplay.RealStart: it no longer puts the money and the weapon back to the place they had
#      before that; nothing else has moved them by then.
#    - InvInterface.SetTooltipPosition: with a gamepad the item tooltip waits 1044 below the middle,
#      out of sight at 16:9 only. It is now Max(Screen.height * 1856 / Screen.width, 1044).
#    A file keep-16x9 in the port's folder leaves all of 2 out: the picture is then the PC's.
#
# The file is known by its checksum (GOG's and Steam's v99i are one file). Any other file is
# copied as it is: an update of the game is set up unpatched and plays as it did before.
set -u
m=${1:?the Managed folder}
o=${2:?the folder to write into}
port=${3:-}
f=Assembly-CSharp.dll
known=bcb33de56b5e84fb07d51d8afb8e8595
patched=492962de5fa97459af1a642af9ffdfb6       # all of it
patched16x9=bad479931808527c53b47180fc1acc80   # 1 alone

# MenuGUI.SetResolutionAspect's 852 bytes, as printf writes them (tools/aspect-il.py prints them)
hud='
\023\060\010\000\024\003\000\000\373\000\000\021\002\176\275\014\000\004\045\173\013\016\000\004
\013\175\020\031\000\004\026\012\176\275\014\000\004\006\105\011\000\000\000\000\000\000\000\007
\000\000\000\016\000\000\000\025\000\000\000\034\000\000\000\043\000\000\000\052\000\000\000\061
\000\000\000\070\000\000\000\173\025\016\000\004\053\070\173\026\016\000\004\053\061\173\027\016
\000\004\053\052\173\030\016\000\004\053\043\173\044\016\000\004\053\034\173\045\016\000\004\053
\025\173\046\016\000\004\053\016\173\047\016\000\004\053\007\173\050\016\000\004\053\000\045\024
\050\023\000\000\012\071\114\002\000\000\045\157\104\001\000\053\007\157\154\000\000\053\157\021
\003\000\012\042\146\146\346\077\376\002\153\157\120\005\000\012\007\157\154\000\000\053\157\021
\003\000\012\045\042\146\146\246\077\103\027\002\000\000\042\232\231\331\077\101\016\002\000\000
\027\157\163\000\000\053\014\027\015\070\364\001\000\000\010\011\232\157\011\002\000\012\173\306
\000\000\012\042\000\200\320\103\063\016\010\011\232\157\070\000\000\012\026\157\275\000\000\012
\010\011\232\157\011\002\000\012\173\306\000\000\012\042\000\000\207\104\067\154\010\011\232\157
\011\002\000\012\173\306\000\000\012\042\000\100\227\104\065\130\010\011\232\157\011\002\000\012
\173\306\000\000\012\042\000\000\207\104\065\024\010\011\232\157\011\002\000\012\173\304\000\000
\012\042\000\240\360\104\066\060\010\011\232\157\065\001\000\012\173\307\000\000\012\042\146\146
\146\077\066\034\010\011\232\042\000\000\200\077\042\000\000\000\100\042\000\000\200\077\163\323
\000\000\012\157\273\000\000\012\010\011\232\157\165\001\000\012\157\165\001\000\012\024\050\177
\000\000\012\071\066\001\000\000\010\011\232\157\130\001\000\012\173\310\000\000\012\010\011\232
\157\274\002\000\012\173\306\000\000\012\131\050\067\001\000\012\042\000\000\200\077\102\014\001
\000\000\010\011\232\157\364\000\000\053\024\050\023\000\000\012\072\371\000\000\000\006\032\062
\020\006\034\077\234\000\000\000\006\036\073\347\000\000\000\053\077\010\011\232\157\274\002\000
\012\173\306\000\000\012\042\000\000\341\103\065\177\010\011\232\157\274\002\000\012\173\306\000
\000\012\042\000\000\076\303\056\027\010\011\232\157\274\002\000\012\173\306\000\000\012\042\000
\000\353\303\101\246\000\000\000\010\011\232\042\000\000\000\077\042\000\000\000\000\163\321\000
\000\012\157\110\005\000\012\010\011\232\042\000\000\000\077\042\000\000\000\000\163\321\000\000
\012\157\107\005\000\012\010\011\232\010\011\232\157\274\002\000\012\042\000\000\000\000\042\000
\000\007\104\163\321\000\000\012\050\275\002\000\012\157\276\002\000\012\053\122\010\011\232\042
\000\000\000\077\042\000\000\200\077\163\321\000\000\012\157\110\005\000\012\010\011\232\042\000
\000\000\077\042\000\000\200\077\163\321\000\000\012\157\107\005\000\012\010\011\232\010\011\232
\157\274\002\000\012\042\000\000\000\000\042\000\000\007\304\163\321\000\000\012\050\275\002\000
\012\157\276\002\000\012\011\027\130\015\011\010\216\151\077\003\376\377\377\053\002\046\046\006
\027\130\012\006\037\011\077\055\375\377\377\176\275\014\000\004\045\173\114\015\000\004\054\025
\045\173\025\016\000\004\173\146\027\000\004\157\165\000\000\053\157\364\010\000\006\173\354\015
\000\004\157\332\026\000\006\052\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000
\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000
\000\000\000\000\000\000\000\000\000\000\000\000'

sum() { md5sum < "$1" 2>/dev/null | cut -d' ' -f1; }
put() { printf "$2" | dd of="$o/$f" bs=1 seek="$1" conv=notrunc 2>/dev/null; }    # put <at> <escapes>

[ -f "$m/$f" ] || { echo "FAIL no $f in the Managed folder"; exit 1; }
cp "$m/$f" "$o/$f" || { echo "FAIL $f could not be copied"; exit 1; }
if [ "$(sum "$m/$f")" != "$known" ]; then
    echo "ok   $f: not the build this patch knows, left as it is"
    exit 0
fi
z4='\000\000\000\000'
put 785520 "$z4\000"                                    # the call: 28 1c 03 00 0a, and 2a (ret) after it
want=$patched16x9
if [ -z "$port" ] || [ ! -e "$port/keep-16x9" ]; then
    put 4024812 "\042\146\146\246\077\014$z4$z4\000\000"    # ldc.r4 1.3, stloc.2
    put 411869 "$z4$z4$z4$z4\000"
    put 1054249 '\050\230\000\000\012\040\100\007\000\000\132\050\227\000\000\012\133\040'
    put 1054267 '\024\004\000\000\050\371\006\000\012\145\014\000\000\000\000\000\000\000'
    set -f; all=
    for line in $hud; do all=$all$line; done            # (no tr: a busybox's failed in a rehearsal)
    put 1758168 "$all"
    want=$patched
fi
if [ "$(sum "$o/$f")" != "$want" ]; then
    cp "$m/$f" "$o/$f" || { echo "FAIL $f could not be copied"; exit 1; }
    echo "ok   $f: the patched file did not check, left as it is"
    exit 0
fi
echo "ok   GalaxyManager.Update: its call into GOG Galaxy's absent library left out (5 bytes)"
if [ "$want" = "$patched" ]; then
    echo "ok   the 4:3 picture: a screen from 4:3 up to 16:9 is filled (a file keep-16x9 in the port's folder leaves this out)"
else
    echo "ok   keep-16x9: the picture stays the PC's, 16:9 between two bars on a narrower screen"
fi
