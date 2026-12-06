# State

Updated: 2026-12-06 (step 0 done; step 1 is next)

<!-- template:start state-rules -->
A current snapshot, rewritten at the end of every step, never appended to. How a feature behaves
belongs on its page in `docs/features/`; working rules are in `CLAUDE.md` and `docs/plan.md`.
Don't repeat those here: point to them.

Keeping it short without losing anything:
- **"Now" covers the current batch only.** Finished batches are in `docs/plan.md`'s table; a
  finished step's detail is on its feature page and in its merge commit.
- **Nothing here repeats another doc.** A line that would is a pointer instead.
- **Rules are never cut to save space.** A rule leaves this file only to a place every session
  reads, or when a test enforces it (then name the test).
- **Before deleting a line, give it a home** if it holds anything not written elsewhere (a feature
  page, `docs/plan.md`, `docs/ideas.md`, `docs/tweaks.md`).
- At each batch end, a fresh agent lists stale or repeated lines (`docs/howto.md`, "Batch-end
  checks").
<!-- template:end state-rules -->

## Now

- Part 1 (`docs/plan.md`), steps 1–8: the whole mechanism, plain look. Step 0 is done; step 1
  (skeleton) is next: start it with `/next-step`.
- The package exists with four placeholder modules and `ArchitectureTests`; there is no app code
  yet. Lepine (`dk-notice/lepine`, checked out beside this project) is the source to copy and
  adapt from: renderer, studio light, orbit camera, `scripts/make-app.sh`, reference-image tests.
  Foldscape (`dk-notice/foldscape`) is the model for video export (`MovieWriter.swift`, its
  `docs/features/timeline-and-video.md`).
- Step 3 needs the back arbors' positions, which no paper gives as numbers: measure from [F2006]
  (`reference/papers/F2006.pdf`) and the fragment scans, or choose, and record each as a decision.
- Papers the owner may still find (step 3 benefits most): Freeth et al. 2008, *Nature* 454:614
  (main article; the supplement is in hand); optional: Carman & Evans 2014, Budiselic et al.
  2020, Jones 2017 (*A Portable Cosmos*). Open-access sources are fetched by the step that needs
  them ([docs/research.md](docs/research.md#what-is-still-missing)).

### Part 1 is done when (owner, 2026-12-06)

- For any date from 500 BC to AD 2100, every gear and pointer, front and back, sits where the 2021
  model puts it, computed from the date through exact ratios.
- Back: Metonic (with month names), Callippic, Olympiad, Saros with generated eclipse glyphs, and
  Exeligmos dials. Front: zodiac, calendar ring, date pointer, Sun, Moon with its phase, the five
  planets, and the optional Dragon Hand.
- The tests pass: ratio facts, cycle closure, Sun, Moon and planets against JPL Horizons within
  their sourced error bands (two-sided), eclipse glyphs against the surviving ones and NASA's
  canon.
- A plain studio-lit bronze look; front and back views; orbit and zoom; pick a date or crank it.
- Every action also from the command line (`--readout`, `--render`) and the control channel.
- A video of any date range, rendered from the command line or the window.

## Decisions that steer future work

Only what a step in any area must respect, one line each, with who decided and when.

### Project

- macOS app in Swift and Metal, the same stack as Lepine; Lepine's code is copied and adapted
  where it fits, not shared as a package (owner, 2026-12-06).
- Reconstruction: Freeth et al. 2021 front with the 2006/2008 back gearing it adopts (owner,
  2026-12-06).
- Part 1 is the whole mechanism in a plain look; ray tracing, the corroded "as found" look, the
  case and Greek inscriptions are Part 2 (owner, 2026-12-06).
- Every action runs without the window: command-line options and a control channel over a local
  socket (`scripts/control.sh`). No MCP server (owner, 2026-12-06).
- Video through AVFoundation, as in Foldscape; no ffmpeg (owner, 2026-12-06).
- MIT license, public repository, US spelling, no CI (owner, 2026-12-06).
- Defaults agreed with the step-0 proposal (owner, 2026-12-06): time faithful (gears run on from
  the epoch), with Re-anchor as a setting; epoch 205 BC [F2014]; calendar ring 365 holes as the
  2021 model has it, with 354 as a switch labelled a post-2021 correction [BTDR2020, WB2024];
  Dragon Hand optional, off by default, labelled hypothetical; planets on the 2021 rings,
  labelled hypothetical; planets calibrated at the epoch in whole-tooth steps, exact as a setting;
  sky tests two-sided wherever the error band is sourced; the case in Part 2.
- Papers and other outside material stay in `reference/` (ignored by git); `ASSETS.md` lists
  them.

### Rules a step in any area can break

- Module boundaries and "Mechanism never reads the clock": `ArchitectureTests`.

### Owner decided: ask before changing

## Owner's direction

A real-time, date-driven Metal model of the Antikythera Mechanism built "the Lepine way": every
part positioned from the input date through the real gear ratios, tested against published facts
and the real sky, and honest about what is reconstructed. Later: the "as found" look from the
fragment scans, ray tracing, the case and inscriptions, a keyframed camera for videos.

## Open questions

- The back arbors' positions (step 3): measured from which figures, or chosen.

## Known limits

- No app yet: step 1 builds it.

## Workflow changes to upstream

Changes to how we work that aren't specific to this project, to copy back into
`dk-notice/claude-project-template`. Delete a line once it's been copied.

## Where things are

| Doc | Holds |
|---|---|
| `docs/plan.md` | Finished steps, the current batch, later batches |
| `docs/research.md` | The research brief: the reconstruction, gear tables, epoch, eclipse model, tests, disputes, gaps, and the sources every tag in the code points to |
| `docs/features/` | One page per feature, with its Decisions |
| `docs/how-it-works.md` | Terms, folders, layers |
| `docs/howto.md` | Testing, checking it works, docs for a step, undoing a step, batch-end checks |
| `docs/testing.md` | What's tested and what isn't |
| `docs/ideas.md`, `docs/bugs.md`, `docs/tweaks.md` | Parked ideas, known bugs, tiny changes |
| `ASSETS.md` | Outside material, its license, and where the papers in `reference/` come from |

## Machine setup

- Owner's machine: MacBook Pro, M4 Max, macOS 27.0.
- Xcode 27.2 (Swift 6.4.2) at `/Applications/Xcode.app`, with its Metal toolchain.
- `gh` signed in to GitHub as `dk-notice`.
- `reference/papers/` holds the PDFs listed in `ASSETS.md`; a fresh clone needs them downloaded
  again by hand.
