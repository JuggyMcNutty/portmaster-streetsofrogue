# Streets of Rogue: what the Linux build is

Read on 2026-12-23 and 2026-12-24 from the two copies at hand, neither of them ever committed:
`gamefiles/`, the Steam Linux install of app 512900, and
`goggamefiles/streets_of_rogue_v99i_83702.sh`, GOG's Linux installer of product 1602894919. They
hold one build (see "Two copies, one build"), so what follows is true of both unless it says
otherwise. The report of `pmu port check` goes at the end of this file once the tools are built.

## The build

| | |
|---|---|
| Unity | 2022.3.60f1, changeset `5f63fdee6d95` (`globalgamemanagers`' header, `UnityPlayer.so`'s strings; `pmu version`: `2022.3.60f1 (supported)`) |
| Platform | Linux x86-64: `StreetsOfRogueLinux.x86_64` (Unity's launcher, 14,720 bytes) and `UnityPlayer.so` (32,920,480 bytes, not stripped) |
| Scripting | Mono: `StreetsOfRogueLinux_Data/Managed/` holds 145 assemblies, `MonoBleedingEdge/x86_64/` the runtime. The class libraries are the 4.x ones (`mscorlib.dll` 4.6 MB, `netstandard.dll`) |
| Size | 435 MB (the Steam folder: 435,416,006 bytes in 199 files; `du -sh` shows 391M on a disk that compresses). Textures: `sharedassets0.assets.resS` 113.8 MB. Sound: `sharedassets0.resource` 108.7 MB. `sharedassets0.assets` 34.3 MB, `sharedassets1.assets` 14.9 MB, `level0` 7.3 MB |
| Scenes | `level0` to `level3` |
| StreamingAssets | two small files (`SaveIcon.png`, `UnityServicesProjectConfiguration.json`): no video, no bundles |
| DLC | the Character Pack: `Character Pack/CharacterPack.dat` (390,260 bytes) beside the data folder, in the Steam copy only. GOG sells it as an installer of its own (product 1138017190), which is not at hand |
| Store data | developer Matt Dabrowski, publisher tinyBuild. Steam: released 2019-07-12, `https://store.steampowered.com/app/512900/Streets_of_Rogue/`. GOG: released 2019-09-27, `https://www.gog.com/en/game/streets_of_rogue`. The game's site: `http://streetsofrogue.com/` |

## Two copies, one build

| | Steam | GOG |
|---|---|---|
| At hand | the installed folder, `gamefiles/` | the installer, `goggamefiles/streets_of_rogue_v99i_83702.sh`: 164,875,296 bytes, md5 `86e0a9f01b9ec470a8c62d6ff183842a` |
| Form | a folder | a shell script (Makeself 2.2.0, MojoSetup) with a zip after it: 277 files, 436,448,245 bytes unpacked. The game is the zip's `data/noarch/game/` |
| Version | not in the folder | `data/noarch/gameinfo`: `v99i`, build `83702`; its files are dated 2025-07-19. GOG's product data named `v99i` as its Linux version on 2026-12-24 |
| The game's folder | 199 files, 435,416,006 bytes | 200 files, 435,033,201 bytes |
| `boot.config` | `build-guid=68ba8c32814c4378a8f613a7eb97b989` | the same |

The 198 files that both have are the same byte for byte (`diff -rq`). The Steam folder alone has
`Character Pack/CharacterPack.dat`. GOG's alone has `goggame-1602894919.info` and
`goggame-1602894919.hashdb`, GOG's own two files, which no string in `Assembly-CSharp.dll` names.

What that means for the port:

- One set of donors (Unity 2022.3.60f1) and one port serve both copies.
- The files do not tell the store: GOG's copy carries Steam's library, and Steam's copy carries
  GOG's bindings. portmaster-unity's setup builds the handheld's game from the data folder
  (`--src` in its `patchscript`), and the two data folders are the same.
- GOG's copies are sold without DRM, and this one is these files: the same code starts on a GOG
  player's PC that has no Steam, and with no GOG Galaxy library either (neither copy ships one).
  That is the best sign so far that it starts on the handheld. The first run there is the proof.
- A player puts either into the port's `gamedata/`: the Steam folder, or GOG's installer as it
  is. The setup reads the installer's zip with PortMaster's 7-Zip (the script is never run) and
  removes the installer once the game is built.

## What is in `Managed/`

- The game: `Assembly-CSharp.dll` (8.5 MB; it also holds the Epic Online Services SDK's C#
  bindings) and `Assembly-CSharp-firstpass.dll`.
- Input: Rewired (`Rewired_Core.dll`, `Rewired_Linux.dll`), `cInput.dll`, `XInputDotNetPure.dll`.
- Network play: Mirror (`Mirror.dll`, its components, transports and authenticators, `kcp2k.dll`,
  `Telepathy.dll`, `SimpleWebTransport.dll`, `Mirror.BouncyCastle.Cryptography.dll`).
- Stores and services: `com.rlabrecque.steamworks.net.dll` (Steamworks.NET 20.2.0 for Steamworks
  SDK 1.57), `GalaxyCSharp.dll` (GOG Galaxy), Unity Services (Core, Analytics), Unity Purchasing,
  Unity Ads, `TwitchChatter.dll`.
- User interface and text: Unity UI, TextMeshPro. Path finding: `AstarPathfindingProject.dll`.
- Left over from other platforms: `SonyPS4SavedGames.dll`, `AlienFXManagedWrapper3.5.dll`.

## Native code the game's assemblies call (P/Invoke)

Counted from the `ImplMap` tables of every assembly that is not Unity's or the class libraries'.

| Assembly | Library named in `DllImport` | Imports | In the build | On the handheld |
|---|---|---|---|---|
| `com.rlabrecque.steamworks.net.dll` | `steam_api` | 944 | `Plugins/libsteam_api.so` (x86-64) | portmaster-unity's Steam stub: Steam answers as not running |
| the same | `sdkencryptedappticket` | 11 | not shipped | reached only after a Steam start that succeeds |
| `Assembly-CSharp.dll` | `libEOSSDK-Linux-Shipping` | 628 | `Plugins/libEOSSDK-Linux-Shipping.so` (x86-64) | portmaster-unity's Epic stub: no platform is created |
| `GalaxyCSharp.dll` | `GalaxyCSharpGlue` | 1231 | not shipped, by GOG's copy either | none: the first call throws, as on a Linux PC |
| `Rewired_Linux.dll` | `libudev`, `SDL2`, `libc.so.6`, `libsteam_api` | 85, 55, 18, 1 | the system's | asmpatch's `rewired-android`: Rewired reads the pad through Unity |
| `XInputDotNetPure.dll`, `AlienFXManagedWrapper3.5.dll`, `SonyPS4SavedGames.dll` | `XInputInterface`, `LightFX.dll`, `SavedGames` | 2, 13, 17 | not shipped | none: they fail on a Linux PC too |

Two files in `Plugins/` are called by nothing:

- `libRakNet.so` (x86-64, 1,858 SWIG `CSharp_*` entry points): no assembly imports a RakNet
  library. Nothing has to be done about it.
- `libEOSSDK-LinuxArm64-Shipping.so`: Epic's SDK built for aarch64 glibc Linux, shipped by the game
  itself. The assemblies name only the x86-64 library, so it is unused; it is what a later attempt
  at online play on the handheld would start from.

## What follows for the port

- A Mono build of Unity 2022.3: portmaster-unity's `mono-arm64` route, with donors built with
  exactly 2022.3.60f1.
- No FMOD and no Wwise: the sound is Unity's own.
- Without Steam the game must still start. `Assembly-CSharp.dll` carries Steamworks.NET's usual
  messages ("SteamAPI_Init() failed", "Shutting down because RestartAppIfNecessary returned
  true"). portmaster-unity's stub answers `RestartAppIfNecessary` and every `Init` with false
  (`runtime/host/steamstub.c`), so the game should log the first message and go on, as GOG's copy
  of these files has to on a PC without Steam: GOG sells it without DRM. The first run on the
  handheld is what proves it.
- What only a store's service gives is not there on the handheld: achievements, the Workshop, the
  stores' match lists.
- The Character Pack is uncertain. The game's strings name the ways it looks for the pack: GOG,
  Microsoft's UWP and GDK, Steam ("Attempting to load DLC by checking Steam", and the same for
  each of the others), and a folder ("Checking folder for DLC: ", "Loaded Character Pack DLC
  (Folder)"). Its file lies beside the data folder, which is all the setup packs, so as things
  stand it does not reach the handheld's game.
- Online play through Epic or Steam is out of reach of the stubs. Play on one handheld, alone or
  shared, needs neither.

## How this was read

```sh
head -c 64 gamefiles/StreetsOfRogueLinux_Data/globalgamemanagers | strings -n 4   # 2022.3.60f1
file gamefiles/StreetsOfRogueLinux.x86_64 gamefiles/UnityPlayer.so
ls gamefiles/StreetsOfRogueLinux_Data/Managed | wc -l                              # 145
cat gamefiles/StreetsOfRogueLinux_Data/Plugins/Steamworks.NET.txt
nm -D --defined-only gamefiles/StreetsOfRogueLinux_Data/Plugins/libRakNet.so | grep -c CSharp_   # 1858
# the P/Invoke table: dnfile's ImplMap rows of each assembly (ImportScope.row.Name), counted
# the game's messages: strings -e l gamefiles/StreetsOfRogueLinux_Data/Managed/Assembly-CSharp.dll

# GOG's installer is read as a zip and never run:
head -c 65536 goggamefiles/streets_of_rogue_v99i_83702.sh | grep -a -c -E 'Makeself|MojoSetup'
mkdir -p build/gog && 7z x -tzip -y -obuild/gog goggamefiles/streets_of_rogue_v99i_83702.sh
cat build/gog/data/noarch/gameinfo
diff -rq gamefiles build/gog/data/noarch/game
# GOG's own data on the product, no login: https://api.gog.com/products/1602894919?expand=downloads
```

## `pmu port check`

Not run yet.
