# How it works

For a reader who knows programming but not this project. Filled in at step 0 and kept true by
every step that changes what it describes. For the mechanism itself (its gears, dials and the
papers behind them), see [research.md](research.md).

## Terms

- **b1:** the main drive wheel, 223 teeth, turning once per (mean) year. Every gear has a label
  like this from the 2021 reconstruction [F2021-SI Table S8]: a letter for the arbor (axle), a
  number for its place on it.
- **Arbor:** an axle and the gears fixed to it, turning together. Several arbors can turn about
  one **axis** (e2 inside e3, on axis e); the layout places axes.
- **Pitch radius:** the radius at which a gear meshes, half way between its tooth tips and roots;
  two meshing gears' axes stand their pitch radii apart, plus a small allowance for loose teeth.
- **Layer:** the plane a gear turns in, counted from b1 back to the back plate; gears in one layer
  must not overlap unless they mesh.
- **Train:** a chain of meshing gears from b1 to one output; its ratio is an exact fraction.
- **Epoch (FM1):** the moment the dials start from: the first full moon of the Saros dial, 205 BC
  (astronomical year −204) May 12, 13:21 UT [F2014]. Where each pointer stands then was settled by
  the epoch check ([features/back-gearing.md](features/back-gearing.md)).
- **Synodic month:** new moon to new moon, about 29.53 days. The back spirals count these in
  cells, each month starting at first crescent.
- **Metonic:** the 19-year cycle of 235 months; the upper back spiral (5 turns, 235 cells) shows
  its calendar, a version of the Corinthian one: twelve months a year, Phoinikaios to Apellaios.
- **Intercalary year:** a year of 13 months, here with month IV (Machaneus) repeated, which keeps
  the lunar calendar in step with the seasons; 7 of the 19 years.
- **Callippic:** four Metonic cycles less a day, 76 years; a small dial inside the Metonic spiral
  (hypothetical).
- **Olympiad (Games dial):** the 4-year cycle of the Panhellenic games; a small dial inside the
  Metonic spiral, turning the other way, naming two festivals for each year (Isthmia and Olympia
  in year 1).
- **Saros:** 223 months, after which eclipses repeat; the lower back spiral (4 turns, 223 cells).
- **Exeligmos:** three Saros cycles, after which eclipses repeat at nearly the same time of day; a
  small dial inside the Saros spiral adds 0, 8 or 16 hours.
- **Lunar anomaly:** the Moon's varying speed, fastest at perigee (nearest the Earth) and slowest
  at apogee (farthest); the pin-and-slot on the e3/e4 table reproduces it.
- **Pin-and-slot:** two gears, k1 and k2, on axes 1.1 mm apart; a pin on k1 drives k2 through a
  slot, so k2 runs alternately ahead of and behind k1, by up to about 6.5°.
- **Mean / true:** a mean position moves evenly (the Moon's from the gear ratio alone); the true
  one adds the anomaly. The mechanism's Sun on the back dials and in the phase is the mean Sun.
- **Phase:** the Moon's longitude minus the Sun's: 0° new, 180° full; a half-silver sphere on the
  front shows it.
- **Faithful / re-anchored:** faithful runs the gears on from the epoch, keeping the real
  machine's drift; re-anchored resets the dials to look right on a chosen date.
- **Julian day:** days since noon UT on 1 January 4713 BC (Julian calendar), the astronomers'
  continuous count; every moment is one, held as an exact fraction (`Moment`).
- **Spokes A to D:** b1's four spokes, at 1, 4, 7 and 10 o'clock as Fragment A shows them
  [F2021-SI §5.1].
- **Front dial:** rings round b1's axis: in the middle the Moon, then rings for Mercury, Venus,
  the true Sun, Mars, Jupiter, Saturn and the Date (the 2021 display), then the zodiac (360°,
  twelve signs from Krios) and the movable Egyptian calendar ring outside it.
- **Date pointer:** a short pointer fixed to b1 through the Circular Plate, reaching out to the
  calendar ring; it turns with b1, so it shows the mean Sun on the zodiac.
- **Pillars, Strap, Circular Plate:** b1 carries four short and four long pillars on its rim; the
  short ones hold the Strap, a narrow plate across b1, and the long ones the Circular Plate in
  front of it. The front gearing (step 7) sits between them.
- **Parapegma:** a star calendar inscribed on the plates above and below the front dial.
- **Control channel:** a local socket a running window listens on (`--control`), through which
  `scripts/control.sh` sends it commands.
- **Hypothetical:** a part with no physical evidence, reconstructed from what the dials needed
  (the planet trains, the Dragon Hand, the Callippic gearing).

## Folders

| Folder | Holds |
|---|---|
| `Sources/Mechanism/` | Exact fractions, moments and calendar dates, the epoch and starting readings (`Epoch`), gear specs (`GearSpec`), b1's motion (`MainDrive`), the back arbors' rates (`BackGearing`) and each back gear's angle (`BackGearAngles`, and `LunarTable` for the Moon's uneven train on the e3/e4 table), the back face's layout (`BackLayout`, `BackDialLayout`), the front face's layout (`FrontLayout`), the back pointers' readings (`BackDials`) and the Metonic calendar (`MetonicCalendar`), the Moon (`Moon`, `PinAndSlot`) |
| `Sources/Geometry/` | Meshes: `GearShape` (teeth, spokes, holes, rings), `PlateShape`, `ShaftShape`, and from Lepine `Outline`, `Triangulation`, `Extrusion`, `Mesh` |
| `Sources/Renderer/` | Metal: `FrameRenderer`, shaders, materials, the studio light and its `.hdr` image, offscreen images |
| `Sources/AntikytheraApp/` | The window, the command line (`LaunchOptions`), the commands (`ControlCommand`, run by `Viewer`), the control channel, the camera, the scene and the plates shown (`MechanismScene`, `Plate`), the `--layout` drawings (`LayoutDrawing` for the back, `FrontLayoutDrawing` for the front) |
| `Tests/<Module>Tests/` | `MechanismTests`, `GeometryTests`, `AppTests` and `ArchitectureTests` (no `RendererTests` yet); `Tests/AppTests/References/` holds the stored frames |
| `scripts/` | `test.sh` (build and test), `make-app.sh` (`build/Antikythera.app`), `control.sh` (commands to a running window), `check-docs.py` (doc checks), `template.py` (shared template text) |
| `reference/` | Papers and other material kept on this machine only (ignored by git): `ASSETS.md` |

## Layers

Mechanism → Geometry → Renderer → App, each using only those before it (`CLAUDE.md`,
"Architecture (fixed)"). A moment flows in at the App (from the date control, the command line or
the control channel); Mechanism turns it into the angle of every arbor and the reading of every
dial; Geometry's meshes, built once, are placed at those angles; the Renderer draws them.
