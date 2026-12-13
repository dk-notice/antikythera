# Build plan

What gets built, in order. Each step ends with something the owner can see or try (or a measured
result), committed. How a finished feature works, which tests guard it and why it is built that way
is on its page in `docs/features/`; what a step did and how it was checked is in its merge commit
(`git log --grep "Step 7c"`). Finished steps are in the table at the end.

**Status:** v0.1 to v0.5 released. Batch 6, "Fidelity", under way: steps 28 to 52 done, the back and front halves with them (two research passes on 2026-12-11 between steps 32 and 33, whose findings the owner agreed as steps 33 and 38 and items in later steps); next are step 53, the design lock, a light session for the pictures, and step 54's checks; it ends with
`v0.6`; then batch 7, "Ready for release", which ends with `v1.0`. The design is locked from step 53 on (owner, 2026-12-12): no later step changes a part's shape, size or place (step 53, below).

## How the batches work (Part 2)

Part 1 (steps 1–9) built a first working version; Part 2 improves it in batches.

- **Batches:** themed batches of 3–5 steps, chosen with the owner from their wishes and
  `docs/ideas.md` (a chosen idea moves here with its details, and leaves that file) and written
  here before they're built. After a batch, the owner uses the result for a while; then the next batch's outline is re-read with
  them and adjusted. Later batches are outlines: their step numbers may change when written out.
- **Numbering:** whole numbers, counting on from the last finished step; a finished step keeps
  its number. When a planned step splits, or one is added or moved, the plan's unbuilt steps are
  renumbered in order (with every "step N" that points at them) rather than given a letter, and
  the batches likewise (owner, 2026-12-10). Letters (`27k`) belong to steps already built.
- **Tweaks and bugs:** one that belongs to a planned step is marked "Planned: step N" in
  `docs/tweaks.md` or `docs/bugs.md` and named in the step; the rest are done in light sessions
  (`/light-step`): one is planned before v0.6's checks (step 54: the pictures) and one before v1.0's (step
  58); a batch's proposal can add one before its own.
- **Versions:** each batch ends with batch-end checks (`docs/howto.md`), a tag and a GitHub
  release of the signed, notarized app ([releases.md](features/releases.md)). `v1.0` is the first
  public release: the whole machine, frame, case and inscriptions included (owner, 2026-12-08).
  Part 1 was first tagged `v1.0`, then renamed `v0.1`.
- **Order** (owner, 2026-12-08, revised 2026-12-10): ship early; show how the parts work together;
  finish the machine; lock the design; then the release, the web version, Explained, Real
  light, Film and the real sky (the lock in place of a second fidelity batch, so no part moves
  once the release and the web version exist: owner, 2026-12-12). Why: the
  release pipeline was the riskiest unknown and every batch ships through it; the frame moved
  every depth on the back, so what depends on where parts sit (the scans, the lighting, the
  guide's spotlights) comes after it; guide mode describes dials the inscriptions batch draws; the
  guided tour needs the keyframed camera.

## Batch 5 (v0.5) — Inscriptions

Done: steps 25a–27k (table below), released as `v0.5`. Measured on the papers' figures and drawings only, not
NYU's PTMs, photographs or models: the editors' CT composites are better evidence, and the
readings stay theirs (owner, 2026-12-09).

## Later batches (outlines)

### Batch 6 (v0.6) — Fidelity

Every known difference between the drawn parts and the reference set
([research.md](research.md#the-reference-set-which-source-settles-a-part)), settled top to
bottom, before the release batch (owner, 2026-12-10). The order builds up, so no step undoes an
earlier one (owner, 2026-12-10, after a review of all 226 parts in seven kinds; reordered the
same day once step 30 found four back axes misplaced): the shared numbers first (step 30, done);
then the back half, where things stand before what stands there: the axes, the shafts and tubes,
the layers' depths, the gears on them, the pointers, b1's details, and the plate's markings
last; then the front half from the back forwards: the gearing between b1 and the Strap, the
planets' gears behind the Circular Plate, the Moon phase
cylinder and the cover in front of the dial, the cylinder's two arrangements, the pointers and stones, and the alternative
moon-phase gears; then the whole machine: the case's clearances after the last part has moved,
evidence tags after every part exists, and an audit to close. Before batch 7 because the credit
line on exports (step 56) reads the evidence tags. Steps 28 to 52 before its checks, far past
the 3–5 rule, kept together as one batch (owner, 2026-12-10), with a full `scripts/test.sh` run
and a look at every reference picture after step 37, when the back half is done. Renumbered in
whole numbers on 2026-12-10 (owner), and again on 2026-12-11 when the research passes added
steps 33 and 38: that day's 33 to 36 became 34 to 37, and 37 and every later step moved up two. On 2026-12-11 again, after step 40, step 41 was added (owner) and every later step moved up one. On 2026-12-11 the fittings steps 46 and 47 were added before the audit (owner), and every later step moved up two. On 2026-12-12 batch 10, Fidelity II (steps 65–67), and steps 81 and 82 were added (recommended, owner OK'd): that day's 65 to 77 became 68 to 80, 78 became 83, and batches 10 to 12 became 11 to 13. On 2026-12-12 again step 47 was split at its proposal (recommended, owner OK'd): the crank's handle became step 48, and 48 and every later step moved up one. On 2026-12-12 again step 49 was split at its proposal (recommended, owner OK'd): the audit stays step 49, the CT checks and measured data became step 50, and every later step moved up one. On 2026-12-12 again Fidelity II moved from after Explained to straight after this batch (owner): it became batch 7 (steps 52–54, v0.7), that day's batches 7 to 9 became 8 to 10, their steps 52 to 66 became 55 to 69, and the later versions moved down one (v1.4 to v1.6 became v1.3 to v1.5). On 2026-12-12 again step 50 was split at its proposal (recommended, owner OK'd): the sizes from the papers stay step 50, the CT checks became step 51, and every later step moved up one. On 2026-12-12 again step 51's redraws were split off by its proposal's rule (recommended, owner OK'd): they became step 52, and that day's 52 and every later step moved up one. On 2026-12-12 again the design was locked (owner): Fidelity II (that day's batch 7, steps 54 to 56) and steps 84 to 86 were dropped, the lock became step 53 and the v0.6 checks step 54; that day's 57 to 83 became 55 to 81, 87 became 82, and batches 8 to 13 became 7 to 12.

Steps 28 to 52 are done (table below); what each found is in its merge commit and on its
feature pages.

- **53 — The design lock** (owner, 2026-12-12, in place of the second fidelity batch): the
  design as it stands frozen, so no later step moves a part. Fidelity's bar was no blatant
  errors, then lock it down and stop fiddling (owner, 2026-12-12); the remaining guesses (291
  `chosen` tags, `scripts/count-chosen.py`) stay as drawn, each already tagged as a choice.
  - **Locked:** every tooth count, module and arbor; the trains, the epoch and the planets'
    calibration; every arbor's place and every part's depth; every part's size and shape (gears,
    tubes, arbors, spokes, plates, pillars, pins, rivets, bridges, blocks, pointers, the Moon
    phase cylinder, the crank knob); the frame and the case; the dials' scales, spirals, cells,
    glyphs and inscriptions with their letter sizes and places; the hypothetical parts as
    designed; the list of fittings left out (each feature page's "Known limits"); and the
    reconstruction options and their defaults (no option is added or removed).
  - **Not locked:** materials, finishes, colors, lighting and age; labels, the camera, views,
    the window and its controls; exports, the web version and everything else in the later
    batches that draws the locked parts without changing them.
  - **The lock itself:** a design manifest, one generated text file listing every drawn part's
    key sizes and its place, with the source tag of each number; a test that fails when the
    drawn model and the manifest differ, so a change is deliberate (re-approved as the reference
    pictures are); a `design-lock` git tag; a rule in `CLAUDE.md`: a locked item changes only
    for a blatant error (a collision, a wrong or missing part) by the owner's dated decision.
    To settle in its proposal: what the manifest lists per part, so it catches a moved part
    without a re-approval for every unrelated edit.
- **A light session for the pictures** (recommended, owner OK'd, 2026-12-11; the code session
  before it dropped at the lock, owner, 2026-12-12), `/light-step`, not a numbered step: what
  `docs/tweaks.md` marks "Planned: the light session before step 54": the docs pictures steps 28
  to 47 left stale (`layout-front.svg`, `ring-markings.png`, the front dial's pictures, the
  cutaway picture, and the rest listed there), so v0.6 ships with current pictures of the locked
  design.
- **54 — Batch-end checks and v0.6,** kept lean (owner, 2026-12-12): the checks
  `docs/howto.md` lists, no new work; anything they find that would change a locked item is
  recorded as a known limit, not fixed, unless it is a blatant error.

### Batch 7 (v1.0) — Ready for release

What's left before strangers use it (owner, 2026-12-10): clearer views, honest exports, no
half-built setting, every Apple silicon Mac, then the checks and the first public release.

- **55 — The views reworked** (owner, 2026-12-10), after 27h so it groups every view and
  setting there is:
  - **Colors: Bronze, Mark Hypothetical, By Evidence**, one choice replacing Tint by Evidence.
    Bronze is new: every part in bronze, the machine as it might have looked new, with a short
    note in the window's corner while it is on ("Hypothetical parts shown in bronze") and the
    inscriptions' restored letters drawn, as a complete machine had them (owner, 2026-12-10,
    widening that day's "restored letters with the tint only"); they are the restored-letter
    meshes the tint already shows, in their places, so no letter moves (step 53's lock).
    Mark Hypothetical, today's look,
    stays the default. By Evidence is today's three tints.
  - **Hypothetical Parts: Show or Hide**, as today; Mark Hypothetical greyed out while they are
    hidden, as it then looks the same as Bronze.
  - **The View menu in groups:** Front, Back and Side (⌘1–⌘3); Colors and Hypothetical Parts;
    Plates, One Train, Labels; Exploded View, Cutaway; the Settings panel and the control bar.
  - **A Mechanism menu** for actions on the machine, out of the View menu: Now, Epoch, a day,
    month or year back and forward, run and stop, Reset Spiral Pointers, Step Calendar Ring.
  - **The Settings panel in two tabs,** View and Mechanism (the reconstruction options, unchanged).
  - Each a command, on the command line and the control channel too; to settle in its proposal:
    the `colors` command's name and what becomes of `evidence on|off` and `--evidence`.
  - With it, two small fixes:
    - The Callippic pointer (2026-12-08, step 21's outside review): `BackDialPointers.swift`
      draws it `.paleBronze`, where the front's hypothetical pointers (true Sun, Dragon Hand,
      lunar-day) are `.darkPaleBronze`. Make it `.darkPaleBronze`, and show the owner the changed
      `back-quarter-year` reference image before re-approving it.
    - The dome in every list of plates (2026-12-10, docs tidy and an outside review):
      `Plate.earthDome` (`dome`) works, but `scripts/control.sh`'s help, `README.md`'s View
      bullet and `docs/features/case.md`'s `control.sh` sample line leave it out. Build the
      usage and help lists from `Plate.allCases`, as `Plate.names` already is.
- **56 — Credit and disclosure on exports** (owner, 2026-12-09; before v1.0, owner, 2026-12-10,
  as step 55's Bronze look shows hypothetical parts unmarked): a credit line under the date caption on `--render` stills and `--video` frames, up to three short lines, all generated from
  data:
  - always "Modern reconstruction (Freeth et al. 2021)", from one constant in Mechanism;
  - "Hypothetical: …" naming, by short group names kept with the evidence entries (planet
    gearing, Dragon Hand, Callippic dial…), the hypothetical parts actually drawn in the export
    after plates, train and `--hypothetical hidden`, decided once per export, not per frame;
  - each option that differs from `ReconstructionOptions.standard` with its source tag ("with
    354-day calendar ring [BTDR2020]"), plus re-anchoring.

  Its own switch `--credit on|off` (on), separate from `--caption`, a checkbox in the Export
  Video sheet and an option of the `video` command. Each line about 60 characters at most, then
  "+N more". Not shown in the window (the evidence view does that). The full record in the file's
  metadata: PNG text chunks and MP4 metadata items (AVFoundation): app version, commit (written
  in by `make-app.sh`/`make-release.sh`; a plain `swift build` records "commit: unknown", owner
  agreed), every setting in its command-line form, the date or range, and the full uncut text.
  Tests: text built from evidence data and options; the hypothetical line exactly when a
  hypothetical part is drawn (default on; off with `--hypothetical hidden`; off for `--train
  metonic`; on for `--train callippic`); every non-default option named with its tag (a test over
  all options); metadata round-trips for a still and a short video.

  It covers the other picture outputs too, pictures only (owner, 2026-12-09): `--layout` SVG
  drawings (back, front, one train) get the credit as a small text line in a corner, its
  "Hypothetical" line from what the drawing shows (the Callippic dial on the back, the planet
  trains), plus the full record in an SVG `<metadata>` element; the control channel's `capture`
  gets the same line and PNG text chunks as `--render`. `--credit off` turns it off for all of
  them. The text outputs (`--readout`, `--glyphs`, `--connections`, `--train` text) stay plain,
  with no header (owner decided). Tests as for stills, plus: each picture output carries the
  credit by default and drops it with `--credit off`. With it, the About panel (`AboutPanel`)
  credits what `ASSETS.md` credits and it doesn't yet: IJ2019's (CC BY 4.0) and IAM2016's (CC
  BY-NC 4.0) translations, which the Lettering setting shows (2026-12-10, seen in v0.5's
  `--version`), and George Douros's Aegean font, public domain, so not required, but the panel
  credits the CC0 studio light (2026-12-10, an outside review).
- **57 — M1 and M2 Macs** (owner, 2026-12-10, reversing that morning's "not now" once the fix
  turned out small): the studio light converted to 16-bit floats on the GPU at launch, so no
  32-bit float filtering is needed and `StudioEnvironment`'s M3-only guard goes; the same
  16-bit image step 62 plans for the web. To settle in its proposal: whether the lamps' brightness
  survives half floats (measure the image's brightest pixels; else sample it by hand from the
  32-bit copy). Checked here by forcing the 16-bit path on an M3-or-later Mac against the
  reference pictures, then on M1 and M2 Macs by testers the owner knows, with a signed build
  before v1.0. Then the README, `releases.md` and `CLAUDE.md` say Apple silicon again.
- **A light session before step 58** (owner, 2026-12-10), `/light-step`, not a numbered step:
  what's left in `docs/tweaks.md` and `docs/bugs.md` marked "Planned: the light session before
  step 58" (US spellings, small hardening, the idle window's redrawing, the two label-ordering
  bugs, lighter docs), and building the English and covers' lettering only when first shown
  (an outside review, 2026-12-10; recommended, owner OK'd, 2026-12-12): `MechanismScene.init`
  builds and uploads every inscription in both languages, about 2 s in all (`--render` takes
  about 2.4 s); building the English and the covers' letters when first shown makes launch and
  `--render` faster, at the cost of a pause when first switched on. The GPU-error flake stays a watched bug, not
  reproduced.
- **58 — Batch-end checks and v1.0:** a full docs audit, a fresh-eyes review, and the downloaded
  app checked on a Mac that never built it; tag `v1.0`, the first public release. Two rules for
  the web version first (owner, 2026-12-10), with the architecture table's change in `CLAUDE.md`:
  - `ArchitectureTests` fails when Mechanism, ModernSky or Geometry uses an Apple-only framework
    (Foundation is fine). Today's uses are named exceptions, so the test passes: Core Text and
    Core Graphics in `LetteringShape` and `DrawnLetter`, and `simd` in seven Geometry files.
    Step 60 empties the list.
  - A `CLAUDE.md` rule for the Renderer: only Metal features WebGPU also has (no tile shaders or
    imageblocks, memoryless targets, programmable blending, mesh shaders, MetalFX or MPS).
  - Also from the outside review (2026-12-10): `ArchitectureTests` lists the frameworks Renderer
    may import (today any but AppKit, SwiftUI and AVFoundation pass), and catches `Date.init()`,
    `NSDate` and `autoupdatingCurrent` as clock reads; `CFBundleVersion` counts up per release
    instead of always 1 (`scripts/make-app.sh`).

### Batch 8 (v1.1) — The web version

Decided (owner, 2026-12-10): a web version of the same mechanism, in this repo (a `Web/` folder
and a small Swift module exposing Mechanism and Geometry to JavaScript), not a branch or a second
repo. The Mac app stays the main product and stays dependency-free, C libraries included; the web
side uses no JavaScript libraries either. Six steps before its checks, past the 3–5 rule: when
the batch is written out, it splits in two or a step moves.
The first release is a viewer; the batch ends with the web version doing everything the Mac app
does except video, before Real light starts. From then on a step is done when it works in both,
and every merge builds and tests both. A Linux-only GitHub Actions check builds the web side on
every push and publishes it to GitHub Pages on each merge to `main`; the Mac side keeps no CI.
Outlines; the batch's proposal settles the details. Its proposal also asks (recommended,
owner OK'd, 2026-12-12) whether front and back side by side is wanted, now that step 55's
views are in use (`docs/ideas.md`).

- **59 — Toolchain test:** the open-source Swift toolchain through swiftly with the Swift SDK for
  WebAssembly (with Foundation, not Embedded Swift), versions matching Xcode's Swift and pinned in
  `docs/howto.md`. Mechanism built to WebAssembly, `--readout`'s readings shown in a browser and
  compared with the Mac app's. The download's size measured. If it fails, stop and report: the
  rest of the batch depends on it.
- **60 — Portable Geometry:** our own TrueType reader in Geometry for the bundled Aegean font
  (cmap, loca/glyf with composite glyphs, hmtx, head, OS/2 cap height), replacing Core Text and
  Core Graphics; the fallback-font rescaling in `LetteringShape` removed (Aegean has every
  letter). Small helpers on the standard library's SIMD types in place of Apple's `simd`. Under
  the lock (step 53) the letters' outlines, sizes and places don't change: the design-lock test
  passes with the manifest unchanged, and a letter that moves is a bug in the reader, not a
  re-approval. A reference picture that differs only by rounding is shown to the owner before
  it is re-approved. Step 58's exception list emptied.
- **61 — The core in the browser:** an exports file (`@_expose(wasm)`) passing meshes and readings
  as plain number arrays, and our own small WASI shim in JavaScript (no JavaScriptKit).
  The front dial's depth stack and `q1Spin` (`FrontDial.swift`, `BackDialPointers.swift`, about
  100 lines of chosen depths in the App) move to Mechanism or Geometry first, so the web side
  doesn't copy them (outside review, 2026-12-10); a move only, every depth the same, so the
  design-lock test passes with the manifest unchanged.
- **62 — The renderer in WebGPU:** our Metal renderer ported by hand to WGSL (not Three.js), so
  both look the same: checked against the Mac reference pictures within a stated tolerance, as
  two GPUs never match pixel for pixel. Our own mipmap pass, the studio image at 16-bit float,
  4× multisampling; a clear message where the browser has no WebGPU (no WebGL fallback).
  The uniform structs are written by hand in Swift and Metal (`FrameRenderer.swift`,
  `MeshShading.h`, `Shaders.metal`, `Environment.metal`) and WGSL would make a third copy: a
  test of their field offsets and sizes comes with it (outside review, 2026-12-10).
- **63 — The viewer, published:** the mechanism with the date field, the crank, Front, Back and
  Side, orbit, zoom and pan, in HTML matching the Mac app's bar. The Linux CI and GitHub Pages
  publishing set up, and `CLAUDE.md`'s "No CI" rule rewritten to match.
- **64 — Catching up:** the Settings panel, the views (plates, evidence, one train,
  exploded, cutaway, labels) and the rest of the commands, split into steps when proposed (the
  steps after it renumbered then). Video
  stays Mac-only (`docs/ideas.md`).
- **65 — Batch-end checks and v1.1:** the two tracks written into `CLAUDE.md`'s project
  sections and `docs/howto.md` (not into `/next-step`, which comes from the template).

### Batch 9 (v1.2) — Explained

Right after the web version, so the public site explains its dials from early on (owner,
2026-12-10). Its proposal also asks (recommended, owner OK'd, 2026-12-12) about two parked
ideas: screen callouts, and reading a cover on its own (`docs/ideas.md`).

- **66 — Guide mode:** a spotlight and cards (owner, 2026-12-08, replacing "each dial region
  tinted its own color"): a side panel lists one card per dial, front (calendar ring, zodiac, Sun
  and Date pointer, Moon, planets, Parapegma) and back (Metonic, Saros, Games, Callippic marked
  hypothetical, Exeligmos), plus General help. Picking a card spotlights its dial (its parts in
  their own colors, the rest dimmed), turns the view to its side, and shows a short plain
  paragraph with the dial's live reading from `--readout`. The spotlight builds on step 17's
  train selection rather than doing it again. The cards' text is data: one Markdown file the app
  loads, readable on GitHub. Commands `guide <dial>|off` (the reply gives the card) and
  `--guide <dial>` for `--render` and `--video`. Clicking a part to open a card: not wanted
  (owner, 2026-12-08). A proposal was agreed on 2026-12-08 but no code was kept; its "Is there a
  better way?" check is done. Modeled on Skoulatos & Brandl's digital model, the help menus the
  owner liked in [BRU2020 Figs. 12–13, PDF p.10]; its sidebar "Structure of the Antikythera
  Mechanism" (PDF p.17) is a plain outline of the dials, a base for the cards' wording. Tone
  model: one short plain paragraph per dial, and a history timeline that could become an "about"
  card, as in [AUTH2019], whose wording is copyrighted: a model, not a source. The education
  outline can feed the cards' wording.
  Owner asked (2026-12-10), not yet agreed: the readout following the index letters, as the
  machine was read: the Saros glyph under the pointer to its Back Plate Inscription paragraph,
  the zodiac letter by the Sun to its Parapegma line, a planet near a synodic mark to the Front
  Cover's text, live as the date moves, the lookup in Mechanism. To settle: summaries in our own
  words (the editions' translations are copyrighted), and how a mostly restored line shows
  that only some of its letters survive.
- **67 — Gear-train schematic:** every train from b1 to each output as a flat diagram, as in Lin
  & Yan's models [BRU2020 Fig. 14], from the same tooth counts as the model, in a panel and as an SVG from the command line. Builds on step
  18's single-train layout and step 17's text rather than doing them again.
- **68 — See-through parts** (owner asked, 2026-12-08; planned, owner, 2026-12-10): the renderer drawing
  parts translucent, so a spotlit dial (step 66) or one train shows with the rest ghosted round
  it, and the exploded and cutaway views can keep their context. See-through materials drawn
  after the solid ones; weighted blended order-independent transparency (McGuire & Bavoil 2013)
  where they overlap; the coverage kept in alpha for smooth edges kept apart from a part's own
  see-through amount. On both versions. Estimated at about one session. The ray tracer (not
  scheduled) would need its own.
- **69 — Batch-end checks and v1.2.**

### Batch 10 (v1.3) — Real light

Without ray tracing, so the Mac and web versions light the same (owner, 2026-12-10): WebGPU has
no hardware ray tracing, and Lepine's ray tracer moved to "Not scheduled" as a possible Mac-only
extra. Materials stay the renderer's color, metallic and roughness values, which both renderers
share. Each step built on both versions. Five steps before its checks (six until b1's finer details moved to batch 6, now step 36).

- **70 — Materials research:** what the parts were made of and how, added to
  `docs/research.md` with source tags: the alloy (to check: Price 1974, a simple tin bronze,
  cold-worked; Voulgaris et al. 2018, three alloys of copper, tin and lead, and which parts of
  Fragment A differ), how plates and teeth were worked, the case's wood. The papers named here
  come from a planning chat and are checked before anything relies on them.
- **71 — Lighting:** ambient occlusion with specular occlusion; a key light found from the
  studio image, with a soft shadow map (then `darkBronze`, which exists only because nothing
  casts shadows, reconsidered); a reflection capture from the mechanism's center, so bronze
  reflects bronze; many shifted frames combined for `--render` and video. Checked with it: gears
  lying face to face told apart (step 34, 2026-12-11; recommended, owner OK'd, 2026-12-12): with
  every gear but b1 solid and the same bronze, a gear on top of a larger one shows only by its
  edge from straight behind; the contact shadows and ambient occlusion should mark that edge.
- **72 — Materials:** the bronze's color from published optical constants for step 70's alloy, not
  chosen by eye; finishes drawn by the shaders from how each part was made (plates hammered then
  scraped, teeth filed, oiled wood grain, lapis's gold veins, turquoise's matrix), in coordinates
  that turn with the part; no lathe marks, as the evidence is cold-worked sheet and hand-cut
  teeth; small per-part variation seeded from the part's name, stable for tests. No image files.
- **73 — Age as a setting:** new (the default) and used: slight darkening in recesses and wear on
  edges, as a working instrument would have. Not "as found" (owner, 2026-12-06, confirmed
  2026-12-10: `docs/ideas.md`, "Not wanted").
- **74 — The fragments' scans in place** (owner's idea, 2026-12-06)**,** last so they are fitted
  to the final model and lit as it is: the real fragments' scans (A, B, C, G-1, CC BY 4.0
  [NYU-FRAG], the only four scanned openly) superimposed where they belong, semi-transparent,
  each fitted to its gears. The scans are fitted to the locked model, never the model to the
  scans: where a scan disagrees with a drawn part, the difference is recorded as a known limit
  on the part's feature page, unless the owner dates it a blatant error (step 53).
- **75 — Batch-end checks and v1.3.**

### Batch 11 (v1.4) — Film

Video files are Mac only: the web version gets none unless asked (owner, 2026-12-10;
`docs/ideas.md`). The timeline and the guided tour run in both versions; the tour is here, not
in Explained, as it is built on step 76 (owner, 2026-12-10).

- **76 — A keyframed camera and date timeline** for videos, like Foldscape's timeline (today's
  videos have a fixed or orbiting camera).
- **77 — The guided tour:** on step 76's timeline, the camera moving to each of step 66's
  spotlit dials and the date run to show it working, also written as a movie (owner,
  2026-12-08).
- **78 — Batch-end checks and v1.4.**

### Batch 12 (v1.5) — The real sky

- **79 — True-sky overlay** (owner's request, 2026-12-06; owner, 2026-12-10: wanted): ghost
  markers on the front rings for where the Sun, Moon and planets really were, beside the
  machine's pointers, labelled modern, and optionally the real eclipses beside the Saros glyphs,
  so the machine's errors show as it runs. `ModernSky` only, which Mechanism may not import. From `ModernSky`'s formulas
  (Standish's planets, good to under 0.3° over 3000 BC to AD 3000 [S1992]) plus the Sun's and
  Moon's main periodic terms [M1998 ch.25, ch.47], not VSOP87 or ELP: the machine's errors are
  whole degrees. Before about 500 BC the uncertainty in Earth's rotation (ΔT) blurs the Moon by
  a fraction of a degree. On both versions.
  With it, the machine's error in numbers (owner, 2026-12-10): each body's signed difference,
  machine minus sky, in degrees ("Sun +0.6°, Moon −1.9°"), labeled modern, beside the markers
  and on the command line (`--readout` with the overlay's option); none outside 3000 BC–AD 3000,
  as with Re-anchor (`Anchoring`). Tested within the error bands the sky tests already use.
- **80 — Eclipse glyph times by the ZigZag Model** [F2014; F2014-SI, in hand], tested to about
  2.5 h rms. Under the design lock the hours go in the
  readout and labels; drawing them on the glyphs changes locked markings, so it needs the
  owner's OK at this step's proposal.
- **81 — Modern aids for the viewer's location** (owner, 2026-12-07); needs 79 (visibility) and
  80 (glyph hours). A city-level location, typed in or from macOS Location Services, never stored
  in the repository (it is public). It drives clearly labelled modern aids, not the machine: the
  gearing computes geocentric directions, so no dial or pointer changes with place. Dates and
  times in the local time zone (cheap); the glyph hours for the viewer's longitude (modest);
  which predicted lunar eclipses were visible there, the Moon above the horizon (needs more of
  `ModernSky`); the Parapegma's star dates for the viewer's latitude. Solar eclipse visibility
  isn't worth it (narrow tracks; only 210–149 BC is committed). Not taken: making the machine
  itself "work for" a place; its calendar and games are Greek customs, and recomputing them
  would make it a modern planetarium.
- **82 — Batch-end checks and v1.5.**

### Not scheduled

- Ray tracing from Lepine, as a Mac-only extra (owner, 2026-12-10: moved out of Real light, since
  WebGPU has none): bronze reflecting bronze, the stones' sparkle; it would honor the cutaway
  defined in step 19b.
- The education piece: writing, not the app.
- Switchable reconstructions and the uneven zodiac: not wanted, as they add parts and markings
  to the locked design (owner, 2026-12-12).

## Finished steps

One line each; the feature page has the detail, the merge commit the record.

| Step | What it built |
|---|---|
| 0 | The project set up from the template: architecture, test script, research brief, asset sources |
| 1 | b1 turning with the date in a window; `--render`, `--readout`, the control channel; calendar dates ([main-drive-wheel.md](features/main-drive-wheel.md), [dates-and-time.md](features/dates-and-time.md)) |
| 2a | The back trains as exact fractions and the epoch check, FM1 at 13:21 UT ([back-gearing.md](features/back-gearing.md)) |
| 2b | The Moon's pin-and-slot, longitude and phase; every back dial read by name ([moon.md](features/moon.md)) |
| 3a | The back face's layout and its `--layout` drawing ([layout.md](features/layout.md)) |
| 3b | The front face's layout: rings, zodiac, b1 against it, pillars, Strap and plates ([layout.md](features/layout.md)) |
| 4a | The fixed back gears in 3D, meshing at every date; the plates shown or hidden ([back-gearing-3d.md](features/back-gearing-3d.md)) |
| 4b | The Moon's uneven train in 3D: k1 and k2 riding on e3 ([back-gearing-3d.md](features/back-gearing-3d.md)) |
| 5a | Eclipse glyphs by the Eclipse Year Model, checked against F2014 and NASA's canon ([eclipse-glyphs.md](features/eclipse-glyphs.md)) |
| 5b | The back dials in 3D: the spirals' slot, the small dials, the five pointers ([back-dials-3d.md](features/back-dials-3d.md)) |
| 5c | The glyphs engraved in Greek letters; the spiral pointers' manual reset, the first reconstruction option ([pointer-reset.md](features/pointer-reset.md)) |
| 6a | The mean and true Sun, the calendar ring's leap step, the Moon phase setting; checked against JPL ([sun-and-calendar.md](features/sun-and-calendar.md)) |
| 6b | The front dial in 3D: zodiac, calendar ring and holes, Sun and Moon pointers, phase sphere ([front-dial.md](features/front-dial.md)) |
| 6c | Budiselic et al.'s 354-day lunar ring as a switch ([lunar-ring.md](features/lunar-ring.md)) |
| 7a | The five planets and the Dragon Hand as numbers; checked against JPL ([planets.md](features/planets.md)) |
| 7b | The planet rings, stones, Dragon Hand and eclipse-limit triangles in 3D ([planets.md](features/planets.md)) |
| 7c | The gearing from b1 to the Strap in 3D: Mercury, Venus, the Dragon Hand, b0 and q1 ([front-gearing.md](features/front-gearing.md)) |
| 7d | The Circular Plate, the true Sun's gearing and the nested output tubes ([circular-plate.md](features/circular-plate.md)) |
| 7e | Mars's, Jupiter's and Saturn's gearing in 3D ([circular-plate.md](features/circular-plate.md)) |
| 8a | The control bar: date field, stepping, Now, running at a speed ([window-and-commands.md](features/window-and-commands.md)) |
| 8b | The Settings panel with every reconstruction option ([window-and-commands.md](features/window-and-commands.md)) |
| 8c | The crank a1, its knob on the control bar, the Side view ([crank.md](features/crank.md)) |
| 8d | Re-anchor, from the new `ModernSky` module; checked against JPL for AD 1950–2004 ([re-anchor.md](features/re-anchor.md)) |
| 8e | Every part held: ring discs, posts, brackets and rivets, in the hypothetical color ([front-dial.md](features/front-dial.md)) |
| 9a | Video from the command line, File → Export Video and the `video` command ([video.md](features/video.md)) |
| 9b | Batch-end checks for Part 1; dates refused after AD 999,999; tagged `v0.1` |
| 10 | Cleanup: re-anchored glyph dates worked out in `EclipseGlyphs`; no change on screen |
| 11 | The evidence view: every part classed and tinted; hypothetical parts hidden on request ([evidence-view.md](features/evidence-view.md)) |
| 12 | Settings remembered between launches; Restore Defaults ([window-and-commands.md](features/window-and-commands.md)) |
| 13 | The release pipeline: icon, About, signing, notarizing, a draft GitHub release ([releases.md](features/releases.md)) |
| 14 | Batch-end checks; the README for strangers; `CHANGELOG.md`; `v0.2` released |
| 15 | The connection audit: what drives and holds every part, `--connections` ([connections.md](features/connections.md)) |
| 16a | The phase device held and meshed; the lunar-day pointer's hub on its tube ([front-gearing.md](features/front-gearing.md)) |
| 16b | The fixings on b1's spokes: Venus's bracket, Mercury's pipe, b1's disk and rivets ([front-gearing.md](features/front-gearing.md)) |
| 17 | One train at a time, in the window and on the command line ([one-train.md](features/one-train.md)) |
| 18 | One train drawn flat by `--layout --train` ([layout.md](features/layout.md)) |
| 19a | The exploded view ([exploded-view.md](features/exploded-view.md)) |
| 19b | The cutaway view ([cutaway-view.md](features/cutaway-view.md)) |
| 20a | The papers' names for every part ([connections.md](features/connections.md)) |
| 20b | Gear labels round each gear's rim ([labels.md](features/labels.md)) |
| 20c | Labels on plates and brackets ([labels.md](features/labels.md)) |
| Pan | Shift-drag or right-drag pans the view ([window-and-commands.md](features/window-and-commands.md)) |
| 21 | Batch-end checks; the control socket out of `/tmp`; `v0.3` released |
| 21b | The planet rings checked against JPL away from the calibration date ([planets.md](features/planets.md)) |
| 22 | The frame: the Main Plate, b1's brackets and spacers, the arbors' bearings ([frame.md](features/frame.md)) |
| Cleanup | `/simplify` over all of `Sources/`, outputs checked byte-identical |
| 23a | The wooden case holding the plates ([case.md](features/case.md)) |
| 23b | The Back Cover and the 2021 Front Cover ([case.md](features/case.md)) |
| 24 | Batch-end checks; the case's bottom fixed; `v0.4` released |
| 25a | The back dials' inscriptions: month names, years, Games, Exeligmos hours ([back-dials-3d.md](features/back-dials-3d.md)) |
| 25b | The Back Plate Inscription ([back-plate-inscription.md](features/back-plate-inscription.md)) |
| 25c | The Back Cover Inscription ([back-cover-inscription.md](features/back-cover-inscription.md)) |
| 26a | The Parapegma and the zodiac's index letters ([parapegma.md](features/parapegma.md)) |
| 26b | The Front Cover Inscription ([front-cover-inscription.md](features/front-cover-inscription.md)) |
| 26c | The display rings' markings and the Earth's dome ([ring-markings.md](features/ring-markings.md)) |
| 27a | The back inscriptions placed from the papers' figures ([back-plate-inscription.md](features/back-plate-inscription.md)) |
| 27b | The front inscriptions placed from the papers' figures ([parapegma.md](features/parapegma.md), [front-cover-inscription.md](features/front-cover-inscription.md)) |
| 27c | Every engraved letter in the Aegean font; the hooked alpha, the 6 and the thetas ([lettering.md](features/lettering.md)) |
| 27d | The Back Plate Inscription's ordinary lines as IJ2019 reads them ([back-plate-inscription.md](features/back-plate-inscription.md)) |
| 27e | The evidence view for the inscriptions: restored letters in blue ([evidence-view.md](features/evidence-view.md)) |
| 27f | The evidence view for the dials' markings: the letters, strokes and holes that survive told apart from the reconstructed rest ([evidence-view.md](features/evidence-view.md)) |
| 27g | The Back Plate Inscription re-set: each block at the line spacing of Iversen's drawing, line 0 in its room, bars just over their letters, line 29 without `·ΛΞ` ([back-plate-inscription.md](features/back-plate-inscription.md)) |
| 27h | Greek or English lettering: the dials' words in English as the edition translates them, a setting ([english-lettering.md](features/english-lettering.md)) |
| 27i | The Back Plate Inscription in English: IJ2019's translation line by line, restored letters blue with the tint, index rows Greek ([back-plate-inscription.md](features/back-plate-inscription.md)) |
| 27j | The Back Cover, Front Cover and Parapegma in English: IAM2016's translation line by line in its own CC BY-NC file, untranslated lines and index letters Greek, three misprints corrected, the Parapegma's names by meaning ([english-lettering.md](features/english-lettering.md)) |
| 27k | Batch-end checks; cell 226's month as the edition breaks it; `v0.5` released |
| 28 | q1 and b0 at q1's measured 5.3 mm; open planet rings on arms; the Moon's central disc; the dome over q1 and the Front Cover 2 mm out ([front-dial.md](features/front-dial.md)) |
| 29 | Front markings: the zodiac scale the right way out (strokes from the cutout, index letters outside them, names beyond); no editorial bars on the Front Cover; Parapegma col. ii x+8's blank ([parapegma.md](features/parapegma.md), [front-dial.md](features/front-dial.md), [front-cover-inscription.md](features/front-cover-inscription.md)) |
| 30 | The open numbers settled, no code: the central arbor 2.1 mm in radius; the Moon cylinder at Wright's 60 mm; the moulding standing 38.3 mm; the 2021 layers partly known; and, on Fragment A's CT, axes e, c, d and f found on the wrong side or off, for step 31 ([research.md](research.md#dimensions-and-rendering-references)) |
| 31 | The back axes where Fragment A's CT has them: e right of b seen from the front, c at 193°, d beyond it, f following e, each within 3 mm of its place on the CT and held there by a test; f1 at the 2006 table's 13.6 / 14.6 mm; f's bearing kept in the back plate ([layout.md](features/layout.md), [frame.md](features/frame.md)) |
| 32 | Shafts and tubes at their sizes: one central arbor 4.2 mm across from b3 to the Moon pointer, b1 and b2 turning on the fixed tube round it; every tube and Mercury's pipe hollow, the inner four with 0.35 mm walls to pass Venus's idler; holes in the gears on the central axis; Spoke B's and C's holes 6.6 and 4.3 mm across with arbors to fit ([front-gearing.md](features/front-gearing.md), [main-drive-wheel.md](features/main-drive-wheel.md), [frame.md](features/frame.md)) |
| 33 | The back layers at the fragment's depths: each back gear at its own depth from Fragment A's CT, fitted to the published thicknesses, faces 0.02 mm apart, gears that are apart in plan sharing depth; the Main Plate 5.4 mm and the back plate 16.9 mm behind b1's middle (22.95 before; 16.2 ± 0.4 on the CT), the case 6 mm shallower; e3 and e4 one piece, k2 held by a bridge on a lug on e4's rim; b1's spacers in one ring and its brackets where the CT has them ([back-gearing-3d.md](features/back-gearing-3d.md), [frame.md](features/frame.md)) |
| 34 | The back gears as found: every gear but b1 a solid disc (the four chosen spokes of step 4a gone), e3 checked whole on Fragment A's CT; e4 a ring with its inner edge from the CT, 41.4 mm from e, about 8 mm of rim; f1 at Table S8's size with its two radii swapped (tips 13.6 mm, roots 12.9, pitch 13.2), arbor f 0.9 mm nearer e ([back-gearing-3d.md](features/back-gearing-3d.md), [layout.md](features/layout.md)) |
| 35 | The spiral pointers' cap and bracket [ASCE2014 §2.1, Figs. 4–5]: each spiral pointer's shaft ends in a 3.3 mm square tip carrying a stepped head cap, its disc cut to two flats with the four cavities found on the CT; a two-sided bracket round the cap, the bar sliding through its upper holes and a 1.5 mm square pin through its lower ones and the disc; the bar's tip turned down to the plate with the arrow pin above the guiding pin. Sizes not dimensioned in the paper measured on its section drawing. The bars stand 5.6 mm behind the plate, the Back Cover 9.1 mm (5.4 before), following the brackets' tops; all three small pointers' hubs 5.4 mm across [FJ2012 §2.8] ([back-dials-3d.md](features/back-dials-3d.md), [case.md](features/case.md)) |
| 36 | b1 and Fragment D in finer detail: Spoke D's block tapered 5.5 to 5.0 mm with its 1.4 mm hole [F2021-SI Fig. S12d]; every pillar's end pierced 1 mm with its retaining pin [F2021-SI §5.2; FJ2012 §2.7]; Fragment D's arbor square in the disk and r1 and round beyond, 3.6 and 5.2 mm as measured on Fig. S14, with its cross pin and domed tip ending in a new hole in the Strap [F2021-SI §5.4, §6.2.8]; three rivets joining Venus's disk to r1 [FJ2012 §3.6.2]; "ME" on the D-plate's face against the Strap [F2021-SI §5.5.1]; Spoke C's 18.1 mm bearing ring where it stands out past the spoke [FJ2012 §2.6] ([front-gearing.md](features/front-gearing.md), [main-drive-wheel.md](features/main-drive-wheel.md)) |
| 37 | Back markings corrected: Saros cells 214 and 219 keep their Σ and Η with no index line, F2014's stand-ins "3" and "4" no longer engraved [F2014-SI p.5]; the Saros dial's four fiducial marks inside its innermost turn, the one at 3 o'clock surviving and three presumed [J2020 §2; IAM2016 pp.188–189; IJ2019 Fig. 1]; a test holding the Back Plate Inscription's clearance band to its bars as drawn. The Saros scale's last strip kept, after measuring Iversen's drawing ([back-dials-3d.md](features/back-dials-3d.md), [eclipse-glyphs.md](features/eclipse-glyphs.md), [back-plate-inscription.md](features/back-plate-inscription.md)) |
| 38 | The gearing between b1 and the Strap as the 2021 text has it: r1 over Spoke D and Mercury's 20 over Spoke B [F2021-SI Fig. S21a, Fig. S22 caption], Mercury's 89, 40 and 20 at module 0.51; the nine tubes spaced evenly to 8.8 mm with 0.5 mm walls; Venus's disk on r1 and the D-plate on the Strap, a hair apart [F2021-SI §5.4]; the D-plate round about r1 and narrowing to the idler's lobe [F2021-SI Fig. S14]; the mean Sun's bar forked astride Spoke D's block and pinned through its hole [F2021-SI §6.2.6; F2021 Fig. 5a]; Mercury's two arbors through the Strap [F2021-SI §6.2.8] ([front-gearing.md](features/front-gearing.md), [circular-plate.md](features/circular-plate.md)) |
| 38a | Show or hide single parts, a debugging aid: `parts only\|hide\|all` over the control channel and `--parts` for `--render`, by the names `Connections` gives every drawn part; not in the window's panels, not kept between launches ([single-parts.md](features/single-parts.md)). The D-plate drawn alone: its outline, both holes and its letters seen. |
| 39 | The superior planets' gears at their full size: the layers behind the Circular Plate in the 2021 model's order as Supplementary Video S1 shows it (each pin gear on a hub, nearer the plate than its slot gear; Saturn's pair turned round), Jupiter's pin gear on Spoke B, modules 0.46 to 0.50 where Mars's train had 0.38 and Jupiter's slot and output gears 0.40 ([circular-plate.md](features/circular-plate.md)) |
| 40 | The Moon phase cylinder as Fragment C has it: a drum 60 mm across with a 6.3 mm rim on the central arbor's squared end, the phase sphere in its edge hole 25.2 mm out, the Moon pointer on its rim, q1 and the sphere's arbor between two cheeks inside, the lost spacer on its back; Mercury's ring widened to meet it; the Earth's dome a half sphere on a collar; the Front Cover's moulding 38.3 mm high and moulded as [F2021-SI Fig. S5c] draws it ([moon-cylinder.md](features/moon-cylinder.md), [case.md](features/case.md)). |
| 41 | The Moon phase cylinder's two arrangements: by default the 2021 pictures' look, a rod 3.7 mm across from under the dome to the phase sphere on the drum's face, q1 and b0 3.85 mm higher to drive it; as a setting under Alternative reconstructions (`--moon-cylinder wright`), step 40's cylinder as Wright found it in Fragment C; the same 60 mm drum in both, the rod classed hypothetical ([moon-cylinder.md](features/moon-cylinder.md)) |
| 42 | The front pointers and stones at Fig. 7's sizes: the Moon pointer and the Dragon Hand 68.7 mm out, on the zodiac's degree strokes [FJ2012 §2.8]; the planets' stones 3.6 mm and the opposition stones 1.7 mm; the golden sphere 5 mm in a ring of 16 rays, a part of its own; the Sun's pointer from 35 mm; the Dragon Hand on a disc 36 mm across under the Moon phase cylinder; four arms to a ring ([front-dial.md](features/front-dial.md), [planets.md](features/planets.md)) |
| 43 | Carman & Di Cocco's moon-phase gears drawn: an input gear on the mean Sun's tube, a pin gear and a slot gear on a stepped stud in the Moon phase cylinder, q1 turned round to face the sphere, in both of the cylinder's arrangements; the Moon's train and the connections run through them ([moon.md](features/moon.md), [moon-cylinder.md](features/moon-cylinder.md)) |
| 44 | The case in the exploded view: the walls stay as a sleeve and the plates slide out with the wood that holds them (battens, ledge, rails), the Back Cover's bolts sliding back first; packed gears come apart in the 2008 diagram's rows; an arbor's free end keeps its length and Spoke D's block holds no layers together; every turning part but the crank checked against the case's wood; the two spiral pointers meeting at the slots' end left as a known limit ([exploded-view.md](features/exploded-view.md), [case.md](features/case.md)) |
| 45 | Evidence tags corrected: the crank axle reconstructed (only a1's socket is left [FJ2012 §1.4.1; P1974 p.27]); the fixed tube [FJ2012 §3.5; F2021-SI §6.2.6], the central arbor [W2006 p.328] and k1's pin [FJ2012 Fig. 9] surviving; arbor p and the Callippic dial's arbor hypothetical, and pale; the Parapegma Plates' rivets named apart, only the lower plate's surviving [IAM2016 §3.9]. In the plain look the fixed tube is bronze ([evidence-view.md](features/evidence-view.md)) |
| 46 | Fittings redrawn from Price 1974 and Wright 2005, each measured first on Fragment A's CT: a1 a block 7.0 mm thick with its toothed band 2.1 mm proud [P1974 p.27] and a rectangular socket 6.0 by 9.0 mm (CT), the crank axle 10.8 mm across with its end in the socket; b1's hub 15.5 mm in radius with one large rivet a spoke (CT); the fixed tube 8.7 mm across, squared to 6.0 mm from just behind b1's middle [W2005c p.2; FJ2012 §3; CT], the fixed 51 and 49 on square holes; k2's slot open through its rim, the lost closing piece with its tooth a part of its own, and k1 and k2 on one stepped stud [W2005b p.61] 5.4 and 2.6 mm across (CT); k2's bridge 7 mm wide and 1.0 mm thick (CT); the back arbors e, f, l and m as the CT has them, o at 4 mm [P1974 p.36], the rest 3.3 mm but the two hypothetical ones, still 2.0; the superior planets' studs ending in a pin across [F2021 Fig. 6b] |
| 47 | The surviving fittings with measured sizes: the pillar pins at FJ2012's 1.0 mm, resting on their plates [FJ2012 §4.2]; the small back pointers' 1.0 mm tagged [FJ2012 §2.8]; the block beside k1 on e3's back with its peg, and e4's inner edge at the CT's 40.65 mm, k2 a hair behind it (CT); the bridge over d1, its supports where the CT has them at Price's 11.8 by 32.5 mm [P1974 p.30], its lost top reconstructed. Not drawn, each a known limit: a1 at the CT's 12.0 mm (a loose, tilted part), the CT's lug over k2, the washers, the bridges under the back spirals, the spacer under e3, the blocks under f, g and h, the wedges, b1's h-clips and the square holes (recommended, owner OK'd, 2026-12-12) |
| 48 | The crank's knob: a turned, fluted knob 40 mm across on a neck, pinned to the axle, in a pale wood by default and bronze as a setting (`knob wood|bronze`), designed by the owner as no paper describes one; the published designs and the notes on friction and lubrication collected in research.md (owner, 2026-12-12) |
| 49 | The parts audit: 255 parts read against the reference set, kind by kind ([testing.md](testing.md#the-parts-audit)); sources found for numbers tagged by a render (the zodiac's zero [IAM2016 §3.2, §3.9], the front module [F2021-SI p.37], the plates' 2.0 mm [P1974 p.20]); sizes following a render tagged chosen; the Moon phase cylinder compared with Carman & Di Cocco's CT sizes, twelve chosen for step 50; the case's walls at Price's 6.0 mm and the Main Plate's single CT sheet decided; the chosen numbers sorted; accuracy rescored (recommended, owner OK'd, 2026-12-12) |
| 50 | Sizes from the papers: the front pins 1 mm and the slots their minimum length plus 0.2 mm, the Circular Plate's hole 40 mm [FJ2012 §4.2]; b1's disk 1.1 mm (CT); the walls 6.0 mm [P1974 p.15] and the battens against the Main Plate's edges [W2006 p.324]; the Metonic months 1.2 mm [FJ2012 §1] and Fragment F's lines 2.0 mm [IAM2016 §4.4]; twelve of the Moon phase cylinder's sizes from Carman & Di Cocco's CT times 0.9 [CDC2016 §1]; k2's slot 1.64 mm; the sizes measured on the drawn parts (`PublishedSizesTests`) |
| 51 | The CT checks, no part moved: step 49's list read on Fragment A's CT and published slices ("The CT checks" in research.md); what agrees tested as data (`FragmentACTReadingsTests`); six redraws split off as step 52, the Main Plate's lower end to batch 7 (drawn in a light step, 2026-12-12), six readings that differ from a higher-ranked paper kept by the ranking; the Games dial not in the scan |
| 52 | The CT redraws: Spokes B and D at Price's 17.3 mm; the short pillars at their places on Fragment A's CT, the Strap kept 25.3 mm; b1's brackets with their feet, rivets, uprights and 1.4 mm lips; the spacer under d2 round its own center, open 141°; Fragment D's arbor 4.6 mm round and rivets 11.9 mm out; the spiral pointers' guiding pin 0.75 × 2.2 mm (`CTRedrawsTests`; [frame.md](features/frame.md), [front-gearing.md](features/front-gearing.md), [main-drive-wheel.md](features/main-drive-wheel.md), [back-dials-3d.md](features/back-dials-3d.md)) |

## Batch-end checks

One line per batch: what came back and where it went. The detail is in each batch-end merge.

- **Batch 5 (step 27k, 2026-12-10):** code review of the code since v0.4, 7 points: 5 fixed (the
  month in Metonic cell 226 now has the edition's line breaks, with a test; one engraving width;
  no ligatures; two stale comments), 1 parked (the bar's proportions, `docs/ideas.md`), 1 half
  taken (licence notes on two tests; IJ2019's text stays in place, "Not taken"). Docs read: an
  outside review's 12 points applied, then 4 readers' 19 points: 17 corrected, 1 the shared
  template's wording (under "Workflow changes to upstream" in `state.md`), 1 not taken
  (`connections.md`'s sample without its two header lines); session history removed from 20 pages.
  The check of the corrections found 7 more: 4 fixed, 1 already right, 2 not changed (a prompt in
  `releases.md` not checked against Apple's tool; the v0.5 file name, right since the release). A
  last check of the lead's own later edits found 8: 7 fixed (four lines on the dome, whose height
  and clearance were the 354 ring's, now measured for both; a changelog "Fixes" line for things
  never shipped; a stale tweak; this line), 1 not wrong (`state.md` was 252 lines before the trim). `state.md` 252 → 205 lines: the
  finished batch's steps, already on their feature pages and in the table, cut.
- **Batch 4 (step 24, 2026-12-9):** code review 6 points and one suspicion: 2 fixed, 3 to
  `docs/bugs.md` (now step 44), 2 not taken. Docs read: 48 points, 45 corrected, then 13 more
  from the check of the corrections. Before the checks, the owner found the case 14.5 mm too high
  at the bottom (fixed, `CaseShapeTests`).
- **Batch 3 (step 21, 2026-12-8):** outside review by another AI model, 11 points: 6 fixed with
  tests, 3 decided by the owner (the lunar ring named by the civil calendar; the eccentre stays on
  b1; the planets' sky test became step 21b), 2 parked. Docs read: 30 points, 29 corrected, then 4
  more.
- **Batch 2 (step 14, 2026-12-8):** code review 7 points: 5 fixed with tests, 1 half fixed, 1 to
  `docs/bugs.md` (fixed in step 21). Docs read: 28 points, 26 corrected, then 5 more.
- **Part 1 (step 9b, 2026-12-7):** code review 6 points: 4 fixed with tests, 2 built in step 10.
  Docs read: 24 points, 20 corrected. Part 1's "done when" list audited, every condition held by a
  test or a run.
