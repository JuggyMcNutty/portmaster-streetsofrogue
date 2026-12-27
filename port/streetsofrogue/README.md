# Streets of Rogue on PortMaster

Streets of Rogue runs on Unity's 64-bit (arm64) Android player, its own code on Unity's Mono for 64-bit ARM, run natively by
[portmaster-unity](https://github.com/wild1walker/portmaster-unity)'s `ua_host`. No game files come
with this port: you provide your own copy, and the first launch builds the game from it on the
handheld.

Thanks to Matt Dabrowski for [Streets of Rogue](http://streetsofrogue.com/).

## What you need

- **the Linux build of Streets of Rogue (Unity 2022.3.60f1): its folder, the archive it came in (.zip, .7z, .tar.gz) or GOG's installer (.sh).** The setup checks the Unity version it was built with (this port is made
  for 2022.3.60f1).
- Unity's Android player comes with the port (`donor/`: small games built with Unity for it, whose APKs carry the player); nothing is downloaded, no Wi-Fi.
- About 2 GB free on the card during the setup.
- A 64-bit (aarch64) handheld with GLES 3 (no 32-bit userland needed).

## Setting it up

1. Copy the game (its folder, the archive it came in, or GOG's Linux installer `.sh`) into
   `ports/streetsofrogue/gamedata/`.
2. Launch Streets of Rogue from the Ports menu. PortMaster's patcher shows the setup's progress: it finds
   (or unpacks) the game, unpacks Unity's player, converts the game for the handheld's GPU and
   packs it for the player (a few minutes). If it is interrupted, launch again: it continues
   where it stopped. The log is `ports/streetsofrogue/patchlog.txt`.
3. When it is done the game starts. The setup uses up the game's folder in `gamedata/` (its files
   are moved into the converted game), and deletes the archives or installers you put there once
   the game is built (`keep_installers=1` in `ports/streetsofrogue/setup.txt` keeps them).

The Character Pack, the game's DLC: where your copy has the pack, the setup takes its file,
`Character Pack/CharacterPack.dat`, to where the game looks for it. Steam's copy has it beside the
data folder, so copy the game's whole folder. With GOG's installers, put the pack's installer
into `gamedata/` beside the game's. That way has not been tried with GOG's own file: if the pack
does not show, install it on a computer and copy its folder `Character Pack` into `gamedata/`.

Saves and settings: `ports/streetsofrogue/data/`. PortMaster's exit hotkey quits. The game's options
(pointer mode, keys, ...) are in `ports/streetsofrogue/port.env`; `log.txt` is the last run's log.

The first start asks for a controller (choose Gamepad) and then shows a short settings menu:
leave it with Done, and answer Yes within ten seconds when the game asks whether the picture
looks right (the cursor starts on No). Both come at every start until the game's tutorial is
finished. The game draws them at 1024x768, and from the Yes on at the screen's own size.

On a TrimUI Smart Pro (a PowerVR GPU) those first screens are scaled to the screen. On an R36H
(a Mali GPU, 640x480) only their bottom left part shows, with most of the menu off the screen,
and other handhelds without a PowerVR GPU should show them the same way. The way through
there: the interact button for Gamepad, down four times, interact for Done, then left and
interact for Yes.

On a small handheld the game's lighting costs half the frame rate. On the TrimUI Smart Pro it
runs at 15 to 19 frames a second as it starts, and at 30 with Settings, Graphics, Lighting Type
set to None. The game uses the setting from its next start.

What the port changes: it answers the game's Steam calls as a PC without Steam does. Every start
is told that Steam is not running, and no user, ownership or DLC is faked
([`steamstub.c`](https://github.com/wild1walker/portmaster-unity/blob/1ca7998707acd4c19d72e6593578d90bf51d7c9c/runtime/host/steamstub.c)).
Epic's library is a stand-in too, which gives the game no platform. The setup leaves out the
game's one call into GOG Galaxy's library, which no copy of the game has. The Character Pack's
file is copied from your copy as it is, and the game's own check for it is not touched. The
stores' services are not there: no achievements, no Workshop, no online play through them.

## Controls

| Button | Action |
|--|--|
| Left Stick | Move |
| Right Stick | Aim |
| R2 | Attack |
| L2 | Special ability |
| B (some firmwares: A) | Interact (hold: extra info) |
| A (some firmwares: B) | Cancel, quick-use health item |
| Y (some firmwares: X) | Inventory |
| X (some firmwares: Y) | Missions (hold: teleport to objective) |
| L1 / R1 | Cycle weapons |
| D-Pad | Use toolbar items |
| Select | Character stats |
| Start | Pause menu |
| Select + Start | Quit |

Which face button is which depends on the firmware's button map. Where it goes by position, the
bottom button (printed B on most handhelds) interacts: so on a TrimUI Smart Pro under spruceOS.
Where it goes by the printed letters, the button printed A interacts, and the game's own prompts
name the printed buttons: so on an R36H under dArkOS.

## Licences

The port's code is MIT (`licenses/`); its source is at
[portmaster-streetsofrogue](https://github.com/JuggyMcNutty/portmaster-streetsofrogue), where problems
can be reported too. The setup's tools and files are removed when the setup is
done (to set the game up again, install the port again first); their licences are in `licenses/`
too. Unity is a trademark of Unity Technologies; this port is not affiliated with Unity
Technologies or the game's makers.
