# State

Updated: 2026-12-12 (step 52 done; next are the two light sessions before step 53)

Last workflow retro: 2026-12-12.

<!-- template:start state-rules -->
A current snapshot, rewritten at the end of every step, never appended to. How a feature behaves
belongs on its page in `docs/features/`; working rules are in `CLAUDE.md` and `docs/plan.md`.
Don't repeat those here: point to them.

Keeping it short without losing anything:
- **"Now" covers the current batch only**, and says where it stands and what's next: a finished
  step gets one line at most (its number, its name, anything still open). Its detail (sizes,
  sources, what was tried) is on its feature page and in its merge commit, not here. Finished
  batches are in `docs/plan.md`'s table.
- **Nothing here repeats another doc.** A line that would is a pointer instead.
- **Rules are never cut to save space.** A rule leaves this file only to a place every session
  reads, or when a test enforces it (then name the test).
- **Before deleting a line, give it a home** if it holds anything not written elsewhere (a feature
  page, `docs/plan.md`, `docs/ideas.md`, `docs/tweaks.md`).
- At each batch end, a fresh agent lists stale or repeated lines (`docs/howto.md`, "Batch-end
  checks").
- **"Workflow changes to upstream" holds only what the owner changed or agreed**, tagged as
  decisions are: never a session's own lessons (those are for `/workflow-retro`).
<!-- template:end state-rules -->

## Now

- Batch 5 (v0.5), "Inscriptions" (steps 25a–27k), done and released: what each step built is in
  `docs/plan.md`'s finished-steps table and on the feature pages; the batch-end checks under
  "Batch-end checks" there.
- Batch 6 (v0.6), "Fidelity", under way: steps 28 to 52 done. One line each; what each built,
  with its sizes, sources and dated decisions, is on its feature page and in `docs/plan.md`
  (its "What it found" line and the finished-steps table):
  - 28: q1 at its measured size, open planet rings on arms, the Moon's central disc, the Front
    Cover 2 mm out. 29: the zodiac scale the right way out, the Front Cover and Parapegma
    fixes. 30: research and decisions, no code (the central arbor, the Moon cylinder at
    Wright's 60 mm, the moulding 38.3 mm: owner, 2026-12-10).
  - 31: axes e, c, d and f at the CT's places; f's bearing kept in the back plate (owner,
    2026-12-10: [layout.md](docs/features/layout.md), [frame.md](docs/features/frame.md)).
    32: one central arbor, every tube hollow. Two research passes after it (owner,
    2026-12-11; [research.md](docs/research.md#dimensions-and-rendering-references)); what
    differed the owner agreed that day as steps 33 and 38 and items in later steps.
  - 33: each back gear at its depth on the CT, fitted to the published thicknesses, which the
    owner kept over thinning gears (2026-12-11:
    [back-gearing-3d.md](docs/features/back-gearing-3d.md)). 34: every gear but b1 a solid
    disc; it left two parked ideas (`docs/ideas.md`). 35: the spiral pointers' cap and
    bracket, the Back Cover moved back with them
    ([back-dials-3d.md](docs/features/back-dials-3d.md)). 36: Spoke D's block, the pillars'
    pinned ends, Fragment D's arbor ([front-gearing.md](docs/features/front-gearing.md),
    [main-drive-wheel.md](docs/features/main-drive-wheel.md)). 37: the back markings; the
    Saros scale's last strip kept (owner, 2026-12-11).
  - 38: the gearing between b1 and the Strap at the 2021 figures' places, the nine tubes
    evenly spaced with 0.5 mm walls (owner, 2026-12-11). 38a: `parts only|hide|all`, a
    debugging aid ([single-parts.md](docs/features/single-parts.md)); a later step that
    changes a part others cover looks at it this way (`docs/howto.md`, "Checking it works").
    39: the layers behind the Circular Plate in the 2021 model's order
    ([circular-plate.md](docs/features/circular-plate.md)). 40 and 41: the Moon phase
    cylinder as Wright found it, then the 2021 pictures' look as the default and Wright's a
    setting (owner, 2026-12-11: [moon-cylinder.md](docs/features/moon-cylinder.md)). 42: the
    front pointers and stones ([front-dial.md](docs/features/front-dial.md)). 43: Carman & Di
    Cocco's phase gears drawn ([moon.md](docs/features/moon.md)).
  - 44: the case in the exploded view; the two spiral pointers meeting where the slots end
    left as a known limit (owner, 2026-12-11:
    [exploded-view.md](docs/features/exploded-view.md)). 45: evidence tags corrected
    ([evidence-view.md](docs/features/evidence-view.md)).
  - Steps 36 and 38 to 46 left tweaks for the first light session before step 53
    (`docs/tweaks.md`).
  - 46: the fittings Price 1974 and Wright 2005 describe, each measured first on Fragment A's
    CT (a1, b1's hub, the fixed tube, k2's slot and stud, the bridge over k2, the back arbors).
  - 47: split at its proposal, the crank's handle becoming step 48 and every later step moving
    up one (recommended, owner OK'd, 2026-12-12). The fittings with a measured size and place:
    the pillar pins at FJ2012's 1.0 mm on their plates, the block beside k1 with its peg and
    e4's inner edge at its measure (CT), the bridge over d1 with its supports measured on the CT
    first. Left as known limits (recommended, owner OK'd, 2026-12-12, each on its feature page):
    a1 at the CT's 12.0 mm (loose and tilted), the CT's lug over k2, the washers, the spiral
    bridges, and the fittings without sizes; for batch 7, the lug and the square holes in the
    gears (`docs/ideas.md`).
  - 48: no paper gives the crank's handle a shape or size (the designs found are in
    [research.md](docs/research.md#the-cranks-handle-in-the-papers)), so the knob is the owner's
    design: fixed, a whole hand's grasp, turned and fluted, wood by default and bronze a setting
    (`knob wood|bronze`), not under the alternatives; the crank handle and the 2021 video's
    hand-wheel not drawn (owner, 2026-12-12: [crank.md](docs/features/crank.md)).
  - 49: the parts audit, split at its proposal (recommended, owner OK'd, 2026-12-12). 255 parts
    read; tags fixed, no part moved; its results in
    [testing.md](docs/testing.md#the-parts-audit), the decisions it led to on their feature pages
    (the front rings' radii, the Main Plate's single sheet, the case's walls, the Moon phase
    cylinder's twelve sizes). [accuracy.md](docs/accuracy.md) rescored: motion 95, parts 72,
    guesses 40.
  - Steps 36 and 38 to 47 left pictures for the second light session before step 53
    (`docs/tweaks.md`).
  - 50: split at its proposal, the CT checks becoming step 51 (recommended, owner OK'd,
    2026-12-12). The sizes a source gives, drawn and measured on the drawn parts
    (`PublishedSizesTests`; what each is: `docs/plan.md`'s table). b0 keeps its mesh, so the
    sphere on the rod sits 0.41 mm into the thicker disc (recommended, owner OK'd, 2026-12-12:
    [moon-cylinder.md](docs/features/moon-cylinder.md)); four reference pictures re-approved (owner).
  - 51: the CT checks, no part moved (readings: research.md, "The CT checks"; what agrees:
    `FragmentACTReadingsTests`). Six redraws split off as step 52, the Main Plate's lower end
    drawn in a light step, six readings kept by a higher-ranked paper (recommended, owner OK'd,
    2026-12-12: `docs/plan.md`, step 51, and the feature pages).
  The count of `chosen` tags is a script, `scripts/count-chosen.py`, its line in every report
  (light session, 2026-12-12; `docs/howto.md`, "Project additions").
  - 52: six parts redrawn to their CT readings (`CTRedrawsTests`); the Strap kept 25.3 mm, the
    brackets' lips short of the pillars, Spoke A's 25 mm reading kept by FJ2012 (recommended,
    owner OK'd, 2026-12-12: `docs/plan.md`, step 52). accuracy.md: parts 75, guesses 41.
  Next: two light sessions (code, then pictures: `docs/tweaks.md`), then step 53's checks and
  v0.6; then batch 7 (v0.7), Fidelity II, before batch 8 (v1.0), "Ready for release"
  (`docs/plan.md`). Batch 7 is re-planned after a session that agrees the tolerances (owner,
  2026-12-12: `docs/plan.md`, batch 7). The CT readings and pictures are in `reference/PAK2018-CT/step51/`
  (outside git; the tools' 2.2 GB volume is rebuilt with `reference/tools/mkvol.swift` in a
  scratch folder).
  Batch 6's order, splits and renumbering (owner, 2026-12-10 and 2026-12-11) are in
  `docs/plan.md`, batch 6. Every tweak and bug is marked with the step that takes it, or with one
  of the two light sessions planned before step 53 or the one before step 60, except the
  GPU-error flake, which is watched (`docs/bugs.md`, `docs/tweaks.md`; recommended, owner OK'd,
  2026-12-11 and 2026-12-12).
- An outside review of fidelity to F2021 (2026-12-10), each finding checked against the papers,
  gave steps 28, 29, 34, 35, 37 and 45; its b1 and Fragment D details are steps 32 and 36.
- A review of every drawn part against the reference set (2026-12-10, not a numbered step; 226
  parts in seven kinds: gears, shafts and tubes, linkages, frame, case and covers, indicators,
  markings): every tooth count, pin distance and surviving gear's size matched its source; what
  it found wrong or open went to step 30 (the shared numbers and the chosen back axes, done) and
  is in steps 31 (the four back axes, moved), 32 (tubes and arbors), 39 (the superior planets'
  gears), 40 (the Moon cylinder, the moulding) and 42 (the front pointers and stones); step 49
  repeated it as an audit.
- A test-suite review (2026-12-10, not a numbered step): a full run 253.6 s to 19.7 s, eight
  duplicates removed, a 60 s budget (`docs/testing.md`, "Keeping the suite lean").

## Decisions that steer future work

Only what a step in any area must respect, one line each, with who decided and when.

### Project

- macOS app in Swift and Metal, the same stack as Lepine; Lepine's code is copied and adapted
  where it fits, not shared as a package (owner, 2026-12-06).
- Reconstruction: Freeth et al. 2021 front with the 2006/2008 back gearing it adopts (owner,
  2026-12-06).
- Part 1 is the whole mechanism in a plain look; ray tracing, the case and Greek inscriptions are
  Part 2 (owner, 2026-12-06). The corroded "as found" look was later turned down for the evidence
  view and the fragments in place (`docs/ideas.md`, "Not wanted").
- Defaults agreed with the step-0 proposal (owner, 2026-12-06): time faithful (gears run on from
  the epoch), with Re-anchor as a setting; epoch 205 BC [F2014]; calendar ring 365 holes as the
  2021 model has it, with 354 as a switch labelled a correction to the 2021 model [BTDR2020, WB2024];
  planets on the 2021 rings, labelled hypothetical; planets calibrated at the epoch in
  whole-tooth steps, exact as a setting;
  sky tests two-sided wherever the error band is sourced; the case in Part 2.
- Pure 2021 (owner, 2026-12-08): every default is the model of Freeth et al. 2021 and its
  supplement; every other choice is an alternative, under "Alternative reconstructions" in the
  Settings panel, closed by default, and listed with its source in
  [window-and-commands.md](docs/features/window-and-commands.md#pure-2021-and-the-alternatives)
  (`ReconstructionOptionsTests`). So the Dragon Hand is fitted by default, labelled hypothetical,
  and exact planet calibration is an idealization among the alternatives.
- Reference set (owner, 2026-12-10; seven ranks since 2026-12-11, recommended, owner OK'd, as
  a side session reported it): a part's shape, size or place comes from F2021 and its
  supplement in words and numbers; else the modern papers 2021 relies on for it, Wright's 2005
  observations among them; else a size scaled from a published CT slice or photograph; else
  Price 1974, pre-CT, for shapes more than sizes; else a 2021 render, for the layout of
  hypothetical parts only; else this project's own CT reading; else chosen. A size that
  follows a render is tagged chosen, and a render's shape is copied only by the owner's
  decision (the Moon phase cylinder's rod; the Sun's rays, the Dragon Hand's disc and four
  arms to a ring: owner, 2026-12-11). Where this project's CT reading clearly contradicts Price
  1974, the CT's size is drawn, for the parts the owner agreed (a1's socket, b1's hub, the
  bridge over k2; the Main Plate's thickness: owner, 2026-12-12); elsewhere Price still outranks it. Step 49 admitted
  Carman & Di Cocco's CT measurements for the Moon phase cylinder's chosen sizes only, ranked
  with this project's own CT reading (recommended, owner OK'd, 2026-12-12; in `research.md`'s
  ranking since step 49). All other papers serve only the alternatives and the
  tests ([research.md](docs/research.md#the-reference-set-which-source-settles-a-part)).
- Mechanics settled before building (owner, 2026-12-06), each a setting where it says so, all in
  one options value (`CLAUDE.md`, "Architecture"):
  - Moon phase: the 2021 two-gear differential by default; Carman & Di Cocco's pin-and-slot
    [CDC2016] as a setting, its Earth–Moon : Earth–Sun ratio defaulting to Aristarchus's 19:1,
    its gears drawn since step 43.
    Freeth's four-gear version (same output as two gears) is not offered.
  - Zodiac: even 360° scale, as in 2021. Uneven (solar anomaly) is planned as a setting,
    step 84, from the zodiac marks measured in [ECT2010] (in hand).
  - Spiral pointers at the end of their spirals: reset automatically by default; "manual" shows
    "reset needed" and a control, as on the original.
  - Calendar ring in leap years: steps back a day automatically by default; manual as a setting.
  - Teeth: even triangles. No uneven dividing: nobody has published it tooth by tooth.
  - Arbor and dial positions: measured where the evidence is clear, chosen where not, each marked
    (step 3).
  - Plates: each can be shown or hidden, to see the gearing.
- After v1.0: the web version, then Explained, then Real light; Real light without ray
  tracing; age a setting, new or used (owner, 2026-12-10: `docs/plan.md`, batches 9, 10 and
  11). A second fidelity batch (recommended, owner OK'd, 2026-12-12), moved to straight after
  batch 6, before v1.0 and the web version, so every part is settled and locked before
  anything is built on it; no hurry for v1.0 (owner, 2026-12-12: `docs/plan.md`, batch 7).
- Fidelity's bar (owner, 2026-12-12): no blatant errors in the design, then lock it down and
  stop fiddling; under 1 mm is splitting hairs. "1 to 3 mm" was a casual remark, not a set
  number (owner, 2026-12-12). Exact tolerances to be agreed in a session of their own, which
  then re-plans batch 7 (`docs/plan.md`, batch 7).
- Tests (owner, 2026-12-10): a full run's tests within 60 s (`scripts/test.sh` warns above it);
  the suite reviewed for duplicate, low-value and slow tests at each batch end (`docs/howto.md`,
  "Tests still lean"); the shared testing workflow lives in the template.

### Rules a step in any area can break

Only the project-wide ones. Each feature's own rules, with the tests that enforce them, are in
its page's Decisions (`docs/features/`); read the page before changing that feature.

- Dates run from 4713 BC to the end of AD 999,999 (`CalendarDate.latestYear`, `Viewer.earliest`,
  `Viewer.latest`); a run's moments are on the millisecond and a crank's on `Crank.momentGrid`.
  A new way of moving the date keeps its moments in range and on a fixed grid: Mechanism's
  128-bit fractions trap on overflow, and a moment ~10⁵ times finer than the crank's grid is the
  finest tested (`FractionTests/fineMomentsAtTheEndOfTheRangeDontOverflow`,
  `ControlChannelTests/computesAtBothEndsAndRefusesPastTheLatest`, `crankAndSideView`).
- Every window action is a `ControlCommand` run by `Viewer.perform` (dragging and zooming send
  `camera`); a new control goes the same way, so the control channel can check it
  (`ControlChannelTests`).
- Published numbers about one gear (teeth, radii, spokes, bearings) go in Mechanism's `GearSpec`;
  the pin-and-slot's two dimensions, which belong to a pair of gears, are in `PinAndSlot`;
  Geometry holds only chosen proportions (`SpokeLayout`).
- A part's name is the papers' where they give one (owner, 2026-12-08: front gears by system and
  teeth, "Mercury 72"; back spindles "arbor e"; 2021's name where sources disagree; named plates
  and scales and the systems capitalized as most papers write them, generic parts lowercase), a plain
  descriptive one for what this project added; the scheme is in
  [connections.md](docs/features/connections.md). A gear label is also its key in the code, so a
  rename runs through every module and test (step 20a did it with a script over quoted names).
- Every drawn part carries a name from Mechanism's `Connections`, with what drives it and what
  holds it, and takes its evidence class (`Evidence`) from that entry; a new part gets an entry
  (and a source for its class), and the App decides no class of its own. A part with no driver or
  holder drawn beside it lists a gap naming a later step, or no step for an owner's dated
  decision to leave it undrawn (the lunar-day pointer's train, owner, 2026-12-08)
  (`ConnectionAuditTests`); a step that fills a gap deletes it. A surviving part is never held
  by a hypothetical one, but q1 on the 2021 rod
  (`EvidenceTests/noSurvivingPartIsHeldOnlyByAHypotheticalOne`); bronze is never hypothetical
  and pale never surviving (`EvidenceViewTests/paleMeansHypotheticalAndBronzeMeansNot`), so a
  changed class may change the plain material too. The plain look keeps its
  materials (evidence view: [evidence-view.md](docs/features/evidence-view.md)).
- Each back arbor has its own width (`BackLayout.shaftRadius(of:)`; `BackLayout.shaftRadius`
  is only the unmeasured ones'): a new hole, stub or label clearance reads the axis's own, and
  a wider arbor keeps `BackLayoutTests/noArborPassesThroughAGearOnAnotherAxis` passing. The
  fixed tube's width is its own too, not the innermost output tube's (`fixedPipeRadius`); a
  gear planted on its square joins `FrontGearLayout.onThePipesSquare`
  (`StrapHoleTests/theFixedGearsSquareHolesSitOnTheTubesSquare`). k2's slot through the rim
  may be no wider than a tooth's root (`GearShape.slotMouth` traps).
- k2 reaches past e4's inner edge, drawn at its measure since step 47, so it stands behind e4:
  a change to the table's depths keeps `BackGearMeshTests/tableGearsHitNothing` passing, and
  the block beside k1 `theBlockBesideK1HitsNothing`; a gear or shaft moved in front of the Main
  Plate near d keeps `FrameTests/bridgeOverD1ClearsWhatTurnsBesideIt` passing.
- Every mesh the scene uploads must be closed (touching closed pieces allowed), since the cutaway
  draws each cut part's inside as its cut face: a new shape or part must keep
  `CutawayTests/everyDrawnMeshIsClosed` passing.
- Only the central arbor and what is fixed on it (b3, the Moon phase cylinder) is solid
  on the central axis: a new gear, hub, tube or plate round it needs a hole no narrower than
  the arbor (`FrontGearLayout.centralBore` for a gear), or
  `CutawayTests/onlyTheCentralArborAndWhatIsFixedOnItIsSolidOnTheAxis` fails.
- Every reconstruction switch is a field of `ReconstructionOptions`, passed in with the moment
  (`PointerResetTests`, `CalendarRingTests`, `MoonPhaseTests`), with a group in the Settings
  panel (`SettingsPanelTests`); a new option that changes which parts are drawn goes in
  `PartLabels.optionSets`, so the label tests cover it.
- The window keeps every Settings panel choice between launches (`SavedSettings`, kept as the
  command-line option and value); a new setting gets a line in `SavedSettings.remember` and
  `SavedSettings.options`, and a command in
  `SavedSettingsTests/everySettingComesBackAtTheNextLaunch` (nothing fails without it). A new
  plate setting shown by default goes in `SavedSettings.laterPlates`, so lists saved before it
  show it; one hidden by default (the covers) stays out of it.
- Every word engraved on a dial takes a `LetteringLanguage` and has its English, placed by its
  Greek line (`Lettering.saying`); a new one joins `LetteringFontTests.everyEnglishLine` and the
  placement tests' English runs ([english-lettering.md](docs/features/english-lettering.md)).
  A long inscription's English is its edition's translation line for line, fitted from its Greek
  line's start (`BackPlateInscription.englishLettering`, step 27i), the edition's brackets read by
  `EnglishLettering.typed`, placed by `EnglishLettering.fitted`; the other three likewise from
  `IAM2016Translations` (step 27j), whose CC BY-NC text stays in that file alone.
- A part put inside the Moon phase cylinder, or a change to q1's size, its hole or the rim's
  height, keeps `MoonPhaseAnomalyTests/gearsFitInsideTheCylinder` passing: Carman & Di
  Cocco's lower gears pass 0.1 mm under q1's edge and 0.1 mm above the rim's edge. A setting
  that draws parts of new names joins `PartLabels.optionSets`, or `parts only` won't know them.
- A new shaft, tube or post no longer than it is wide needs its name's kind in
  `ExplodedView.joiningKinds`, or it becomes a layer and holds layers together in the exploded
  view (nothing fails; look at a side view). A change to the back gears' depths or the spiral
  pointers' pins keeps `ExplodedViewTests/backGearsComeApartInTheDiagramsRows` passing (layers
  form at 0.45 of shared depth; the nearest cases are 0.41 and 0.50). A piece named apart from
  its part only so the exploded view can move it (the bar's fork) is added by hand in
  `Trains.drawn`, or one-train view drops it (`OneTrainTests/nothingInATrainFloats` holds the
  fork); so is a part that keeps another on and carries nothing (the bridge over k2, the
  studs' pins). A new piece of the case's wood joins `CoverClearanceTests.wood`.
- The Strap's hole and the D-plate's bearing are cut over r1's axis wherever r1 stands
  (`FrontGearTrains.strapMesh`, `dPlateMesh`; `StrapHoleTests`), and the arbor's tip must end
  inside the Strap (`FragmentDTests`): a step that moves r1 or the Strap's depth keeps both
  passing. The D-plate's lobe follows the idler 26, and the Strap has a hole for each arbor in
  `FrontGearLayout.strapBearings`, whose ends stand in front of it: a part put in the Circular
  Plate's first layer keeps `CircularPlateLayoutTests/nothingCollides` passing. A new pin or rivet on a part in a collision test joins that test's parts
  (`CircularPlateLayoutTests.parts` has the pillars' pins).
- Behind the Circular Plate the superior planets' layers keep the 2021 order and their modules
  the surviving gears' range (`CircularPlateLayoutTests/superiorLayersFollowThe2021OrderAtSurvivingSizes`),
  and Mars's pin gear, in a layer a1 reaches, stays inside a1's teeth
  (`CrankTests/a1ClearsWhatTurnsOnB1`): a part moved into layers 2 to 5 makes room some other way.
- A new back part deeper than the spiral pointers' brackets must move the Back Cover with it:
  the cover's place is `SpiralPointerFixing.reach` and 0.3 mm (`CoverClearanceTests` fails
  otherwise).
- Reference data is committed in `Tests/MechanismTests/Data/` and refetched only with its script:
  NASA's eclipse canon with `scripts/fetch-eclipses.py`, JPL's Sun and Moon with
  `scripts/fetch-sky.py`, JPL's planets with `scripts/fetch-planets.py`.
- The version is written once, `AboutPanel.version`; a release's tag must be `v` plus it
  (`scripts/make-release.sh` refuses otherwise). Releases are built only from a tag, signed with
  the Developer ID by hash and notarized with the keychain profile `lepine-notary` (owner,
  2026-12-08); nothing secret goes in the repository; a release's notes are its tagged
  `CHANGELOG.md` section, written before tagging ([releases.md](docs/features/releases.md)).

### Owner decided: ask before changing

- Every dated decision under "Project" above is the owner's: none is reopened without a new
  reason. Nothing further is listed here.

## Owner's direction

A real-time, date-driven Metal model of the Antikythera Mechanism built "the Lepine way": every
part positioned from the input date through the real gear ratios, tested against published facts
and the real sky, and honest about what is reconstructed. What comes later: `docs/plan.md`, the
later batches.

## Open questions

- Fidelity's tolerances, then batch 7's plan: a session of its own before batch 7 (owner,
  2026-12-12). No known difference from the CT over 5 mm is left. Proposed 2026-12-12, not yet
  decided: blatant means off a source by more than 2 mm *and* more than 5% of the part's size
  (the evidence itself is uncertain by about that much); parts with no evidence only have to
  fit, be held and fall within the surviving parts' range. Batch 7 as four checks then a lock:
  the known differences settled; places read by eye checked on the CT; an automatic test of
  every chosen size against the surviving parts' range; a side-by-side look against the
  published photographs; then every part's size and place frozen by a test, changed only for
  new evidence. Of the 175 or so chosen numbers, perhaps half have no evidence at all and stay
  chosen (`docs/accuracy.md`, measure 3).
- The 2021 papers' renders and videos leave the Main Plate out and show a plain full-height
  case: no evidence for the frame or case (checked 2026-12-12).

## Known limits

Each feature page's "Known limits" holds them; the ones a stranger meets first:
[case.md](docs/features/case.md) (sizes chosen),
[frame.md](docs/features/frame.md) (the frame's sizes chosen), [circular-plate.md](docs/features/circular-plate.md)
(modules chosen to fit), [re-anchor.md](docs/features/re-anchor.md),
[evidence-view.md](docs/features/evidence-view.md), [releases.md](docs/features/releases.md)
(Apple silicon and macOS 27 only), [video.md](docs/features/video.md),
[window-and-commands.md](docs/features/window-and-commands.md).

## Workflow changes to upstream

Changes to how we work that aren't specific to this project, to copy back into
`dk-notice/claude-project-template`. Delete a line once it's been copied.

- A worktree session can't land the way `/next-step` says (owner, 2026-12-11: that session
  landed from the main checkout instead): the guard's merge check reads the pass records in the
  main checkout's `build/`, but a worktree's checks write theirs in its own. Either the guard
  also accepts the records of the worktree that has the branch, or the skill says to land from
  the main checkout.
- A project's own count printed by `land.py` beside "Test cost" (recommended, owner OK'd,
  2026-12-12: here, `scripts/count-chosen.py`'s line): a hook in the shared script that runs a project script if one exists.
- `/next-step`, before "Wrap up?": say if the step's findings change later steps, and propose
  the plan change first (recommended, owner OK'd, 2026-12-12; in `CLAUDE.md` for now).
- `CLAUDE.md`, "Testing": `scripts/test.sh` with nothing after it, no `| tail`, `;` or `&&`
  (recommended, owner OK'd, 2026-12-12; in `CLAUDE.md` for now).

## Where things are

| Doc | Holds |
|---|---|
| `docs/plan.md` | How the batches work, the current batch's unfinished steps, later batches, a one-line table of finished steps, one line per batch-end check |
| `docs/education/` | An outline for teaching material about the mechanism |
| `docs/history.md` | A timeline of the mechanism's discovery, imaging and decoding, with sources |
| `docs/research.md` | The research brief: the reconstruction, gear tables, epoch, eclipse model, tests, disputes, gaps, and the sources every tag in the code points to |
| `docs/features/` | One page per feature, with its Decisions |
| `docs/how-it-works.md` | Terms, folders, layers |
| `docs/howto.md` | Build and run, testing, writing a test, checking it works, reading by kind of step, docs for a step, checking a cleanup, undoing a step, batch-end checks, project additions |
| `docs/testing.md` | What's tested and what isn't |
| `docs/accuracy.md` | Four estimated scores of how accurate the model is (motion, parts, guesses, coverage), what would raise each and where to stop, with their history; rescored at steps 49 and 50 and each batch's end (owner, 2026-12-12) |
| `docs/ideas.md`, `docs/bugs.md`, `docs/tweaks.md` | Parked ideas, known bugs, tiny changes |
| `ASSETS.md` | Outside material, its license, where the papers in `reference/` come from, and reading them |
| `CHANGELOG.md` | What each version adds; its section is the release's notes |
| Sister projects | Lepine (`dk-notice/lepine`, beside this project): the renderer's source, and for anything more of it (ray tracing). Foldscape (`dk-notice/foldscape`): the model for video |

## Machine setup

- Owner's machine: MacBook Pro, M4 Max, macOS 27.0.
- Xcode 27.2 (Swift 6.4.2) at `/Applications/Xcode.app`, with its Metal toolchain.
- `gh` signed in to GitHub as `dk-notice`.
- `reference/papers/` holds the PDFs listed in `ASSETS.md`; a fresh clone needs them downloaded
  again by hand.
