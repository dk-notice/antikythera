# Testing

## Running them

`scripts/test.sh` (all), or with one target, suite or test as its argument; its header gives the
forms. The full log is `build/test.log`. A full run ends with the tests' time per target:

```
Tests took 42.3 s: WebCoreTests 3.8 s, SceneTests 22.0 s, ModernSkyTests 0.0 s, MechanismTests 8.3 s, GeometryTests 1.6 s, ArchitectureTests 0.3 s, AppTests 6.2 s.
```

## Keeping the suite lean

- **Budget:** a full run's tests take at most 60 s (owner, 2026-12-10); `scripts/test.sh` warns
  above it.
- **The scene-building tests run one after another** (their suites are `@MainActor`), so
  their time adds up;
  in a full run's log a main-actor test's time includes its wait, so time a slow suite alone
  (`scripts/test.sh <Suite>`).
- **One scene per target:** a test that only reads the scene takes it from `SharedScene.get()`,
  SceneTests' the scene alone, AppTests' the scene with its renderer; building one costs about
  0.4 s, its lettering built only when first drawn. A test that reads the scene's whole mesh list
  builds its own (`CutawayTests/everyDrawnMeshIsClosed`).
- **Over budget, or at a batch end:** `docs/howto.md`, "Tests still lean"; a test is removed
  only with the owner's OK (below).

## CI

A Linux CI on GitHub (step 76b, [ci-and-site.md](features/ci-and-site.md)) runs, on every push:
the tests of Mechanism, ModernSky, Geometry, Scene, WebCore and `ArchitectureTests`;
`check-docs.py` and `check-tests.py`; the WebAssembly core's check (`Web/core/check.mjs`); and the
web viewer's kept and shared settings (`Web/check-kept-settings.mjs`); and, on the assembled
site, that every script parses and finds the modules it imports, and every file the page
fetches is there (`Web/check-site.mjs`).
AppTests needs Metal and AppKit, so it runs only on a Mac: GitHub's Macs are slow, virtual and
have no real GPU (owner, 2026-12-06). The gate is still a full `scripts/test.sh` pass on a Mac
that covers each push to `main` (`docs/howto.md`, "Guards"); the CI is an independent second check.

## Kinds of test

The plan is four layers, from cheapest to strongest ([research.md](research.md#testing)):

1. **Ratio facts:** each gear train's exact fraction equals its published period relation.
2. **Cycle closure:** each dial's cycle closes where the papers say (the Saros pointer after 223
   months, the Metonic calendar after 235).
3. **Known errors against the sky:** positions compared with JPL Horizons; the mechanism must be
   wrong in exactly its known ways, so the tolerance is two-sided.
4. **Eclipses:** the generated glyphs against the surviving ones and NASA's eclipse canon.

Besides these: **architecture** (which module may import what), **geometry** (closed solids; in the layout, meshing distances and no overlaps; teeth that never cross), **reference images** of rendered frames, and the
**commands** through the control channel.

The **design lock** (`DesignLockTests`, [design-lock.md](features/design-lock.md)) compares every
drawn part's box, triangles and volume, under each setting that changes what is drawn, with the
approved manifest; like a reference image, a stored manifest is replaced only after a person has
looked at the list of changes. The comparison itself is checked on a made-up manifest.

A reference image that no longer matches writes the new frame and a difference image to
`build/reference-images/`. Look at them; a stored image is replaced only after a person has looked at
the new one.

**The WebAssembly build** is compared with the Mac by `Web/core/check.sh`, run by hand before
merging a change to the portable modules and by the Linux CI on every push (the Mac's readouts
stored in `Web/core/readouts.txt`, kept true by `StoredReadoutTests`): the readout on a set of dates and option sets, the design
manifest, every part's box, triangles and volume recomputed in JavaScript from the exported
arrays, the web viewer's date moves, its exploded parts, its readings, its views and the cut,
and the guide: the cards file read in WebAssembly, the Saros card's words and its spotlight
([web-core.md](features/web-core.md)). The web viewer's controls and gestures have no
automated check: they were tried by hand in the browser. Its kept and shared settings have one:
`node Web/check-kept-settings.mjs` (step 77b) checks which settings a link or a browser's kept
text gives (unknown names and odd values left out), what each command keeps (the views but
one train), what Copy Link writes (the guide card, carried but never kept, among it), and that a link naming every plate is taken (the plates
read from `core.js`, so a new plate is counted); not what the page then does with them, which was tried by hand
([web-viewer.md](features/web-viewer.md)). `scripts/test.sh` doesn't run it (it needs the
WebAssembly toolchain), so it is run by hand.

**The WebGPU renderer** is compared with the Mac by `Web/renderer/check.py`, run by hand before
merging a change to the web renderer or to the Metal shaders it copies: views drawn in Chrome
without a window, with ambient occlusion and shadows off and on, the stored reference pictures'
dates and options among them, each against the Mac's `--render`, within a tolerance over 4 × 4 blocks
([web-renderer.md](features/web-renderer.md#checked-against-the-mac)). Three cases are also drawn
without multisampling, with FXAA, as Safari draws them, and the page's multisampling check must
keep Chrome at 4×; two are cut away, a half and a quarter, within their own limit; one is the Saros guide card,
within the guide cases' limit. Safari itself
is checked by hand, through the benchmark.

## What each group of tests guards

Grouped by what they protect; a group's suites are named so `scripts/test.sh <Suite>` can run
them. The test files' doc comments give the numbers and sources. Each group says what it
doesn't cover, so a change there is checked another way.

### The rules of the code (ArchitectureTests)

- **Guards:** each module imports only what `CLAUDE.md`'s table allows (Mechanism, ModernSky,
  Geometry and Scene only the C library's math, no Foundation; no `simd` in Geometry or Scene);
  Mechanism never reads the clock; the shaders, and the Renderer's Swift that sets them up, use
  nothing WebGPU lacks; every folder under `Sources/` is in the table; the test folders the Linux
  CI builds import only the portable modules, the C library, Foundation and Swift Testing (on the Mac every
  module is visible to every test, so a stray `import Renderer` passes there). Each check's own reader is
  tested on planted text (imports after `;` or a comment, each clock read, each WebGPU gap).
- **Doesn't guard:** memoryless render targets; whether a module's code belongs where it is.

### The model as numbers (MechanismTests, ModernSkyTests)

- **Time and arithmetic:** `FractionTests` (exact fractions, no overflow at AD 999,999),
  `CalendarDateTests` (Meeus both ways, every day 600 BC–AD 2200, the 1582 reform, typed forms
  and their refusals), `DateEntryTests` (the date field's two forms, moved here from AppTests with
  `DateEntry` in step 76a), `MainDriveTests`, `EpochTests`, `ReadoutDecimalsTests` (the readout's own
  decimal writing, which replaced `String(format:)`), `ReadoutTests` (what `--readout` prints,
  moved here from AppTests in step 76b so the Linux CI runs it), `ReadingsTests` (the web's
  readings card: the readout's numbers in its words, a stopped pointer, the setting line).
- **Guide mode:** the cards file has one short paragraph for every card and no unknown heading,
  its reader keeps only the cards' text, each card's reading matches the readout, and each card
  lights its own dial and no other back dial's, fading theirs; only markings fade, each into
  the lit part that holds it, and every marking is a part held by one that isn't
  (`GuideCardTests`).
- **The trains:** every ratio against its period relation (`BackGearingTests`,
  `FrontGearingTests`, `PlanetTests` with the pins and calibration), each output's train from the
  crank link by link (`TrainsTests`), a1's turns and clearances (`CrankTests`), k1/k2's pin and
  slot and e6's uneven turn (`LunarTableTests`).
- **The dials:** each cycle closes and each pointer reads where the gearing puts it
  (`BackDialsTests`, `MetonicCalendarTests`, `BackPointerTests`, `PointerResetTests`,
  `MoonTests`, `MoonPhaseTests`, `MoonPhaseAnomalyTests`, `SunTests`, `CalendarRingTests`,
  `LunarRingTests`, `DragonHandTests`, `FrontDialTests`); the ring marks where the motion puts
  them (`SynodicScaleTests`, `AgeOfTheMoonScaleTests`); F2014's 51 glyphs and every surviving one
  (`EclipseGlyphsTests`); the web's Moments land on the minute the dial shows their event (the
  sphere full or new, the Games dial entering year 1), the Mars pointer turning back at its
  station, a month after its moment or at once from within that month, the
  eclipses on the readings card's glyph days, none past the latest date or with the Saros
  pointer stopped (`NotableMomentTests`); the Moments list both apps run has a line for each,
  and the Moon's motion takes away what the Gears preset takes from the back (`MomentLineTests`,
  in SceneTests, with `PlateLayersTests` for the plates' order and the presets).
- **Against the sky, two-sided** (the model must be wrong in its published ways, not more and not
  less): Sun and Moon (`SkyTests`), the planets in both windows (`PlanetSkyTests`,
  `PlanetRingSkyTests`), NASA's eclipse canon (`EclipseRecordTests`), re-anchored on the modern
  sky (`ReanchorTests`, `ReanchorSkyTests`). ModernSkyTests check the modern formulas themselves:
  ΔT against NASA's tables, the mean Sun, Moon, anomaly and node against Meeus's examples and JPL
  in 205–150 BC, Standish's planets against JPL.
- **Layout and evidence:** places, meshing distances and no collisions (`BackLayoutTests`,
  `FrameTests`, `FrontLayoutTests`, `FrontGearLayoutTests`, `CircularPlateLayoutTests`); parts
  against the CT readings (`FragmentACTReadingsTests`, `FragmentDTests`); `CaseTests`,
  `CoverTests`, `BackScaleTests`, `SpiralPointerFixingTests`; what survives and the markings
  against the editions (`EvidenceTests`, `MarkingEvidenceTests`); labels and English
  (`GearLabelTextTests`, `EnglishLetteringTests`); the defaults are the 2021 model
  (`ReconstructionOptionsTests`); every hypothetical part in a credit group
  (`ReconstructionCreditTests`).
- **Doesn't guard:** that a published number was read right from its paper (the parts audit
  below is a reading, not a test); sizes on the drawn meshes (SceneTests do that).

### The meshes (GeometryTests)

- **Guards:** shapes closed, facing out and at their sizes (`GearShapeTests`, `TurnedShapeTests`,
  `CaseShapeTests`, `BackPlateShapeTests`, `FrontDialShapeTests`, `PiercedLugShapeTests`,
  `FragmentDShapeTests`, `SpiralPointerFixingShapeTests`, `PartLabelShapeTests`); the crown gears'
  flat-shaded triangles lit as they face, within 0.5° (`CrownGearShapeTests`); teeth never cross
  at 241 moments (`BackGearMeshTests`, `FrontGearMeshTests`); lettering in its place and clear of
  everything (`GlyphMarkTests`, `MarkingSplitTests`, `FrontDialWordsTests`, `LetteringFontTests`
  with every character engraved in Greek and English from the baked font,
  `BackInscriptionTests`, `BackPlateInscriptionTests`, `BackCoverInscriptionTests`,
  `FrontCoverInscriptionTests`, `ParapegmaInscriptionTests`, `LongInscriptionEnglishTests`,
  `RingMarkingsTests`); the baked outlines against Core Text's stored numbers
  (`TrueTypeFontTests`: sizes, advances, the boxes of a simple and a composite glyph, kerning, a
  contour of control points only, every label character in the labels' font), so no Apple
  framework is needed.
- **Doesn't guard:** our TrueType reader itself, which runs only in `scripts/bake-fonts.sh`
  (when it took over in step 69, all 15,629 engraved letter loops matched Core Text point for
  point, a one-off check); whether the committed baked files still match the fonts:
  `scripts/bake-fonts.sh --check` does that.

### What Scene decides (SceneTests)

- **Guards:** only plain bronze ages, and only used bronze is worn (`AgeColorTests`); where the
  cut's wedge falls for its kind, angle and opening (`CutawayWedgeTests`); turns, products and
  points match Apple's `simd` to the last bit on the Mac, and the inverse undoes a place
  (`TransformTests`); the drawn model against the approved manifest, written as `printf` writes it
  (`DesignLockTests`, above). The drawn parts, with no GPU, so on Linux too (moved from AppTests
  in step 76c): every part named, driven and held (`ConnectionAuditTests`); each view's parts
  (`ExplodedViewTests`, `CutawayTests`: every mesh closed and facing out, only the central arbor
  solid on the axis; `OneTrainTests`, `PartFilterTests`, `EvidenceViewTests`: the classes, every
  pin iron, pale only where hypothetical); labels on their own metal (`GearLabelTests`,
  `PartLabelTests`); clearances (`CoverClearanceTests`, `CrankMeshTests`, `PhaseDeviceTests`,
  `FrontDialStackTests`, `StrapHoleTests`); sizes on the drawn meshes (`PublishedSizesTests`,
  `CTRedrawsTests`); each part's finish from how it was made (`FinishTests`); guide mode's spotlight keeping the
  card's parts, fading other engraving on a lit plate or ring and dimming the rest, nothing
  moved; over every card and the options that change parts, only engraving fades (but the sink
  floor's reconstructed half) and the Front Cover's molding and Sub-Plate's bar are dimmed with a
  front card; the list of markings is what the scene draws as engraving, both ways
  (`SpotlightTests`).
- **Doesn't guard:** how those parts look drawn, and the commands that reach them: AppTests keeps
  a suite of the same name for the views, `GearLabelTests`, `FinishTests` and
  `ConnectionAuditTests` (below). The connection audit's printout and its marks for what
  hiding leaves unheld come from the App's `ConnectionAudit`, so they stay in AppTests.

### The web exports (WebCoreTests)

- **Guards:** each option's number reaches its own option, and a number out of range, too many or
  too few is refused (`OptionCodesTests`); the web viewer's date, typed, stepped, cranked, set to
  now or run, lands where the Mac's command does, a moment where `NotableMoment` finds it, and a
  refused move leaves it (`ShownMomentTests`);
  the settings it holds keep a by-hand reset and an anchor where they were made as the date moves,
  a refused setting changes nothing, and the drawer's words and state cover every setting
  (`ShownSettingsTests`); the Views drawer's codes pick the look, train and stamps the Mac's
  commands pick, the nodes' train is refused without the Dragon Hand, and its words cover every
  plate, look and fitted train (`ShownViewTests`); the cut's codes pick the Mac's `Cutaway`,
  out-of-range ones are refused, and its words read back as the Mac's `Cut` (`CutWordsTests`);
  the guide's lines put together read as the Mac's `guide` reply for every card, the cards' list
  names each with its face, and card codes out of range are refused (`ShownGuideTests`);
  what `core.js` copies by hand: its plates' order, default plates, evidence classes, ages,
  looks, trains, guide cards, cut kinds, standard options, part stride and cut word count, read from the file
  as text, and the parts' and meshes' words read back at the offsets it uses, each stamp after
  its part, material, finish and cut pattern included (`CoreLayoutTests`); every line of the
  text answers `core.js` splits on tabs and newlines has its kind's count of fields, so no
  setting's note, label, moment or reading holds either (`TextAnswersTests`).
- **Doesn't guard:** what crosses to JavaScript in WebAssembly, which `Web/core/check.sh` checks,
  by hand and in the Linux CI (above), including each setting word's effect and WebCore's copy of
  `Anchoring`, through the stored readouts. The Settings, Views and Guide drawers themselves have no test:
  their controls were checked by hand in the browser. `CoreLayoutTests` reads the words at the offsets
  `PartWords` documents, not `core.js`'s own code: a typo in `core.js`'s reader shows only in
  `check.mjs` (the places) or the renderer's pictures (material and finish).

### The app as a user drives it (AppTests)

- **Commands and options:** `LaunchOptionsTests`, `RunningTests` (with the time bar's speed slider: its
  stops and words),
  `AppReadoutTests` (the readout's parts that need the App: `Anchoring`, the clock's date),
  `StoredReadoutTests` (`Web/core/readouts.txt` against `--readout`), `SettingsDrawerTests` (every option placed in the drawer, the folded calibration naming what is off), `SavedSettingsTests`, `OrbitCameraTests` (with the views
  and limits the web's `camera.js` copies, the opening view, the moves' time and the 35° turn among them),
  `CrankKnobTests`, `IdleWindowTests`, `CameraMoveTests` (a view eases there and a drag stops it;
  Explode and an opening cut turn the camera from a face), `MomentsCommandTests` (every Moments
  line is the window's own commands; `moment`, `jump` and `moments`, a jump keeping nothing), and `ControlChannelTests` (commands over a real socket,
  Live and what ends it, refusals, only whole lines in time run, the socket's folder and its `0600` mode).
- The floating panels' layout and look have no test: they were checked by screenshot (step 79c),
  the Guide drawer too (step 80a).
- **Pictures:** stored frames, all bronze since step 60, with a pixel's change and the whole
  picture's mean change both bounded (`ReferenceImageTests`); the studio image held exactly in
  half floats, so M1 and M2 get the light the tests use (`StudioLightTests`, reading the `.hdr`
  file by path); occlusion only darkens, darkens gaps and leaves open faces, follows
  `--occlusion`, keeps one pass's brightness when supersampled and sees a cutaway
  (`AmbientOcclusionTests`; its limits were measured in step 59's bronze: with every part a
  mirror metal the back view darkened in over 3.6% of its pixels, between the angle clamped at
  90°, 3.35%, and not, 3.83%); the three shadow lights, shadows that only darken and are drawn
  again when parts move and let go when Shadows goes off (`ShadowTests`); finishes that move with
  their parts and are faint in a whole view, the switch overriding every part's own
  (`FinishTests`); the back paler and pinker
  just polished, darker and browner used (`AgeTests`).
- **The web renderer's uniforms:** each struct laid out alike in Swift, Metal, WGSL and the
  JavaScript's offset tables, the occlusion's and shadows' included, the shadow maps' partial
  frame (`FrameCut`) at the frame's offsets, and the Mac's settings it copies
  (`UniformLayoutTests`); its pictures are checked by hand (above).
- **Files:** the `--layout` SVGs (`LayoutDrawingTests`, `FrontLayoutDrawingTests`,
  `TrainDrawingTests`), each movie setting reaching its frames, the window's single parts among them (`MovieTests`), the credit and
  record (`ExportCreditTests`).
- **Views through the window and the command line:** each view's command, its easing in the
  window, `--render` and `--video`, and that it isn't kept between launches (`ExplodedViewTests`,
  `CutawayTests` with the cut faces in a picture, `OneTrainTests` with `--train`'s printout,
  `PartFilterTests` with every drawn part nameable, `EvidenceViewTests`, `GuideCommandTests` with the
  drawer turning it off and the bundled cards file); a label carried into the
  Mac's frame (`GearLabelTests`); the `--connections` printout and what hiding hypothetical parts
  leaves unheld (`ConnectionAuditTests`). Where the parts go is in SceneTests.
- **Doesn't guard:** there is no `RendererTests`: the renderer is tested only through the
  pictures above, and the rounding in the studio image's blurred levels only within
  `ReferenceImageTests`' tolerance. Checked by hand instead ([howto.md](howto.md#checking-it-works)):
  an M1 or M2 itself (the tests run on an M4), the window's frame rate with occlusion, shadows and
  finishes on, whether shadow edges or finishes flicker while cranking, whether each finish looks
  like what it stands for, how the window feels (dragging, zooming) and whether the look is
  right. The release scripts (signing, notarizing, the draft release) have no automated test:
  they need the owner's certificate and Apple's service, and are checked by running them
  ([releases.md](features/releases.md)).

## The parts audit

Step 49 (2026-12-12) read every part `--connections` lists against the reference set
([research.md](research.md#the-reference-set-which-source-settles-a-part)): each number's
source from the code, checked in the paper's text, its rank, and whether a place was read by
eye. It repeats the review of 2026-12-10 (226 parts then). It is a reading, not a test: what it
found measurable, steps 50 to 52 commit as data with tests (step 51's readings: [research.md](research.md#dimensions-and-rendering-references), "The CT checks").

| Kind | Parts | Matched | Findings | Already left by an owner decision |
|---|---|---|---|---|
| Gears | 69 | 56 | 8 | 7 |
| Shafts and tubes | 48 | 39 | 3 | 7 |
| Linkages | 29 | 13 | 4 | 4 |
| Frame | 31 | 15 | 10 | 4 |
| Case and covers | 15 | 11 | 3 | 1 |
| Indicators | 39 | 34 | 5 | 6 |
| Markings | 24 | 13 | 5 | 6 |
| **All** | **255** | **181** | **38** | **35** |

Of the 38 findings, 16 were tags or comments fixed in step 49 (a source found for a render's
number, a size following a render tagged chosen, a page corrected, an unused constant
deleted); 3 were decided by the owner (the front rings' radii kept, agreeing with IAM2016
within its error; the Main Plate's single 2.0 mm sheet from the CT; the case's walls at Price's
6.0 mm); 19 go to steps 50 and 51 (places read by eye to check on Fragment A's CT, and sizes a
higher-ranked source gives: b1's spoke widths, the pins' 1 mm radius and the Circular Plate's
40 mm hole [FJ2012 §4.2], the back dials' 1.2 mm letters, and others; two were found twice).
No tooth count, train ratio or pin distance differed from its source.

**The Moon phase cylinder against Carman & Di Cocco** [CDC2016 §1], their CT sizes times the
0.9 of their note 8, checked against the paper: of 25 sizes, 9 kept (Wright, F2021 or IAM2016
give them, within 0.6 mm of CDC's), 12 chosen ones replaced in step 50 (owner OK'd,
[moon-cylinder.md](features/moon-cylinder.md)), 4 not taken, the design locked since (q1 about 4.7 mm deep,
its window, the arbor's slot, its collar and pipe).

**Dial readings against the 2021 papers:** F2021 and its supplement give no dated readings.
F2014, which F2021 cites for the eclipses, gives six at the epoch (the Saros dial's first month,
the mean Sun, the Moon at apogee, the Sun's distance from the node, the glyphs of months 2 and
8): `--readout` agrees with all six, by construction, since the epoch and the glyphs were set
from F2014.

**The chosen numbers sorted by reading** (`scripts/count-chosen.py`'s 302 tags on `main` as
step 49 began): 120 free picks on surviving or reconstructed parts, 28 bounded by a source or
a fit, 117 on hypothetical parts, 36 the app's own, 1 not a tag. The free picks by kind:
markings 34, indicators 25, case and covers 20, frame 15, linkages 13, gears 11, shafts and
tubes 2. The 113 doc-comment mentions cover about 254 numbers more (54 free, 58 bounded, 127
hypothetical, 15 the app's own). Untagged guesses: about 25 numbers with no tag or mark, none
a size above 0.1 mm on a real part; those on real parts were tagged. Step 49's tag fixes took
the count to 307: five numbers that had passed as measured or carried no mark are now marked
chosen. The sort of 2026-12-11 counted numbers (305: 117 free, 46 bounded, 102 hypothetical, 40
the app's own), not tags, so the two compare only roughly.

## Opt-in tests

None yet.

## Removed with the owner's OK

Tests removed, and files given a new skip or expected-failure marker, with the owner's agreement.
`scripts/check-tests.py` lets exactly these through. One line each, e.g.
"- `oldExportTest`: replaced by `exportRoundTrip` (owner, 2026-12-10)".

Removed in the test-suite review (owner, 2026-12-10), each fault still caught by the test named:

- `faithfulIsTheDefault` (`ReanchorTests`): `ReconstructionOptionsTests/defaultsArePure2021`.
- `namesStayInsideTheirScales` (`FrontDialShapeTests`): `FrontDialWordsTests`, the same bands in
  both languages and for both rings.
- `shaftsPassClearOfOtherGears` (`BackLayoutTests`): `FrameTests/arborsPassClearOfOtherGears`,
  along each arbor's whole drawn length.
- `everyLetterIsDrawn` (`BackCoverInscriptionTests`, `FrontCoverInscriptionTests`,
  `ParapegmaInscriptionTests`): `LetteringFontTests/everyEngravedLetterComesFromTheBundledFont`,
  and each suite's `lettersDontTouch`, which needs every letter's outline.
- `theConsecutiveMonthAndSouthernLimitsExcludeGlyphs` (`EclipseGlyphsTests`):
  `theModelGeneratesF2014sTableCellByCell`, whose exact lists hold cells 2, 31 and 38.
- `eachLabelSaysNameTeethAndSource` (`GearLabelTextTests`): `everyLabelComesFromTheGearsData`,
  the same rule for every gear.

Rewritten in step 33 (owner, 2026-12-11), when each back gear got its own depth and the layers
no longer stand apart; none was removed, and the number of tests is unchanged:

- `noTwoGearsInOneLayerOverlap` and `gearsInDifferentLayersAreApartFrontToBack`
  (`BackLayoutTests`): `gearsThatShareDepthAreApartUnlessTheyMesh`, the same collisions for
  gears that share depth rather than a layer, and `gearsStandAtTheirDepthsOnTheCT`.
- `mainPlateStandsBetweenLayersTwoAndThree` (`FrameTests`): `mainPlateStandsBetweenM1AndM2`,
  without the layer gap, since faces may touch.
- `spacersLieUnderB1sRim` (`FrameTests`): `spacersFormOneRingUnderB1sInnerRim`, since on the CT
  the spacers reach inside the rim.
- `tableGearsFitTheirLayers` (`BackGearMeshTests`): `tableGearsStandBesideTheGearsTheyMesh`.
  `tableGearsHitNothing` and `tableFixingsHitNothing` keep their names, checking by depth and
  for k2's bridge and lug in place of the posts and bracket.

Rewritten in step 38 (owner, 2026-12-11), when the D-plate took the outline of Fig. S14 and was
joined to the Strap; none was removed:

- `venusArborsStandOnTheDPlate` (`FrontGearLayoutTests`):
  `theDPlateCarriesVenussTwoArborsUnderTheStrap`, the same two arbors inside the plate's new
  outline, with metal round each bearing. `layersFitBetweenB1AndTheStrap` and
  `venusBracketStandsOnSpokeCsFlatAndHoldsItsArbor` keep their names: the first now holds each
  gap, the two joins a hair and the rest equal.


## Renamed

Tests given a new name, old name first. `scripts/check-tests.py` reads these lines.

- `everyGearIsLabelledOnEachFace` is now `everyGearIsLabeledOnEachFace`: US spelling (owner, 2026-12-10).
- `marsTurnsBackAMonthAfterItsMoment` is now `marsTurnsBackAtItsStation`: the moment shown is the station itself within its lead (step 79).
- `cancelledMovieLeavesNothing` is now `canceledMovieLeavesNothing`: US spelling (owner, 2026-12-10).
- `everyListedFaceIsLabelled` is now `everyListedFaceIsLabeled`: US spelling (owner, 2026-12-10).
- `ageIsNewUnlessChosen` is now `ageIsUsedUnlessChosen`: Used became the default age (owner, 2026-12-13).
- `circularPlateIsLabelledRoundItsRim` is now `circularPlateIsLabeledRoundItsRim`: US spelling (owner, 2026-12-10).
- `frontCoverMouldingIsClosedAndMoulded` is now `frontCoverMoldingIsClosedAndMolded`: US spelling (owner, 2026-12-10).
- `frontCoverIsThe2021PlateInItsMoulding` is now `frontCoverIsThe2021PlateInItsMolding`: US spelling (owner, 2026-12-10).
- `restoredLettersOnlyWithTheTint` is now `restoredLettersInBronzeAndByEvidence`: the Bronze look draws the restored letters too (step 55; owner, 2026-12-10).
- `everyGearLiesOnTheMainPlate` is now `backGearsStandOnThePlateAndMayOverhangItsEnds`: the shorter Main Plate carries every arbor, and h1 overhangs its lower end (owner, 2026-12-12).
- `caseStaysAndItsFixingsGoWithTheirPlates` is now `wallsStayAndEveryPlateTakesWhatHoldsIt`: the battens and rails no longer stay with the case (step 44; owner, 2026-12-11).
- `pngFrameIsExactlyTheRenderedFrame` is now `pngFrameIsTheRenderedFrame`: a movie frame matches a fresh render up to the GPU's rounding noise, not to the byte (recommended, owner OK'd, 2026-12-14).
- `dragonHandReachesTheTriangles` is now `dragonHandReachesTheZodiac`: the hand reaches past the true Sun's ring to the zodiac's degree strokes (step 42; recommended, owner OK'd, 2026-12-11).
