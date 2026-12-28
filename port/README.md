## Notes

Thanks to Matt Dabrowski for [Streets of Rogue](http://streetsofrogue.com/), where every floor can be solved by fighting, sneaking, hacking or talking.

This port does not include the game: you need the Linux build of Streets of Rogue (Unity 2022.3.60f1): its folder, the archive it came in (.zip, .7z, .tar.gz) or GOG's installer (.sh). Copy it into
`ports/streetsofrogue/gamedata/`, then start Streets of Rogue from the Ports menu. The first launch builds the
game on the handheld from your copy (a few minutes, once). Unity's Android player comes with the port (`donor/`: small games built with Unity for it, whose APKs carry the player); nothing is downloaded, no Wi-Fi. It needs a 64-bit (aarch64) handheld.

The game runs on Unity's own Android player, through
[portmaster-unity](https://github.com/wild1walker/portmaster-unity)'s `ua_host` (its mono-arm64
route). Saves and settings are in `ports/streetsofrogue/data/`; the game's options are in
`ports/streetsofrogue/port.env`.

The first start asks for a controller (choose Gamepad) and then shows a short settings menu:
leave it with Done, and answer Yes within ten seconds when the game asks whether the picture
looks right (the cursor starts on No). Both come at every start until the game's tutorial is
finished. The game draws them at 1024x768, scaled to the handheld's screen (seen on a TrimUI
Smart Pro and on an R36H, 640x480), and from the Yes on at the screen's own size.

On a screen from 4:3 up to 16:9 the picture fills the screen, where a PC shows a 16:9 strip
between two bars. At 4:3 the level is a third bigger, and a sixth of a PC's view is off the
screen on each side: what comes from the left or the right is seen later, and of the controls
painted on the ground where a run starts the left part is cut off until the camera moves. The
menus and the map are whole. For the PC's picture put an empty file `keep-16x9` into
`ports/streetsofrogue/` before the setup. On a 16:9 screen nothing changes.

On a small handheld the game's lighting costs half the frame rate. On the TrimUI Smart Pro it
runs at 15 to 19 frames a second as it starts, and at 30 with Settings, Graphics, Lighting Type
set to None. The game uses the setting from its next start.

The Character Pack, the game's DLC: where your copy has the pack, the setup takes its file,
`Character Pack/CharacterPack.dat`, to where the game looks for it. Steam's copy has it beside the
data folder, so copy the game's whole folder. With GOG's installers, put the pack's installer
into `gamedata/` beside the game's. That way has not been tried with GOG's own file: if the pack
does not show, install it on a computer and copy its folder `Character Pack` into `gamedata/`.

What the port changes: it answers the game's Steam calls as a PC without Steam does. Every start
is told that Steam is not running, and no user, ownership or DLC is faked
([`steamstub.c`](https://github.com/wild1walker/portmaster-unity/blob/1ca7998707acd4c19d72e6593578d90bf51d7c9c/runtime/host/steamstub.c)).
Epic's library is a stand-in too, which gives the game no platform. The setup leaves out the
game's one call into GOG Galaxy's library, which no copy of the game has
(`setup/files/assembly-csharp.sh`). On a
screen narrower than 16:9 it changes the camera and the places of the HUD, as said above. The Character Pack's file is copied from your copy as it is
(`setup/hooks/post_install`), and the game's own check for it is not touched. By the handheld's
GPU the setup chooses how Unity scales a picture that the game draws at another size than the
screen's, one of Unity's own player settings (`setup/hooks/pre_convert`). The stores' services
are not there: no achievements, no Workshop, no online play through them.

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

## Compile

The port's source (its settings, hook, patch and tests) is at
[portmaster-streetsofrogue](https://github.com/JuggyMcNutty/portmaster-streetsofrogue). The port folder is made by
portmaster-unity's `pmu port new` from the port's settings, `port.toml`. On Linux or macOS with git and Docker (pmu runs in Docker: setup-rs/tools/pmu.sh):

```sh
git clone --recurse-submodules https://github.com/wild1walker/portmaster-unity.git
cd portmaster-unity
runtime/build.sh                                            # ua_host, the runtime (Docker)
runtime/mono64/build.sh; tools/mono64/build-mono.sh <line> tools/mono64/work  # the Mono bridge and Unity's Mono, aarch64 (Docker)
setup-rs/tools/build_pmu.sh tools/port/out/pmu               # the setup's tools, pmu, aarch64 (Docker)
tools/asmpatch/build.sh                                     # asmpatch (.NET 8 SDK)
setup-rs/tools/pmu.sh port new streetsofrogue --out <port folder>   # reads <port folder>/port.toml
DONORS=<donor folder> setup-rs/tools/pmu.sh port package <port folder>   # -> <port folder>/out/streetsofrogue.zip
```

Build from portmaster-unity's commit `1ca7998` (2026-12-26) or a later one: its Mono then has
the thread-exit patch for the 2022.3 line (`tools/mono64/patches/thread-exit-2022.3.patch`),
without which the game freezes on its way back to the main menu.
