# Tweaks

<!-- template:start intro -->
Tiny changes noticed while using or reading the project: a default, a label, a range, a stale
comment. They are done together in a `/light-step` session. An entry says what was seen, where and when, and what to do. A finished tweak is deleted from here in the
commit that makes it. Bugs are in [bugs.md](bugs.md); bigger ideas in [ideas.md](ideas.md).
<!-- template:end intro -->

- **The About panel doesn't credit the English translations** (**Planned: step 51**; 2026-12-10, step 27k, seen in
  v0.5's `--version`): it names the reconstruction, the studio light and Lepine, but not IJ2019's
  (CC BY 4.0) or IAM2016's (CC BY-NC 4.0) translations the Lettering setting shows. To do: a line
  for each in `AboutPanel`, as `ASSETS.md` credits them.
- **The Callippic pointer is pale bronze** (**Planned: step 50**; 2026-12-08, step 21's outside review):
  `BackDialPointers.swift`, `dial.isHypothetical ? .paleBronze : .darkBronze`, where the front's
  hypothetical pointers (true Sun, Dragon Hand, lunar-day) are `.darkPaleBronze`. Readable as it
  is (rendered at 205 BC August 25, plain and evidence view). To do: `.darkPaleBronze`, and show
  the owner the changed `back-quarter-year` reference image before re-approving it.
- **A doc picture shows the solid display discs** (**Planned: the light session before step 49**;
  2026-12-10, step 28): `ring-markings.png` was captured from the window with a camera, before
  step 28 opened the rings and added the Moon's disc and before step 29 turned the zodiac the
  right way out (`parapegma.png` was re-captured then; `exploded-view.png`, the other picture
  this entry named, was re-rendered in step 31). To do: re-capture it with the recipe its page
  gives (or find one), and look that the caption still holds.
- **The cutaway picture is from before the case** (**Planned: the light session before step 49**; 2026-12-09, step 24's docs check):
  `docs/features/cutaway-view.png` was made in step 19b with the recipe `train all`, `cutaway
  half 90`, `camera 70 15 110 0 0 15`, `capture`. Steps 31, 32, 33 and 35 re-captured it with that recipe
  at the epoch (the window's frame scaled to 960 × 570), for the moved back gears, the hollow
  tubes, the packed back layers and step 34's solid gears: it frames the center tubes,
  with the Earth's dome and without the case. Step 34 did not re-capture it, so it still shows
  gears with spokes: the window opened at a saved tall frame, and no command sets its size.
  To do: find a recipe that shows the case too,
  re-capture, and write the recipe under the picture.
- **The dome is missing from some lists of plates** (**Planned: step 50**; 2026-12-10, docs tidy, widened by an outside
  review; the app's usage and help and the Settings table got it in step 27k): `Plate.earthDome`
  (`dome`) works, but `scripts/control.sh`'s help, `README.md`'s View bullet and
  `docs/features/case.md`'s `control.sh` sample line still leave it out (its `--render` lines got it
  in step 28). To do: add it there; better, build
  the usage and help lists from `Plate.allCases` (as `Plate.names` already is).
- **UK spellings to US** (**Planned: the light session before step 53**; owner, 2026-12-10: fix all, no automated check): about 140 places in
  code, tests and docs: moulding (also the part name "Front Cover moulding" and the identifiers
  `frontCoverMoulding`, `mouldingDepth`…), labelled, cancelled and cancelling (also the replies
  "cancelled …" and "Cancelled: nothing was kept."), greyed, licence, colour; `CLAUDE.md`'s own
  "labelled" too. Leave `docs/research.md` and quotations from the papers (F2021's "centre") as
  they are. A part name is a key in the code: rename with a script over quoted names, as step
  20a did, and run the full tests.
- **Small hardening, from an outside review** (**Planned: the light session before step 53**; 2026-12-10, each checked in the code; none seen
  failing):
  - `Shaders.metal`: `max(fwidth(c), 1e-6)` before the cut-face `smoothstep` (undefined when its
    edges are equal) and `1 / max(dfg.y, 1e-4)`.
  - Typed dates: `CalendarDate` accepts "T2026-12-06" and "2026-12-06TTT" as midnight (empty
    pieces dropped), and `DateEntry` takes "+5:+3" as 05:03 and "+6" as a day (`Int("+5")`):
    refuse them.
  - `ControlChannel`: a line over `maxLineLength` is cut and still run; refuse it instead. Add a
    send timeout (`SO_SNDTIMEO`) so a client that never reads can't tie up a thread.
  - `VideoExportSheet`'s save panel offers only .mp4 for H.264 and HEVC, though `Movie` writes
    .mov too.
  - Tests: `CutawayTests` (an `Issue.record` in the `guard case .video` else, and wait for the
    cancelled video's task), `try!` to `try` in `FrontDialTests` and `CutawayTests`,
    `MovieTests` removes its temp folder, `ModernSkyTests` `#require`s rows before indexing,
    `ControlChannelTests`' fixed 200 ms sleep.
  - Scripts: `relight-ptm.swift` checks the file's length against its header and the result of
    `CGImageDestinationFinalize`; `control.sh` refuses `--socket` without a value and makes
    `video`'s path absolute as `capture`'s is; `make-release.sh` removes its temporary files in
    the `EXIT` trap.
- **Credit the Aegean font in the About panel** (**Planned: step 51**; 2026-12-10, an outside review): it is public
  domain, so no credit is required; the README credits it, and the panel credits the CC0 studio
  light, so for consistency add George Douros's Aegean there.
- **Lighter docs, as the template now asks** (**Planned: the light session before step 53**;
  2026-12-11, the template update to 896cfda): trim `docs/testing.md` to what each suite covers
  and doesn't, not each test's assertions; cut finished-step detail from `state.md`'s "Now" to
  one line a step at most, after checking each fact is on its feature page or in
  `docs/plan.md`; then lower `STATE_LIMIT` in `scripts/check-docs.py` from 28,000 towards the
  template's 16,000, once the file fits.
- **Two docs pictures are out of date** (**Planned: the light session before step 49**;
  2026-12-10, step 31, noticed while regenerating the back's pictures):
  `docs/features/layout-front.svg` predates steps 28 and 29 (q1's circle is drawn 2.90 mm in
  radius, not 4.82, and the Parapegma's letters have moved since), and `docs/features/crank.png`,
  a crop of the side view, predates step 31's moved back gears and step 33's shallower back half. Fix: `--layout front.svg --face
  front --date -204-05-12T13:21`, and the crank page's `--render` line, cropped as before.
- **Pictures from before step 32's wider arbor and tubes** (**Planned: the light session before
  step 49**; 2026-12-11, step 32): step 32 re-made the pictures where its change shows
  (`main-drive-wheel`, `front-gearing`, `back-gearing-3d`, `frame`, `exploded-view`,
  `cutaway-view`, the Moon train's layout drawing). Left as they were, the difference being a
  few pixels at the center (the central arbor's end 4.2 mm across where arbor b's was 2 mm, the
  inner rings' hubs a little wider): `one-train.png` (a window capture; its page gives no
  recipe), `labels.png`, both `circular-plate` pictures and the front
  dial's pictures (`evidence-back.png` was re-made in step 33). Step 33's packed back gears
  show in `one-train.png` and `labels.png` too. Step 34 re-made `one-train.png` (its recipe is
  now under it), `labels.png` (the page's command, cropped by eye) and both `circular-plate`
  pictures. To do: re-make the front dial's pictures.
- **Pictures from before step 38's moved pin gears** (**Planned: the light session before step
  46**; 2026-12-11, step 38): step 38 re-made `front-gearing.png` and `main-drive-wheel.png`.
  Not re-made, and not checked for how much they differ: the other pictures that show the
  gearing between b1 and the Strap or the tubes (`cutaway-view.png`,
  `one-train.png`, `labels.png`, `layout-train-moon.svg`). To
  do: re-make each with its page's recipe. Step 39 re-made both `circular-plate` pictures and
  moved the superior planets' gears, which show in the same four pictures and in any drawing
  of Mars's, Jupiter's or Saturn's train.
- **Pictures from before step 40's Moon phase cylinder and taller cover** (**Planned: the light
  session before step 49**; 2026-12-11, step 40): step 40 made the two `moon-cylinder` pictures, and step 41 the cylinder's four (the rod across
  the front is now the default, so every picture below shows the older arrangement too).
  Not re-made: every picture that shows the front's middle or the Front Cover (`front-dial.png`,
  whose caption says so, `ring-markings.png`, `lunar-ring.png`, `planets.png`, `covers.png`,
  `case.png`, `evidence-dials.png`, `front-cover-inscription.png`, `labels.png`,
  `cutaway-view.png`, `one-train.png`, `layout-train-moon.svg` (`exploded-view.png` was
  re-made in step 44), the
  README's picture if it shows the front). To do: re-make each with its page's recipe.
- **Pictures from before step 42's pointers, stones and rays** (**Planned: the light session
  before step 49**; 2026-12-11, step 42): no docs picture was re-made. Every picture of the
  front dial shows the shorter Dragon Hand, the Moon pointer across the zodiac, the smaller
  stones, the bare golden sphere and three arms to a ring: the list in the entry above, with
  `front-gearing.png` and `circular-plate.png` if they show the rings' arms. To do: re-make
  each with its page's recipe, together with that entry's.
- **Pictures from before step 46's fittings** (**Planned: the light session before step 49**;
  2026-12-12, step 46): no docs picture was re-made. `crank.png` shows a1 as a thin disc on a
  3 mm axle; `main-drive-wheel.png`, `front-gearing.png` and `single-parts.png` the smaller
  hub with small rivets and the round fixed tube; `back-gearing-3d.png`, `evidence-back.png`,
  `one-train.png`, `exploded-view.png` and `cutaway-view.png` the thin arbors, the narrow
  bridge over k2 and the thin axle; `layout-train-moon.svg` lists "arbor k1" and "arbor k2",
  now the lunar table stud; `circular-plate.png` and `circular-plate-gearing.png` the studs
  without their pins. To do: re-make each with its page's recipe, with the
  entries above.
- **One-train view leaves out a part's small fixings** (**Planned: the light session before step 49**; 2026-12-11, step 36's review): it draws a
  train's parts and what holds them (`Trains.drawn`), so nothing held by nobody else is drawn:
  the pillars' retaining pins, the cross pin of r1's arbor, the pin through Spoke D's block (step 38), the rivets joining Venus's disk to
  r1, the D-plate's letters, Spoke C's bearing ring, and, since step 16b, b1's central disk and
  spoke rivets. Their holes show empty (`train venus`: the Strap's hole with the arbor's tip and
  no pin). To do: also draw a part that is held by a drawn part and turns with it, and check
  `OneTrainTests` and the `one-train.png` picture.
  Step 40's Moon phase cylinder spacer is left out the same way (`--train moon`).
- **A capture can catch the window part-way through an easing** (2026-12-11, seen after step
  38): with the window behind other windows, `explode 1` then `capture` two seconds later gave
  a half-exploded picture; six seconds later it had settled. Until looked into, take a second
  capture and compare. To do: find out whether a hidden window eases slower than its second,
  and either make `capture` wait for the easing or say so in `docs/howto.md`, "Checking it
  works".
- **`--render` can't look closely at a part** (proposed for the light session before step 49,
  not yet agreed; 2026-12-11, step 38a's check): it takes `--view front|back|side` only, so a
  close-up of one small part (the D-plate's letters, 2 mm high) needs a window, `camera` and
  `capture`. To do: a `--camera <yaw> <pitch> <distance> [<x> <y> <z>]` option for `--render`,
  read as the `camera` command is.
- **The pillar pins at FJ2012's thickness** (proposed for the light session before step 49, not yet agreed; 2026-12-11, from a search of the papers'
  measurements): `FrontLayout.pillarPinDiameter` is 0.9 mm (chosen); FJ2012 §4.2.1 and §4.2.2
  give "Pin thickness: 1.0 mm".
- **The pillar pins resting on the plate** (proposed for the light session before step 49, not yet agreed; 2026-12-11, the same search): the model leaves
  0.1 mm between plate and pin (chosen); FJ2012 §4.2 has the pin resting on the plate
  ("Shoulder to bottom of pin" equals the plate's thickness: 1.5 mm for the short pillars, 2.0
  for the long).
- **The small back pointers' thickness has a source** (proposed for the light session before step 49, not yet agreed; 2026-12-11, the same search):
  `BackDialLayout.pointerSize`'s 1.0 mm, tagged "chosen: not published", equals the Exeligmos
  pointer's "about 1.0 mm thick" [FJ2012 §2.8]. Only the tag needs the citation.
- **A worktree session can't merge the way `/next-step` says** (2026-12-11, the light session
  that folded the feature pages' old sections away): the skill has it run the two checks on its
  branch and merge with `git -C <main checkout>`, but the guard's merge check reads the pass
  records in the main checkout's `build/`, and the checks wrote theirs in the worktree's. That
  session removed its worktree and landed from the main checkout instead (owner, 2026-12-11).
  To do, in the shared template: either the guard also accepts the records of the worktree that
  has the branch, or the skill says to land from the main checkout.
