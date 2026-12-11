# Build plan

What gets built, in order. Each step ends with something the owner can see or try (or a measured
result), committed. How a finished feature works, how it was checked and why it is built that way
is on its page in `docs/features/`; what a step did is in its merge commit
(`git log --grep "Step 7c"`). Finished steps are in the table at the end.

**Status:** v0.1 to v0.5 released. Next: batch 6, "Fidelity" (from step 28), which ends with
`v0.6`; then batch 7, "Ready for release", which ends with `v1.0`.

## How the batches work (Part 2)

Part 1 (steps 1–9) built a first working version; Part 2 improves it in batches.

- **Batches:** themed batches of 3–5 steps, chosen with the owner from their wishes and
  `docs/ideas.md` (marked "Planned: step N" there) and written here before they're built. After
  a batch, the owner uses the result for a while; then the next batch's outline is re-read with
  them and adjusted. Later batches are outlines: their step numbers may change when written out.
- **Numbering:** whole numbers, counting on from the last finished step; a finished step keeps
  its number. When a planned step splits, or one is added or moved, the plan's unbuilt steps are
  renumbered in order (with every "step N" that points at them) rather than given a letter, and
  the batches likewise (owner, 2026-12-10). Letters (`27k`) belong to steps already built.
- **Tweaks and bugs:** one that belongs to a planned step is marked "Planned: step N" in
  `docs/tweaks.md` or `docs/bugs.md` and named in the step; the rest are done in light sessions
  (`/light-step`): one is planned before v1.0's checks (step 38); a batch's proposal can add one
  before its own.
- **Versions:** each batch ends with batch-end checks (`docs/howto.md`), a tag and a GitHub
  release of the signed, notarized app ([releases.md](features/releases.md)). `v1.0` is the first
  public release: the whole machine, frame, case and inscriptions included (owner, 2026-12-08).
  Part 1 was first tagged `v1.0`, then renamed `v0.1`.
- **Order** (owner, 2026-12-08, revised 2026-12-10): ship early; show how the parts work together;
  finish the machine; then the web version, Explained, Real light, Film and the real sky. Why: the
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

The parts and markings as the papers have them, before the release batch (owner, 2026-12-10:
the release work split in two, as nine steps was past the 3–5 rule). First because the credit line on
exports (step 36) reads the evidence tags that steps 29 and 30 change.

- **28 — q1 at its measured size, and the planet rings opened** (owner, 2026-12-10, from two
  outside reviews). The rings (owner, 2026-12-10, second review's F6): today the seven display
  outputs (date, Saturn, Jupiter, Mars, Sun, Venus, Mercury) are solid discs stacked 0.3 mm apart
  (`FrontDial.swift`, 1.8 mm deep), recorded in `front-dial.md` as our reading of "turned by".
  F2021 says "nested tubes with arms supporting the rings" (abstract) and F2021-SI "annular
  rings" (§6.4.1); its Fig. 6f shows open rings, a see-through center, and arms at staggered
  depths behind. So: open rings with their faces flush, narrow gaps between them, each held from
  behind by arms on its tube; the decision in `front-dial.md` rewritten. That frees only ~1.8 mm:
  the dome's height is set mainly by the Front Cover. q1: drawn with
  its measured outer radius, 5.3 ± 0.2 mm [F2006-SN Notes 3, p.14], not today's chosen 3.19 mm
  (`FrontGearing.bevelPitch`), and b0 grown to mesh it. A first look: the Moon's parts stand
  about 2 mm higher (b0 reaches further below the axle), the Earth's dome about 2 mm higher to
  cover q1 (nearer F2021 Fig. 7's half sphere), so the Front Cover about 4 mm further out
  (`Case.mouldingDepth`, chosen). To settle in its proposal: where the extra depth goes, and
  the reference pictures to re-approve with the owner (`FrontDialStackTests`,
  `CoverClearanceTests`). Rings and q1 are one step because both move the front's depths and
  re-approve the same pictures. With it, the tweak "q1's comment and research.md say its size
  isn't published" (`docs/tweaks.md`).
- **29 — Markings and evidence tags corrected** (owner, 2026-12-10, from an outside review of
  fidelity to F2021; each point checked against the papers):
  - **Zodiac scale turned the right way out:** degree strokes from the zodiac's inner edge
    (66.54 → 69.54 mm), the groove along their outer ends [IAM2016 §3 n.7], the Parapegma index
    letters "outside and immediately clockwise" of their strokes [IAM2016 §3.1] (about 70.3 mm),
    the sign names further out (about 72.3 mm), so a letter mid-sign (Libra's Β, Γ, Δ) misses
    its name. Today it's inverted (`FrontDialLayout.zodiacLines`, `ParapegmaInscription`
    index letters at 72.15 mm between strokes). `indexLettersFitBetweenTheStrokes` is redefined
    for the new layout (a deliberate change, named in the proposal), and `parapegma.md`'s
    decision and "Not checked" rewritten.
  - **Saros "3" and "4" left blank** (owner, 2026-12-10, reopening that morning's "stay digits":
    F2014-SI itself says the real symbols "would not have been at all likely" to look so): the
    glyphs in cells 214 and 219 keep their eclipse marks with no index letter; the readout and
    `--glyphs` still name them. `lettering.md` and `eclipse-glyphs.md` rewritten.
  - **No editorial overbars on the Front Cover** (owner, 2026-12-10): IAM2016 §2.4 p.60 says
    numerals on the bronze are "as a rule" not overstruck, the one exception BCI II.3, whose bar
    over σλ stays. `barsSitOverTheirOwnLetters` changes with it.
  - **The Saros fiducial mark:** the short radial line inside the innermost turn at 3 o'clock,
    one of four presumed at 90° [IAM2016 pp.188–189; J2020 §2], drawn and tagged surviving.
  - **Numbers and text:** f1 at F2006-SN's 13.6 / 14.6 mm (tip average 14.0 ± 0.2, Notes 3
    p.14), not Table S8's, which looks like a typo (its 12.9 repeats e6's), if `e4 ~ f1` still
    meshes; the Exeligmos hub 5.4 mm across, as its own comment cites [FJ2012 §2.8]; the
    one-letter gap in Parapegma col. ii x+8 [IAM2016 p.87]; stale comments in `LetteringShape`
    (the plates were serifed, no lunate sigma) and `LunarRing` (step 7 doesn't draw its gears).
  - **Evidence tags:** the crank axle reconstructed (only a1's socket survives); the Metonic
    pointer's bracket and cap, the r1 arbor (Fragment D, F2021-SI §5.4), the fixed tube
    (F2021-SI §6.2.6) and the k1 pin (FJ2012 Fig. 9) raised; arbor p and the Callippic arbor
    hypothetical; the two Parapegma rivets named apart, only the one at the midpoint of PP2's upper
    edge (Fragment 20) surviving [IAM2016 §3.9]. Unchanged under the "any piece survives" rule: the pillars and
    the Exeligmos pointer. The back scales' dividers are split only if a source lists the
    surviving cells. `evidence-view.md` updated with it.
  - **From `docs/ideas.md`** (owner, 2026-12-10): the inscription bar's proportions guarded by a
    test comparing the drawn bar's top with `BackPlateInscription.barTop`, as this step changes
    the bars; and the Saros scale's last strip narrowed to a width measured on Iversen's drawing
    [IJ2019 Fig. 1], so lines 20 and 22 of the Back Plate Inscription come back within ±15%.
    Both re-approve the same back pictures. If the step is too big at its proposal, it splits
    (the steps after it renumbered).
- **30 — Back hardware as found** (owner, 2026-12-10, same review):
  - **Solid gears:** no spokes but b1's. Today every gear with a root radius of 12 mm or more
    gets four (`SpokeLayout.back`, step 4a's look-through choice), 13 surviving back gears and
    the large front ones among them; no paper gives any other gear spokes. k1's axle, now "on
    e3's first spoke", is re-placed on solid e3.
  - **Hollow tubes:** the nested front tubes and the Mercury pipe drawn as tubes with their
    chosen 0.5 mm walls (`RingShape`), solid only for the Moon's arbor and pins.
  - **The spiral pointers' cap and bracket** [ASCE2014 §2.1, Figs. 3–5]: the shaft ends in a
    stepped cap between the Back Plate and the bar (today it passes through the bar), a
    two-sided bracket round the cap with the bar sliding through its upper holes and a square
    pin through its lower, and the small arrow pin above the guiding pin at the tip. The bar
    moves back to make room; the small pointers keep clear (`CoverClearanceTests`).
  - **e3 and e4 one piece** [J2017 p.219], with k2 held by a bridge pinned to a lug on e3, part
    of which survives [FJ2012 §2.4.3, Fig. 9]; the four "e4 posts" and the cantilevered "k2
    bracket" go. The bridge's sizes stay chosen (unpublished); e5 keeps its clearance from e3.
    `back-gearing-3d.md` and `connections.md` rewritten.
- **31 — The Moon's phase sphere where Fig. 7 has it** (owner, 2026-12-10, noticed in step 28):
  the sphere stands 20 mm out along the Moon pointer (`FrontDialLayout.moonSphereRadiusOut`,
  chosen at step 6b); in [F2021 Fig. 7] it is about 29 mm out, near the Moon disc's edge (a rough
  first measure, 118 pixels against the calendar's 330 for 81 mm). To settle in its proposal: the
  distance measured properly on Fig. 7, and whether the sphere then sits on the disc, in a hole
  through it, or just past its edge. The phase axle lengthens with it; the front pictures are
  re-approved. Before step 32, so Carman & Di Cocco's gears are drawn to the sphere's final place.
- **32 — Carman & Di Cocco's moon-phase gears drawn** (owner, 2026-12-10: their setting exists,
  so v1.0 shouldn't ship it with no gears drawn). With them in the Moon's train, check that `--train moon --moon-phase carman-di-cocco` is titled "(hypothetical)" again: today the
  train ends at the sphere with "nothing drawn turns it" and no hypothetical gear (step 21's
  outside review, parked here).
- **33 — The case in the exploded view** (owner, 2026-12-10: the two case bugs in `docs/bugs.md`,
  from step 24's review): how the case comes apart, decided in the proposal, so the Main Plate no
  longer passes through its battens nor the Back Cover's bolts through the walls, and the test that
  no part passes another extended to the case's parts; and every turning part checked against the
  case's walls, ledge and battens over `CoverClearanceTests`' dates and options.
- **34 — Batch-end checks and v0.6.**

### Batch 7 (v1.0) — Ready for release

What's left before strangers use it (owner, 2026-12-10): clearer views, honest exports, no
half-built setting, every Apple silicon Mac, then the checks and the first public release.

- **35 — The views reworked** (owner, 2026-12-10), after 27h so it groups every view and
  setting there is:
  - **Colors: Bronze, Mark Hypothetical, By Evidence**, one choice replacing Tint by Evidence.
    Bronze is new: every part in bronze, the machine as it might have looked new, with a short
    note in the window's corner while it is on ("Hypothetical parts shown in bronze") and the
    inscriptions' restored letters drawn, as a complete machine had them (owner, 2026-12-10,
    widening that day's "restored letters with the tint only"). Mark Hypothetical, today's look,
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
  - With it, two tweaks (`docs/tweaks.md`): the Callippic pointer in `.darkPaleBronze` like the
    front's hypothetical pointers, and the dome in every list of plates, built from
    `Plate.allCases`.
- **36 — Credit and disclosure on exports** (owner, 2026-12-09; before v1.0, owner, 2026-12-10,
  as step 35's Bronze look shows hypothetical parts unmarked): a credit line under the date caption on `--render` stills and `--video` frames, up to three short lines, all generated from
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
  credit by default and drops it with `--credit off`. With it, two tweaks (`docs/tweaks.md`): the
  About panel credits IJ2019's and IAM2016's translations and the Aegean font.
- **37 — M1 and M2 Macs** (owner, 2026-12-10, reversing that morning's "not now" once the fix
  turned out small): the studio light converted to 16-bit floats on the GPU at launch, so no
  32-bit float filtering is needed and `StudioEnvironment`'s M3-only guard goes; the same
  16-bit image step 42 plans for the web. To settle in its proposal: whether the lamps' brightness
  survives half floats (measure the image's brightest pixels; else sample it by hand from the
  32-bit copy). Checked here by forcing the 16-bit path on an M3-or-later Mac against the
  reference pictures, then on M1 and M2 Macs by testers the owner knows, with a signed build
  before v1.0. Then the README, `releases.md` and `CLAUDE.md` say Apple silicon again.
- **A light session before step 38** (owner, 2026-12-10), `/light-step`, not a numbered step:
  what's left in `docs/tweaks.md` and `docs/bugs.md` marked "Planned: the light session before
  step 38" (US spellings, small hardening, the idle window's redrawing, the two label-ordering
  bugs, the cutaway picture). The GPU-error flake stays a watched bug, not
  reproduced.
- **38 — Batch-end checks and v1.0:** a full docs audit, a fresh-eyes review, and the downloaded
  app checked on a Mac that never built it; tag `v1.0`, the first public release. Two rules for
  the web version first (owner, 2026-12-10), with the architecture table's change in `CLAUDE.md`:
  - `ArchitectureTests` fails when Mechanism, ModernSky or Geometry uses an Apple-only framework
    (Foundation is fine). Today's uses are named exceptions, so the test passes: Core Text and
    Core Graphics in `LetteringShape` and `DrawnLetter`, and `simd` in seven Geometry files.
    Step 40 empties the list.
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
Outlines; the batch's proposal settles the details.

- **39 — Toolchain test:** the open-source Swift toolchain through swiftly with the Swift SDK for
  WebAssembly (with Foundation, not Embedded Swift), versions matching Xcode's Swift and pinned in
  `docs/howto.md`. Mechanism built to WebAssembly, `--readout`'s readings shown in a browser and
  compared with the Mac app's. The download's size measured. If it fails, stop and report: the
  rest of the batch depends on it.
- **40 — Portable Geometry:** our own TrueType reader in Geometry for the bundled Aegean font
  (cmap, loca/glyf with composite glyphs, hmtx, head, OS/2 cap height), replacing Core Text and
  Core Graphics; the fallback-font rescaling in `LetteringShape` removed (Aegean has every
  letter). Small helpers on the standard library's SIMD types in place of Apple's `simd`. Every
  reference picture with letters re-approved with the owner. Step 38's exception list emptied.
- **41 — The core in the browser:** an exports file (`@_expose(wasm)`) passing meshes and readings
  as plain number arrays, and our own small WASI shim in JavaScript (no JavaScriptKit).
  The front dial's depth stack and `q1Spin` (`FrontDial.swift`, `BackDialPointers.swift`, about
  100 lines of chosen depths in the App) move to Mechanism or Geometry first, so the web side
  doesn't copy them (outside review, 2026-12-10).
- **42 — The renderer in WebGPU:** our Metal renderer ported by hand to WGSL (not Three.js), so
  both look the same: checked against the Mac reference pictures within a stated tolerance, as
  two GPUs never match pixel for pixel. Our own mipmap pass, the studio image at 16-bit float,
  4× multisampling; a clear message where the browser has no WebGPU (no WebGL fallback).
  The uniform structs are written by hand in Swift and Metal (`FrameRenderer.swift`,
  `MeshShading.h`, `Shaders.metal`, `Environment.metal`) and WGSL would make a third copy: a
  test of their field offsets and sizes comes with it (outside review, 2026-12-10).
- **43 — The viewer, published:** the mechanism with the date field, the crank, Front, Back and
  Side, orbit, zoom and pan, in HTML matching the Mac app's bar. The Linux CI and GitHub Pages
  publishing set up, and `CLAUDE.md`'s "No CI" rule rewritten to match.
- **44 — Catching up:** the Settings panel, the views (plates, evidence, one train,
  exploded, cutaway, labels) and the rest of the commands, split into steps when proposed (the
  steps after it renumbered then). Video
  stays Mac-only (`docs/ideas.md`).
- **45 — Batch-end checks and v1.1:** the two tracks written into `CLAUDE.md`'s project
  sections and `docs/howto.md` (not into `/next-step`, which comes from the template).

### Batch 9 (v1.2) — Explained

Right after the web version, so the public site explains its dials from early on (owner,
2026-12-10).

- **46 — Guide mode:** a spotlight and cards (owner, 2026-12-08, replacing "each dial region
  tinted its own color"): a side panel lists one card per dial, front (calendar ring, zodiac, Sun
  and Date pointer, Moon, planets, Parapegma) and back (Metonic, Saros, Games, Callippic marked
  hypothetical, Exeligmos), plus General help. Picking a card spotlights its dial (its parts in
  their own colors, the rest dimmed), turns the view to its side, and shows a short plain
  paragraph with the dial's live reading from `--readout`. The spotlight builds on step 17's
  train selection rather than doing it again. The cards' text is data: one Markdown file the app
  loads, readable on GitHub. Commands `guide <dial>|off` (the reply gives the card) and
  `--guide <dial>` for `--render` and `--video`. Clicking a part to open a card: not wanted
  (owner, 2026-12-08). A proposal was agreed on 2026-12-08 but no code was kept; its "Is there a
  better way?" check is done. The education outline can feed the cards' wording.
  Owner asked (2026-12-10), not yet agreed: the readout following the index letters, as the
  machine was read: the Saros glyph under the pointer to its Back Plate Inscription paragraph,
  the zodiac letter by the Sun to its Parapegma line, a planet near a synodic mark to the Front
  Cover's text, live as the date moves, the lookup in Mechanism. To settle: summaries in our own
  words (the editions' translations are copyrighted), and how a mostly restored line shows
  that only some of its letters survive.
- **47 — Gear-train schematic:** every train from b1 to each output as a flat diagram, from the
  same tooth counts as the model, in a panel and as an SVG from the command line. Builds on step
  18's single-train layout and step 17's text rather than doing them again.
- **48 — See-through parts** (owner, 2026-12-10, from `docs/ideas.md`): the renderer drawing
  parts translucent, so a spotlit dial (step 46) or one train shows with the rest ghosted round
  it, and the exploded and cutaway views can keep their context. See-through materials drawn
  after the solid ones; weighted blended order-independent transparency (McGuire & Bavoil 2013)
  where they overlap; the coverage kept in alpha for smooth edges kept apart from a part's own
  see-through amount. On both versions.
- **49 — Batch-end checks and v1.2.**

### Batch 10 (v1.3) — Real light

Without ray tracing, so the Mac and web versions light the same (owner, 2026-12-10): WebGPU has
no hardware ray tracing, and Lepine's ray tracer moved to "Not scheduled" as a possible Mac-only
extra. Materials stay the renderer's color, metallic and roughness values, which both renderers
share. Each step built on both versions. Six steps before its checks, past the 3–5 rule: when the
batch is written out, it splits in two or a step moves.

- **50 — Materials research:** what the parts were made of and how, added to
  `docs/research.md` with source tags: the alloy (to check: Price 1974, a simple tin bronze,
  cold-worked; Voulgaris et al. 2018, three alloys of copper, tin and lead, and which parts of
  Fragment A differ), how plates and teeth were worked, the case's wood. The papers named here
  come from a planning chat and are checked before anything relies on them.
- **51 — Lighting:** ambient occlusion with specular occlusion; a key light found from the
  studio image, with a soft shadow map (then `darkBronze`, which exists only because nothing
  casts shadows, reconsidered); a reflection capture from the mechanism's center, so bronze
  reflects bronze; many shifted frames combined for `--render` and video.
- **52 — Materials:** the bronze's color from published optical constants for step 50's alloy, not
  chosen by eye; finishes drawn by the shaders from how each part was made (plates hammered then
  scraped, teeth filed, oiled wood grain, lapis's gold veins, turquoise's matrix), in coordinates
  that turn with the part; no lathe marks, as the evidence is cold-worked sheet and hand-cut
  teeth; small per-part variation seeded from the part's name, stable for tests. No image files.
- **53 — Age as a setting:** new (the default) and used: slight darkening in recesses and wear on
  edges, as a working instrument would have. Not "as found" (owner, 2026-12-06, confirmed
  2026-12-10: `docs/ideas.md`, "Not wanted").
- **54 — b1 and Fragment D in finer detail** (owner, 2026-12-10: after v1.0, from an outside
  review; `docs/ideas.md` has the list): b1's spoke bearings and holes, Spoke D's tapered block,
  the pillars' retaining-pin holes and r1's stepped arbor at their published sizes, just before
  the scans, as b1 is in Fragment A and a wrong bearing would show against it.
- **55 — The fragments' scans in place,** last so they are fitted to the final model and lit as
  it is.
- **56 — Batch-end checks and v1.3.**

### Batch 11 (v1.4) — Film

Video files are Mac only: the web version gets none unless asked (owner, 2026-12-10;
`docs/ideas.md`). The timeline and the guided tour run in both versions; the tour is here, not
in Explained, as it is built on step 57 (owner, 2026-12-10).

- **57 — A keyframed camera and date timeline** for videos.
- **58 — The guided tour:** on step 57's timeline, the camera moving to each of step 46's
  spotlit dials and the date run to show it working, also written as a movie (owner,
  2026-12-08).
- **59 — Batch-end checks and v1.4.**

### Batch 12 (v1.5) — The real sky

- **60 — True-sky overlay** (owner, 2026-12-10: wanted): ghost markers for where the Sun, Moon and
  planets really were, beside the machine's pointers, labelled modern. From `ModernSky`'s formulas
  (Standish's planets, good to under 0.3° over 3000 BC to AD 3000 [S1992]) plus the Sun's and
  Moon's main periodic terms [M1998 ch.25, ch.47], not VSOP87 or ELP: the machine's errors are
  whole degrees. On both versions.
  With it, the machine's error in numbers (owner, 2026-12-10): each body's signed difference,
  machine minus sky, in degrees ("Sun +0.6°, Moon −1.9°"), labeled modern, beside the markers
  and on the command line (`--readout` with the overlay's option); none outside 3000 BC–AD 3000,
  as with Re-anchor (`Anchoring`). Tested within the error bands the sky tests already use.
- **61 — Eclipse glyph times by the ZigZag Model.**
- **62 — Modern aids for the viewer's location;** needs 60 (visibility) and 61 (glyph hours).
- **63 — The uneven zodiac as a setting.**
- **64 — Batch-end checks and v1.5.**

### Not scheduled

- Ray tracing from Lepine, as a Mac-only extra (owner, 2026-12-10: moved out of Real light, since
  WebGPU has none): bronze reflecting bronze, the stones' sparkle; it would honor the cutaway
  defined in step 19b.
- The education piece: writing, not the app.
- Switchable reconstructions: blocked by data.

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
- **Batch 4 (step 24, 2026-12-09):** code review 6 points and one suspicion: 2 fixed, 3 to
  `docs/bugs.md` (now step 33), 2 not taken. Docs read: 48 points, 45 corrected, then 13 more
  from the check of the corrections. Before the checks, the owner found the case 14.5 mm too high
  at the bottom (fixed, `CaseShapeTests`).
- **Batch 3 (step 21, 2026-12-08):** outside review by another AI model, 11 points: 6 fixed with
  tests, 3 decided by the owner (the lunar ring named by the civil calendar; the eccentre stays on
  b1; the planets' sky test became step 21b), 2 parked. Docs read: 30 points, 29 corrected, then 4
  more.
- **Batch 2 (step 14, 2026-12-08):** code review 7 points: 5 fixed with tests, 1 half fixed, 1 to
  `docs/bugs.md` (fixed in step 21). Docs read: 28 points, 26 corrected, then 5 more.
- **Part 1 (step 9b, 2026-12-07):** code review 6 points: 4 fixed with tests, 2 built in step 10.
  Docs read: 24 points, 20 corrected. Part 1's "done when" list audited, every condition held by a
  test or a run.
