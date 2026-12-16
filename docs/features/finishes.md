# Finishes

## What it does

Draws faint marks on each part's surface from how it was made, from the research in
[research.md](../research.md#materials-and-workmanship):

| Finish | Parts | What it looks like |
|---|---|---|
| **Planished and scraped sheet** | The plates, covers and Strap, and the rings (the dial rings, Spoke C's bearing ring) | A gentle unevenness from hammer blows, soft hollows about 6 mm across, and a faint sheen of scraper strokes running one way across each plate; file marks on the edges |
| **Planished sheet** | The gears, pointers and the other sheet parts | Hollows under half as deep as the plates' (the faces were probably polished where gears rub); file marks along the edges and teeth |
| **Turned** | Arbors, tubes, pipes, rods, studs, pegs, hubs (the planets' on the Circular Plate, the followers', the bar's), the crank's axle, and the knob in pale bronze (`--knob bronze`) | Fine grooves round the axis and faint rings along it; circles round the center on the ends |
| **Filed** | The iron pins | Grooves along the length |
| **Wood** | The case, its ledge, battens and rails | Grain along each board: dark latewood bands and fine streaks; oiled, so a little glossy |
| **Turned wood** | The crank's cedar knob | Close grain, rings round its end |
| **Lapis lazuli** | Venus's stone | Gold-colored flecks of pyrite in an uneven blue |
| **Turquoise** | Mercury's stone | A dark web of its host rock (its matrix) |

The engraving, the golden sphere and the Sun's rays, the Moon's sphere and the other stones stay plain. The marks
are clear close up and barely there when the whole machine is in view. Every part's marks
differ slightly from its neighbors', and each finished metal part is a little lighter or darker and more or
less polished than the next (up to 3 % and 0.03 roughness), as no two sheets came out alike.

## How to use it

On by default. **View → Finishes**, or the Settings panel's Light group, turns them off; the
choice is kept between launches.

```
.build/release/Antikythera --render plain.png --finishes off   # every part plain
scripts/control.sh finishes off                                # the same in a running window
```

`--finishes on|off` works for the window, `--render` and `--video`, and a picture's record
names it.

## How it works

- **Marks, not geometry.** Nothing changes shape (the design lock holds): a finish changes only
  how the surface takes the light, three ways: it tilts the surface's normal a little (hammer
  hollows), it stretches reflections across fine grooves (filing, turning, scraping: Filament's
  "bent normal" for anisotropic light, copied from Lepine's finishes), or it changes the
  material's color, metalness and roughness (grain, veins, flecks, turning rings).
- **Per pixel, in the part's own frame.** The vertex shader passes each point's position and
  normal in the part's frame, so the marks turn and move with the part. Each part's own z is its
  axis, as the meshes are built (`ShaftShape`, `GearShape`, `CrankParts`), so "round the axis" and "along the edge" are known without being
  told. A face counts as flat when its normal lies within 8° of z, as a side or edge within 30°
  of the plane across it.
- **Wood grain per board.** Each wooden part is one mesh (the case's four walls are one), so
  its finish carries its boards as boxes in its frame (`Finish.boards`, at most four, from
  `CaseShape.boxBoards()`, `ledgeBoards()`, `battenBoards()`, `railBoards()`). A point takes the
  board it lies deepest in, and that board's grain runs along its longest side on all its faces:
  the side walls' grain runs up their faces and their front, back and end edges alike, the top and
  bottom walls' across. The rings are worked out in 3D round the board's own log axis, so the
  stripes carry round its edges, and where a board's end shows (the top and bottom walls run past
  the side walls) it shows end grain. Each board takes its own piece of the log.
- **Procedural.** Everything is integer hashing (pcg3d, Jarzynski and Olano 2020) and smooth
  value noise: no image files, sharp at any zoom, and only arithmetic WebGPU has too.
- **Seeded from the name.** `Finish.seed(for:)` is FNV-1a over the part's name, the same on every
  launch and Mac (Swift's `hashValue` changes with each launch). A plate flush beside another in
  one face takes that plate's name instead (`PartFinish.scrapedWith`: the Parapegma Plate takes
  the Dial Plate's), so both carry one stroke direction, color and polish.
- **Fading with distance.** Each patterned mark (hammer hollows, turning rings, grain, flecks,
  veins) fades out when it covers fewer than about 4 pixels and is gone below 2, so a far view
  stays calm and a turning part doesn't shimmer. The grooves' stretched reflections don't fade:
  they change smoothly from pixel to pixel.
- **Who gets what** (`PartFinish`, Scene): by material first (wood, the knob's cedar, lapis, turquoise,
  iron), then for bronze a name ending " pin" filed, then the last word of the name ("arbor", "tube", "hub" … turned; "Plate",
  "Cover", "ring" and the Strap scraped; the rest sheet). A follower's hub, named for its
  follower, is marked turned where it is drawn (`ScenePart.turned`). A new part gets a finish
  without being listed.
- **Cost**, measured on an M4 Max: about 0.5 ms a frame at 2560 × 1600 (7.7 to 8.2 ms for a
  whole offscreen frame), 0.2 to 1.0 ms at 3456 × 2160. On an M1, whose GPU is many times slower,
  perhaps 4 to 7 ms, by the ratio the occlusion's estimate used ([lighting.md](lighting.md)): an estimate, not measured. View → Finishes is the fallback.

## Files

- `Finish` (its kinds and seed) and `DrawItem.finish`, in Scene; who gets what in `PartFinish`
  and `ScenePart.turned()`, in Scene; the boards from `CaseShape`, as Geometry's `Box`.
- The marks, in the Renderer's finishes shader (`finishedSurface`), lit by the main shader with
  the part-frame position passed in `DrawUniforms`; `RenderScene.finishes` and `FrameRenderer`.
- The switch: `LaunchOptions`, `ControlCommand` and `Viewer`, `SavedSettings`, the View menu and
  `SettingsPanel`, `ExportRecord`, `Movie`, in App.
- Tests: `FinishTests` (who gets what, one grain per board, the boards covering
  every face of their part without overlapping, flush plates scraped together, marks
  moving with their parts and faint in a whole view), `ReferenceImageTests` (the stored pictures,
  finished); the switch in `ControlChannelTests`, `LaunchOptionsTests`, `SavedSettingsTests`,
  `ExportCreditTests`.

## Known limits

- Every size and strength is chosen, judged by eye: no source measures tool marks on the
  mechanism, and the research says only how the parts were worked, from its corroded remains.
- Only faces flat in the part's frame get hammer hollows, scraping and a turned end's circles;
  only sides along its axis get file marks and turning grooves. Slanted or curved faces (the domes, the knob's flutes) stay plain
  but for their material's own marks.
- A part whose axis isn't its own z gets its grooves the wrong way round: the parts built
  crosswise (the knob's pin, drawn as part of the knob, and the planet studs' pins), all too
  small to see it.
- The boards are listed by hand beside the solids (`CaseShape`, `PartFinish.boards`): a new
  wooden part, or a wooden part with more than four boards, gets the per-face grain (along x, up
  on faces looking along x) until it is listed. `FinishTests` fails for a wooden part drawn
  without boards.
- The joints are plain butt joints: the top and bottom walls run the whole width and show end
  grain at the box's sides. How the case's boards were joined is not known.
- The pyrite flecks are 0.25 mm across, so they show only close up: smaller ones, nearer most
  lapis, were under a pixel at the usual views.
- No shimmer while cranking in the window (the owner, 2026-12-15, by eye); frames a small crank
  step apart showed no sparkle either.

## Decisions

- **Subtle** (recommended, owner OK'd, 2026-12-13): clear close up, barely there in a whole
  view. Hammer hollows tilt the plates' faces up to about 0.7° (0.012 rad), the gears' 0.3°.
- **Scraping one way across each plate** (step 62): strokes whose direction wandered across the
  plate drew rippling-water reflections, and patches each their own way a tiled mosaic.
- **Smooth noise, not cells** (step 62): hammer hollows and file slants drawn cell by cell made
  hard-edged polygons and a checkerboard; smooth value noise at two sizes reads as worked
  metal.
- **Turning rings on arbors, tubes and hubs only, not gears or plates** (recommended, owner OK'd,
  2026-12-13): center holes show the arbors were turned [V2019-MT §3.1]; Price's metallography
  says the gears and plates were hammered sheet, sawn and filed [P1974 p.63].
- **Kept apart from the material** (step 62): `DrawItem.finish`, not a field of `Material`, so
  the evidence view's recoloring keeps each part's finish (but wood or stone recolored to a
  metal, By Evidence or pale in Mark Hypothetical, loses its grain or flecks), and finishes off draws the plain look without finishes.
- **One grain per board, along its longest side** (bug fix, 2026-12-13: a side wall's edges
  were grained across its face): boards given as boxes rather than the case split
  into a draw item per board, which would change the design lock's piece counts.
- **Plates flush in one face scraped together** (owner, 2026-12-13: a seam showed where the
  Parapegma Plate meets the Dial Plate): each with its own seed, their scraper strokes ran at
  different angles and a glancing light jumped across the joint.
- **One switch, on by default** (recommended, owner OK'd, 2026-12-13), beside Ambient Occlusion
  and Shadows, as the fallback on a slow Mac.
