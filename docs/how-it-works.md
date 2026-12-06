# How it works

For a reader who knows programming but not this project. Filled in at step 0 and kept true by
every step that changes what it describes. For the mechanism itself (its gears, dials and the
papers behind them), see [research.md](research.md).

## Terms

- **b1:** the main drive wheel, 223 teeth, turning once per (mean) year. Every gear has a label
  like this from the 2021 reconstruction [F2021-SI Table S8]: a letter for the arbor (axle), a
  number for its place on it.
- **Arbor:** an axle and the gears fixed to it, turning together.
- **Train:** a chain of meshing gears from b1 to one output; its ratio is an exact fraction.
- **Epoch:** the moment the dials start from: the first full moon of the Saros dial, 205 BC
  (astronomical year −204) May 12 [F2014].
- **Faithful / re-anchored:** faithful runs the gears on from the epoch, keeping the real
  machine's drift; re-anchored resets the dials to look right on a chosen date.
- **Julian day:** days since noon UT on 1 January 4713 BC (Julian calendar), the astronomers'
  continuous count; every moment is one, held as an exact fraction (`Moment`).
- **Spokes A to D:** b1's four spokes, at 1, 4, 7 and 10 o'clock as Fragment A shows them
  [F2021-SI §5.1].
- **Control channel:** a local socket a running window listens on (`--control`), through which
  `scripts/control.sh` sends it commands.
- **Hypothetical:** a part with no physical evidence, reconstructed from what the dials needed
  (the planet trains, the Dragon Hand, the Callippic gearing).

## Folders

| Folder | Holds |
|---|---|
| `Sources/Mechanism/` | Exact fractions, moments and calendar dates, the epoch, gear specs (`GearSpec`), b1's motion (`MainDrive`) |
| `Sources/Geometry/` | Meshes: `GearShape` (teeth, spokes, holes), and from Lepine `Outline`, `Triangulation`, `Extrusion`, `Mesh` |
| `Sources/Renderer/` | Metal: `FrameRenderer`, shaders, materials, the studio light and its `.hdr` image, offscreen images |
| `Sources/AntikytheraApp/` | The window, the command line (`LaunchOptions`), the commands (`ControlCommand`, run by `Viewer`), the control channel, the camera, the scene |
| `Tests/<Module>Tests/` | `MechanismTests`, `GeometryTests`, `AppTests` and `ArchitectureTests` (no `RendererTests` yet); `Tests/AppTests/References/` holds the stored frames |
| `scripts/` | `test.sh` (build and test), `make-app.sh` (`build/Antikythera.app`), `control.sh` (commands to a running window), `check-docs.py` (doc checks), `template.py` (shared template text) |
| `reference/` | Papers and other material kept on this machine only (ignored by git): `ASSETS.md` |

## Layers

Mechanism → Geometry → Renderer → App, each using only those before it (`CLAUDE.md`,
"Architecture (fixed)"). A moment flows in at the App (from the date control, the command line or
the control channel); Mechanism turns it into the angle of every arbor and the reading of every
dial; Geometry's meshes, built once, are placed at those angles; the Renderer draws them.
