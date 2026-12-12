# Build plan

What gets built, in order. Each step ends with something the owner can see or try (or a measured
result), committed. How a finished feature works, how it was checked and why it is built that way
is on its page in `docs/features/`; what a step did is in its merge commit
(`git log --grep "Step 7c"`). Finished steps are in the table at the end.

**Status:** v0.1 to v0.5 released. Batch 6, "Fidelity", under way: steps 28 to 38 done, the back half with them (two research passes on 2026-12-11 between steps 32 and 33, whose findings the owner agreed as steps 33 and 38 and items in later steps); next is step 38a (a debugging command to show or hide single parts), then step 39 (the superior planets' gears at their full size); it ends with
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
  (`/light-step`): one is planned before v0.6's checks (step 46) and one before v1.0's (step
  50); a batch's proposal can add one before its own.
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

Every known difference between the drawn parts and the reference set
([research.md](research.md#the-reference-set-which-source-settles-a-part)), settled top to
bottom, before the release batch (owner, 2026-12-10). The order builds up, so no step undoes an
earlier one (owner, 2026-12-10, after a review of all 226 parts in seven kinds; reordered the
same day once step 30 found four back axes misplaced): the shared numbers first (step 30, done);
then the back half, where things stand before what stands there: the axes, the shafts and tubes,
the layers' depths, the gears on them, the pointers, b1's details, and the plate's markings
last; then the front half from the back forwards: the gearing between b1 and the Strap, the
planets' gears behind the Circular Plate, the Moon phase
cylinder and the cover in front of the dial, the pointers and stones, and the alternative
moon-phase gears; then the whole machine: the case's clearances after the last part has moved,
evidence tags after every part exists, and an audit to close. Before batch 7 because the credit
line on exports (step 48) reads the evidence tags. Seventeen steps before its checks, far past
the 3–5 rule, kept together as one batch (owner, 2026-12-10), with a full `scripts/test.sh` run
and a look at every reference picture after step 37, when the back half is done. Renumbered in
whole numbers on 2026-12-10 (owner), and again on 2026-12-11 when the research passes added
steps 33 and 38: that day's 33 to 36 became 34 to 37, and 37 and every later step moved up two.

- **30 — The open numbers settled:** done (table below). What it found is in
  [research.md](research.md#dimensions-and-rendering-references) and in the steps that use it:
  31 (axes e, c, d and f), 32 (the central arbor), 39 (the layers, partly known) and 40 (the
  Moon cylinder; the moulding).

The back half:

- **31 — The back axes where Fragment A has them:** done (table below).
- **32 — Shafts and tubes at their sizes** (owner, 2026-12-10): done (table below). What it found is in step 38
  (Venus's idler stood nearer the axis than the 2021 model has it, so the inner four tubes have
  0.35 mm walls until then) and in steps 36 and 44.
- **Two research passes** (owner, 2026-12-11; no code, not numbered steps): the back half
  measured on Fragment A's CT and Mercury's and Venus's gears on the 2021 figures; then F2021
  and F2021-SI read line by line against what the app draws. What they found is in
  [research.md](research.md#dimensions-and-rendering-references) ("Depths and places on the
  CT", "Mercury's and Venus's gears in the 2021 figures", "The 2021 text read line by line
  against the model") and on the feature pages' "Known limits". The axes, the layers' order,
  the Main Plate, and every count, train and published size hold. The owner agreed what
  differs on 2026-12-11: steps 33 and 38, and items in steps 34, 36, 39, 40 and 41, each
  marked with that date. Two small records are in `docs/tweaks.md`. Not drawn (owner,
  2026-12-11): the curved plate soldered behind the Zodiac scale [F2021-SI §5.5.1], whose
  shape is shown only in a CT slice (Fig. S15).
- **33 — The back layers at the fragment's depths** (owner, 2026-12-11, from the CT pass):
  done (table below). What it found is in step 38 (a 0.02 mm hair between faces kept the
  labels and the exploded view's order test working) and step 43 (the exploded view no
  longer separates the packed back gears).
- **34 — The back gears as found** (owner, 2026-12-10): done (table below). What it found: on
  the CT e4's rim is about 8 mm wide, not the 6 seen in passing, and a 50-tooth gear inside it
  stands about 24 mm from e, where k1 is drawn at a chosen 26.0; a block shows inside the ring
  ([research.md](research.md#dimensions-and-rendering-references), "Depths and places on the
  CT"). Neither is in a step.
- **35 — The spiral pointers' cap and bracket** (owner, 2026-12-10): done (table below). What
  it found: the Back Cover stands 3.7 mm further back, so the case is that much deeper, before
  step 43 checks its clearances; and the two spiral pointers can stand in the same place where
  the slots end (`docs/bugs.md`), which step 43 takes.
- **36 — b1 and Fragment D in finer detail** (owner, 2026-12-10): done (table below). What it
  found: r1's arbor is 5.2 mm across on [F2021-SI Fig. S14], not the 1.2 mm chosen in step 7c,
  and its end needs a hole in the Strap; both follow r1's place, for step 38. Two things parked
  (`docs/tweaks.md`): no docs picture was re-made, which step 38 takes, and one-train view
  leaves out the new pins and rivets, for the light session before step 46.
- **37 — Back markings corrected** (owner, 2026-12-10): done (table below). What it found:
  Iversen's drawing has the Saros scale's last strip as wide as the others, and its whole dial
  about 2 mm smaller than the model's, so the strip was kept and the Back Plate Inscription's
  lines 20 and 22 stay squeezed (owner, 2026-12-11:
  [research.md](research.md#dimensions-and-rendering-references), "The Saros dial on Iversen's
  drawing"). The back half's check after it: the full `scripts/test.sh` passed and every
  reference picture was looked at.

The front half, from the back forwards:

- **38 — The gearing between b1 and the Strap as the 2021 text has it** (owner, 2026-12-11,
  from the two research passes): done (table below). What it found: with the two joins a hair
  apart (0.02 mm, as step 33's back gears) the exploded view's order test passes, so its front
  half was not reworked; step 43 still settles how packed layers come apart. Mercury's idler's
  and pin gear's arbors now end 1.0 mm in front of the Strap, near Spoke B, inside the space of
  the Circular Plate's first layer: step 39, which tries Mars's train in that layer, must keep
  clear of them (`CircularPlateLayoutTests/nothingCollides` has them). Other pictures that show
  this gearing were not re-made (`docs/tweaks.md`, the light session before step 46).
  Looked at again after the merge (2026-12-11), one train at a time and exploded: the
  D-plate's round end and its narrowing were seen from behind; its lobe end, the idler's
  bearing and the letters were not (step 38a); both exploded-view bugs were seen
  (`docs/bugs.md`).
- **38a — Show or hide single parts** (recommended, owner OK'd, 2026-12-11, after step 38's
  check: the D-plate lies under the Strap with r1 and Venus's disk behind it, and no command
  hides one part): a debugging command over the control channel and for `--render` that draws
  only the parts named, or leaves the named ones out, by the names `Connections` gives every
  drawn part (`hide Strap`, `only D-plate`). Small, one session, before step 39 so the front
  half's later steps can look at each part they change. To settle in the proposal: the
  command's words, and whether the window gets it too or it stays a debugging aid. Done when
  the D-plate's whole outline, its lobe end and its letters are seen in a picture, which step
  38 could not show (below).
- **39 — The superior planets' gears at their full size, if they fit** (owner, 2026-12-10, from
  a review of the gears against the reference set): Mars's train is drawn at module 0.38 and
  Jupiter's slot and output gears at 0.40, finer than any surviving gear (0.42 to 0.58 [F2021-SI
  Table S8]), because step 7e's layers put Mars's train beside Jupiter's slot gear. F2021-SI
  Fig. S23a draws every one of these gears at about 0.5 (measured against the plate's edge, by
  eye: Saturn's 86 about 22 mm in radius, Mars's 80 about 20, Jupiter's 65 about 16.6, Mars's 38
  about 9.7) in the places ours have, so the difference is the layers, which the text doesn't
  give (five between the Strap and the plate [F2021-SI §6.2.2]). To try: Mars's train in layer
  1 beside the true Sun's follower, leaving Jupiter's slot and output gears alone in layer 3; in
  plan the gears' circles then clear at 0.5 (arithmetic only). It breaks a rule of step 7e's own
  stud design, chosen, not published: Mars's pin gear must be the one nearer the plate
  (`CircularPlateLayout.slotLayer`, `studHubRadius`), so the studs are reopened with it. The 2021
  model's own layer order is partly known (step 30,
  [research.md](research.md#dimensions-and-rendering-references)): [F2021 Fig. 6b] shows every
  slot gear on the Strap's side of its pin gear, where ours has Saturn's the other way round,
  and each stud ending in a pinned boss; the rest would need Supplementary Video S1 (in
  hand, below). Done when the search, rerun with the follower's layer allowed, either gives modules
  inside the surviving range, or shows none fits and `circular-plate.md` says why. The front
  pictures are re-approved if anything moves.
  - The paper's three videos are in hand since 2026-12-11, as screen recordings (owner;
    `ASSETS.md`). Claude proposed (2026-12-10), not yet agreed: the layers follow the 2021
    model where Video S1 shows them (it adds the Circular Plate's gears planet by planet from
    about 0:40 to 1:40); the step's proposal reads it first.
  - **Jupiter's pin gear straight out along Spoke B** (owner, 2026-12-11, from the
    line-by-line reading), as [F2021-SI Fig. S23a] draws it and its caption says ("outputs
    aligned on the spokes of b1"), not turned 235° (chosen, step 7e). Tried and undone:
    Jupiter's 45 and 43 then overlap by 0.21 mm, so it goes in with this step's new layers; if
    no layer order clears it, `circular-plate.md` says why.
- **40 — The Moon phase cylinder as Fragment C has it** (owner, 2026-12-10, noticed in step 28;
  rewritten the same day from the text, under the reference set): today the sphere rides on the
  Moon pointer, 20 mm out (`FrontDialLayout.moonSphereRadiusOut`, chosen at step 6b), and the
  Moon disc is a flat 69 mm one measured on Fig. 7 that turns with the pointer. The 2021 text
  has it the other way round: the cylinder carries the sphere and the pointer is attached to
  the cylinder [F2021-SI pp.8–9], and the cylinder survives in Fragment C [W2006 p.326;
  IAM2016 §3, pp.73–74]: a disc with a raised rim 1 mm thick, a 2.7 mm squared center hole, and
  a 7.6 mm hole at the outer edge, touching the rim, where the sphere sat. So: the Moon disc
  becomes that cylinder at Wright's size, about 60 mm across with a rim about 6.3 mm high
  (owner, 2026-12-10, step 30), the sphere in its edge hole, the pointer fixed to the cylinder,
  the phase axle and q1's place following; the Moon disc's evidence class raised from what
  survives; the Earth's dome kept on it. With it, the Front Cover's moulding standing 38.3 mm
  from the Dial Plate, Fragment 3's height as read in step 30 (owner, 2026-12-10; today 25.0 mm,
  `Case.mouldingDepth`, chosen: the least that clears the dome). At 38.3 mm the cover has about
  13 mm more room, enough for the cylinder's rim and for Fig. 7's taller dome, which reopens
  "the dome only as tall as q1 needs" (owner, 2026-12-10, step 28) with a new reason, put to the
  owner in the proposal. To settle there too: how the cylinder sits inside Mercury's ring
  (today's inner edge, 34.5 mm, is measured on Fig. 7); and how wide the frame is, since its
  section spreads about 28 mm at that height by [F2021-SI Fig. S5b]'s proportions, which round
  the 128.8 mm plate would be about 185 mm, wider than the Dial Plate. The front pictures are
  re-approved. Before step 42, so Carman & Di Cocco's gears are drawn to the sphere's final
  place.
  - **The spacer on the back of the cylinder** (owner, 2026-12-11, from the line-by-line
    reading), between it and the Dragon Hand, whose soldered trace survives in Fragment C as
    a part-circle round the axis [F2021-SI §5.5.2, Fig. S16d]. Its size isn't given: chosen
    in the step.
- **41 — The front pointers and stones at Fig. 7's sizes** (owner, 2026-12-10, from the review
  of the indicators): sizes and shapes the text doesn't give, measured on [F2021 Fig. 7] at the
  paper's full resolution, scaled by the dial's 81 mm edge (by eye, to about 0.5 mm; measured
  again in the step):
  - **The Dragon Hand to the zodiac's inner edge:** both ends reach about 67 mm; today 49.4 mm,
    the Sun ring's edge (chosen, step 7b).
  - **The Moon pointer to the zodiac's inner edge,** about 68 mm; today 73.4 mm, across the
    zodiac. The true Sun's pointer, about 74 mm on the figure, stays.
  - **The stones:** the planets' about 4 mm across (today 3.0), the opposition stones about
    1.6 mm (1.2), the golden sphere about 5 mm (3.0).
  - **Rays round the golden sphere** (owner, 2026-12-11, reversing "not copied" of 2026-12-10,
    which took the text's "ray" to be the pointer): the text names them apart ("with 'ray'
    and 'pointer'" [F2021 p.2]), leaves line 22 open ("a sunray of some sort or ... a pointer"
    [F2021-SI p.5]) and has the Sun "portrayed with a 'ray', as in many mediaeval astronomical
    clocks" [F2021-SI p.9]. A ring of rays, its shape and size measured on Fig. 7.
  - **Four arms to a ring** (owner, 2026-12-11), as [F2021 Fig. 5c, d] draw them; three today
    (chosen, step 28).
  - **The Dragon Hand on a disc** on the end of the nodes' tube (owner, 2026-12-11), as [F2021
    Fig. 5b, 6f] draw it, its size measured on Fig. 6f; a narrow hub today. From the front
    the Moon's disc hides it.

  Checked and left as they are: the front pointers' widths (FJ2012 §2.8's 2.0 × 1.2 mm was that
  paper's choice for its 2012 model, not a measurement), the spiral pointers' full length
  (unpublished; chosen in step 35 to pass through the bracket and a millimeter on), and the calendar ring's one peg (IAM2016
  argues for one; no size is published).
- **42 — Carman & Di Cocco's moon-phase gears drawn** (owner, 2026-12-10: their setting exists,
  so v1.0 shouldn't ship it with no gears drawn). With them in the Moon's train, check that
  `--train moon --moon-phase carman-di-cocco` is titled "(hypothetical)" again: today the
  train ends at the sphere with "nothing drawn turns it" and no hypothetical gear (step 21's
  outside review, parked here).

The whole machine:

- **43 — The case in the exploded view** (owner, 2026-12-10: the two case bugs in `docs/bugs.md`,
  from step 24's review): how the case comes apart, decided in the proposal, so the Main Plate no
  longer passes through its battens nor the Back Cover's bolts through the walls, and the test that
  no part passes another extended to the case's parts; and every turning part checked against the
  case's walls, ledge and battens over `CoverClearanceTests`' dates and options.
  With it (owner, 2026-12-11, from step 33): **the packed back gears pulled apart.** The view
  separates parts by depth, and since step 33 the back gears share depth as in the fragment, so
  the gearing behind the Main Plate comes apart in a few groups, not gear by gear. To settle in
  the proposal: what separates gears that share depth (the 2008 diagram's rows,
  `BackLayout.layers`, are at hand; the front's packed layers after step 38 need the same
  answer), and how the arbors stretch between them. `exploded-view.md` and its picture redone.
  With it too (recommended, owner OK'd, 2026-12-11; `docs/bugs.md`): the two spiral pointers,
  which stand in the same place where the slots end while both wait for a reset. To settle in
  the proposal: what the original did there (nothing published says), or a known limit.
  - Claude proposed (2026-12-11, step 38's review), not yet agreed: with it, the two
    exploded-view bugs step 38 left in `docs/bugs.md`: Mercury's arbors stretching past the
    Strap, and Spoke D's block keeping the first three layers on b1 together.
- **44 — Evidence tags corrected** (owner, 2026-12-10, from an outside review; after every
  part exists in its final form, so no tag is set on a part a later step rebuilds): the crank
  axle reconstructed (only a1's socket survives); the r1
  arbor (Fragment D, F2021-SI §5.4), the fixed tube (F2021-SI §6.2.6) and the k1 pin
  (FJ2012 Fig. 9) raised; arbor p and the Callippic arbor hypothetical; the two Parapegma rivets
  named apart, only the one at the midpoint of PP2's upper edge (Fragment 20) surviving [IAM2016
  §3.9]. Unchanged under the "any piece survives" rule: the pillars and the Exeligmos pointer. The
  Metonic pointer's bracket and cap, on this list at first, were raised in step 35, which built them.
  The back scales' dividers are split only if a source lists the surviving cells.
  `evidence-view.md` updated with it.
  - Claude proposed (2026-12-11), not yet agreed: the central arbor, since step 32 one part
    from b3 to the Moon pointer, classed by what survives of it: about 4.0 mm across in
    Fragment A [W2006 p.328]. Today reconstructed. Until the fixed tube is raised,
    `--connections` marks b1, b2 and the central arbor "held only by a hypothetical part".
- **45 — The parts audit** (owner, 2026-12-10): the review of 2026-12-10 done again on the
  finished batch: every part `--connections` lists, kind by kind (gears, shafts and tubes,
  linkages, frame, case and covers, indicators, markings), each number's source read from the
  code and checked against the reference set. Done when nothing is left open: every difference
  is fixed, or the owner's dated decision to leave it is on its feature page. Numbers no source
  gives stay chosen and marked so; the audit's result is a short table in `docs/testing.md`.
  - Claude proposed (2026-12-10), not yet agreed: the audit also checks every place or depth
    that was read by eye from a photograph or figure against Fragment A's CT, now in hand
    (`ASSETS.md`). Axis e stood on the wrong side from step 3a to step 30 because the review
    checked each number's source, not places against the fragment.
- **A light session before step 46** (recommended, owner OK'd, 2026-12-11), `/light-step`, not
  a numbered step: what's left in `docs/tweaks.md` and `docs/bugs.md` marked "Planned: the light session before
  step 46": one-train view drawing a part's pins and rivets, and the docs pictures the front
  half's steps left stale (`layout-front.svg`, `crank.png`, `ring-markings.png`, the front
  dial's pictures, the cutaway picture, and those step 38 left: `docs/tweaks.md`), so v0.6 ships with current pictures; and the feature
  pages' "How it was checked" and "Not checked" sections folded into "Files" and "Known limits"
  (template update `83828bd`).
- **46 — Batch-end checks and v0.6.**

### Batch 7 (v1.0) — Ready for release

What's left before strangers use it (owner, 2026-12-10): clearer views, honest exports, no
half-built setting, every Apple silicon Mac, then the checks and the first public release.

- **47 — The views reworked** (owner, 2026-12-10), after 27h so it groups every view and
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
- **48 — Credit and disclosure on exports** (owner, 2026-12-09; before v1.0, owner, 2026-12-10,
  as step 47's Bronze look shows hypothetical parts unmarked): a credit line under the date caption on `--render` stills and `--video` frames, up to three short lines, all generated from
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
- **49 — M1 and M2 Macs** (owner, 2026-12-10, reversing that morning's "not now" once the fix
  turned out small): the studio light converted to 16-bit floats on the GPU at launch, so no
  32-bit float filtering is needed and `StudioEnvironment`'s M3-only guard goes; the same
  16-bit image step 54 plans for the web. To settle in its proposal: whether the lamps' brightness
  survives half floats (measure the image's brightest pixels; else sample it by hand from the
  32-bit copy). Checked here by forcing the 16-bit path on an M3-or-later Mac against the
  reference pictures, then on M1 and M2 Macs by testers the owner knows, with a signed build
  before v1.0. Then the README, `releases.md` and `CLAUDE.md` say Apple silicon again.
- **A light session before step 50** (owner, 2026-12-10), `/light-step`, not a numbered step:
  what's left in `docs/tweaks.md` and `docs/bugs.md` marked "Planned: the light session before
  step 50" (US spellings, small hardening, the idle window's redrawing, the two label-ordering
  bugs, lighter docs). The GPU-error flake stays a watched bug, not
  reproduced.
- **50 — Batch-end checks and v1.0:** a full docs audit, a fresh-eyes review, and the downloaded
  app checked on a Mac that never built it; tag `v1.0`, the first public release. Two rules for
  the web version first (owner, 2026-12-10), with the architecture table's change in `CLAUDE.md`:
  - `ArchitectureTests` fails when Mechanism, ModernSky or Geometry uses an Apple-only framework
    (Foundation is fine). Today's uses are named exceptions, so the test passes: Core Text and
    Core Graphics in `LetteringShape` and `DrawnLetter`, and `simd` in seven Geometry files.
    Step 52 empties the list.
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

- **51 — Toolchain test:** the open-source Swift toolchain through swiftly with the Swift SDK for
  WebAssembly (with Foundation, not Embedded Swift), versions matching Xcode's Swift and pinned in
  `docs/howto.md`. Mechanism built to WebAssembly, `--readout`'s readings shown in a browser and
  compared with the Mac app's. The download's size measured. If it fails, stop and report: the
  rest of the batch depends on it.
- **52 — Portable Geometry:** our own TrueType reader in Geometry for the bundled Aegean font
  (cmap, loca/glyf with composite glyphs, hmtx, head, OS/2 cap height), replacing Core Text and
  Core Graphics; the fallback-font rescaling in `LetteringShape` removed (Aegean has every
  letter). Small helpers on the standard library's SIMD types in place of Apple's `simd`. Every
  reference picture with letters re-approved with the owner. Step 50's exception list emptied.
- **53 — The core in the browser:** an exports file (`@_expose(wasm)`) passing meshes and readings
  as plain number arrays, and our own small WASI shim in JavaScript (no JavaScriptKit).
  The front dial's depth stack and `q1Spin` (`FrontDial.swift`, `BackDialPointers.swift`, about
  100 lines of chosen depths in the App) move to Mechanism or Geometry first, so the web side
  doesn't copy them (outside review, 2026-12-10).
- **54 — The renderer in WebGPU:** our Metal renderer ported by hand to WGSL (not Three.js), so
  both look the same: checked against the Mac reference pictures within a stated tolerance, as
  two GPUs never match pixel for pixel. Our own mipmap pass, the studio image at 16-bit float,
  4× multisampling; a clear message where the browser has no WebGPU (no WebGL fallback).
  The uniform structs are written by hand in Swift and Metal (`FrameRenderer.swift`,
  `MeshShading.h`, `Shaders.metal`, `Environment.metal`) and WGSL would make a third copy: a
  test of their field offsets and sizes comes with it (outside review, 2026-12-10).
- **55 — The viewer, published:** the mechanism with the date field, the crank, Front, Back and
  Side, orbit, zoom and pan, in HTML matching the Mac app's bar. The Linux CI and GitHub Pages
  publishing set up, and `CLAUDE.md`'s "No CI" rule rewritten to match.
- **56 — Catching up:** the Settings panel, the views (plates, evidence, one train,
  exploded, cutaway, labels) and the rest of the commands, split into steps when proposed (the
  steps after it renumbered then). Video
  stays Mac-only (`docs/ideas.md`).
- **57 — Batch-end checks and v1.1:** the two tracks written into `CLAUDE.md`'s project
  sections and `docs/howto.md` (not into `/next-step`, which comes from the template).

### Batch 9 (v1.2) — Explained

Right after the web version, so the public site explains its dials from early on (owner,
2026-12-10).

- **58 — Guide mode:** a spotlight and cards (owner, 2026-12-08, replacing "each dial region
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
- **59 — Gear-train schematic:** every train from b1 to each output as a flat diagram, from the
  same tooth counts as the model, in a panel and as an SVG from the command line. Builds on step
  18's single-train layout and step 17's text rather than doing them again.
- **60 — See-through parts** (owner, 2026-12-10, from `docs/ideas.md`): the renderer drawing
  parts translucent, so a spotlit dial (step 58) or one train shows with the rest ghosted round
  it, and the exploded and cutaway views can keep their context. See-through materials drawn
  after the solid ones; weighted blended order-independent transparency (McGuire & Bavoil 2013)
  where they overlap; the coverage kept in alpha for smooth edges kept apart from a part's own
  see-through amount. On both versions.
- **61 — Batch-end checks and v1.2.**

### Batch 10 (v1.3) — Real light

Without ray tracing, so the Mac and web versions light the same (owner, 2026-12-10): WebGPU has
no hardware ray tracing, and Lepine's ray tracer moved to "Not scheduled" as a possible Mac-only
extra. Materials stay the renderer's color, metallic and roughness values, which both renderers
share. Each step built on both versions. Five steps before its checks (six until b1's finer details moved to batch 6, now step 36).

- **62 — Materials research:** what the parts were made of and how, added to
  `docs/research.md` with source tags: the alloy (to check: Price 1974, a simple tin bronze,
  cold-worked; Voulgaris et al. 2018, three alloys of copper, tin and lead, and which parts of
  Fragment A differ), how plates and teeth were worked, the case's wood. The papers named here
  come from a planning chat and are checked before anything relies on them.
- **63 — Lighting:** ambient occlusion with specular occlusion; a key light found from the
  studio image, with a soft shadow map (then `darkBronze`, which exists only because nothing
  casts shadows, reconsidered); a reflection capture from the mechanism's center, so bronze
  reflects bronze; many shifted frames combined for `--render` and video.
- **64 — Materials:** the bronze's color from published optical constants for step 62's alloy, not
  chosen by eye; finishes drawn by the shaders from how each part was made (plates hammered then
  scraped, teeth filed, oiled wood grain, lapis's gold veins, turquoise's matrix), in coordinates
  that turn with the part; no lathe marks, as the evidence is cold-worked sheet and hand-cut
  teeth; small per-part variation seeded from the part's name, stable for tests. No image files.
- **65 — Age as a setting:** new (the default) and used: slight darkening in recesses and wear on
  edges, as a working instrument would have. Not "as found" (owner, 2026-12-06, confirmed
  2026-12-10: `docs/ideas.md`, "Not wanted").
- **66 — The fragments' scans in place,** last so they are fitted to the final model and lit as
  it is.
- **67 — Batch-end checks and v1.3.**

### Batch 11 (v1.4) — Film

Video files are Mac only: the web version gets none unless asked (owner, 2026-12-10;
`docs/ideas.md`). The timeline and the guided tour run in both versions; the tour is here, not
in Explained, as it is built on step 68 (owner, 2026-12-10).

- **68 — A keyframed camera and date timeline** for videos.
- **69 — The guided tour:** on step 68's timeline, the camera moving to each of step 58's
  spotlit dials and the date run to show it working, also written as a movie (owner,
  2026-12-08).
- **70 — Batch-end checks and v1.4.**

### Batch 12 (v1.5) — The real sky

- **71 — True-sky overlay** (owner, 2026-12-10: wanted): ghost markers for where the Sun, Moon and
  planets really were, beside the machine's pointers, labelled modern. From `ModernSky`'s formulas
  (Standish's planets, good to under 0.3° over 3000 BC to AD 3000 [S1992]) plus the Sun's and
  Moon's main periodic terms [M1998 ch.25, ch.47], not VSOP87 or ELP: the machine's errors are
  whole degrees. On both versions.
  With it, the machine's error in numbers (owner, 2026-12-10): each body's signed difference,
  machine minus sky, in degrees ("Sun +0.6°, Moon −1.9°"), labeled modern, beside the markers
  and on the command line (`--readout` with the overlay's option); none outside 3000 BC–AD 3000,
  as with Re-anchor (`Anchoring`). Tested within the error bands the sky tests already use.
- **72 — Eclipse glyph times by the ZigZag Model.**
- **73 — Modern aids for the viewer's location;** needs 71 (visibility) and 72 (glyph hours).
- **74 — The uneven zodiac as a setting.**
- **75 — Batch-end checks and v1.5.**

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
  `docs/bugs.md` (now step 43), 2 not taken. Docs read: 48 points, 45 corrected, then 13 more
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
