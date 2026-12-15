# Materials

## What it does

Gives each part the color of what it was made of, from the research in
[research.md](../research.md#materials-and-workmanship) rather than by eye where a source allows:

- **Bronze** (step 61): the gears, plates and pointers are a low-tin bronze, about 5 % tin
  [P1974 Table 5]. They are drawn lightly toned, the pale gold such bronze takes within weeks of
  polishing, as the machine looked in use. That is the Lightly Toned age; the app draws the
  Used age by default, toned brown ([age.md](age.md)).
- **Dark bronze:** the pointers and the Main Plate, so a pointer reads against its plate and the
  gears against the plate behind them.
- **Iron** (step 61): every pin drawn as a part of its own (not the crank knob's, below), as most pins show brighter than the gears in the CT, which fits
  rust [V2018-DS]. Hypothetical pins (the planets' and their studs', the true Sun's, the Moon phase device's)
  are a pale iron.
- **The rest**, chosen by eye in earlier steps: pale bronze for hypothetical
  parts (and the hypothetical Callippic Scale's lines, as pale engraving: [evidence-view.md](evidence-view.md)), the engraving's dark brown, the case's wood, the knob's cedar, the golden sphere, the
  silvered Moon and the planets' stones.

Every plate and cover is the same alloy (the Main Plate drawn dark bronze): the 15 % tin and tin-rich inscription fragments are
noted in `research.md`, not drawn (owner, 2026-12-13). Solder isn't drawn (Known limits).

## How to use it

Nothing to set: the materials are the plain look's. The evidence view recolors them by class, and
Mark Hypothetical pales the hypothetical stones, golden Sun and cedar knob
([evidence-view.md](evidence-view.md)); pins follow it like the bronze parts.

## How it works

The colors are the renderer's metal and non-metal values (`Material`, Filament's model): a
metal's base color is its reflectance at normal incidence.

**How the bronze was set.** Freshly polished copper-tin alloys at 4 and 6 % tin measure about
CIELAB (88, 11, 19) [MKBB2017 Table 1], sRGB (1.00, 0.84, 0.73) as a reflectance. Drawn in the
studio, that is a pale salmon, like a new copper cent. The color chosen by eye in step 1, sRGB
(0.74, 0.52, 0.30), drew like a cent toned towards brown. US cents of 1864–1942 and 1947–1962 are 95 %
copper with tin and zinc, nearly the gears' alloy. Photographed uncirculated (a dealer's 1938,
1940, 1940-S, 1941 and 1942-D), most look pale gold, median sRGB about (242, 195, 141) of 255, a few pinker (near fresh) or
browner (toned). The bronze, sRGB (0.94, 0.75, 0.54), was set so the Front Plate round its lower
inscription draws (246, 198, 148) and of the Back Plate (230, 182, 130), either side of that median.

| | Drawn plate, sRGB of 255 |
|---|---|
| Measured, freshly polished | 248, 210, 189 |
| **Lightly toned (drawn)** | 246, 198, 148 front; 230, 182, 130 back |
| Step 1's color | 222, 152, 79 |

**The other values**, sRGB and roughness: the bronze's roughness is 0.3; iron (0.42, 0.42, 0.43),
0.45; pale bronze (0.70, 0.66, 0.60), 0.45; the pointers' dark bronze (0.40, 0.25, 0.12), 0.35;
and the hypothetical front pointers over the pale rings (the true Sun, the Dragon Hand, the
lunar-day pointer) dark pale bronze, a gray of (0.36, 0.34, 0.31), 0.4, that reads against pale
bronze as dark bronze does against bronze.

**Pins.** `ScenePart` makes any part whose name ends in " pin" iron as it is built, pale iron if
hypothetical, so a new pin can't be left bronze.

## Files

- `Material`, in Scene: every material, each with its source or "chosen"; pins made iron by
  `ScenePart.isPin`, and recolored in the looks by `EvidenceView`, in Scene.
- Tests: `EvidenceViewTests` (pins, and only pins, iron), `PhaseDeviceTests`,
  `ReferenceImageTests` (the stored pictures, in the Bronze look), `AmbientOcclusionTests` (drawn
  in step 59's bronze).

## Known limits

- The toned bronze is matched to photographs of coins, lit by different photographers, not
  measured: a kind of color, not an exact one. The measured value is for fresh polish only.
- The bronze was matched on flat plate in two views; curved and shadowed parts show it darker.
- Solder isn't drawn: no drawn part is solder (the lead-tin spacers between gears and the solder
  joints [V2018-DS] aren't drawn parts), and adding them would break the design lock.
- The dark bronze, iron and pale iron are chosen, for reading against the plates.
- The crank knob's pin is drawn as part of the knob ("crank knob"), so it stays pale bronze
  rather than pale iron.
- The marks of how each part was made are drawn over these colors: [finishes.md](finishes.md);
  the bronze's age changes the plain bronze: [age.md](age.md).

## Decisions

- **A part named "… pin" is drawn iron** (`ScenePart.isPin`,
  `EvidenceViewTests/pinsAndOnlyPinsAreIron`), pale if hypothetical.
- **Lightly toned, not freshly polished** (owner, 2026-12-13): the measured fresh color drew a
  pale salmon that real bronze keeps only for days or weeks; the pale gold of uncirculated cents
  shows the machine in use. The Age setting offers the fresh color, and a used one, the app's default since step 63 ([age.md](age.md)).
- **Dark bronze kept on the pointers and the Main Plate** (the pointers recommended, owner OK'd, 2026-12-13; the Main Plate step 61, after a look): drawn in plain bronze with
  shadows on, b1 and the back gears vanished into the Main Plate and the back pointers into the
  Back Plate.
- **The engraving unchanged** (step 61, chosen after a look): on the paler bronze the Back Plate Inscription reads as
  before, compared at 1920 × 1200.
- **Hypothetical pins pale iron** (recommended, owner OK'd, 2026-12-13): pale still means
  hypothetical, whatever the metal.
- **The occlusion test keeps step 59's bronze** (owner, 2026-12-13): its limits were measured in
  that color; the lighter bronze darkened 3.8 % of the pixels, not 8.6 %, with the occlusion
  unchanged.
