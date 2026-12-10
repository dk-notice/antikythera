# State

Updated: 2026-12-10 (step 27f done: the dials' markings in the evidence view)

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

- Batch 5 (v0.5), "Inscriptions" (steps 25a–27i; batch 5b, steps 28a–e, ends with v1.0), re-read with the owner (2026-12-09). Step 25a done: the Metonic months, years and
  skipped days, the Games and Exeligmos dials' words
  ([back-dials-3d.md](docs/features/back-dials-3d.md)). Step 25b done: the Back Plate Inscription
  ([back-plate-inscription.md](docs/features/back-plate-inscription.md)); 25 was split into 25b
  and 25c (owner, 2026-12-09). Step 25c done: the Back Cover Inscription on the cover's inside
  face ([back-cover-inscription.md](docs/features/back-cover-inscription.md)). Step 26 split into
  26a–c (owner, 2026-12-09); step 26a done: the Parapegma on both plates and its index letters on
  the zodiac ([parapegma.md](docs/features/parapegma.md)). Step 26b done: the Front Cover
  Inscription on the cover's outside face
  ([front-cover-inscription.md](docs/features/front-cover-inscription.md)); NYU's archive of the
  fragments' PTMs, photographs and models is listed in `ASSETS.md` for measuring, with
  `scripts/relight-ptm.swift`. Step 26c done: the Age of the Moon scale, the planet rings'
  synodic marks with F2021 Fig. 8's index letters (on the rings only, owner, 2026-12-09) and the
  Earth's dome ([ring-markings.md](docs/features/ring-markings.md)).
- Step 27 split into 27a (the back inscriptions placed from the papers' figures), 27b (the front
  ones) and 27c (lettering and evidence); measured on the published figures only, not NYU's
  PTMs (owner, 2026-12-09). Step 27a done: the Back Plate Inscription placed from IJ2019 Fig. 1;
  the Back Cover's height stays its rule, as no figure fixes it. Step 27b done: the Parapegma's
  columns placed from IAM2016's drawings of the front face; the Front Cover's offsets checked
  against F2021 Fig. 1b, IAM2016's join of Fragment 29 kept (owner, 2026-12-09).
- 27c split again into 27c–f (owner, 2026-12-10). Step 27c done: every engraved letter in the
  bundled Aegean font, the hooked alpha, the 6 and both thetas drawn in the engraver's forms
  ([lettering.md](docs/features/lettering.md)). Step 27d done: the Back Plate Inscription's
  ordinary lines as IJ2019 reads them, its index rows IAM2016's
  ([back-plate-inscription.md](docs/features/back-plate-inscription.md)).
- 27e split into 27e–h (owner, 2026-12-10). Step 27e done: with the tint on, the four long
  inscriptions' restored letters in blue, line 0 with IJ2019's restoration, engraving tinted by
  class, the catches' classes fixed ([evidence-view.md](docs/features/evidence-view.md)).
- Step 27f done: the dials' markings split into what the editions read and the reconstructed
  rest, blue with the tint, the plain look unchanged ([evidence-view.md](docs/features/evidence-view.md)).
- Next: 27g (every inscription re-set as a whole, owner's idea 2026-12-10), 27h (Greek or
  English), 27i (batch-end checks, v0.5). Then
  batch 5b (owner, 2026-12-10): the views reworked, credit on exports, Carman & Di Cocco's gears,
  the case in the exploded view, v1.0.
- Docs tidy, agreed with the owner (2026-12-10), not yet done: move the feature-specific rules
  under "Rules a step in any area can break" below to their feature pages' Decisions (each names
  its test, so state.md's own rule lets them go), keeping only the project-wide ones; then trim
  `docs/features/window-and-commands.md`'s command tables and test lists to pointers. Do it as a
  `/light-step` or before 27g. `docs/plan.md` was cut from 1,128 to about 330 lines the same day.
- Open from batch 4, in `docs/bugs.md`: how the case comes apart in the exploded view (a choice
  for the owner) and a test of turning parts against the walls; both planned for step 28d.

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
- Mechanics settled before building (owner, 2026-12-06), each a setting where it says so, all in
  one options value (`CLAUDE.md`, "Architecture"):
  - Moon phase: the 2021 two-gear differential by default; Carman & Di Cocco's pin-and-slot
    [CDC2016] as a setting, its Earth–Moon : Earth–Sun ratio defaulting to Aristarchus's 19:1.
    Freeth's four-gear version (same output as two gears) is not offered.
  - Zodiac: even 360° scale, as in 2021. Uneven (solar anomaly) is planned as a setting,
    step 40, from the zodiac marks measured in [ECT2010] (in hand).
  - Spiral pointers at the end of their spirals: reset automatically by default; "manual" shows
    "reset needed" and a control, as on the original.
  - Calendar ring in leap years: steps back a day automatically by default; manual as a setting.
  - Teeth: even triangles. No uneven dividing: nobody has published it tooth by tooth.
  - Arbor and dial positions: measured where the evidence is clear, chosen where not, each marked
    (step 3).
  - Plates: each can be shown or hidden, to see the gearing.
- After v1.0: the web version (W1, W2, …), then Explained (E1, E2), then Real light; Real light
  without ray tracing; age a setting, new or used (owner, 2026-12-10: `docs/plan.md`, Batch W
  and Batch 6).
### Rules a step in any area can break

- Dates run from 4713 BC to the end of AD 999,999 (`CalendarDate.latestYear`, `Viewer.earliest`,
  `Viewer.latest`); a run's moments are on the millisecond and a crank's on `Crank.momentGrid`.
  A new way of moving the date keeps its moments in range and on a fixed grid: Mechanism's
  128-bit fractions trap on overflow, and a moment ~10⁵ times finer than the crank's grid is the
  finest tested (`FractionTests/fineMomentsAtTheEndOfTheRangeDontOverflow`,
  `ControlChannelTests/computesAtBothEndsAndRefusesPastTheLatest`, `crankAndSideView`).
- A run's moment is worked out from its start by `Running.moment(at:)`, rounded to the
  millisecond, never added up per frame (`RunningTests`, `ControlChannelTests/stepsRunsAndStops`).
- Every window action is a `ControlCommand` run by `Viewer.perform` (dragging and zooming send
  `camera`); a new control goes the same way, so the control channel can check it
  (`ControlChannelTests`).
- Published numbers about one gear (teeth, radii, spokes, bearings) go in Mechanism's `GearSpec`;
  the pin-and-slot's two dimensions, which belong to a pair of gears, are in `PinAndSlot`;
  Geometry holds only chosen proportions (`SpokeLayout`).
- Every arbor's rate comes from its tooth counts in `BackGearing`, and every dial reading from
  its arbor's turns plus its `Epoch` starting reading (`BackGearingTests`, `EpochTests`): a dial
  never gets a rate of its own. The Moon too: mean motion from e2, anomaly from e3 − e2
  (`MoonTests`, `BackGearingTests`).
- Front rings, the zodiac's place, the Date pointer on b1, pillars and plates are in
  `FrontLayout`; b1's angle comes from `MainDrive.turnsAtEpoch`, so the Date pointer stays on the
  mean Sun (`FrontLayoutTests`).
- The crank's a1 turns only from b1's turns through 223/48 (`Crank`); a change to its size, its
  place or anything on b1's front near its rim must keep `CrankTests` (clear of everything on
  b1, below the Circular Plate) and `CrankMeshTests` (teeth in b1's gaps) passing.
- Each back gear's angle is `BackGearAngles` (its arbor's turns plus a fixed starting angle);
  a change to a gear's teeth, axis or starting angle must keep `BackGearMeshTests` passing (teeth
  never cross). Layer depths are `BackLayout.layerMiddles` (`BackLayoutTests/gearsInDifferentLayersAreApartFrontToBack`).
- The Moon's uneven train (k1, k2, e6, e1, b3) is `LunarTable`, reached through
  `BackGearAngles.angle`; b3 must keep matching `Moon.longitude` and the pin must stay in k2's
  slot (`LunarTableTests`); k1 and k2 must hit nothing as the table turns
  (`BackGearMeshTests/tableGearsHitNothing`).
- Glyphs come only from the Eclipse Year Model in `EclipseGlyphs`, and so do the dates they
  predict, re-anchored too: `EclipseGlyphs` applies `Reanchor.monthShift`, not the App
  (`EclipseGlyphsTests`); the
  NASA test expects the one known miss, cell 125 (`EclipseRecordTests`). NASA's canon is
  committed in `Tests/MechanismTests/Data/` and refetched only with `scripts/fetch-eclipses.py`.
- The back scales' lines, the followers' places, the pointers' sizes and the glyph marks' places
  are in `BackDialLayout` (`BackScaleTests`, `GlyphMarkTests`); the 3D plate and the `--layout`
  drawing both draw them from there. So are the dials' other inscriptions
  (`BackDialInscriptions.swift`): a new line of letters near a slot, a dial or the skipped-day
  strip must keep `BackInscriptionTests` passing (inside its cell, 0.3 mm from the slots, the
  small dials clear of the strip, each spiral's lines and letters in its own half of the strip
  shared at the junction, `BackDialLayout.isInOwnScale`). The skipped days come only from
  `MetonicCalendar.skippedDayByRadius` (`MetonicCalendarTests`).
- The Back Plate Inscription's lines stand where Iversen's drawing puts them
  (`BackPlateInscription.drawn`, measured on IJ2019 Fig. 1 in millimeters from g), each block at
  the edition's 3.0 mm centered on the drawing (owner, 2026-12-09), a line held off the dials
  where this model's scale is larger (`BackPlateInscription.placedLines`); a change to the
  spirals, the plate or the letter sizes must keep `BackPlateInscriptionTests` passing (letters
  and bars clear of the dials, no line squeezed below 0.7, lines where drawn unless held off),
  and its index rows must name solar glyphs `EclipseGlyphs` draws. Its ordinary lines are
  IJ2019's readings, its index rows (4, 9, 18, 29, 36) IAM2016's, numbered as IAM2016 numbers
  them (owner, 2026-12-09; step 27d). Line 0 is IJ2019's restoration, a spacing above line 1
  (owner, 2026-12-10).
- The four long inscriptions type restored letters as small letters; `lettering(drawing:)` lays
  out the surviving ones (the plain look) or the restored ones, which the scene draws only with
  the evidence view's tint (`MechanismScene.parts(restored:)`; owner, 2026-12-10). A change to an
  inscription's text or placement must keep its tests passing for both
  (`eachLetterStandsInItsPlace`, the clearance tests over `\.isNamed`) and
  `EvidenceViewTests/restoredLettersOnlyWithTheTint`. A Front Cover line is narrowed to end at the
  margin by its last place, restored ones included, by no more than 10%
  (`FrontCoverInscriptionTests/longLinesAreNarrowedToFit`; owner, 2026-12-10: kept).
- Which dial markings survive is `MarkingEvidence` (IAM2016's readings, CE2019's stretches);
  each `Lettering` carries its lost places and each marking is drawn as two parts, "…" and
  "…, reconstructed", always in one material, so the plain look doesn't change (owner,
  2026-12-10). A change to a cell's, glyph's or name's text, or to the Metonic calendar or the
  glyph scheme, must keep `MarkingEvidenceTests` passing (each reading the model's letters there),
  and a change to lettering layout `MarkingSplitTests` (the halves make the whole line).
- The Back Cover Inscription's lines are placed from the Exeligmos dial's center (`i`) and the
  cover's left edge (`BackCoverInscription.placedLines`), read from the front; a change to the
  cover, its catches or axis i must keep `BackCoverInscriptionTests` passing, and the letters,
  0.05 mm proud of the cover's inside face, must keep `CoverClearanceTests` passing. Its text is
  IAM2016's; both plate inscriptions read their typed lines through `InscriptionLetter`
  (owner, 2026-12-09: inside face, placement as chosen).
- The Parapegma's lines are placed from the Parapegma Plates' edges and the edition's margins
  (`ParapegmaInscription.placedLines`), each column's start and end across the plate where
  IAM2016's drawings put them (step 27b), an over-long line narrowed to fit; a change to the
  front plates, the rivets or the zodiac's strokes must keep `ParapegmaInscriptionTests` passing
  (on the plate, inside the column, clear of the rivets, the index letters between their
  degree's strokes). Its text is IAM2016's (step 26a).
- The Front Cover Inscription's lines are placed from the cover's middle (49 lines, the
  edition's line `n` the plate's `n + 6`), line 33's margin and each line's offset measured on
  IAM2016 Fig. 6.1 (`FrontCoverInscription.placedLines`); a change to the cover's size or place,
  or to the letter or bar sizes, must keep `FrontCoverInscriptionTests` passing (on the cover,
  letters clear of each other, each bar over its own line) and the letters, 0.05 mm proud of the
  outside face, `CoverClearanceTests`. Its text is IAM2016's; the whole-face cover is not wanted
  (owner, 2026-12-09).
- Every engraved Greek letter is made from the bundled `Aegean.ttf` (`LetteringShape.aegean`),
  never a font looked up by name; the papers' `2`, `Ϛ` and `Θ` stay typed as the editions print
  them and are drawn by `DrawnLetter` (the Back Cover's thetas handed over as
  `Lettering.ovalTheta`). A new character in any lettering must be a glyph of the font or a drawn
  letter (`LetteringFontTests`), and a bar clears the letters under it
  (`LetteringShape.barClearance`; owner, 2026-12-10: Aegean's tall Φ kept). The app bundle carries
  Geometry's resource bundle (`scripts/make-app.sh`).
- The planet rings' synodic marks stand where turning the model finds each event, worked out in
  closed form from each train's geometry plus the ring's calibration turn (`SynodicScale.degrees`);
  a change to a train, a pin geometry or the calibration must keep `SynodicScaleTests` passing (the
  model run through three cycles lands on every mark), and a change to the rings, stones or letter
  sizes `RingMarkingsTests`. The Age of the Moon scale's day is `LunarRing.monthDays`'s share of the
  turn (`AgeOfTheMoonScaleTests`, two-sided).
- The Earth's dome rides on the Moon pointer's hub, shown or hidden by its own plates entry
  (`dome`, `SavedSettings.laterPlates`; owner, 2026-12-09), 4.3 mm high, the room under the Front Cover:
  a taller front stack must keep `CoverClearanceTests` and
  `FrontDialStackTests/earthDomeClearsThePhaseGearingItCovers` passing (step 26c).
- Re-anchoring reaches Mechanism only as numbers in `ReconstructionOptions.time` (`Reanchor`):
  shifts in days, the Date pointer and ring by whole holes (`dateHoles`), the planets by their
  places (`Planet.Calibration`), handed over by the App's `Anchoring`
  (`ReadoutTests/anchoringCarriesEachOfModernSkysNumbersToItsField`); an anchor only from 3000 BC
  to AD 3000 (`Anchoring.years`, refused by the option and the command); `ModernSky` holds the modern formulas and only the App imports it
  (`ArchitectureTests`). A change to a train or a starting reading must keep `ReanchorTests` and
  the two-sided `ReanchorSkyTests` passing; JPL's modern Sun and Moon are refetched only with
  `scripts/fetch-sky.py`.
- A part's name is the papers' where they give one (owner, 2026-12-08: front gears by system and
  teeth, "Mercury 72"; back spindles "arbor e"; 2021's name where sources disagree; named plates
  and scales and the systems capitalized as most papers write them, generic parts lowercase), a plain
  descriptive one for what this project added; the scheme is in
  [connections.md](docs/features/connections.md). A gear label is also its key in the code, so a
  rename runs through every module and test (step 20a did it with a script over quoted names).
- The case (`Case`) holds every plate and the crank's axle; it is the one part with no holder
  and no gap, and every chain of holders ends at it
  (`ConnectionAuditTests/everyChainOfHoldersEndsAtTheCase`). A change to a plate's size, a
  back gear's place or the back layers' depths must keep `CaseTests` passing (each plate held,
  nothing turning within 0.3 mm of the wood). The plates aren't centered top to bottom (150 mm
  above b1's center, 164.5 below): a case part at the bottom is placed from the bottom edge,
  never mirrored from the top (`CaseShapeTests` checks the drawn meshes). The case and its fixings move in the exploded view
  by `ExplodedView.anchors`, never stretched (`ExplodedViewTests/caseStaysAndItsFixingsGoWithTheirPlates`).
  A new plate setting shown by default goes in `SavedSettings.laterPlates`, so lists saved before
  it show it; one hidden by default (the covers) stays out of it.
- The covers' places are fixed numbers in `Case` (`backCoverStandOff`, `mouldingDepth`), not
  worked out from the parts: a change that makes the front's stack taller, the back pointers
  deeper or a pointer longer must keep `CoverClearanceTests` and `CoverTests` passing (owner,
  2026-12-08: covers hidden by default, the Back Cover on catches into the walls).
- Every drawn part carries a name from Mechanism's `Connections`, with what drives it and what
  holds it, and takes its evidence class (`Evidence`) from that entry; a new part gets an entry
  (and a source for its class), and the App decides no class of its own. A part with no driver or
  holder drawn beside it lists a gap naming a later step, or no step for an owner's dated
  decision to leave it undrawn (the lunar-day pointer's train, owner, 2026-12-08) (`ConnectionAuditTests`); a step that
  fills a gap deletes it. The plain look keeps its
  materials; the evidence view (`EvidenceView`, a view setting like the plates, owner,
  2026-12-07) tints and hides by class (`EvidenceTests`, `EvidenceViewTests`), engraving by its
  part's class too (step 27e). The catches that survive are named apart by corner
  (`Case.catchName`, `catchBearingName`, `backCoverCatchName`).
- The window keeps every Settings panel choice between launches (`SavedSettings`, kept as the
  command-line option and value); a new setting gets a line in `SavedSettings.remember` and
  `SavedSettings.options`, and a command in
  `SavedSettingsTests/everySettingComesBackAtTheNextLaunch` (nothing fails without it). Only the window reads them: `--render`, `--video` and `--readout`
  stay what their command line says (`SavedSettingsTests/onlyTheWindowReadsThem`).
- The version is written once, `AboutPanel.version`; a release's tag must be `v` plus it
  (`scripts/make-release.sh` refuses otherwise). Releases are built only from a tag, signed with
  the Developer ID by hash and notarized with the keychain profile `lepine-notary` (owner,
  2026-12-08); nothing secret goes in the repository; a release's notes are its tagged
  `CHANGELOG.md` section, written before tagging ([releases.md](docs/features/releases.md)).
- A train's flat drawing (`TrainDrawing`) places each gear where the layouts do; a moved axis or
  a new mesh in a train must keep `TrainDrawingTests/everyMeshInEveryTrainTouches` passing (the
  two pitch circles 0 to 0.5 mm apart beyond their radii).
- Every gear the scene draws is in `GearLabel.gears` and hands its face (mesh, holes, what passes
  through it) to `GearLabels` where it is drawn; its label's text comes only from `GearLabel`
  (`Connections`' name and class, `Evidence.fragment`). A new gear, or a part placed against a
  gear's face, must keep `GearLabelTests` passing (each label on its own metal, inside no other
  part); a face pressed against something gets no label (`GearLabels.Face.faces`, as the fixed
  56's front). b0 is the only gear too small for one (`GearLabelTests.unlabelled`).
- The plates and brackets labelled, and on which faces, are listed in `PartLabel`; `PartLabels`
  finds what stands on and in front of each face from the drawn scene, at `PartLabels.moments`
  with each of `PartLabels.optionSets` (the label tests use the same lists). A new option that
  changes which parts are drawn goes in `optionSets`; a part added against a labelled face must
  keep `PartLabelTests` and `GearLabelTests/everyLabelIsOnItsGearAndClearOfOthers` passing.
- The exploded view (`ExplodedView`) works out each part's depth from the parts drawn, never fixed
  depths. A new part turning about an axis across b1's needs an entry in
  `ExplodedView.anchors` (`ExplodedViewTests/everyCrosswisePartHasAnAnchor`); a new
  shaft, tube or post no longer than it is wide needs its name's kind in `joiningKinds`, or it
  becomes a layer and holds layers together (nothing fails; look at a side view).
- The cutaway (`Cutaway`, the renderer's `Cut`) draws each cut part's inside as its cut face, so
  every mesh the scene uploads must be closed (touching closed pieces allowed): a new shape or
  part must keep `CutawayTests/everyDrawnMeshIsClosed` passing. Cut colors are exact through the
  tone mapping (`FrameRenderer.beforeToneMapping`); a change to `pbrNeutral` must keep
  `CutawayTests/cutFacesShowOnlyWhereSomethingIsCut` passing.
- Each output's train is worked out by `Trains` from `Connections` (drives, plus holders that
  carry a part round; bearings, the back shafts and nested tubes, and fixed holders left out),
  never typed in; its turns come from the teeth and must end at the rate the model gives that
  output (`TrainsTests/endsAtTheRateTheModelGives`). A new part or holder must keep each train
  drawing exactly its parts and the shafts and tubes they turn on (`Trains.drawn`,
  `OneTrainTests/eachTrainDrawsExactlyItsParts`, `nothingInATrainFloats`).
- Every reconstruction switch is a field of `ReconstructionOptions`, passed in with the moment
  (`PointerResetTests`, `CalendarRingTests`, `MoonPhaseTests`), with a group in the Settings
  panel (`SettingsPanelTests`); a stopped spiral pointer reads
  exactly 0 or its cell count.
- The true Sun comes only from `Sun` (the mean Sun through Hipparchos' eccentre), the Egyptian
  date only from `CalendarRing` (one hole every 1461 days, never more than half a day off with
  the automatic step). A change to either, or to the Moon, must keep `SkyTests` passing: they
  fail if the model gets more accurate as well as less. JPL's data is committed in
  `Tests/MechanismTests/Data/` and refetched only with `scripts/fetch-sky.py`.
- The gearing on b1's front: each gear's turns relative to b1 from its teeth in `FrontGearing`, its
  axis and layer in `FrontGearLayout`, its angle in `FrontGearAngles`. A change must keep
  `FrontGearingTests` passing (pin gears at the period relations, each follower agreeing with its
  ring) and `FrontGearLayoutTests` (bearings, layers in the 15.0 mm, nothing colliding) and
  `FrontGearMeshTests` (teeth never cross). The fixings on b1's spokes (Venus's bracket, Mercury's
  pipe, the central disk and rivets) are in `FrontGearLayout`, the spokes' measured flats in
  `GearSpec.b1.flats`, Spoke A's cut into b1 as a pocket (`GearShapeTests`,
  `FrontGearLayoutTests/venusBracketStandsOnSpokeCsFlatAndHoldsItsArbor`,
  `mercurysPipeTurnsOnAnArborFixedInSpokeAsFlat`). On the Circular Plate the same gears' list holds its
  gears, `CircularPlateLayout` their places, layers, studs, the pins, slots and follower and the
  tubes; a change must keep `CircularPlateLayoutTests` passing, the true Sun's follower on its
  pointer and each superior output gear on its ring
  (`FrontGearingTests/trueSunFollowerPointsWhereThePointerDoes`, `superiorOutputPointsWhereTheRingDoes`).
- The front's layers above the discs (stones, Date, Sun with its post, lunar-day, Dragon Hand,
  Moon pointers) come from `FrontDial`'s depths and `FrontDial.lifts`; the Moon's parts hang below
  its pointer down to `FrontDial.moonReach`, and q1's turn comes from b0's (`FrontDial.q1Spin`,
  `PhaseDeviceTests`); a new layer or size must
  keep `FrontDialStackTests` passing (each a gap clear of the next, each disc held by its own
  tube, nothing else at the Sun's post's radius; the central parts above the golden sphere).
- What holds the table's parts (k2's bracket, e4's posts) is in `LunarTable`; a change to the
  back layers or e-axis gears must keep `BackGearMeshTests/tableFixingsHitNothing` passing. The
  sub-plate's bar is in `CircularPlateLayout` (`CircularPlateLayoutTests/subPlateIsHeldByItsBar`, `CircularPlateLayoutTests/nothingCollides`).
- The front dial's marks, names, holes and sizes are in `FrontDialLayout`, each front part's
  angle in `FrontDials` (from `MainDrive`, `Sun`, `Moon`, `CalendarRing`, `LunarRing`): never a
  rate of its own (`FrontDialTests`). The ring's peg must stay in a hole (`pegAlwaysSitsInAHole`,
  `lunarRingSitsInAHoleAndIsRead`).
- Each planet's synodic angle comes only from its train's teeth in `Planet.Train` and b1's turns,
  its ring's direction from that and the mean Sun; calibration only at the epoch, to the JPL values
  in `Planet.Calibration` (`PlanetTests`). A change to a train or to the mean Sun must keep
  `PlanetSkyTests` passing (two-sided drift and equation of center), and a change to how a ring
  points or is set must keep `PlanetRingSkyTests` passing (each ring's error within 1° of what
  circles leave out of Kepler's ellipses, faithful and re-anchored); JPL's planets are refetched
  only with `scripts/fetch-planets.py`. The Dragon Hand's start comes from the Eclipse Year Model
  (`DragonHandTests`).
- A movie's frames come only from `Movie.moment(ofFrame:)` and `camera(ofFrame:)` (exact from the
  range, never added up) and are drawn by the same `MechanismScene` as `--render`; a movie is put
  at its path only once read back whole (`MovieTests`).
- The lunar ring's months come only from `LunarRing`: the pointer from b1 through its train,
  months at mean new moons, the ring at each month's start within half a mark of the pointer
  (`LunarRingTests`).
- The Main Plate stands behind layer 2 (`BackLayout.lastLayerBeforeMainPlate`) and every back
  arbor runs into a bearing in it but f's, held by the back plate (`BackLayout.shaft`,
  `heldByBackPlate`); its outline, b1's brackets and spacers and d2's spacer are in `Frame`. A new
  back gear, a moved axis or a longer arbor must keep `FrameTests` passing (each arbor clear of
  other gears along its whole length; brackets and spacers clear of what turns beside them). A
  spacer joins layers in the exploded view (`ExplodedView.joiningKinds`).
- Arbor positions, gear layers and the back plate are in `BackLayout`, dial shapes and pointer
  directions in `BackDialLayout`; a moved axis or resized gear must keep `BackLayoutTests`
  passing (meshing distances, no collisions, everything on the plate).

### Owner decided: ask before changing

- Every dated decision under "Project" above is the owner's: none is reopened without a new
  reason. Nothing further is listed here.

## Owner's direction

A real-time, date-driven Metal model of the Antikythera Mechanism built "the Lepine way": every
part positioned from the input date through the real gear ratios, tested against published facts
and the real sky, and honest about what is reconstructed. What comes later: `docs/plan.md`, the
later batches.

## Open questions

- None open.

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

- `docs/howto.md`, "Trimming `state.md`": also list rules a named test already enforces, to move
  to their feature page's Decisions; and a batch-end pass over `docs/plan.md` that cuts finished
  steps to their one-line table row. Without them, both files only grow (here state.md went from
  229 to 403 lines in three batches, plan.md to 1,128).

- `/next-step` step 5: run the test on `main` as a command of its own, never piped (`| tail`) or
  chained into `git push` with `&&`: a pipe takes the last command's exit code, so a failed run
  still pushes (happened in step 7a; the failure was a one-off GPU error and the rerun passed).
- `docs/howto.md`, "Batch-end checks": at the end of a part or release, audit its "done when"
  list condition by condition (a test or a run for each) before tagging; added here as a
  project-specific check in step 9b, but nothing in it is specific to this project.
- `docs/howto.md`, "Checking a cleanup": record the old commit's outputs twice and compare the two
  before using them as a baseline; something can change from run to run on unchanged code (here,
  mesh handles from a dictionary's order), and it is cheaper to find that before the cleanup.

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
