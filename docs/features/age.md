# Age

## What it does

Shows the bronze at one of three ages, youngest first:

| Age | Looks like | Bronze, sRGB |
|---|---|---|
| **Freshly Polished** | The measured color of freshly polished 4–6 % tin bronze [MKBB2017 Table 1]: a pale salmon, like a new copper cent | 1.00, 0.84, 0.73 |
| **Lightly Toned** | The pale gold bronze takes within weeks of polishing ([materials.md](materials.md)) | 0.94, 0.75, 0.54 |
| **Used** (the default) | Toned brown, like a handled cent, a little blotchy; edges and teeth rubbed bright; recesses darker | 0.68, 0.50, 0.35 |

Only the plain bronze ages: the gears, plates, rings and arbors. The dark bronze of the
pointers and the Main Plate keeps the pointers readable against their plates, pale still means
hypothetical, and iron, wood, gold, silver and the stones keep their colors (By Evidence gives them their class's colors; Mark Hypothetical pales the hypothetical stones,
golden Sun and cedar knob: [evidence-view.md](evidence-view.md)). In the Bronze and
By Evidence looks, every part drawn in plain bronze ages too.

Not "as found": the corroded look of the fragments is not wanted ([ideas.md](../ideas.md), "Not
wanted").

## How to use it

**View → Age**, or the Settings panel's Light group. The choice is kept between launches.

```
.build/release/Antikythera --render used.png --view back --age used
scripts/control.sh age polished          # the same in a running window
```

`--age polished|toned|used` works for the window, `--render` and `--video`, and a picture's
record names it.

## How it works

- **A look, not a reconstruction option.** `Age` (Scene) is a field of `RenderScene`, like
  the occlusion and finishes switches, not of `ReconstructionOptions`: it changes no part, no
  reading and nothing the design lock holds.
- **Swapped at drawing time.** `FrameRenderer` passes each item's material through
  `Age.aged(_:)`, which returns `Material.polishedBronze` or `Material.usedBronze`, and whether the part is
  worn, for exactly `Material.bronze`, and anything else unchanged. Used also marks the item worn
  (`DrawUniforms.worn`, with the Lightly Toned bronze as `rubbedColor`).
- **Used bronze's wear** (`wearSurface` in `Finishes.h`), worked out per pixel in the part's own
  frame, as the finishes are:
  - blotchy toning: smooth noise at about 5 mm and 1.5 mm brightens or darkens the color by up
    to ±12 %, each size fading out where it is under a few pixels across, so far views and
    turning gears don't sparkle;
  - rubbed edges: on sides along the part's axis (gear teeth, plate edges, arbors' sides), the
    color is drawn 35 to 75 % of the way back to the Lightly Toned bronze, and a little smoother; its
    unevenness fades to the middle, 55 %, where it is under a few pixels. A curved surface
    fades from rubbed to toned as its normal turns from across the axis to along it (between
    35 % and 65 % along, a smoothstep); a hard switch at 50 % drew a sharp, wavy edge across the
    crank's fluted bronze knob;
  - darker recesses: the ambient occlusion's open share is squared (`Surface.recess`), so gaps
    between gears and the plate under them darken more than when lightly toned.
- Drawn whether or not the finishes are on: age is the part's color, not a mark of how it was
  made. With finishes off, each part keeps its finish's seed, so its blotches differ from its
  neighbors'.
- **Cost:** a few noise reads per pixel of used bronze. A whole 2560 × 1600 render took
  0.54–0.55 s lightly toned and used alike on an M4 Max.

## Files

- `Age` and its two bronzes (`Material.polishedBronze`, `Material.usedBronze`), in Scene;
  `RenderScene.age`, and the swap and the worn flag in `FrameRenderer`, in the Renderer, whose
  finishes shader works out the wear (`wearSurface`) and darkens the recesses.
- The switch: `LaunchOptions`, `ControlCommand` and `Viewer`, `SavedSettings`, the View menu and
  `SettingsPanel`, `ExportRecord`, `Movie`, in App.
- Tests: `AgeTests` (each age's color, Used's wear), `AgeColorTests` (only plain bronze ages);
  the switch in `ControlChannelTests`, `LaunchOptionsTests`, `SavedSettingsTests`,
  `ExportCreditTests`.

## Known limits

- Used's color and all its wear are chosen by eye. The brown is step 1's bronze, which drew like
  a cent toned towards brown, made a little duller. Only Freshly Polished's color is measured.
- The darker recesses come from the ambient occlusion: with View → Ambient Occlusion off, Used
  keeps its brown and its rubbed edges but its recesses are no darker than Lightly Toned's.
- Every side along a part's axis counts as rubbed, inside holes and slots too; where the wear
  really fell on the machine isn't known.
- Used parts in the Bronze look include the hypothetical ones, drawn in plain bronze there.

## Decisions

- **Three ages: freshly polished, lightly toned, used** (recommended, owner OK'd, 2026-12-13);
  named and ordered youngest first (owner, 2026-12-13: with the toned look called "new", freshly
  polished read as lighter than new); not "as found"
  (owner, 2026-12-06, confirmed 2026-12-10).
- **Recesses darkened through the ambient occlusion** (recommended, owner OK'd, 2026-12-13),
  rather than each gear's tooth roots worked out from its shape: cheaper, and it reaches every
  recess; lost when occlusion is off.
- **Only plain bronze ages** (step 63): the dark bronze's job is contrast, the pale's is to mark
  hypothetical parts, and both keep it at every age. A part meant to age is drawn in
  `Material.bronze` (`AgeColorTests/onlyPlainBronzeAges`).
- **Used the default** (owner, 2026-12-13), in the window, `--render` and `--video`.
  `RenderScene`'s own default stays lightly toned, the bronze as `Material` gives it, so the
  tests that measure the light (`AmbientOcclusionTests`, `ShadowTests`, `FinishTests`) and the
  stored reference pictures keep the bronze they were measured and approved in.
- **Freshly Polished as rough as lightly toned** (step 63): at 0.22, smoother, it mirrored more of the dark
  studio and drew darker overall than lightly toned, the opposite of freshly bright.
- **Used duller than step 1's color** (step 63, after a look): sRGB (0.74, 0.52, 0.30) drew orange,
  and the pointers lost their contrast against the Back Plate.
