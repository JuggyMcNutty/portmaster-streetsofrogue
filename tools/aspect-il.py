#!/usr/bin/env python3
"""aspect-il.py: the 4:3 picture's bytes, as port/patch/assembly-csharp.sh carries them.

It assembles MenuGUI.SetResolutionAspect of Streets of Rogue v99i written again, in the room the
game's own body has (840 bytes of IL), and prints it as printf's octal escapes. The numbers are the
metadata tokens of that one build of Assembly-CSharp.dll (md5 bcb33de5...). tests/assembly-csharp.sh
holds the script's bytes against this program's.

What the method does, for each of the nine canvases of the HUD and the menus:
- the canvas scales by the height above an aspect of 1.8, by the width otherwise: the game's own rule;
- on a screen between 1.3 and 1.7 (4:3, 3:2, 16:10), for everything in the canvas:
  - the two bars above and below (417 high) are switched off;
  - a full-screen background (1080 to 1210 high at full scale) is drawn twice as high;
  - what stands at the canvas's top or bottom is held by that edge and no more by the middle: its
    place is the same at 16:9, and the screen's edge on a taller one. The status and trait lists
    stay, since the game puts them back itself while it runs, and the nugget counter stays, since the
    pause menu shows another one at its place.
Then, as in the game's own body, Fader.RemoveLetterboxSides (which tests the aspect itself) once
the level is loaded, and MouseCursorSet.SetupCursors.
"""

import struct

ROOM = 840
code, label = [], {}


def raw(*x):
    code.append(bytes(x))


def tok(op, t):
    code.append(bytes([op]) + struct.pack('<I', t))


def num(v):
    code.append(b'\x22' + struct.pack('<f', v))


def mark(n):
    label[n] = len(code)


def go(op, n):
    code.append((op, n))


BR, FALSE, TRUE, EQ, GE, GT, LE, LT, LT_ORD, NE = (0x38, 0x39, 0x3A, 0x3B, 0x41, 0x42, 0x43, 0x44, 0x3F, 0x40)
CALL, CALLV, NEW, LDFLD, STFLD, LDSFLD = 0x28, 0x6F, 0x73, 0x7B, 0x7D, 0x7E
DUP, NULL, POP = 0x25, 0x14, 0x26

GC = 0x04000CBD  # GameController.gameController
CAMERASCRIPT, LOADED, CURSORS = 0x04000E0B, 0x04000D4C, 0x04000DEC
MAINGUI, FADER = 0x04000E15, 0x04001766
MENUGUI_GC = 0x04001910
# mainGUI to mainGUI4; nonClickableGUI to nonClickableGUI4; nuggetDisplay
CANVASES = [
    0x04000E15,
    0x04000E16,
    0x04000E17,
    0x04000E18,
    0x04000E24,
    0x04000E25,
    0x04000E26,
    0x04000E27,
    0x04000E28,
]
GET_CAMERA, GET_SCALER, GET_FADER, GET_STATUS, GET_RECTS = (
    0x2B00006C,
    0x2B000144,
    0x2B000075,
    0x2B0000F4,
    0x2B000073,
)
ASPECT, SET_MATCH, UNITY_NE, UNITY_EQ = 0x0A000311, 0x0A000550, 0x0A000013, 0x0A00007F
SIZE, SCALE, SET_SCALE, LOCAL, PARENT = 0x0A000209, 0x0A000135, 0x0A0000BB, 0x0A000158, 0x0A000175
ANCHORED, SET_ANCHORED, SET_MIN, SET_MAX = 0x0A0002BC, 0x0A0002BE, 0x0A000548, 0x0A000547
GAMEOBJECT, SETACTIVE, ABS = 0x0A000038, 0x0A0000BD, 0x0A000137
VEC2, VEC2_ADD, VEC3 = 0x0A0000D1, 0x0A0002BD, 0x0A0000D3
X2, Y2, X3, Y3 = 0x0A0000C4, 0x0A0000C6, 0x0A0000C7, 0x0A0000C8
REMOVE_SIDES, SETUP_CURSORS = 0x060008F4, 0x060016DA
LOCALS = 0x110000FB  # int i, CameraScript, RectTransform[], int j: a signature the game has


def aspect():
    raw(0x07)
    tok(CALLV, GET_CAMERA)
    tok(CALLV, ASPECT)


def rect():
    raw(0x08, 0x09, 0x9A)


def size(c):
    rect()
    tok(CALLV, SIZE)
    tok(LDFLD, c)


def height():
    rect()
    tok(CALLV, ANCHORED)
    tok(LDFLD, Y2)


def hold(edge):  # 1: the top, 0: the bottom
    for setter in (SET_MIN, SET_MAX):
        rect()
        num(0.5)
        num(edge)
        tok(NEW, VEC2)
        tok(CALLV, setter)
    rect()
    rect()
    tok(CALLV, ANCHORED)
    num(0.0)
    num((0.5 - edge) * 1080)
    tok(NEW, VEC2)
    tok(CALL, VEC2_ADD)
    tok(CALLV, SET_ANCHORED)


# this.gc = GameController.gameController, its camera script kept; i = 0
raw(0x02)
tok(LDSFLD, GC)
raw(DUP)
tok(LDFLD, CAMERASCRIPT)
raw(0x0B)
tok(STFLD, MENUGUI_GC)
raw(0x16, 0x0A)
mark('canvas')
tok(LDSFLD, GC)
raw(0x06)
code.append(b'\x45' + struct.pack('<I', len(CANVASES)))
switch = len(code)
code.append(bytes(4 * len(CANVASES)))
cases = []
for c in CANVASES:
    cases.append(len(code))
    tok(LDFLD, c)
    go(BR, 'have')
mark('have')
raw(DUP, NULL)
tok(CALL, UNITY_NE)
go(FALSE, 'pop')  # players 2 to 4 are not always there
raw(DUP)
tok(CALLV, GET_SCALER)
aspect()
num(1.8)
raw(0xFE, 0x02, 0x6B)
tok(CALLV, SET_MATCH)
aspect()
raw(DUP)
num(1.3)
go(LE, 'popa')
num(1.7)
go(GE, 'pop')
raw(0x17)
tok(CALLV, GET_RECTS)
raw(0x0C, 0x17, 0x0D)  # the inactive ones too; j = 1: not the canvas
go(BR, 'more')
mark('each')
size(Y2)
num(417.0)
go(NE, 'nobar')
rect()
tok(CALLV, GAMEOBJECT)
raw(0x16)
tok(CALLV, SETACTIVE)
mark('nobar')
size(Y2)
num(1080.0)
go(LT, 'place')
size(Y2)
num(1210.0)
go(GT, 'place')
size(Y2)
num(1080.0)
go(GT, 'tall')
size(X2)
num(1925.0)
go(LE, 'place')  # (1920x1080: a menu's frame)
mark('tall')
rect()
tok(CALLV, SCALE)
tok(LDFLD, X3)
num(0.9)
go(LE, 'place')  # (texts are at half scale)
rect()
num(1.0)
num(2.0)
num(1.0)
tok(NEW, VEC3)
tok(CALLV, SET_SCALE)
mark('place')
rect()
tok(CALLV, PARENT)
tok(CALLV, PARENT)
raw(NULL)
tok(CALL, UNITY_EQ)
go(FALSE, 'next')
rect()
tok(CALLV, LOCAL)
tok(LDFLD, Y3)
height()
raw(0x59)
tok(CALL, ABS)
num(1.0)
go(GT, 'next')  # not held by the middle
rect()
tok(CALLV, GET_STATUS)
raw(NULL)
tok(CALL, UNITY_NE)
go(TRUE, 'next')
raw(0x06, 0x1A)
go(LT_ORD, 'main')
raw(0x06, 0x1C)
go(LT_ORD, 'top')
raw(0x06, 0x1E)
go(EQ, 'next')  # the nugget counter: the pause menu has one of its own at the same place
go(BR, 'bottom')  # players 1 and 2 above, 3 and 4 below
mark('main')
height()
num(450.0)
go(GT, 'top')
height()
num(-190.0)
go(EQ, 'bottom')  # the inventory, which opens out of the toolbar
height()
num(-470.0)
go(GE, 'next')
mark('bottom')
hold(0.0)
go(BR, 'next')
mark('top')
hold(1.0)
mark('next')
raw(0x09, 0x17, 0x58, 0x0D)
mark('more')
raw(0x09, 0x08, 0x8E, 0x69)
go(LT_ORD, 'each')
go(BR, 'step')
mark('popa')
raw(POP)
mark('pop')
raw(POP)
mark('step')
raw(0x06, 0x17, 0x58, 0x0A, 0x06, 0x1F, len(CANVASES))
go(LT_ORD, 'canvas')
tok(LDSFLD, GC)
raw(DUP)
tok(LDFLD, LOADED)
go(FALSE, 'cursors')
raw(DUP)
tok(LDFLD, MAINGUI)
tok(LDFLD, FADER)
tok(CALLV, GET_FADER)
tok(CALLV, REMOVE_SIDES)
mark('cursors')
tok(LDFLD, CURSORS)
tok(CALLV, SETUP_CURSORS)
raw(0x2A)

# branches in their short form (2 bytes for 5) wherever they reach
short = {i for i, x in enumerate(code) if isinstance(x, tuple)}
while True:
    at = [0]
    for i, x in enumerate(code):
        at.append(at[-1] + (len(x) if isinstance(x, bytes) else 2 if i in short else 5))
    far = {i for i in short if not -128 <= at[label[code[i][1]]] - at[i + 1] <= 127}
    if not far:
        break
    short -= far
il = bytearray()
for i, x in enumerate(code):
    if i == switch:
        il += struct.pack(f'<{len(cases)}i', *(at[c] - at[i + 1] for c in cases))
    elif isinstance(x, bytes):
        il += x
    else:
        d = at[label[x[1]]] - at[i + 1]
        il += struct.pack('<Bb', x[0] - 0x0D, d) if i in short else struct.pack('<Bi', x[0], d)
assert len(il) <= ROOM, len(il)
body = struct.pack('<HHII', 0x3013, 8, len(il), LOCALS) + bytes(il)
body += bytes(12 + ROOM - len(body))

if __name__ == '__main__':
    for i in range(0, len(body), 24):
        print(''.join(f'\\{b:03o}' for b in body[i : i + 24]))
