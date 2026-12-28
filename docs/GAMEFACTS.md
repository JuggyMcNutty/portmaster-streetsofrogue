# Streets of Rogue: what the Linux build is

Read on 2026-12-23 and 2026-12-24 from the two copies at hand, neither of them ever committed:
`gamefiles/`, the Steam Linux install of app 512900, and
`goggamefiles/streets_of_rogue_v99i_83702.sh`, GOG's Linux installer of product 1602894919. They
hold one build (see "Two copies, one build"), so what follows is true of both unless it says
otherwise. The report of `pmu port check` is at the end of this file, and "What the report adds"
says how it sits with the rest.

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
- Both were rehearsed on 2026-12-24, each through the port's own setup
  (`deps/portmaster-unity/tools/port/rehearse.sh`). They end in the same packed game, byte for
  byte (`StreetsofRogue.apk`, 337,969,041 bytes). GOG's install keeps `goggame-1602894919.info`
  besides; nothing else differs but the logs.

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

## What the report adds

`pmu port check` ran on 2026-12-24 (exit status 0); its report is the last section. Held against
the tables above:

- **The route.** Three routes fit: `mono-arm64`, which it recommends, `il2cpp-arm64` and `box64`.
  Its note on `mono-arm64` lists the Unity lines upstream ran that route with to a game's title:
  2019.4, 2020.3, 2021.3 and 6000.0. 2022.3 is not among them; it is in `il2cpp-arm64`'s list,
  and `deps/portmaster-unity/docs/mono-arm64.md` counts a 2022.3 player among those it read. So
  a 2022.3 game on this route may be new ground.
- **The donors** it names are the two in `donors/`.
- **The tables agree with it.** It names the same libraries behind P/Invoke (it leaves out the
  system's `libudev`, `SDL2` and `libc.so.6`) and the same services. Two of its wordings are easy
  to misread:
  - "Epic Online Services: not on the handheld" is said of the two SDK files in `Plugins/`. The
    game's calls into `libEOSSDK-Linux-Shipping` go to the runtime's `eos` stub, as the table
    says: the setup matches the name without `lib` (`setup-rs/crates/androiddata/src/plugins.rs`),
    and the stub's `EOS_Platform_Create` gives no platform (`runtime/host/plugstubs.c`).
  - "Rewired ... (source edition)" means that Rewired's `InputManager` class is compiled into
    `Assembly-CSharp.dll`, where asmpatch's `rewired-android` changes what `DetectPlatform`
    answers. `Rewired_Core.dll` and `Rewired_Linux.dll` are in the build as well.
- **Input beyond Rewired.** The game's own code also calls Unity's old `Input` class: the survey
  counts 84 call sites for axes and buttons, 133 for keys and 99 for the mouse, and 603 for text
  entry (its examples: `MailScript`, `CharacterCreation`). Its advice: try the pad first;
  `UA_POINTER=1` where a menu needs the mouse; `UA_KEYMAP` for keys the pad has no binding for;
  text opens `ua_host`'s on-screen keyboard. The settings it proposes for the port:
  `asmpatch = "auto"`, `streaming_assets = "both"`, `UA_PAD_NAME = "Xbox Wireless Controller"`.
- **Video.** One `VideoPlayer` is in the main data, with no clip there.
- **Files.** Of 12 reads of `Application.dataPath`, the survey follows one to `System.IO`, and
  that one is a library's (`Crosstales.Common.Util.BaseConstants.get_APPLICATION_PATH` in
  `Assembly-CSharp-firstpass.dll`). On Android `dataPath` is the APK file;
  `android_data.data_path = true` would give such reads a `Game_Data/` folder beside it, and the
  proposed settings leave it off. Saves and custom characters go through `persistentDataPath`
  (110 reads).
- **The Character Pack is still open.** None of the reads the survey names is the pack's folder
  lookup ("Checking folder for DLC: "), so the report does not say which folder that lookup
  builds. The method that holds those strings has to be read first. The rehearsal with the Steam
  folder adds one fact: the setup uses up the folder it is given, and afterwards no file of
  `Character Pack/` is left anywhere in the port's folder.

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

Run on 2026-12-24 with portmaster-unity aeb1439a7209:

```text
.. reading the game's settings and scenes
.. reading the StreamingAssets bundles
.. building asmpatch for its survey (tools/asmpatch/build.sh with ~/.dotnet/dotnet)
.. asmpatch --survey
game: Streets of Rogue
  data: <repo>/gamefiles/StreetsOfRogueLinux_Data (383 MB; the build: 415 MB)
  build: linux, StreetsOfRogueLinux.x86_64 (x86_64)
  Unity 2022.3.60f1, mono, .NET 4.x (libmonobdwgc-2.0)
  graphics APIs: OpenGLCore, Vulkan -> shaders from glcore
  scenes: 4; screen [1024, 768]; colour space gamma; active input handling: Input Manager
  code: AlienFXManagedWrapper3.5, Assembly-CSharp-firstpass, Assembly-CSharp, AstarPathfindingProject, GalaxyCSharp, Mirror.Authenticators, Mirror.BouncyCastle.Cryptography, Mirror.Components, ...
  input: Rewired Assembly-CSharp.dll (source edition); InControl no; Input System no; legacy Input: axes/buttons 16, keys 25, mouse 19, touch 8; OnMouse* 6; UI pointer handlers 14; UI selection calls 4
  UI input modules in scenes: Unity UI, Rewired, Unity UI, Input Manager (pad navigation and mouse)
  verdict: reads the mouse, but also selects UI elements (pad navigation may work; UA_POINTER=1 where it does not)
  textures (main data): RGBA32 876 (114 MB), DXT5 104 (8 MB), RGB24 71 (5 MB), DXT1 81 (1 MB)

routes:
  [no ] android: Unity's armv7 Mono player on a 32-bit userland: removed with armhf (tag last-armhf)
        - the android route (Unity's armv7 Mono player on a 32-bit userland) was removed with armhf (tag last-armhf): mono-arm64 runs such games on Unity's arm64 player
        + the donor donor-2022.3.60f1-mono-armv7.apk (Unity's player, shipped in the release: `tools/donor/build.sh <Unity 2022.3.60f1 editor> MonoArmv7 <DONORS dir>`)
  [yes] mono-arm64: the game's own assemblies on Unity's Mono for aarch64 Linux (shipped with the port), in Unity's arm64 Android player (for 64-bit systems; no IL2CPP compile)
        + the release ships Unity's Mono for the game's Unity line, built for aarch64 Linux (`pmu port package` runs tools/mono64/build-mono.sh, Docker; docs/mono-arm64.md)
        + tested to the title in the arm64 rig with Unity 2019.4, 2020.3, 2021.3 and 6000.0
        + the donor donor-2022.3.60f1-il2cpp-arm64.apk (Unity's player, shipped in the release: `tools/donor/build.sh <Unity 2022.3.60f1 editor> Il2cppArm64 <DONORS dir>`)
        + the donor donor-2022.3.60f1-mono-armv7.apk (Unity's player, shipped in the release: `tools/donor/build.sh <Unity 2022.3.60f1 editor> MonoArmv7 <DONORS dir>`)
  [yes] il2cpp-arm64: the game's code compiled with IL2CPP on the handheld, on Unity's arm64 IL2CPP Android player
        + the setup compiles the game's code with Unity's IL2CPP on the handheld (`pmu il2cpp --on-device`): one to a few hours on a Cortex-A53, about 1.6 GB free, about 500 - 700 MB of memory, and Wi-Fi: Unity's IL2CPP tools and its arm64 IL2CPP player (with its static libraries), Debian's compilers and .NET, which no donor carries (the one route whose setup downloads)
        + tested to the title in the arm64 rig with Unity 2017.4 - 2022.3
  [yes] box64: the game's own x86-64 Linux player under box64 (tools/box64, `pmu route`)
        + box64 and the player's x86-64 libraries on the handheld (tools/box64)
        + GL mode gles (GLES 3 shaders added by the setup)
        + Mono JIT under emulation: expect about half the Android route's frame rate (Mono AOT of the assemblies helps first-use hitches)

recommended route: mono-arm64
donors the port ships (Unity's player; the handheld never downloads it): donor-2022.3.60f1-il2cpp-arm64.apk, donor-2022.3.60f1-mono-armv7.apk
  build each with tools/donor/build.sh <the Unity editor of that version> MonoArmv7|Il2cppArm64 <DONORS dir>
  (tools/donor/get-editor.sh <version> <dir>: that editor with Android Build Support, unpacked on a Mac);
  `port package` takes them from --donors DIR or $DONORS (docs/porting.md, "Donors")
- reads of Application.dataPath reach System.IO (asmpatch --survey says where; on Android dataPath is the APK or OBB file): when the game needs files there or writes there, android_data.data_path = true gives those reads Game_Data/ beside the APK, with the data folder's own files
- StreamingAssets read as files (asmpatch: reads of Application.streamingAssetsPath reach System.IO): android_data.streaming_assets = "both" puts them beside the APK (Game_Data/StreamingAssets/, 0.0 MB, also in the OBB) and asmpatch's streaming-assets patch gives those reads that folder
- Rewired (Assembly-CSharp.dll (source edition)): asmpatch's rewired-android patch (Rewired then reads the pad through Unity's Android input); UA_PAD_NAME names the pad as one Rewired's Android definitions know
- reads the mouse and also selects UI elements: try the pad first; UA_POINTER=1 (with UA_POINTER_TOGGLE) where menus need the mouse
- reads keyboard keys (Input.GetKey, 25 references): map pad buttons with UA_KEYMAP (e.g. start:escape) where the pad has no binding
- text input (UI InputField, Input.inputString, UnityEngine.UI.InputField in scenes): Unity's soft keyboard opens ua_host's on-screen keyboard (the pad types); UA_OSK = "done" in runtime answers it at once where text does not matter (docs/input.md)
- video: 1 VideoPlayers in the main data, clips none there: android-data adds Hidden/VideoDecodeAndroid (keep android_data.video_shader on); VP8/VP9 and H.264 decode built in, AAC/HEVC/MP3 only with the system's libavcodec (else silent)
- native plugins: libEOSSDK-Linux-Shipping.so: Epic Online Services: not on the handheld; libEOSSDK-LinuxArm64-Shipping.so: Epic Online Services: not on the handheld; libRakNet.so: not shipped: a game that calls it needs an ARM build; libsteam_api.so: Steamworks: the runtime has a stub (Steam not running: SteamAPI_Init fails, most games go on)
- P/Invoke into GalaxyCSharpGlue (GalaxyCSharp), LightFX.dll (AlienFXManagedWrapper3.5), SavedGames (SonyPS4SavedGames), XInputInterface (XInputDotNetPure), libEOSSDK-Linux-Shipping (Assembly-CSharp), libsteam_api (Rewired_Linux), sdkencryptedappticket (com.rlabrecque.steamworks.net), steam_api (com.rlabrecque.steamworks.net): each needs an ARM library or a stub
- services: Epic Online Services, GOG Galaxy, Steamworks, Unity Ads / IAP / Analytics, Unity Netcode / Mirror / Photon networking

port config (port new starts from these): {"android_data": {"asmpatch": "auto", "streaming_assets": "both"}, "runtime": {"UA_PAD_NAME": "Xbox Wireless Controller"}}

asmpatch --survey:
  input survey of <repo>/gamefiles/StreetsOfRogueLinux_Data/Managed
  
  Rewired: 
    Assembly-CSharp.dll: Rewired.InputManager (source edition), DetectPlatform sets Linux
    -> asmpatch rewired-android (Rewired then reads pads through Unity input; android-data adds its Joy<j>Axis<a> axes)
    Rewired's UI input module (RewiredStandaloneInputModule) is in the build: it takes Unity's mouse and touches as Unity's
    StandaloneInputModule does, so pointer mode reaches the uGUI elements it serves (with its "Allow Mouse Input If Touch
    Supported" off it takes only touches on Android, where Input.touchSupported is true: UA_POINTER=touch)
  InControl: no
  Input System package: no
  legacy Input (UnityEngine.Input):
    axes/buttons      84 (CharacterCreation/<ScrollingMenuCoroutine>d__294.MoveNext, CharacterSelect.Update, InvInterface/<inventoryCoroutine>d__214.MoveNext, LevelEditor.Update, ...)
    keys             133 (TabSelect.Update, CharacterCreation/<ScrollingMenuCoroutine>d__294.MoveNext, InvSlot.ClickInvBox, LevelEditor.OnPointerDown, ...)
    mouse             99 (Bullet.FindStoppingPoint, Bullet.FindParticleStoppingPoint, Bullet.LateUpdateBullet, ButtonHelper.PressedScrollingMenuButtonMouse, ...)
    touch             17 (tk2dButton.Update, tk2dButton/<coHandleButtonPress>d__36.MoveNext, tk2dTileMapDemoPlayer.Update, tk2dUIManager.CheckInputs, ...)
    joystick names     8 (MenuGUI.OpenMainMenu, kWazEjCyZNUiOeMdbBclEquPEFIxA.mfRLUdWgtHdlBEkWPhDsTFnmBStOA, kWazEjCyZNUiOeMdbBclEquPEFIxA.yrieabCtISDWxlQaSzGvCvJhAZUwA, aWmBJidSPtBobaxpidxHzNpsAIkh.Start, ...)
  mouse messages (OnMouse*): 14 (AgentMouseBox.OnMouseEnter, AgentMouseBox.OnMouseOver, AgentMouseBox.OnMouseExit, AgentMouseBox.OnMouseDown, ...)
  UI pointer handlers (IPointer*/IDrag*/IScroll*): 12 (ButtonHelper, CharacterSheet, Chatlog, FollowButtonHelper, ...)
  UI navigation: 0 handler types, 18 selection calls (SetSelectedGameObject/Select) (TabSelect.Update, Chatlog.SelectInput, Chatlog.PlayerEntersInput, MainGUI.ShowSetSeed, ...)
  text entry (InputField, TMP_InputField, TouchScreenKeyboard): 603 (MailScript.Update, MailScript.submit, CharacterCreation.OpenCharacterCreation, CharacterCreation.SetBasicDetails, ...) -> the soft keyboard opens ua_host's on-screen keyboard
  pointer locked (Cursor.lockState = Locked): 1 (Crosstales.Common.Util.FreeCam.StartLooking)
  UI hit tests of its own (Raycast, RaycastAll outside an input module, at no mouse or touch position): 0
  not counted above: 228 input call sites in library code compiled into the game (Rewired's own, asset demos/examples) (Rewired.Integration.UnityUI.RewiredPointerInputModule.ClearSelection, Rewired.Integration.UnityUI.RewiredPointerInputModule.DeselectIfSelectionChanged, Rewired.Integration.UnityUI.RewiredPointerInputModule/UnityInputSource.Rewired.UI.IMouseInputSource.get_enabled, Rewired.Integration.UnityUI.RewiredPointerInputModule/UnityInputSource.Rewired.UI.IMouseInputSource.GetButtonDown, ...)
  
  verdict: reads the mouse, but also selects UI elements (pad navigation may work; UA_POINTER=1 where it does not)
    the game locks the system pointer in places (mouse look, or a cursor of its own there): while it is locked the game
    reads mouse motion, not the pointer's position
  
  file access (paths the code reads and where they reach):
    streamingAssetsPath      1 reads, 1 reach System.IO/native: File.ReadAllText
        Unity.Services.Core.Configuration.dll: Unity.Services.Core.Configuration.StreamingAssetsUtils.GetFileTextFromStreamingAssetsAsync
    dataPath                12 reads, 1 reach System.IO/native: Directory.GetDirectories, Directory.GetFiles; Unity APIs: WWW.ctor
        Assembly-CSharp-firstpass.dll: Crosstales.Common.Util.BaseConstants.get_APPLICATION_PATH
    persistentDataPath     110 reads, 107 reach System.IO/native (writes): Directory.CreateDirectory (write), Directory.Delete (write), Directory.Exists, Directory.GetDirectories, Directory.GetFiles, Directory.Move (write), DirectoryInfo.GetDirectories, DirectoryInfo.GetFiles, ...; Unity APIs: UnityWebRequest..ctor, UnityWebRequest.Get, UnityWebRequest.ctor, UploadHandlerRaw.ctor
        Assembly-CSharp.dll: GameSaveSampleLogic.Save
        Assembly-CSharp.dll: CharacterCreation.OpenLoad
        Assembly-CSharp.dll: CharacterCreation.OpenLoadOld
        Assembly-CSharp.dll: CharacterCreation.OpenLoad2
        Assembly-CSharp.dll: CharacterCreation.SaveCharacter
        Assembly-CSharp.dll: CharacterCreation.LoadCharacterLight
        ... 101 more
    -> StreamingAssets read with System.IO: android-data --streaming-assets both (asmpatch streaming-assets), or loose (streaming-assets-all)
    -> files read or written at Application.dataPath: on Android that is the APK/OBB file; android-data --data-path (asmpatch data-path) gives those reads Game_Data/ beside the APK, with the data folder's own files
```

## What the first runs on the handheld add (2026-12-24)

From the logs and two profiles of the TrimUI Smart Pro (`docs/PORTLOG.md`):

- The game starts and plays without Steam and without GOG Galaxy's library. The logs show no
  call into Epic's SDK.
- `GalaxyManager.Update` asks GOG Galaxy's library every frame and logs the same
  `DllNotFoundException` every frame. That costs under 1.5 ms a frame on the handheld and writes
  6.5 MB of log in 8 minutes. Neither copy ships the library, so a Linux PC runs the same code
  (not observed there).
- The game draws with a 2D lighting system of its own (`Light2D.LightingSystem`: its
  `RenderObstacles`, `RenderLightSources` and `RenderAmbientLight` run every frame) and with
  image effects. On the main thread the lighting system is on the stack in up to an eighth of
  the samples in play.
- The code names a Graphics page in the Settings with a resolution, a VSync, a lighting and a
  screen-shake choice (`ResolutionButton`, `VSyncButton`, `LightingButton`, `ChangeLightingType`,
  `ScreenShakeButton` in `Assembly-CSharp.dll`). What each does on the handheld is not measured.
- The game asks for `vSyncCount 1` and no frame-rate target (`targetFrameRate -1`).

## What the runs on the R36H add (2026-12-26)

From the logs of an R36H with a 640x480 panel (`docs/PORTLOG.md`) and the assembly's IL, read
with `ilspycmd -il` on this computer:

- **The Linux build sets 1024x768 at its first starts.** `MenuGUI.OpenFirstControllerSelect`
  calls the game's own `SetResolution(1024, 768, windowed)` where `GameController.linuxVersion`
  is set, then shows "Please select a controller" (Keyboard, Gamepad). `MenuGUI.OpenMainMenu`
  goes there, or straight to the first graphics menu when Rewired counts no joystick, as long as
  the save does not say `SessionDataBig.finishedTutorial`. Seen: a second start on data whose
  tutorial had been begun showed both screens again.
- **The first graphics menu** has Gamepad Setup, Screen Resolution, Full Screen Mode, Monitor
  Select and Done. Done sets the size chosen there, the window's own where Unity gives one
  mode, and asks "Does this look OK? Reverting in 10 seconds." with No selected.
  Without a Yes the game sets 1024x768 again (`MenuGUI.CloseYesNoScreen`, `ResolutionRevert`).
  After a Yes come the story's pages and the tutorial's level.
- **At 640x480 the picture is whole**: the play in 16:9 with a bar above and below, the menus
  and texts at 0.625 of their 1024x768 size, readable.
- **"Please select a controller" takes A only**: B leaves it as it was. The first menu's legend
  shows the pad's glyphs, a green one for Select and a red one for Close.
- **`Couldn't save settings data!` and `Couldn't save game data!` in the log are the cloud's.**
  `SaveLoad`'s settings routine writes the file, starts its backup and then calls
  `SteamGog.CloudSave` inside the same `try`; whatever that throws is caught under the message.
  The files were written: `GameSettings.dat` was newer and larger afterwards, and `SavedGame.dat`
  was there. Only the settings routine was read; the other message follows its file's line in
  the log the same way. The Smart Pro's logs have both.
- **Memory**: Mono's heap is 144 MB at the first screens and 240 MB in the tutorial's level; the
  game holds some 1,020 MB and then 1,175 to 1,203 MB, resident and swapped together, and up to
  1,226 MB while that level loads.

## The picture on a screen narrower than 16:9 (2026-12-28)

From v99i's IL and C# (`ilspycmd`), `level0`'s own numbers, and the game run on this computer at
1024x768 on a virtual display (`Xvfb`), as shipped and patched side by side:

- **The level's cameras are 2D Toolkit's** (`tk2dCamera`): 1920x1080 native, one override for any
  screen, `FitVisible`. `GetScaleForOverride` fits the width on a screen narrower than 16:9. So
  at 4:3 the game draws 1920x1440 of the level, more than on a PC, and two bars hide the rest.
- **The bars are the HUD's**: `MainGUI/Letterbox/LetterboxTop` and `LetterboxBottom`, 3000x417,
  always on; at 16:9 they lie outside the canvas. `LetterboxLeft` and `Right` are for screens
  above 1.8 (`Fader`).
- **Every part of the HUD and the menus is held by the canvas's middle**, laid out for 1920x1080:
  the health bar at -936, the map at 807, the pause menu's links and credits as far out. A canvas
  1440 wide cuts them off at the sides, so at 4:3 it has to stay 1920 wide.
- **`MenuGUI.SetResolutionAspect` is where the game fits the canvases**: from
  `GameController.Awake3` at every load of the scene, and a frame after every `SetResolution`.
  With `-screen-fullscreen 0` or `1` on the command line `Awake3` leaves it out: do not start
  the game with that for a test. The port gives the game no arguments.
- **Who puts HUD parts back by himself**: `BuffDisplay` (money, weapon) keeps its place in
  `Awake` and goes back to it in `RealStart`; `StatusEffectDisplay` (status effects, traits) keeps
  its own too and uses it again in play (`SetupPosition`, from `CameraScript.ChangeInterfaceSizes`).
  `MainGUI` keeps the toolbar's and the inventory's in `RealAwake`, after `Awake3`.
- **Split screen** is not offered below 1.7 or above 1.8: "Split-Screen mode not available in
  non-16:9 resolutions. Is this OK?". Players then share one picture.
- **The controls on the ground** where floor 1-1 starts are part of the level, left of the start.
