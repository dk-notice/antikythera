# Build plan

What gets built, in order. Each step ends with something the owner can see or try (or a measured
result), committed. How a finished feature works, which tests guard it and why it is built that way
is on its page in `docs/features/`; what a step did and how it was checked is in its merge commit
(`git log --grep "Step 7c"`).

**Status:** batches 1 to 10 done, `v1.0.1` released. Batch 11, the web version: steps 75a, 75b,
76a, 76b, 76c and 76d done, the viewer published; next, 76f (Safari's multisampling), built
before 76e (owner, 2026-12-15). The
design is locked from step 53 on (owner, 2026-12-12): no later step changes a part's shape,
size or place ([design-lock.md](features/design-lock.md)).

Contents: how the batches work; the next batch; later batches; not scheduled; finished batches;
finished steps; batch-end checks.

## How the batches work (Part 2)

Part 1 (steps 0–9b) built a first working version; Part 2 improves it in batches.

- **Batches:** themed batches of 3–5 steps, chosen with the owner from their wishes and
  `docs/ideas.md` (a chosen idea moves here with its details, and leaves that file) and written
  here before they're built. After a batch, the owner uses the result for a while; then the next
  batch's outline is re-read with them and adjusted. Later batches are outlines: their step
  numbers may change when written out.
- **Numbering:** whole numbers, counting on from the last finished step; a step keeps its
  number once given. When a planned step splits, the new part takes a letter (`71b`); a step
  added between two others takes a letter too; later steps and batches are never renumbered, so
  no "step N" in the docs or code goes stale (recommended, owner OK'd, 2026-12-14; replaces
  renumbering, owner 2026-12-10: the splits at steps 65 and 71 each left stale step numbers
  across the docs and code comments).
- **Open questions:** what a step's proposal must settle is listed under the step as "To
  settle", including any "Owner asked (date), not yet agreed" line (`CLAUDE.md`, "Nothing
  outside the step gets built").
- **Tweaks and bugs:** one that belongs to a planned step is marked "Planned: step N" in
  `docs/tweaks.md` or `docs/bugs.md` and named in the step; the rest are done in light sessions
  (`/light-step`); a batch's proposal can add one before its own.
- **Versions:** each batch ends with batch-end checks (`docs/howto.md`), a tag and a GitHub
  release of the signed, notarized app ([releases.md](features/releases.md)). `v1.0` is the first
  public release: the whole machine, frame, case and inscriptions included (owner, 2026-12-08).
- **Order** (owner, 2026-12-08, revised 2026-12-10, 2026-12-12, 2026-12-13 and 2026-12-14): ship
  early; show how the parts work together; finish the machine; lock the design; materials and
  light; the release; then the portable core and the web version, Explained, the fragments' scans, Film and the real sky. Why:
  - the release pipeline was the riskiest unknown, and every batch ships through it;
  - the frame moved every depth on the back, so what depends on where parts sit (the scans, the
    lighting, the guide's spotlights) comes after it;
  - the lock replaced a second fidelity batch, so no part moves once the release and the web
    version exist (owner, 2026-12-12);
  - materials and light came before the release, so it and the web version start from the
    finished look (owner, 2026-12-13);
  - guide mode describes dials the inscriptions batch drew; the guided tour needs the keyframed
    camera.

## Next: Batch 11 (v1.1) — The web version

Decided (owner, 2026-12-10):

- A web version of the same mechanism, in this repo (a `Web/` folder and a small Swift module
  exposing the portable modules to JavaScript), not a branch or a second repo.
- The Mac app stays the main product and stays dependency-free, C libraries included; the web
  side uses no JavaScript libraries either.
- The web version ends doing everything the Mac app does except video. From then on a step is
  done when it works in both, and every merge builds and tests both.
- A Linux-only GitHub Actions check builds the web side on every push and publishes it to GitHub
  Pages on each merge to `main`; the Mac side keeps no CI.

Decided at the batch's re-read (owner, 2026-12-14; the numbering, the release, the exposure
lines and the stale comments: recommended, owner OK'd, 2026-12-14):

- Split in two batches: batch 10 makes the core portable and checks it in WebAssembly, the Mac
  app the only thing shipped (`v1.0.1`, as the labels' font changes); batch 11 is the WebGPU
  viewer, published first, then the Settings and views caught up (`v1.1`).
- Standard Swift, not Embedded Swift. The WASM file's limit is 10 MB compressed (owner,
  2026-12-14, raised from an earlier 3 MB: a few seconds' load is fine). Step 68 measured
  20.3 MB gzipped with Foundation and 2.75 MB without, so Foundation leaves all four portable
  modules, with only the C library's math in its place: Mechanism and ModernSky at step 68
  (owner, 2026-12-14), Geometry at step 70, Scene from its start at step 71. No font file
  ships: both fonts' outlines are baked by a script and committed (step 70).
- A sixth module, Scene, platform-neutral (no Apple framework, no Metal), between Geometry and
  Renderer, App and the web exports: `CLAUDE.md`'s table and `ArchitectureTests` change with it.
- The gear and part labels move to Routed Gothic Narrow (Darren Embry, SIL OFL 1.1, Leroy-style
  technical lettering), read by the same reader as Aegean (owner, 2026-12-14); NormStroke
  (single-stroke) is not taken.
- Both fonts ship as baked outlines, not font files: a script reads the full fonts on the
  developer's Mac and writes their outlines (owner, 2026-12-14): whole character ranges, not
  only the letters used today (recommended, owner OK'd, 2026-12-14). The baked labels' font is named "Antikythera Labels", as OFL 1.1 reserves the
  name "Routed Gothic" to unmodified copies (owner, 2026-12-14).
- The studio light ships as the raw `.hdr`, decoded in JavaScript and prefiltered on the GPU
  as on the Mac; pre-baked lighting is parked unless a cold load feels slow (`docs/ideas.md`).
- Front and back side by side stays parked (`docs/ideas.md`).
- Re-confirmed (owner, 2026-12-14): the web version as planned, no JavaScript libraries.
  Stopping at the Mac app, and drawing the web version with Three.js over the WebAssembly core,
  were considered and declined: the Mac-only start was deliberate, and now that others may be
  interested the web version is wanted.

### Batch 11 (v1.1) — The web version

The web interface (agreed 2026-12-15; recommended, owner OK'd, except where marked "owner"),
which 76e builds and 77, 78 and 78b fill, so no step writes throwaway HTML or CSS:

- A museum instrument, not a web page: the mechanism full-window on a dark ground, with quiet
  floating controls and no page chrome. Plain HTML, CSS and JavaScript, no libraries.
- No modal dialogs. Settings and Views open as a drawer on the right on desktop and a
  half-height bottom sheet on a portrait phone. A drawer never blocks the mechanism: it stays
  open while the visitor turns the model, and closes with its ×, Escape or its word pressed
  again. Only the small popovers (Moments, the date) close on a click outside.
- Words, not icons: every button is a plain word (Views, Settings, Moments, Explode, Front,
  Back, Greek, English, Live); only play, pause, close and chevrons are bare symbols. The
  same vocabulary as the Mac: "Colors" becomes "Evidence" and "Labels" "Part stamps" in
  both apps (the commands keep their names).
- Desktop: top left, the title, a line saying how the dials are set (today's sky, or the
  2021 model's drift from 205 BC), and, only while in use, a pill for the one train shown
  (with its ×) and the evidence legend. Top right, Views and Settings (Guide joins them in
  step 80, not before: no dead button). Bottom left, Front/Back, Explode and Greek/English
  (no Side button: the visitor orbits to it). Bottom center, a time bar that folds away:
  Live, the date (opening the date popover), Play/Pause, the crank (desktop only, its handle
  redrawn), the speed slider and Moments. Bottom right, a readings card that folds to a pill.
- Phone, portrait: Settings at top right; a two-line readings strip with Live above a dock of
  four words, at least 44 px tall (Front/Back, Time, Views, and Guide from step 80). Time opens a
  low sheet with Play, the speed slider, the date and a strip of Moments.
- Time: Live means following the clock, nothing else. The date popover has steppers and typing
  for year, month and day, BC/AD, Today and 205 BC; the − Year … Year + buttons move into
  it, and the arrow keys still step the date. No lunar-cycle slider. The speed slider stops
  at 1 day, 1 week, 30 days and 1 year a second each way, Paused in the middle (owner:
  no 1-hour stop); Play starts at 1 week a second.
- First open: today, live, re-anchored to today's sky, on the web only (the Mac keeps
  Faithful until decided at 79). A visitor who never changes it is re-anchored to the day of
  each visit; one who picks Faithful keeps it. The command line, `--render` and the tests stay
  Faithful (Pure 2021). The default camera fits the whole case at a gentle three-quarter
  angle. Age stays Used and Finishes on, with no switch on the web.
- Peel-back as presets of the plate list (whole, no case, gears), its order following the face
  in view; the plates one by one under them, folded.

- Measured at 76d ([web-viewer.md](features/web-viewer.md#measuring-its-speed)): the panels
  are frosted glass, the blur costing nothing measurable on the Mac or an iPhone (owner,
  2026-12-15); phones start at full quality, shadows and full density, once 76f is in.
- **76f — Safari without multisampling** (built before 76e, owner, 2026-12-15; its number
  kept by the plan's numbering rule): Safari shades every sample of a multisampled pass (WebKit
  bug 326660), so the lit pass's 4× multisampling makes it 9× slower on the Mac and 5× on an
  iPhone 18 Pro than without; without it, both run at 60 fps at full quality. At load, find
  whether the browser has the bug by drawing a small picture with 4× multisampling and
  counting how often the shader runs (a storage-buffer counter: about 4 times a pixel with the
  bug, once without), and draw without multisampling only there, so a fixed Safari gets it back
  by itself; Chrome and Firefox keep the Mac's 4×. `check.py` keeps comparing Chrome's
  pictures with the Mac's.
  To settle: how edges are smoothed without multisampling (an edge filter such as FXAA, or
  drawing at a higher density, compared in pictures); whether the probe's counter itself
  makes a browser shade per sample (check in Chrome first, as the probe's idea came with that
  warning).
- **76e — The web interface's shell:** the layout above, with Front/Back, Greek/English,
  Explode, the time bar, the date popover, Live, the crank and the readings card, every
  control sending the Mac's command strings. The readings card reads fields from WebCore
  (Moon phase, Sun and sign, Metonic year and Games, Saros), worded once in Mechanism so the
  Mac can share them, not parsed from the readout's text; b1's angle only when switched on in
  Settings. The drawers open empty of settings until 77 and 78 fill them.
  To settle: whether the drawers' wording comes from WebCore too, so both apps share it.
- **77 — Settings caught up:** the Settings panel and every reconstruction option, Re-anchor and
  the rest of the commands. Re-anchor needs the App's `Anchoring` (ModernSky's sky turned into
  Mechanism's options) where WebCore can call it: WebCore may import ModernSky since step 73;
  where `Anchoring` lives is settled in this step's proposal. Pointer reset and leap step set by
  hand at another date than the one shown (`--last-reset`) are not in WebCore's options yet.
  With the Occlusion and Shadows switches, the shadow maps' 192 MB let go while Shadows is off,
  as the Mac does (step 75b makes them at load and keeps them). Settings kept in localStorage as `SavedSettings` keeps them on the
  Mac, with Restore Defaults; shareable URL parameters override them for that visit, as
  command-line options do on the Mac (`CLAUDE.md`, "Exposure"). In the Settings drawer, in
  this order: the alternatives, each with one plain line (the Sun-distance field only while
  Carman & Di Cocco is picked); Display (Shadows, Occlusion); then, folded, Calibration and
  resets (Faithful or Re-anchored, Re-anchor to Date Shown, planet calibration, pointer reset
  and leap step as two Automatic/By hand choices with the reset control, b1's angle). At the
  foot, Copy Link, Restore Defaults and About and credits, opened in place: the inscription
  translations' CC BY 4.0 and CC BY-NC 4.0 require their credit on the web too. The
  re-anchored first open above lands here.
- **78 — Views caught up:** plates, evidence, one train, exploded, cutaway and labels (the
  cutaway with the cut's shader, `meshCutFragment`, which step 75a left unported). Video
  stays Mac-only (`docs/ideas.md`). In the Views drawer: Explode, going all the way apart and
  turning the camera about 35° off a straight-on face so the layers read, its slider shown only
  while exploded; Dial text; Layers (the presets, then the plates, the Moon phase cylinder
  among them); Evidence (Bronze, Mark Hypothetical, By Evidence, Hide hypothetical parts, and the
  legend: Survives, Reconstructed, Hypothetical); Cutaway (its Facing slider only while cut);
  One train; Part stamps, with a line saying they are engraved on the metal. The renames above
  in both apps. Camera moves are short eases in JavaScript; `--render` and the control channel
  go straight to where they end.
- **78b — Moments:** a popover of dates that set the date, the calibration and the face in
  view: Today; the next full moon, new moon, lunar eclipse and solar eclipse, each "by the
  mechanism" (found by stepping its own Moon phase and Saros glyphs forward in Mechanism, so the
  Mac can use it, with no eclipse table shipped); the 205 BC epoch; an Olympic Games year;
  Mars turning retrograde, running at 1 week a second; the Moon's fast and slow motion, with
  the gears uncovered, at 1 day a second. Pick a date at the foot opens the date popover. The
  rising of Sirius waits for step 80's readout of the index letters.
- **79 — Batch-end checks and v1.1:** the two tracks written into `CLAUDE.md`'s project
  sections and `docs/howto.md` (not into `/next-step`, which comes from the template). The outside
  review of Scene, WebCore and `Web/`, put off at 75a (owner, 2026-12-14), offered again here.
  The owner decides, after using the web version, which of its choices the Mac takes up: the
  re-anchored first open, the default framing, the layout.

## Later batches

### Batch 12 (v1.2) — Explained

Right after the web version, so the public site explains its dials from early on (owner,
2026-12-10). Its proposal also asks (recommended, owner OK'd, 2026-12-12) about two parked
ideas: screen callouts, and reading a cover on its own (`docs/ideas.md`).

- **80 — Guide mode:** a spotlight and cards (owner, 2026-12-08, replacing "each dial region
  tinted its own color").
  - A side panel lists one card per dial, front (calendar ring, zodiac, Sun and Date pointer,
    Moon, planets, Parapegma) and back (Metonic, Saros, Games, Callippic marked hypothetical,
    Exeligmos), plus General help.
  - Picking a card spotlights its dial (its parts in their own colors, the rest dimmed), turns
    the view to its side, and shows a short plain paragraph with the dial's live reading from
    `--readout`. The spotlight builds on step 17's train selection rather than doing it again.
  - The cards' text is data: one Markdown file the app loads, readable on GitHub.
  - The Guide button joins the web viewer's top right and the phone's dock (76e), and the
    rising of Sirius joins the Moments (78b) once the index letters are read.
  - Commands `guide <dial>|off` (the reply gives the card) and `--guide <dial>` for `--render`
    and `--video`. Clicking a part to open a card: not wanted (owner, 2026-12-08).
  - Models: Skoulatos & Brandl's digital model, the help menus the owner liked in
    [BRU2020 Figs. 12–13, PDF p.10]; its sidebar "Structure of the Antikythera Mechanism" (PDF
    p.17) is a plain outline of the dials, a base for the cards' wording. Tone: one short plain
    paragraph per dial, and a history timeline that could become an "about" card, as in
    [AUTH2019], whose wording is copyrighted: a model, not a source. The education outline can
    feed the cards' wording.
  - A proposal was agreed on 2026-12-08 but no code was kept; its "Is there a better way?" check
    is done.

  To settle:
  - Owner asked (2026-12-10), not yet agreed: the readout following the index letters, as the
    machine was read: the Saros glyph under the pointer to its Back Plate Inscription paragraph,
    the zodiac letter by the Sun to its Parapegma line, a planet near a synodic mark to the Front
    Cover's text, live as the date moves, the lookup in Mechanism. To settle: summaries in our
    own words (the editions' translations are copyrighted), and how a mostly restored line shows
    that only some of its letters survive.
- **81 — Gear-train schematic:** every train from b1 to each output as a flat diagram, as in Lin
  & Yan's models [BRU2020 Fig. 14], from the same tooth counts as the model, in a panel and as an
  SVG from the command line. Builds on step 18's single-train layout and step 17's text rather
  than doing them again.
- **82 — See-through parts** (owner asked, 2026-12-08; planned, owner, 2026-12-10): the renderer
  drawing parts translucent, so a spotlit dial (step 80) or one train shows with the rest ghosted
  round it, and the exploded and cutaway views can keep their context. See-through materials
  drawn after the solid ones; weighted blended order-independent transparency (McGuire & Bavoil
  2013) where they overlap; the coverage kept in alpha for smooth edges, apart from a part's own
  see-through amount. On both versions. Estimated at about one session. The ray tracer (not
  scheduled) would need its own.
- **83 — Batch-end checks and v1.2.**

### Batch 13 (v1.3) — The fragments' scans

What was left of "Real light" when its materials and lighting moved before v1.0 (owner,
2026-12-13). One step before its checks, under the 3–5 rule: when written out it grows or
joins a neighbor. Reading scans other people made is new exposure, the owner's call at its
proposal (`CLAUDE.md`, "Exposure").

- **84 — The fragments' scans in place** (owner's idea, 2026-12-06), after the lighting so they
  are fitted to the final model and lit as it is: the real fragments' scans (A, B, C, G-1, CC BY
  4.0 [NYU-FRAG], the only four scanned openly) superimposed where they belong, semi-transparent,
  each fitted to its gears. The scans are fitted to the locked model, never the model to the
  scans: where a scan disagrees with a drawn part, the difference is recorded as a known limit
  on the part's feature page, unless the owner dates it a blatant error (step 53).
- **85 — Batch-end checks and v1.3.**

### Batch 14 (v1.4) — Film

Video files are Mac only: the web version gets none unless asked (owner, 2026-12-10;
`docs/ideas.md`). The timeline and the guided tour run in both versions; the tour is here, not
in Explained, as it is built on step 86 (owner, 2026-12-10).

- **86 — A keyframed camera and date timeline** for videos, like Foldscape's timeline (today's
  videos have a fixed or orbiting camera).
- **87 — The guided tour:** on step 86's timeline, the camera moving to each of step 80's
  spotlit dials and the date run to show it working, also written as a movie (owner,
  2026-12-08).
- **88 — Batch-end checks and v1.4.**

### Batch 15 (v1.5) — The real sky

- **89 — True-sky overlay** (owner's request, 2026-12-06; owner, 2026-12-10: wanted): ghost
  markers on the front rings for where the Sun, Moon and planets really were, beside the
  machine's pointers, labeled modern, and optionally the real eclipses beside the Saros glyphs,
  so the machine's errors show as it runs. On both versions.
  - `ModernSky` only, which Mechanism may not import. From its formulas (Standish's planets,
    good to under 0.3° over 3000 BC to AD 3000 [S1992]) plus the Sun's and Moon's main periodic
    terms [M1998 ch.25, ch.47], not VSOP87 or ELP: the machine's errors are whole degrees.
    Before about 500 BC the uncertainty in Earth's rotation (ΔT) blurs the Moon by a fraction of
    a degree.
  - With it, the machine's error in numbers (owner, 2026-12-10): each body's signed difference,
    machine minus sky, in degrees ("Sun +0.6°, Moon −1.9°"), labeled modern, beside the markers
    and on the command line (`--readout` with the overlay's option); none outside 3000 BC–AD
    3000, as with Re-anchor (`Anchoring`). Tested within the error bands the sky tests already
    use.
- **90 — Eclipse glyph times by the ZigZag Model** [F2014; F2014-SI, in hand], tested to about
  2.5 h rms. Under the design lock the hours go in the readout and labels.
  To settle: drawing them on the glyphs changes locked markings, so it needs the owner's OK at
  this step's proposal.
- **91 — Modern aids for the viewer's location** (owner, 2026-12-07); needs 89 (the modern sky)
  and 90 (glyph hours). A city-level location, typed in or from macOS Location Services, never
  stored in the repository (it is public). It drives clearly labeled modern aids, not the
  machine: the gearing computes geocentric directions, so no dial or pointer changes with place.
  - Taken: dates and times in the local time zone (cheap); the glyph hours for the viewer's
    longitude (modest); which predicted lunar eclipses were visible there, the Moon above the
    horizon (needs more of `ModernSky`); the Parapegma's star dates for the viewer's latitude.
  - Not taken: solar eclipse visibility (narrow tracks; only 210–149 BC is committed); making
    the machine itself "work for" a place (its calendar and games are Greek customs, and
    recomputing them would make it a modern planetarium).
- **92 — Batch-end checks and v1.5.**

## Not scheduled

- Ray tracing from Lepine, as a Mac-only extra (owner, 2026-12-10: moved out of Real light, since
  WebGPU has none): bronze reflecting bronze, the stones' sparkle; it would honor the cutaway
  defined in step 19b.
- The education piece: writing, not the app.
- Switchable reconstructions and the uneven zodiac: not wanted, as they add parts and markings
  to the locked design (owner, 2026-12-12).

## Finished batches

One line each; the steps are in the next table, the record in each batch-end merge.

| Batch | Theme | Steps | Version | Note |
|---|---|---|---|---|
| Part 1 | A first working version | 0–9b | `v0.1` | First tagged `v1.0`, then renamed `v0.1` |
| 2 | Evidence and the release pipeline | 10–14 | `v0.2` | |
| 3 | How the parts work together | 15–21 | `v0.3` | |
| 4 | The frame and the case | 21b–24 | `v0.4` | |
| 5 | Inscriptions | 25a–27k | `v0.5` | Measured on the papers' figures and drawings, not NYU's PTMs, photographs or models: the editors' CT composites are better evidence, and the readings stay theirs (owner, 2026-12-09) |
| 6 | Fidelity | 28–54 | `v0.6` | Every known difference from the reference set settled, down to no blatant errors, then the design locked (step 53). Kept as one batch, far past the 3–5 rule (owner, 2026-12-10). An outside review of fidelity to F2021 (2026-12-10) gave steps 28, 29, 34, 35, 37 and 45 |
| 7 | Ready for release | 55–57 | `v0.7`, `v0.7.1` (pre-releases) | Clearer views, honest exports, every Apple silicon Mac. Closed early when materials and light moved before the release (owner, 2026-12-13); its batch-end checks folded into batch 8's |
| 8 | Materials and light | 58–64 | `v0.8` (pre-release) | Without ray tracing and with only Metal features WebGPU has, so the web version lights the same; three light sessions between its steps; no part's shape, size or place changed; `v0.8` seen working on an M1 with macOS 15 |
| 9 | The release | 65–67 | `v1.0` | The first full release, seen working on an M1 with macOS 15 (owner, 2026-12-14). Step 65 split in three (recommended, owner OK'd, 2026-12-13) |
| 10 | The portable core | 68–74 | `v1.0.1` | Mechanism, ModernSky, Geometry and the new Scene free of Apple's frameworks, built to WebAssembly by the new WebCore and checked against the Mac; the labels in Antikythera Labels |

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
| 27f | The evidence view for the dials' markings: surviving letters, strokes and holes told apart from the reconstructed rest ([evidence-view.md](features/evidence-view.md)) |
| 27g | The Back Plate Inscription re-set at the line spacing of Iversen's drawing ([back-plate-inscription.md](features/back-plate-inscription.md)) |
| 27h | Greek or English lettering: the dials' words in English as the edition translates them, a setting ([english-lettering.md](features/english-lettering.md)) |
| 27i | The Back Plate Inscription in English, IJ2019's translation line by line ([back-plate-inscription.md](features/back-plate-inscription.md)) |
| 27j | The Back Cover, Front Cover and Parapegma in English, IAM2016's translation line by line in its own CC BY-NC file ([english-lettering.md](features/english-lettering.md)) |
| 27k | Batch-end checks; cell 226's month as the edition breaks it; `v0.5` released |
| 28 | q1 and b0 at q1's measured size; open planet rings on arms; the Moon's central disc; the dome and the Front Cover moved out ([front-dial.md](features/front-dial.md)) |
| 29 | Front markings corrected: the zodiac scale's order, no editorial bars on the Front Cover, a Parapegma blank ([parapegma.md](features/parapegma.md), [front-dial.md](features/front-dial.md), [front-cover-inscription.md](features/front-cover-inscription.md)) |
| 30 | The open numbers settled, no code; four back axes found misplaced on Fragment A's CT ([research.md](research.md#dimensions-and-rendering-references)) |
| 31 | The back axes moved to where Fragment A's CT has them, each held there by a test ([layout.md](features/layout.md), [frame.md](features/frame.md)) |
| 32 | Shafts and tubes at their sizes: one central arbor, hollow tubes, holes in the gears on the central axis ([front-gearing.md](features/front-gearing.md), [main-drive-wheel.md](features/main-drive-wheel.md), [frame.md](features/frame.md)) |
| 33 | The back layers at Fragment A's depths; the Main Plate and back plate moved, the case shallower ([back-gearing-3d.md](features/back-gearing-3d.md), [frame.md](features/frame.md)) |
| 34 | The back gears as found: solid discs but b1, e4 a ring, f1 at Table S8's size ([back-gearing-3d.md](features/back-gearing-3d.md), [layout.md](features/layout.md)) |
| 35 | The spiral pointers' cap and bracket [ASCE2014]; the Back Cover deeper to clear them ([back-dials-3d.md](features/back-dials-3d.md), [case.md](features/case.md)) |
| 36 | b1 and Fragment D in finer detail: Spoke D's block, the pillar pins, Fragment D's arbor, Venus's rivets, "ME" on the D-plate ([front-gearing.md](features/front-gearing.md), [main-drive-wheel.md](features/main-drive-wheel.md)) |
| 37 | Back markings corrected: Saros cells 214 and 219, the Saros dial's fiducial marks ([back-dials-3d.md](features/back-dials-3d.md), [eclipse-glyphs.md](features/eclipse-glyphs.md), [back-plate-inscription.md](features/back-plate-inscription.md)) |
| 38 | The gearing between b1 and the Strap as the 2021 text has it: r1, Mercury's gears, the nine tubes, Venus's disk, the D-plate, the mean Sun's bar ([front-gearing.md](features/front-gearing.md), [circular-plate.md](features/circular-plate.md)) |
| 38a | Show or hide single parts, a debugging aid: `parts` and `--parts` ([single-parts.md](features/single-parts.md)) |
| 39 | The superior planets' gears at full size, in the 2021 model's layer order ([circular-plate.md](features/circular-plate.md)) |
| 40 | The Moon phase cylinder as Fragment C has it; the Earth's dome; the Front Cover's molding ([moon-cylinder.md](features/moon-cylinder.md), [case.md](features/case.md)) |
| 41 | The Moon phase cylinder's two arrangements: the 2021 pictures' rod by default, Wright's as a setting ([moon-cylinder.md](features/moon-cylinder.md)) |
| 42 | The front pointers and stones at Fig. 7's sizes; the golden sphere's rays; the Dragon Hand's disc ([front-dial.md](features/front-dial.md), [planets.md](features/planets.md)) |
| 43 | Carman & Di Cocco's moon-phase gears drawn, in both cylinder arrangements ([moon.md](features/moon.md), [moon-cylinder.md](features/moon-cylinder.md)) |
| 44 | The case in the exploded view; turning parts checked against the case's wood ([exploded-view.md](features/exploded-view.md), [case.md](features/case.md)) |
| 45 | Evidence tags corrected: the crank axle, the fixed tube, the central arbor, k1's pin, arbor p, the Callippic arbor, the Parapegma rivets ([evidence-view.md](features/evidence-view.md)) |
| 46 | Fittings redrawn from Price 1974, Wright 2005 and Fragment A's CT: a1, b1's hub, the fixed tube, k2's slot and bridge, the back arbors ([back-gearing-3d.md](features/back-gearing-3d.md), [crank.md](features/crank.md)) |
| 47 | The surviving fittings at measured sizes: pillar pins, the block beside k1, the bridge over d1; what stays undrawn listed ([back-gearing-3d.md](features/back-gearing-3d.md), [frame.md](features/frame.md)) |
| 48 | The crank's knob, designed by the owner; wood or bronze (`knob`) ([crank.md](features/crank.md)) |
| 49 | The parts audit: 255 parts read against the reference set ([testing.md](testing.md#the-parts-audit)); render-tagged sizes sourced or tagged chosen; accuracy rescored |
| 50 | Sizes from the papers for pins, slots, walls, plates and twelve of the Moon phase cylinder's sizes (`PublishedSizesTests`) |
| 51 | The CT checks, no part moved: readings that agree tested as data (`FragmentACTReadingsTests`); six redraws split off as step 52 |
| 52 | The CT redraws: Spokes B and D, the short pillars, b1's brackets, the spacer under d2, Fragment D's arbor, the guiding pin (`CTRedrawsTests`; [frame.md](features/frame.md), [front-gearing.md](features/front-gearing.md)) |
| 53 | The design lock: a generated manifest of every drawn part, `DesignLockTests`, the `design-lock` tag ([design-lock.md](features/design-lock.md)) |
| 54 | Batch-end checks, kept lean; `v0.6` released |
| 55 | The views reworked: View → Colors, the View menu in groups, a Mechanism menu, the Settings panel in tabs ([evidence-view.md](features/evidence-view.md), [window-and-commands.md](features/window-and-commands.md)) |
| 56 | Credit on exports: every picture written carries the reconstruction's credit and its record ([export-credit.md](features/export-credit.md)) |
| 57 | M1 and M2 Macs: the studio light as half floats; `v0.7` a pre-release ([lighting.md](features/lighting.md), [releases.md](features/releases.md)) |
| 58 | Materials research in `docs/research.md`, "Materials and workmanship" |
| 59 | Ambient occlusion, on by default ([lighting.md](features/lighting.md)) |
| 60 | Soft shadows from the studio's lights, on by default ([lighting.md](features/lighting.md)) |
| 61 | Colors: lightly toned bronze, dark bronze pointers and Main Plate, iron pins ([materials.md](features/materials.md)) |
| 62 | Finishes: faint marks of how each part was made, View → Finishes ([finishes.md](features/finishes.md)) |
| 63 | Age as a setting: freshly polished, lightly toned or used, the default ([age.md](features/age.md)) |
| 64 | Batch-end checks covering batches 7 and 8: the docs pictures re-made; `v0.8` a pre-release |
| 65 | Rules for the web version in `ArchitectureTests` and `make-app.sh` ([releases.md](features/releases.md)) |
| 66 | Stricter tests, each proven on a planted fault |
| 67 | Batch-end checks and v1.0: every doc read against the code, a fresh-eyes review, `v1.0` released |
| 68 | The toolchain and size gate: Swift 6.4.2 for WebAssembly, the readout in a browser matching `--readout`; Foundation out of Mechanism and ModernSky (20.3 MB to 2.75 MB) ([web-core.md](features/web-core.md)) |
| 69 | Portable Geometry: our own TrueType reader in place of Core Text and Core Graphics (every ordinary letter point for point as before), the four drawn letters as computed outlines (manifest re-approved), the labels in Routed Gothic Narrow; Foundation and `simd` moved to step 70 ([lettering.md](features/lettering.md), [labels.md](features/labels.md)) |
| 70 | Baked letter outlines: both fonts' outlines compiled into Geometry by `scripts/bake-fonts.sh`, no font file shipped, the labels' as "Antikythera Labels"; Foundation and `simd` out of Geometry ([lettering.md](features/lettering.md)) |
| 71 | The Scene module's foundation: materials, finishes, age, cut, camera, draw items and the views' choices moved out of the Renderer and App into a platform-neutral module, with its own `Transform`; `SceneTests`; the step split, 72 placing the parts ([web-core.md](features/web-core.md)) |
| 72 | The parts placed in Scene: every part's place for a moment, the exploded view, the labels, the parts filter and the design manifest moved from the App; Scene's `MeshList` numbers every mesh and the renderer copies it to the GPU; `Transform` with Apple's turns to the last bit; `DesignLockTests` in `SceneTests`, with no GPU ([web-core.md](features/web-core.md)) |
| 73 | The core in WebAssembly: WebCore, a seventh module, hands the readout, meshes, parts and design manifest to JavaScript; `Web/core/` builds one 3.24 MB (gzipped) file and `check.sh` compares it with the Mac; step 68's probe folded in ([web-core.md](features/web-core.md)) |
| 74 | Batch-end checks and v1.0.1: the code and docs changed since v1.0 read; the web core refuses inputs WebAssembly would wrap ([web-core.md](features/web-core.md)) |
| 75a | The renderer in WebGPU, studio-lit: the Metal shaders ported to WGSL, the studio light decoded and blurred, materials, finishes and age, 4× multisampling; `Web/index.html` draws the front at a date; `check.py` compares four views with the Mac's in Chrome; `UniformLayoutTests` ([web-renderer.md](features/web-renderer.md)) |
| 75b | Ambient occlusion and shadows in WebGPU: the Mac's occlusion passes, shadow lights, 4096² maps and soft edges ported; `check.py` with both on and at the reference pictures' dates and options; `UniformLayoutTests` covers their structs ([web-renderer.md](features/web-renderer.md)) |
| 76a | The web viewer: the Mac window's bar but Settings, the crank knob, running, keys, orbit, pan, zoom and pinch; WebCore holds the date and moves it as the Mac's commands do (`ShownMoment`), with `DateEntry`, `ShownDates` and `Run` moved into Mechanism; no Web Worker ([web-viewer.md](features/web-viewer.md)) |
| 76b | Published: the Linux CI (the portable modules' tests, `check-docs`, `check-tests`, the core built and checked against the Mac's stored readouts) and the web viewer on GitHub Pages from `main`; the readout tests that need no App moved to MechanismTests; `UniformLayoutTests` left to the Mac ([ci-and-site.md](features/ci-and-site.md)) |
| 76c | Scene tests on Linux: the App tests that only read the scene's parts moved to SceneTests, so the Linux CI covers where every part goes; `core.js`'s hand-copied constants and word offsets held to Swift (`CoreLayoutTests`); `check.mjs`'s manifest within the slack; the Linux test folders' imports checked ([testing.md](testing.md)) |
| 76d | Safari and iPhone measured: a benchmark and test settings from the address (`?bench`, `?shadows=off`, which never makes the shadow maps, `?occlusion`, `?dpr`, `?blur`, `?msaa=1`); the blur free, and Safari's slowness all from shading every sample under multisampling ([web-viewer.md](features/web-viewer.md#measuring-its-speed)) |

## Batch-end checks

One line per batch: what came back and where it went. The detail is in each batch-end merge.

- **Batch 10 (step 74, 2026-12-14):** aimed at what changed since v1.0, as step 67 had read
  everything (recommended, owner OK'd, 2026-12-14). Fresh-eyes code review (Opus) of the code
  since v1.0, 10 points: 3 fixed (`core.js` refuses numbers WebAssembly would wrap; WebCore
  refuses a wrong option count or long date before reading, which trapped the core, with a
  refusals check in `check.mjs` shown failing on the planted fault; a parts-filter test that
  GPU noise alone could pass), 7 moved into steps 75 and 76 (the web core's hand-kept
  layouts and loose ends; recommended, owner OK'd, 2026-12-14). Docs: the 57 changed since v1.0 read by 4
  Sonnet readers, 16 points: 9 corrected, 7 not taken (step numbers as history in
  `how-it-works.md`, `testing.md`, `ASSETS.md`, `accuracy.md`, and the step-68 probe's sizes in
  `web-core.md`, left as before). No outside review (offered before batch 11, owner,
  2026-12-14). A full run 677 tests in 32.4 s, so no hunt for slow tests. Renders, readouts and a
  movie at both ends of the date range looked right; `Web/core/check.sh` all same.
  `scripts/compare-outputs.sh` v1.0 against v1.0.1: 11 of 25 outputs differ, all holding
  lettering, labels or the Callippic scale (the manifest's changes only in lettering). `state.md`
  303 → 298 lines (the Now lines; the batch order a pointer to this file), `plan.md` 465 → 476 (this note). Accuracy unchanged.
- **Batch 9 (step 67, 2026-12-14):** the whole docs audited, as batch 6 had left for this step:
  9 Sonnet readers over the README, `how-it-works.md`, `testing.md`, `howto.md`, `ASSETS.md`, the
  changelog and all 44 feature pages; about 90 points, nearly all corrected (most of them build
  history a stranger can't use, a dozen wrong numbers or descriptions: the dome's height, the
  video's speed now measured, the `--connections` sample, the View tab's groups); 4 not taken
  (old changelog sections left as they were released; a Parapegma quote that is the edition's,
  not the translation's; "Not verified" lines kept as honest limits); 2 in shared template text,
  noted in `docs/tweaks.md`. Fresh-eyes code review (Opus), 7 points: 2 fixed (the saved-settings
  test now sets a non-default age; `CalendarDate`'s range start), 2 parked under Tools in
  `docs/ideas.md` (Mechanism's defaulted options; the mean Sun by separate routes), 2 to
  `docs/bugs.md` (a window movie ignores the single-parts filter; a record's reset rounded to
  the second), 1 already parked ("One value for the look"). No outside review (Gemini's of
  2026-12-13 stands). Full runs 661 tests in 28.5 to 28.9 s, so no hunt for slow tests; one
  flaky failure (`MovieTests/windowWritesAMovieFromItsCamera`, in `docs/bugs.md`). Renders,
  readouts and a movie at both ends of the date range looked right. `state.md` 272 → 270 lines
  (the Now lines; the rules naming their tests left in place this time), `plan.md` 444 → 458 (this note).
  Accuracy unchanged.
- **Batch 8 (step 64, 2026-12-13), covering batch 7:** kept lean: the code and docs changed
  since v0.6 read, no outside review (Gemini's of the same day was done in two light sessions).
  Fresh-eyes code review, 8 points: 4 fixed (the shadow-map test compared with fresh maps and
  Restore Defaults' look with a launch's, each proven on a planted fault; the maps drawn again
  after a failed GPU buffer; the control channel's listener closed by its own thread;
  `Finish.boards` capped), 4 parked under Tools in `docs/ideas.md` (one value for the look; the
  Swift and Metal structs' layout; materials matched by value; lettering failing silently).
  Docs read by 4 readers: 17 places corrected, history wording left. All 34 docs pictures
  re-made, their recipes given `--credit off`. A full run 654 tests in 28.0 s, so no hunt for
  slow tests. `state.md` 298 → 295 lines (the Now lines, two rules moved to their pages'
  Decisions with their tests); `plan.md` 477 → 457 (batch 8's section). Accuracy unchanged.
- **Batch 6 (step 54, 2026-12-13):** kept lean: only what changed since v0.5 was read (step 67 audits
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
