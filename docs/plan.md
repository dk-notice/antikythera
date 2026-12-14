# Build plan

What gets built, in order. Each step ends with something the owner can see or try (or a measured
result), committed. How a finished feature works, which tests guard it and why it is built that way
is on its page in `docs/features/`; what a step did and how it was checked is in its merge commit
(`git log --grep "Step 7c"`). Finished steps are in the table at the end.

**Status:** v0.1 to v0.6 released. Batch 6, "Fidelity", done at step 54 (the design locked at 53; the docs pictures re-made in a light session, 2026-12-13); batch 7, "Ready for release", closed at step 57 (`v0.7`); batch 8, "Materials and light" (`v0.8`), under way from step 58, then batch 9, the release (`v1.0`). The design is locked from step 53 on (owner, 2026-12-12): no later step changes a part's shape, size or place ([design-lock.md](features/design-lock.md)).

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
  (`/light-step`); a batch's proposal can add one before its own (two are planned before step 64).
- **Versions:** each batch ends with batch-end checks (`docs/howto.md`), a tag and a GitHub
  release of the signed, notarized app ([releases.md](features/releases.md)). `v1.0` is the first
  public release: the whole machine, frame, case and inscriptions included (owner, 2026-12-08).
  Part 1 was first tagged `v1.0`, then renamed `v0.1`.
- **Order** (owner, 2026-12-08, revised 2026-12-10 and 2026-12-13): ship early; show how the
  parts work together; finish the machine; lock the design; then materials and light, the
  release, the web version, Explained, the fragments' scans, Film and the real sky (the lock in
  place of a second fidelity batch, so no part moves once the release and the web version
  exist: owner, 2026-12-12; materials and light before the release, so it and the web version
  start from the finished look: owner, 2026-12-13). Why: the
  release pipeline was the riskiest unknown and every batch ships through it; the frame moved
  every depth on the back, so what depends on where parts sit (the scans, the lighting, the
  guide's spotlights) comes after it; guide mode describes dials the inscriptions batch draws; the
  guided tour needs the keyframed camera.

## Batch 5 (v0.5) — Inscriptions

Done: steps 25a–27k (table below), released as `v0.5`. Measured on the papers' figures and drawings only, not
NYU's PTMs, photographs or models: the editors' CT composites are better evidence, and the
readings stay theirs (owner, 2026-12-09).

## Current and later batches

### Batch 6 (v0.6) — Fidelity

Every known difference between the drawn parts and the reference set
([research.md](research.md#the-reference-set-which-source-settles-a-part)), settled top to
bottom, before the release batch (owner, 2026-12-10), down to no blatant errors; the rest stays
as drawn at the lock (step 53). The order builds up, so no step undoes an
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
whole numbers as steps were split, added or dropped (2026-12-10 to 2026-12-12, each by the
owner or recommended and owner OK'd); this file's git history records each renumbering.

Steps 28 to 54 are done (table below); what each found is in its merge commit and on its
feature pages. An outside review of fidelity to F2021 (2026-12-10), each finding checked against
the papers, gave steps 28, 29, 34, 35, 37 and 45.

### Batch 7 (v0.7) — Ready for release

What was left before strangers use it (owner, 2026-12-10): clearer views, honest exports, no
half-built setting, every Apple silicon Mac. Steps 55 to 57 are done (table below), shipped as
the `v0.7` and `v0.7.1` pre-releases. The batch closed there when materials and lighting moved
before the release (owner, 2026-12-13); its checks and `v1.0` became batch 9, and its
batch-end checks fold into batch 8's.

### Batch 8 (v0.8) — Materials and light

Moved before the release and the web version (owner, 2026-12-13), from the "Real light" batch
that came after them, so the first public release and the web version start from the finished
look. Without ray tracing, so the web version can light the same later (owner, 2026-12-10):
WebGPU has no hardware ray tracing, and Lepine's ray tracer stays under "Not scheduled" as a
possible Mac-only extra. Built on the Mac only; step 69 ports it to WebGPU (recommended, owner
OK'd, 2026-12-13). So that the port stays possible, materials stay the renderer's color,
metallic and roughness values, and the Renderer uses only Metal features WebGPU also has (a
`CLAUDE.md` rule since step 59, "Architecture"). Each step times its GPU cost on the M4 Max and
estimates an M1's, as no M1 is at hand (shadows and ambient occlusion cost GPU time); View →
Ambient Occlusion and View → Shadows are the fallbacks on a slow Mac. Under the
design lock: materials and lighting change, no part's shape, size or place
([design-lock.md](features/design-lock.md)). Six steps before its checks.

- **A light session before step 58** (owner, 2026-12-10), `/light-step`, not a numbered step:
  what's left in `docs/tweaks.md` and `docs/bugs.md` marked "Planned: the light session before
  step 58" (US spellings, small hardening, the idle window's redrawing, the two label-ordering
  bugs, lighter docs). Split in two (recommended, owner OK'd, 2026-12-13): the first, done
  2026-12-13, fixed the two label-ordering bugs, the idle window's redrawing and built the
  lettering when first shown; the second, done 2026-12-13, did the US spellings, the small
  hardening and the lighter docs (recommended, owner OK'd, 2026-12-13). The GPU-error flake
  stays a watched bug, not reproduced.
- **Two light sessions before step 64**, from an outside review by another AI model (Gemini,
  of commit ca73a00, checked against the code 2026-12-13; scheduled so, recommended, owner OK'd,
  2026-12-13), each `/light-step`, not a numbered step, doing the entries marked for it in
  `docs/bugs.md` and `docs/tweaks.md`, first so step 64's pictures are made once:
  - **Renderer fixes**, done 2026-12-13: the specular occlusion clamped at 45°, the WebGPU
    features the Renderer used against its rule, the shadow maps kept after Shadows is off,
    GPU errors in the window unreported, the crown gears' flank normals. The occlusion pattern
    shared by every pass was measured and left as it is: the blur already removes it
    (recommended, owner OK'd, 2026-12-13; [lighting.md](features/lighting.md)).
  - **Hardening**, done 2026-12-13: the About panel's credit and license line (P. Iversen; MIT
    with the translations' licenses as exceptions, recommended, owner OK'd, 2026-12-13), the
    control channel's partial lines, slow clients and socket mode, `video cancel`, a video path
    with spaces and `control.sh`'s exit code, Mark Hypothetical kept enabled with hypothetical
    parts hidden (recommended, owner OK'd, 2026-12-13), the lunar ring's "(repeated)" label,
    inscription comments and Back Cover II line 14's unread trace.
- **64 — Batch-end checks and v0.8**, a pre-release, covering batch 7 too; the docs pictures
  re-made in the new materials, the README's download advice and settings lists, and stale
  doc lines (`docs/tweaks.md`).

### Batch 9 (v1.0) — Release

- **65 — Batch-end checks and v1.0:** a full docs audit, a fresh-eyes review, and the downloaded
  app checked on a Mac that never built it; tag `v1.0`, the first public release. Two rules for
  the web version first (owner, 2026-12-10), with the architecture table's change in `CLAUDE.md`
  (the third, the Renderer's, came in step 59):
  - `ArchitectureTests` fails when Mechanism, ModernSky or Geometry uses an Apple-only framework
    (Foundation is fine). Today's uses are named exceptions, so the test passes: Core Text and
    Core Graphics in `LetteringShape` and `DrawnLetter`, and `simd` in 18 Geometry files (12
    call it; six import it unused: drop those). Step 67 empties the list.
  - Also from the outside review (2026-12-10): `ArchitectureTests` lists the frameworks Renderer
    may import (today any but AppKit, SwiftUI and AVFoundation pass), and catches `Date.init()`,
    `NSDate` and `autoupdatingCurrent` as clock reads; `CFBundleVersion` counts up per release
    instead of always 1 (`scripts/make-app.sh`).
  - From the Gemini review (2026-12-13): `ArchitectureTests` also scans the `.metal` files for
    features WebGPU lacks (tile shaders, imageblocks, mesh shaders), finds an import after `;`
    or a comment, and counts `timespec_get` as a clock read; `make-app.sh` writes
    `NSHumanReadableCopyright` (the About panel's license line) and checks the binary and
    `default.metallib` are arm64 with minimum macOS 15 (`otool -l`).
  - Tests made stricter (Gemini review, 2026-12-13), each proven on a planted fault:
    `ReanchorSkyTests` gets the lower bound on the Moon's anomaly that `SkyTests` has
    (`> 0.25`); `MovieTests` renders a movie with explode, cutaway, occlusion off and a
    non-default option (today dropping any of them in `Movie.write` passes); a cutaway with
    occlusion on and off; `DesignLockTests` runs `DesignManifest.differences` on a changed
    manifest; `ReferenceImageTests` also bounds the whole picture's mean change (a uniform
    shift under 24 levels passes today); `AmbientOcclusionTests` checks where the darkening
    falls, not only how much.

### Batch 10 (v1.1) — The web version

Decided (owner, 2026-12-10): a web version of the same mechanism, in this repo (a `Web/` folder
and a small Swift module exposing Mechanism and Geometry to JavaScript), not a branch or a second
repo. The Mac app stays the main product and stays dependency-free, C libraries included; the web
side uses no JavaScript libraries either. Six steps before its checks, past the 3–5 rule: when
the batch is written out, it splits in two or a step moves.
The first release is a viewer; the batch ends with the web version doing everything the Mac app
does except video. From then on a step is done when it works in both,
and every merge builds and tests both. A Linux-only GitHub Actions check builds the web side on
every push and publishes it to GitHub Pages on each merge to `main`; the Mac side keeps no CI.
Outlines; the batch's proposal settles the details. Its proposal also asks (recommended,
owner OK'd, 2026-12-12) whether front and back side by side is wanted, now that step 55's
views are in use (`docs/ideas.md`).

- **66 — Toolchain test:** the open-source Swift toolchain through swiftly with the Swift SDK for
  WebAssembly (with Foundation, not Embedded Swift), versions matching Xcode's Swift and pinned in
  `docs/howto.md`. Mechanism built to WebAssembly, `--readout`'s readings shown in a browser and
  compared with the Mac app's. The download's size measured. If it fails, stop and report: the
  rest of the batch depends on it.
- **67 — Portable Geometry:** our own TrueType reader in Geometry for the bundled Aegean font
  (cmap, loca/glyf with composite glyphs, hmtx, head, OS/2 cap height), replacing Core Text and
  Core Graphics; the fallback-font rescaling in `LetteringShape` removed (Aegean has every
  letter). Small helpers on the standard library's SIMD types in place of Apple's `simd`. Under
  the lock (step 53) the letters' outlines, sizes and places don't change: the design-lock test
  passes with the manifest unchanged, and a letter that moves is a bug in the reader, not a
  re-approval. A reference picture that differs only by rounding is shown to the owner before
  it is re-approved. Step 65's exception list emptied.
  Two gaps the Gemini review found (2026-12-13), for the step's proposal: `DrawnLetter`'s four
  engraver's forms (`.thousandSign`, `.six`, `.ovalTheta`, `.dottedTheta`) use Core Graphics'
  stroking and shape intersection, which a font reader doesn't replace: draw their outlines
  ourselves or keep them as stored outlines; a stroker of our own won't match Apple's
  vertices, so their triangle counts may change and the manifest is then shown to the owner
  as a reference picture is, not taken as a bug. The gear and part labels use the system font
  DIN Condensed (`GearLabelShape.fontName`), which can't be shipped: the web build needs a
  bundled, openly licensed font (the owner's OK; labels aren't in the manifest).
  `Triangulation`'s fallback ear can come out inverted on a near-flat reflex corner, more
  likely with raw font outlines: check it then.
- **68 — The core in the browser:** an exports file (`@_expose(wasm)`) passing meshes and readings
  as plain number arrays, and our own small WASI shim in JavaScript (no JavaScriptKit).
  The front dial's depth stack and `q1Spin` (`FrontDial.swift`, `BackDialPointers.swift`, about
  100 lines of chosen depths in the App) move to Mechanism or Geometry first, so the web side
  doesn't copy them (outside review, 2026-12-10); a move only, every depth the same, so the
  design-lock test passes with the manifest unchanged. Bigger than that (Gemini review,
  measured 2026-12-13): placing every part for a moment and the exploded view's layers live
  in the App too, mixed with the Metal uploads (`FrontDial` 679 lines, `MechanismScene` 542,
  `ExplodedView` 399, `FrontGearTrains` 347, `CircularPlate` 125, `CrankParts` 85); about
  1,000–1,500 lines to separate from the uploads, so this step likely splits when the batch
  is written out.
- **69 — The renderer in WebGPU:** our Metal renderer ported by hand to WGSL (not Three.js), so
  both look the same: checked against the Mac reference pictures within a stated tolerance, as
  two GPUs never match pixel for pixel. Our own mipmap pass, the studio image at 16-bit float,
  4× multisampling; a clear message where the browser has no WebGPU (no WebGL fallback).
  It ports batch 8's lighting, materials and age setting too, as the reference pictures show them.
  The uniform structs are written by hand in Swift and Metal (`FrameRenderer.swift`,
  `MeshShading.h`, `Shaders.metal`, `Environment.metal`) and WGSL would make a third copy: a
  test of their field offsets and sizes comes with it (outside review, 2026-12-10). Five
  fields follow a `float3` (in `FrameUniforms`, `DrawUniforms`, `OcclusionUniforms`): Metal
  puts them at +16, WGSL at +12 (Gemini review, 2026-12-13).
- **70 — The viewer, published:** the mechanism with the date field, the crank, Front, Back and
  Side, orbit, zoom and pan, in HTML matching the Mac app's bar. The Linux CI and GitHub Pages
  publishing set up, and `CLAUDE.md`'s "No CI" rule rewritten to match.
- **71 — Catching up:** the Settings panel, the views (plates, evidence, one train,
  exploded, cutaway, labels) and the rest of the commands, split into steps when proposed (the
  steps after it renumbered then). Video
  stays Mac-only (`docs/ideas.md`).
- **72 — Batch-end checks and v1.1:** the two tracks written into `CLAUDE.md`'s project
  sections and `docs/howto.md` (not into `/next-step`, which comes from the template).

### Batch 11 (v1.2) — Explained

Right after the web version, so the public site explains its dials from early on (owner,
2026-12-10). Its proposal also asks (recommended, owner OK'd, 2026-12-12) about two parked
ideas: screen callouts, and reading a cover on its own (`docs/ideas.md`).

- **73 — Guide mode:** a spotlight and cards (owner, 2026-12-08, replacing "each dial region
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
- **74 — Gear-train schematic:** every train from b1 to each output as a flat diagram, as in Lin
  & Yan's models [BRU2020 Fig. 14], from the same tooth counts as the model, in a panel and as an SVG from the command line. Builds on step
  18's single-train layout and step 17's text rather than doing them again.
- **75 — See-through parts** (owner asked, 2026-12-08; planned, owner, 2026-12-10): the renderer drawing
  parts translucent, so a spotlit dial (step 73) or one train shows with the rest ghosted round
  it, and the exploded and cutaway views can keep their context. See-through materials drawn
  after the solid ones; weighted blended order-independent transparency (McGuire & Bavoil 2013)
  where they overlap; the coverage kept in alpha for smooth edges kept apart from a part's own
  see-through amount. On both versions. Estimated at about one session. The ray tracer (not
  scheduled) would need its own.
- **76 — Batch-end checks and v1.2.**

### Batch 12 (v1.3) — The fragments' scans

What was left of "Real light" when its materials and lighting moved before v1.0 (owner,
2026-12-13). One step before its checks, under the 3–5 rule: when written out it grows or
joins a neighbor. Reading scans other people made is new exposure, the owner's call at its
proposal (`CLAUDE.md`, "Exposure").

- **77 — The fragments' scans in place** (owner's idea, 2026-12-06)**,** after the lighting so
  they are fitted to the final model and lit as it is: the real fragments' scans (A, B, C, G-1, CC BY 4.0
  [NYU-FRAG], the only four scanned openly) superimposed where they belong, semi-transparent,
  each fitted to its gears. The scans are fitted to the locked model, never the model to the
  scans: where a scan disagrees with a drawn part, the difference is recorded as a known limit
  on the part's feature page, unless the owner dates it a blatant error (step 53).
- **78 — Batch-end checks and v1.3.**

### Batch 13 (v1.4) — Film

Video files are Mac only: the web version gets none unless asked (owner, 2026-12-10;
`docs/ideas.md`). The timeline and the guided tour run in both versions; the tour is here, not
in Explained, as it is built on step 79 (owner, 2026-12-10).

- **79 — A keyframed camera and date timeline** for videos, like Foldscape's timeline (today's
  videos have a fixed or orbiting camera).
- **80 — The guided tour:** on step 79's timeline, the camera moving to each of step 73's
  spotlit dials and the date run to show it working, also written as a movie (owner,
  2026-12-08).
- **81 — Batch-end checks and v1.4.**

### Batch 14 (v1.5) — The real sky

- **82 — True-sky overlay** (owner's request, 2026-12-06; owner, 2026-12-10: wanted): ghost
  markers on the front rings for where the Sun, Moon and planets really were, beside the
  machine's pointers, labeled modern, and optionally the real eclipses beside the Saros glyphs,
  so the machine's errors show as it runs. `ModernSky` only, which Mechanism may not import. From `ModernSky`'s formulas
  (Standish's planets, good to under 0.3° over 3000 BC to AD 3000 [S1992]) plus the Sun's and
  Moon's main periodic terms [M1998 ch.25, ch.47], not VSOP87 or ELP: the machine's errors are
  whole degrees. Before about 500 BC the uncertainty in Earth's rotation (ΔT) blurs the Moon by
  a fraction of a degree. On both versions.
  With it, the machine's error in numbers (owner, 2026-12-10): each body's signed difference,
  machine minus sky, in degrees ("Sun +0.6°, Moon −1.9°"), labeled modern, beside the markers
  and on the command line (`--readout` with the overlay's option); none outside 3000 BC–AD 3000,
  as with Re-anchor (`Anchoring`). Tested within the error bands the sky tests already use.
- **83 — Eclipse glyph times by the ZigZag Model** [F2014; F2014-SI, in hand], tested to about
  2.5 h rms. Under the design lock the hours go in the
  readout and labels; drawing them on the glyphs changes locked markings, so it needs the
  owner's OK at this step's proposal.
- **83 — Modern aids for the viewer's location** (owner, 2026-12-07); needs 81 (visibility) and
  82 (glyph hours). A city-level location, typed in or from macOS Location Services, never stored
  in the repository (it is public). It drives clearly labeled modern aids, not the machine: the
  gearing computes geocentric directions, so no dial or pointer changes with place. Dates and
  times in the local time zone (cheap); the glyph hours for the viewer's longitude (modest);
  which predicted lunar eclipses were visible there, the Moon above the horizon (needs more of
  `ModernSky`); the Parapegma's star dates for the viewer's latitude. Solar eclipse visibility
  isn't worth it (narrow tracks; only 210–149 BC is committed). Not taken: making the machine
  itself "work for" a place; its calendar and games are Greek customs, and recomputing them
  would make it a modern planetarium.
- **84 — Batch-end checks and v1.5.**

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
| 30 | The open numbers settled, no code: the central arbor 2.1 mm in radius; the Moon cylinder at Wright's 60 mm; the molding standing 38.3 mm; the 2021 layers partly known; and, on Fragment A's CT, axes e, c, d and f found on the wrong side or off, for step 31 ([research.md](research.md#dimensions-and-rendering-references)) |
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
| 40 | The Moon phase cylinder as Fragment C has it: a drum 60 mm across with a 6.3 mm rim on the central arbor's squared end, the phase sphere in its edge hole 25.2 mm out, the Moon pointer on its rim, q1 and the sphere's arbor between two cheeks inside, the lost spacer on its back; Mercury's ring widened to meet it; the Earth's dome a half sphere on a collar; the Front Cover's molding 38.3 mm high and molded as [F2021-SI Fig. S5c] draws it ([moon-cylinder.md](features/moon-cylinder.md), [case.md](features/case.md)). |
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
| 53 | The design lock: every drawn part's place, size, triangles and volume in a generated manifest, at the epoch and under each setting that changes what is drawn (`--design-manifest`); `DesignLockTests` fails when the drawn model differs; the `design-lock` tag ([design-lock.md](features/design-lock.md)) |
| 54 | Batch-end checks, kept lean (owner, 2026-12-12): the code and docs changed since v0.5 read, two tests added from the review, `state.md` trimmed; `v0.6` released |
| 55 | The views reworked: View → Colors (Bronze, with the restored letters; Mark Hypothetical, the default; By Evidence), `colors` and `--colors` in place of `evidence` and `--evidence`; the View menu in groups, a Mechanism menu, the Settings panel in View and Mechanism tabs; the Callippic pointer in the hypothetical pointers' dark shade; the dome in every plate list ([evidence-view.md](features/evidence-view.md), [window-and-commands.md](features/window-and-commands.md)) |
| 56 | Credit on exports: every picture written (`--render`, `--video`, `capture`, `--layout`) carries "Modern reconstruction (Freeth et al. 2021)", the hypothetical groups it draws and the alternatives chosen with their sources, and its full record and settings in the file; `--credit on\|off`, a checkbox in Export Video; the About panel credits the translations and the Aegean font ([export-credit.md](features/export-credit.md)) |
| 57 | M1 and M2 Macs: the studio light decoded as half floats (exactly, measured), which every Apple GPU filters, on every Mac alike; the M3-only guard gone; `StudioLightTests`; the docs say Apple silicon; `v0.7` a pre-release for M1 and M2 testers (recommended, owner OK'd, 2026-12-13; [window-and-commands.md](features/window-and-commands.md), [releases.md](features/releases.md)) |
| 58 | Materials research: the bronze (about 5 % tin, unleaded, hammered sheet annealed), the solder and iron pins, the turned arbors, the case's wood (species unknown) and measured colors of copper-tin alloys, with sources, in `docs/research.md`, "Materials and workmanship"; step 61 rewritten from it |
| 59 | Ambient occlusion: screen-space GTAO with specular occlusion adapted from Lepine, 6 mm reach; on by default, off by View → Ambient Occlusion, the Settings panel, `--occlusion` or `occlusion` (recommended, owner OK'd, 2026-12-13); stills and movie frames averaged over 8 shifted passes; the gears face to face from behind told apart; split from the lighting step, shadows now step 60; the reflection capture dropped (owner, 2026-12-13) ([lighting.md](features/lighting.md)) |
| 60 | Shadows: the studio's softbox and two lamps cast soft shadows by 4096² shadow maps with percentage-closer soft edges, adapted from Lepine; maps drawn again only when the parts move; one sample pattern in the window, turned per pixel in stills; on by default, off by View → Shadows, the Settings panel, `--shadows` or `shadows`; no contact shadows needed; dark bronze moved to step 61 (recommended, owner OK'd, 2026-12-13); the reference pictures drawn all bronze (owner, 2026-12-13) ([lighting.md](features/lighting.md)) |
| 61 | Colors: the bronze lightly toned, the pale gold of uncirculated 95/5 bronze cents, matched to their photographs, not the measured freshly polished color, which drew pale salmon (owner, 2026-12-13); dark bronze kept on the pointers and the Main Plate, as the gears vanished into it with shadows on (the pointers recommended, owner OK'd, 2026-12-13); every pin iron, pale if hypothetical; solder not drawn; the plan split, finishes now step 62 (recommended, owner OK'd, 2026-12-13) ([materials.md](features/materials.md)) |
| 62 | Finishes: faint marks of how each part was made, drawn by the shaders in the part's own frame and seeded from its name (planished and scraped plates, filed edges and teeth, turned arbors, tubes and hubs, filed pins, the case's and knob's grain, lapis's pyrite, turquoise's matrix); subtle, and View → Finishes to turn them off (recommended, owner OK'd, 2026-12-13); the stored test pictures re-made (owner OK'd, 2026-12-13) ([finishes.md](features/finishes.md)) |
| 63 | Age as a setting: freshly polished (the measured fresh color), lightly toned (step 61's bronze) or used, the default (owner, 2026-12-13) (toned brown, blotchy faces, edges and teeth rubbed bright, recesses darker through the ambient occlusion) (recommended, owner OK'd, 2026-12-13); only plain bronze ages; View → Age, `--age`, `age` ([age.md](features/age.md)) |

## Batch-end checks

One line per batch: what came back and where it went. The detail is in each batch-end merge.

- **Batch 6 (step 54, 2026-12-13):** kept lean: only what changed since v0.5 was read (step 65 audits
  all of it), no outside review. Fresh-eyes code review, 8 points: 3 fixed (two tests, each
  proven on a planted fault: every drawn part has an evidence class, every exploded-view anchor
  names a drawn part; Venus's and Mercury's disks turned with the options passed in), 3 parked
  under Tools in `docs/ideas.md` (one list of option sets; the design lock per piece and over
  Carman & Di Cocco's ratio), 2 not taken. Docs read by 4 readers: 6 points, all corrected (four
  depths and sizes left from earlier steps, a spoke corner, the options' list).
  A full run 608 tests in 25.4 s, so no hunt for slow tests. `state.md` 370 → 286 lines (the
  batch's step lines, already in the table and on the feature pages, cut; the outside review's
  steps moved to batch 6's text); `plan.md` 480 → 488. Accuracy unchanged. The check of
  the corrections found 4 more, all fixed (two slips in this line, the changelog's case depth).
- **Batch 5 (step 27k, 2026-12-10):** code review of the code since v0.4, 7 points: 5 fixed (the
  month in Metonic cell 226 now has the edition's line breaks, with a test; one engraving width;
  no ligatures; two stale comments), 1 parked (the bar's proportions, `docs/ideas.md`), 1 half
  taken (license notes on two tests; IJ2019's text stays in place, "Not taken"). Docs read: an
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
