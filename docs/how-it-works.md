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
- **Hypothetical:** a part with no physical evidence, reconstructed from what the dials needed
  (the planet trains, the Dragon Hand, the Callippic gearing).

## Folders

| Folder | Holds |
|---|---|
| `Sources/Mechanism/` | Placeholder until step 1 |
| `Sources/Geometry/` | Placeholder until step 1 |
| `Sources/Renderer/` | Placeholder until step 1 |
| `Sources/AntikytheraApp/` | Placeholder until step 1: prints one line |
| `Tests/ArchitectureTests/` | The architecture test |
| `scripts/` | `test.sh` (build and test), `check-docs.py` (doc checks), `template.py` (shared template text) |
| `reference/` | Papers and other material kept on this machine only (ignored by git): `ASSETS.md` |

## Layers

Mechanism → Geometry → Renderer → App, each using only those before it (`CLAUDE.md`,
"Architecture (fixed)"). A moment flows in at the App (from the date control, the command line or
the control channel); Mechanism turns it into the angle of every arbor and the reading of every
dial; Geometry's meshes, built once, are placed at those angles; the Renderer draws them.
