# A 4:3 picture for Streets of Rogue

## Context

On a 4:3 screen the game plays in a 16:9 strip. The R36H's 640x480 shows the level and the HUD
in the middle 640x360, with a black bar of 60 lines above and below
(`build/r36h/runs/tut-pt2/wshot-13.png`): a quarter of the panel is unused and the level is
drawn at a third of its size.

Decided with the owner (2026-12-28):

- **A closer view**: the level fills the height, scaled up by a third; a PC player's left and
  right sixth are not seen (1440x1080 of the 1920x1080 view).
- **The HUD goes out to the screen's edges.**
- **It is the default on 4:3 screens.** That is an exception to rule 3, by the owner's word;
  `AGENTS.md` and the READMEs say so.
- The R36H is free for the runs.

## What the game does today (v99i, read 2026-12-28)

From `build/decomp/installed` (IL, and C# by `ilspycmd`) and from `level0`:

- **The level's cameras** are 2D Toolkit's. The main ones in `level0` have a native size of
  1920x1080 and one override: any screen, `FitVisible`, centred. `tk2dCamera.GetScaleForOverride`
  then scales by the width on a screen narrower than 16:9 and by the height otherwise. So at
  4:3 the game already draws a taller view (1920x1440), at a third of its size.
- **The bars are the HUD's.** `level0` has `Letterbox` with `LetterboxTop` and `LetterboxBottom`
  (and `Left`, `Right`, which `Fader` turns on above an aspect of 1.8). The HUD canvases scale
  by `CanvasScaler.matchWidthOrHeight`, which `MenuGUI.SetResolutionAspect` sets to 1 (height)
  above 1.8 and to 0 (width) at or below it. At 4:3 that is a canvas 1920 wide and 1440 high,
  the HUD in its middle 1080, the bars over the rest of the level. (That the two bars are
  always on is inferred from the picture, not read from the scene.)
- **The lighting follows the camera**: `Light2D.LightingSystem.Start` sizes its textures from
  the camera's `orthographicSize` and `aspect`; `CameraScript` sets `5.4 / ZoomFactor`.
- **Split screen** is forced to "Full" (one shared camera) below 1.7 and above 1.8. Unchanged.
- No other code compares the aspect with a number (`Fader`'s two methods: above 1.8 only).

## Approach

Two changes of a constant in `Assembly-CSharp.dll`, each of the same length as what it
replaces, applied by the setup's existing assembly patch and guarded by the file's checksum as
`port/patch/galaxy-quiet.sh` is. No scene file changes: upstream's JSON plugins refuse a
`MonoBehaviour`, which both the cameras and the canvas scalers are.

1. **`tk2dCamera.GetScaleForOverride`, the `FitVisible` case.** Today: `num2 = 1920/1080;
   if (width/height < num2) scale by width, else by height`. The 16 bytes that compute `num2`
   (IL_0088 to IL_0097) become `ldc.r4 1.3; stloc.2` and no-ops. Then a screen of 4:3 or wider
   scales by the height: the closer view. A screen narrower than 1.3 (1:1, 5:4) stays as today,
   where the cut would be too much.
2. **`MenuGUI.SetResolutionAspect`**: its `ldc.r4 1.8` (IL_0020) becomes `1.3`. The HUD canvases
   then match the height from 4:3 up: 1440x1080 at 4:3, the two bars outside the screen. The
   branch's other call, `Fader.RemoveLetterboxSides`, tests 1.8 itself and does nothing here.

Both are the same arithmetic as today at 16:9 and wider, so **the Smart Pro's picture must not
change by a pixel**; that is checked, not assumed (it rests on the canvases' reference size
being 1920x1080). Screens between 4:3 and 16:9 (3:2, 16:10, 5:3) get the same change with a
smaller cut. Because nothing changes at 16:9, the patch needs no choice by screen at setup.

**The risk is the HUD.** At 1440 units wide, a HUD element anchored to a corner moves in; one
placed from the centre, or a menu wider than 1440 units, is cut at the sides. The game chose
bars over this, so some screens probably do not fit. That is found by looking, first on this
computer, and decides whether step 2 stays as it is. The fallback keeps the HUD's canvases at
1920 wide and turns the two bars off instead: a rewrite of `SetResolutionAspect`'s body within
its own 840 bytes (it repeats one line for eleven canvases, so there is room). If neither gives
a whole HUD, I stop and show the pictures.

**One script for the one file.** The setup takes one command per assembly
(`ASSEMBLY_PATCHES=(Assembly-CSharp.dll '...')`), so the new edits go into the script that
already patches it, renamed `port/patch/assembly-csharp.sh`: the known checksum in, three edits,
one checksum of the result, the unpatched file on any mismatch.

**Off switch.** A player who wants the PC's view keeps it by a file `keep-16x9` in the port's
folder before the setup: the patch then leaves these two edits out (the Galaxy one stays). How
the script sees that folder is read from the generated `patchscript` in the first step; if it
cannot without editing generated files, the switch waits and the README says so.

## Files to modify

- `port/patch/galaxy-quiet.sh` -> `port/patch/assembly-csharp.sh`; `port/port.toml` (`[files]`)
- `tests/galaxy-quiet.sh` -> `tests/assembly-csharp.sh`, `tests/run.sh`
- generated by `pmu port new`, not by hand: `port/streetsofrogue/setup/*`
- `port/README.md`, `port/streetsofrogue/README.md`, `README.md`, and
  `port/streetsofrogue/port.json` with `port.toml` if the description or instructions change
- `AGENTS.md` (rule 3's exception; the R36H's notes), `docs/GAMEFACTS.md`, `docs/PORTLOG.md`
- `docs/UPSTREAM.md` only if something of upstream's is found (one command per assembly, perhaps)

## Reuse

- `port/patch/galaxy-quiet.sh` and `tests/galaxy-quiet.sh`: the checksum guard and its test
- `build/dotnet-tools/ilspycmd` (`DOTNET_ROOT=$HOME/.dotnet DOTNET_ROLL_FORWARD=Major`) to
  read the patched methods back as C#
- `build/r36h/setup-go.sh`, `tut.sh`, `cool-tut.sh`, `scn.sh panel|step|run`, `runsum.py`
- `tools/tsp-scn.sh`, `build/tsp-setup-go.sh`, `tools/fps-sum.sh` on the Smart Pro
- `build/mutate-blit.sh` as the model for breaking the new test's subject on purpose

## Steps

- [x] **Offsets.** Find the two edits' file offsets in the known `Assembly-CSharp.dll`
      (md5 `bcb33de5...`), patch a copy under `build/aspect/`, and read both methods back with
      `ilspycmd`: the C# must show `1.3f` in both and nothing else changed (IL diff of the
      whole file: these lines only).
- [x] **A look on this computer** (with the owner's yes: a window opens on his desktop). A copy
      of `gamefiles/` under `build/aspect/pc` with the patched assembly, started with
      `-screen-width 640 -screen-height 480 -screen-fullscreen 0` and `XDG_CONFIG_HOME` and
      `HOME` pointed into `build/aspect/pc-home`, so no save of his is touched. Screenshots,
      before and after: title, first menus, settings, character select, a floor with its HUD,
      the map, the inventory, a shop, a dialog, the pause menu. The same at 1280x720: identical.
- [x] **Decide the HUD**: step 2 as planned, or the fallback, by those pictures. Show them.
- [x] **Test first**: `tests/assembly-csharp.sh` (the known file gives the new checksum; any
      other file comes out as it went in; a broken result falls back; `keep-16x9` if it is
      built), then the script. Break each on purpose once and see the test fail.
- [x] `port.toml`, `pmu port new`, `tests/run.sh` with the new files staged; both rehearsals
      of the setup; `tools/pkg-names.sh` on the zip.
- [x] **R36H** (check `emulationstation` and the journal first, say what goes on the card):
      `setup-go.sh` with the zip, the setup's log line for the patch, the panel at the first
      screens (1024x768 is 4:3 too), `tut.sh` into the tutorial's level, panels there.
      `cool-tut.sh` before and after for the frame rate and memory (`runsum.py`): the same
      pixels are drawn as today under the bars, so no loss is expected; measured all the same.
- [x] **Smart Pro**: setup with the same zip, `tools/tsp-scn.sh` title and Home Base runs,
      screenshots compared with today's package pixel for pixel, frame rate by `fps-sum.sh`.
- [x] Write up: `GAMEFACTS.md` (the cameras, the bars), `PORTLOG.md` (the runs), the READMEs
      (what a 4:3 screen shows and what it does not, the off switch), `AGENTS.md`.
- [x] A 640x480 screenshot from the R36H for PortMaster's 4:3 rule (`port/screenshot.png`,
      pmcheck's one error today), if the owner wants it replaced.
- [ ] Commit; no push, no release, no package to anyone: those are the owner's word.

## Verification

- `ilspycmd` on the patched file: two constants differ, nothing else
- `tests/run.sh` green; the mutations caught
- R36H panels: no bars, the level to all four edges, lights to the edges, every HUD screen of
  the list whole
- Smart Pro: screenshots identical to the release's, frame rate within the runs' spread
- The game's saves and settings are the same files as before (no setting is added)

## Not in this plan

- Screens narrower than 4:3 (1:1, 5:4): as today, bars
- Split screen on 4:3: the game's own "Full" mode, as today; looked at once, not reworked
- A release: after the owner has played it
