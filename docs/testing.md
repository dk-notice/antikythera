# Testing

## Running them

`scripts/test.sh` (all), or with one target, suite or test as its argument; its header gives the
forms. The full log is `build/test.log`. A full run ends with the tests' time per target:

```
Tests took 31.5 s: WebCoreTests 0.0 s, SceneTests 2.2 s, ModernSkyTests 0.0 s, MechanismTests 8.0 s, GeometryTests 1.5 s, ArchitectureTests 0.3 s, AppTests 19.5 s.
```

## Keeping the suite lean

- **Budget:** a full run's tests take at most 60 s (owner, 2026-12-10); `scripts/test.sh` warns
  above it.
- **The scene-building App tests run one after another** (their suites are `@MainActor`), so
  their time adds up;
  in a full run's log a main-actor test's time includes its wait, so time a slow suite alone
  (`scripts/test.sh <Suite>`).
- **One scene:** an App test that only reads the renderer and scene takes them from
  `SharedScene.get()` (`Tests/AppTests/SharedScene.swift`); building one costs about 0.4 s, its lettering built only when first drawn. A test
  that reads the scene's whole mesh list builds its own (`CutawayTests/everyDrawnMeshIsClosed`).
- **Over budget, or at a batch end:** `docs/howto.md`, "Tests still lean"; a test is removed
  only with the owner's OK (below).

## No CI

There is no CI on GitHub (owner, 2026-12-06): GitHub's Macs are slow, virtual and have no real GPU,
so they could run only part of the tests. The check is a full `scripts/test.sh` pass on a Mac that
covers each push to `main` (`docs/howto.md`, "Guards").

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
merging a change to the portable modules: the readout on nine dates and option sets, the design
manifest, and every part's box, triangles and volume recomputed in JavaScript from the exported
arrays ([web-core.md](features/web-core.md)). `scripts/test.sh` doesn't run it (it needs the
WebAssembly toolchain); CI does from step 76.

## What each area's tests cover

One line per suite: what it guards, not each assertion. The test files' doc comments give the
numbers and sources.

**ModernSkyTests:** ΔT against NASA's tables; the mean Sun, Moon, anomaly and node against
Meeus's examples and JPL's Sun and Moon in 205–150 BC; Standish's planets against JPL.

**ArchitectureTests:** each module imports only what `CLAUDE.md`'s table allows (Mechanism,
Geometry and Scene the C library's math only, no Foundation, and no `simd` in Geometry or Scene), Mechanism never reads the clock, the shaders use
nothing WebGPU lacks, nor does the Renderer's Swift set it up
(`shadersUseOnlyWhatWebGPUHas`), every folder under `Sources/` is in the
table. Each check's own reader is tested on planted text: imports after `;` or a comment, each
clock read, each WebGPU gap.

**MechanismTests**, the model as numbers:

- Time and arithmetic: `FractionTests` (exact fractions, no overflow at AD 999,999),
  `CalendarDateTests` (Meeus both ways, every day 600 BC–AD 2200, the 1582 reform, typed forms
  and their refusals), `MainDriveTests`, `EpochTests`, `ReadoutDecimalsTests` (the readout's
  own decimal writing, which replaced `String(format:)`).
- The trains: `BackGearingTests` and `FrontGearingTests` (each ratio against its period
  relation), `PlanetTests` (the planet trains, pin geometry and calibration), `TrainsTests` (each output's train from the crank, link by link), `CrankTests`
  (a1's turns and its clearances), `LunarTableTests` (k1/k2's pin and slot, e6's uneven turn).
- The dials: `BackDialsTests` (each cycle closes), `MetonicCalendarTests` (the months and skipped
  days against the dial), `BackPointerTests`, `PointerResetTests`, `MoonTests`, `MoonPhaseTests`,
  `MoonPhaseAnomalyTests` (Carman & Di Cocco's gears fit and turn), `SunTests`,
  `CalendarRingTests`, `LunarRingTests` (the 354-day ring), `DragonHandTests`, `FrontDialTests`,
  `SynodicScaleTests` and `AgeOfTheMoonScaleTests` (the ring marks where the motion puts them),
  `EclipseGlyphsTests` (F2014's 51 glyphs and every surviving one).
- Against the sky, two-sided: `SkyTests` (Sun and Moon), `PlanetSkyTests` and
  `PlanetRingSkyTests` (planets in both windows), `EclipseRecordTests` (NASA's canon),
  `ReanchorTests` and `ReanchorSkyTests` (re-anchored on the modern sky).
- Layout and evidence: `BackLayoutTests`, `FrameTests`, `FrontLayoutTests`,
  `FrontGearLayoutTests`, `CircularPlateLayoutTests` (places, meshing distances, no collisions),
  `FragmentACTReadingsTests` and `FragmentDTests` (parts against the CT readings), `CaseTests`,
  `CoverTests`, `BackScaleTests`, `SpiralPointerFixingTests`, `EvidenceTests` and
  `MarkingEvidenceTests` (what survives, and the markings against the editions),
  `GearLabelTextTests`, `EnglishLetteringTests`, `ReconstructionOptionsTests` (the defaults are
  the 2021 model), `ReconstructionCreditTests` (every hypothetical part in a credit group).

**GeometryTests**, the meshes:

- Shapes closed, facing out and at their sizes: `GearShapeTests`, `TurnedShapeTests`,
  `CaseShapeTests`, `BackPlateShapeTests`, `FrontDialShapeTests`, `PiercedLugShapeTests`,
  `FragmentDShapeTests`, `SpiralPointerFixingShapeTests`, `PartLabelShapeTests`.
- The crown gears' (q1's, a1's) flat-shaded triangles lit as they face, within 0.5°:
  `CrownGearShapeTests`.
- Teeth never cross at 241 moments: `BackGearMeshTests`, `FrontGearMeshTests`.
- Lettering in its place and clear of everything: `GlyphMarkTests`, `MarkingSplitTests`,
  `FrontDialWordsTests`, `LetteringFontTests` (every character engraved, in Greek and in English, from the baked font),
  `BackInscriptionTests`, `BackPlateInscriptionTests`, `BackCoverInscriptionTests`,
  `FrontCoverInscriptionTests`, `ParapegmaInscriptionTests`, `LongInscriptionEnglishTests`,
  `RingMarkingsTests`.
- The baked outlines (step 70) against what Core Text gave when our own reader took over
  (step 69: then all 15,629 engraved letter loops matched point for point, a one-off check):
  `TrueTypeFontTests`, with Core Text's numbers stored, so it needs no Apple framework (sizes,
  advances, the boxes of a simple and a composite glyph, kerning, a contour of control points
  only, every label character in the labels' baked font). Not tested: the reader itself, which
  runs only in `scripts/bake-fonts.sh`; its output is what the tests read, and
  `scripts/bake-fonts.sh --check` says whether the committed files still match the fonts.

**SceneTests**, what Scene decides with no GPU (steps 71, 72): `AgeColorTests` (only plain
bronze ages, and only used bronze is worn), `CutawayWedgeTests` (where the cut's wedge falls for
its kind, angle and opening), `TransformTests` (turns, products and points match Apple's `simd`
to the last bit on the Mac; the inverse undoes a place), `DesignLockTests` (the drawn model
against the approved manifest, and the manifest's numbers written as `printf` writes them).
Most tests of the drawn parts still run in AppTests, on the shared scene and its renderer
(`SharedScene`); many only read the scene's meshes and could move here.

**WebCoreTests**, the exports' inputs (step 73): `OptionCodesTests` (each option's number reaches
its own option, and a number out of range, too many or too few is refused). What crosses to
JavaScript is checked by `Web/core/check.sh`, not here.

**AppTests**, the app as a user drives it:

- Commands and options: `LaunchOptionsTests`, `DateEntryTests`, `RunningTests`, `ReadoutTests`,
  `ControlChannelTests` (commands over a real socket, refusals, only whole lines in time run,
  the socket's folder and its `0600` mode),
  `SettingsPanelTests`, `SavedSettingsTests`, `OrbitCameraTests`, `CrankKnobTests`,
  `IdleWindowTests`.
- Pictures and files: `ReferenceImageTests` (stored frames, all bronze since step 60: the pale
  look of hypothetical parts is held by `EvidenceViewTests`; a pixel's change and the whole
  picture's mean change both bounded), `StudioLightTests`,
  `AmbientOcclusionTests` (occlusion only darkens, darkens gaps and leaves open faces, drawn in
  step 59's bronze, which its limits were measured in; with every part a mirror metal, the
  back view darkened in over 3.6% of its pixels, halfway between the angle clamped at 90°
  (3.35%) and not (3.83%); an off
  frame keeps nothing of an occluded one; `--render` follows `--occlusion`; a supersampled still
  keeps one pass's brightness; where the darkening falls, on a made-up block on a plate; the
  occlusion seeing a cutaway), `ShadowTests` (the studio's three shadow lights found where they
  are; shadows only darken, and darken a fair share; the maps are drawn again when the parts move, and let go when the window's Shadows goes off; `--render` follows `--shadows`),
  `FinishTests` (each part takes the finish of how it was made, seeded from its name the same
  way every launch; the marks move with their parts; faint in a whole view; the switch overrides
  every part's own finish; the Parapegma Plate scraped with the Dial Plate; no wood grain on wood tinted to a metal By Evidence; each board of the case's wood has one
  grain along its longest side, its boards covering every face of its part without overlapping),
  `AgeTests` (the back draws paler and pinker just polished, darker and browner used; that only
  plain bronze ages, and only used bronze is worn, is Scene's `AgeColorTests`),
  `LayoutDrawingTests`, `FrontLayoutDrawingTests`, `TrainDrawingTests` (the `--layout` SVGs),
  `MovieTests` (each movie setting reaches its frames), `ExportCreditTests`.
- Views: `ExplodedViewTests`, `CutawayTests` (every drawn mesh closed and facing out; where the
  wedge falls is Scene's `CutawayWedgeTests`),
  `OneTrainTests`, `PartFilterTests`, `EvidenceViewTests` (the looks, and every pin iron, pale only
  where hypothetical), `GearLabelTests`, `PartLabelTests`.
- The drawn parts fit: `DesignLockTests` (the manifest), `ConnectionAuditTests` (every part named,
  driven and held), `CoverClearanceTests`, `CrankMeshTests`, `PhaseDeviceTests`,
  `FrontDialStackTests`, `StrapHoleTests`, `PublishedSizesTests` and `CTRedrawsTests` (sizes
  measured on the drawn meshes).

`RendererTests` doesn't exist yet: the renderer is tested through `ReferenceImageTests`,
`AmbientOcclusionTests`, `ShadowTests`, `FinishTests` and `AgeTests`, and
`StudioLightTests` (in `AppTests`, reading the `.hdr` file by path) checks that half floats hold the
studio image exactly, so M1 and M2 get the same studio light the tests use (the rounding in its
blurred levels is checked only by `ReferenceImageTests`' tolerance). Not tested: an M1 or M2 itself (the
tests run on an M4), the window's frame rate with occlusion, shadows and finishes on, whether shadow edges or finishes flicker while cranking, whether each finish looks like what it stands for, how the window feels (dragging, zooming) and whether the look is right, which
are checked by hand ([howto.md](howto.md#checking-it-works)). The release scripts (signing,
notarizing, the draft release) have no automated test: they need the owner's certificate and
Apple's service, and are checked by running them ([releases.md](features/releases.md)).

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
- `cancelledMovieLeavesNothing` is now `canceledMovieLeavesNothing`: US spelling (owner, 2026-12-10).
- `everyListedFaceIsLabelled` is now `everyListedFaceIsLabeled`: US spelling (owner, 2026-12-10).
- `ageIsNewUnlessChosen` is now `ageIsUsedUnlessChosen`: Used became the default age (owner, 2026-12-13).
- `circularPlateIsLabelledRoundItsRim` is now `circularPlateIsLabeledRoundItsRim`: US spelling (owner, 2026-12-10).
- `frontCoverMouldingIsClosedAndMoulded` is now `frontCoverMoldingIsClosedAndMolded`: US spelling (owner, 2026-12-10).
- `frontCoverIsThe2021PlateInItsMoulding` is now `frontCoverIsThe2021PlateInItsMolding`: US spelling (owner, 2026-12-10).
- `restoredLettersOnlyWithTheTint` is now `restoredLettersInBronzeAndByEvidence`: the Bronze look draws the restored letters too (step 55; owner, 2026-12-10).
- `everyGearLiesOnTheMainPlate` is now `backGearsStandOnThePlateAndMayOverhangItsEnds`: the shorter Main Plate carries every arbor, and h1 overhangs its lower end (owner, 2026-12-12).
- `caseStaysAndItsFixingsGoWithTheirPlates` is now `wallsStayAndEveryPlateTakesWhatHoldsIt`: the battens and rails no longer stay with the case (step 44; owner, 2026-12-11).
- `dragonHandReachesTheTriangles` is now `dragonHandReachesTheZodiac`: the hand reaches past the true Sun's ring to the zodiac's degree strokes (step 42; recommended, owner OK'd, 2026-12-11).
