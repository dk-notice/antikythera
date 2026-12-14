# How it works

For a reader who knows programming but not this project. For the mechanism itself (its gears, dials and the
papers behind them), see [research.md](research.md).

## Terms

- **b1:** the main drive wheel, 223 teeth, turning once per (mean) year. Every gear has a label
  like this from the 2021 reconstruction [F2021-SI Table S8]: a letter for the arbor (axle), a
  number for its place on it. Gears in front of b1 have no letters (but r1, q1, b0): the papers
  name them by system and teeth, "Mercury 72", "fixed gear 51". Every part's name is the papers'
  where they give one ([connections.md](features/connections.md)).
- **Fragment:** one of the surviving pieces, A to G and smaller ones; 27 of the 30 surviving
  gears are in Fragment A, one each in B, C and D [F2021 p.1].
- **Arbor:** an axle and the gears fixed to it, turning together. Several arbors can turn about
  one **axis** (e2 inside e3, on axis e); the layout places axes.
- **Pitch radius:** the radius at which a gear meshes, half way between its tooth tips and roots;
  two meshing gears' axes stand their pitch radii apart, plus a small allowance for loose teeth.
- **Layer:** a back gear's row in the 2008 gearing diagram [F2008-SI Fig. 14], counted from b1
  back to the back plate: the gears' order front to back. Each gear has its own depth
  (`BackLayout.frontFaceDepths`), and gears whose depths overlap must not overlap in plan unless
  they mesh ([features/back-gearing-3d.md](features/back-gearing-3d.md)).
- **Main Plate:** the bronze plate the gearing is planted on, behind b1 and the first two rows of
  gears; every other back gear turns behind it, and every arbor but f's turns in a bearing in it
  ([features/frame.md](features/frame.md)).
- **Case:** the wooden box round the plates' face that holds every plate; a **rebate** is the step
  cut along its inside that the back plate sits in, a **batten** a wooden strip under the Main
  Plate's side edge, fixed to the case's side ([features/case.md](features/case.md)).
- **Epoch (FM1):** the moment the dials start from: the first full moon of the Saros dial, 205 BC
  (astronomical year −204) May 12, 13:21 UT [F2014]. Where each pointer stands then was settled by
  the epoch check ([features/back-gearing.md](features/back-gearing.md)).
- **Synodic month:** new moon to new moon, about 29.53 days. The back spirals count these in
  cells, each month starting at first crescent.
- **Age of the Moon:** the days since new moon; in the 2021 model a scale on the true Sun's ring,
  read by the Moon pointer ([features/ring-markings.md](features/ring-markings.md)).
- **Synodic event:** a moment in a planet's cycle against the Sun: a conjunction, a station (where
  it seems to stop and turn back), a greatest elongation (farthest from the Sun) or an opposition;
  marked on the planets' rings with index letters into the Front Cover Inscription.
- **Metonic:** the 19-year cycle of 235 months; the upper back spiral (5 turns, 235 cells) shows
  its calendar, a version of the Corinthian one: twelve months a year, Phoinikaios to Apellaios.
- **Intercalary year:** a year of 13 months, here with month IV (Machaneus) repeated, which keeps
  the lunar calendar in step with the seasons; 7 of the 19 years.
- **Skipped day:** every month counts its days 1 to 30, but 110 of the 235 leave one day number
  out, making them 29 days long; the number left out is inscribed inside the Metonic spiral's
  innermost turn, on the radius of the months it applies to.
- **Callippic:** four Metonic cycles less a day, 76 years; a small dial inside the Metonic spiral
  (hypothetical).
- **Olympiad (Games dial):** the 4-year cycle of the Panhellenic games; a small dial inside the
  Metonic spiral, turning the other way, naming two festivals for each year (Isthmia and Olympia
  in year 1).
- **Scale, cell lines, follower:** each back spiral is a slot cut through the plate; the scale
  is the engraved strip outside it, divided by radial cell lines into month cells. A spiral
  pointer's follower is the pin at its end that rides in the slot, so the pointer slides through
  its bracket to the turn its reading is in, and back to the inner end when the cycle ends.
- **Pointer reset:** getting a spiral pointer's follower from the outer end of its slot back to
  the inner end when a cycle ends. Automatic (the default) jumps it back by itself; manual stops
  it at the end until a reset, as the original needed.
- **Reconstruction options:** every choice of reconstruction a user can switch, as one value
  (`ReconstructionOptions`) passed into Mechanism with the moment: the pointer reset, the calendar ring's leap step, the
  Moon phase gearing, which calendar ring (365 or 354), the planets' calibration, the Dragon Hand,
  the Moon phase cylinder (2021 or Wright's), the crank knob's material and the time (faithful or
  re-anchored). The defaults (`ReconstructionOptions.standard`) are
  **pure 2021**: the model of Freeth et al. 2021; every other choice is an alternative to it
  ([the list](features/window-and-commands.md#pure-2021-and-the-alternatives)).
- **Saros:** 223 months, after which eclipses repeat; the lower back spiral (4 turns, 223 cells).
- **Eclipse glyph:** a small inscription in a Saros cell: Σ if a lunar eclipse is possible at that
  month's full moon, Η if a solar one is possible at its new moon, and an index letter (Α1 … Ω2, then 2, 3, 4; the dial leaves the 3 and 4 blank)
  pointing to a description beside the dial. Generated by the **Eclipse Year Model** [F2014], which
  divides each month into 38 eclipse-year units (EYu) and marks months whose full or new moon falls
  near a node point. Engraved in its cell as Greek letters (Σ, Η, the index letter, barred in the
  second alphabet), a line of letters being a `Lettering`.
- **Exeligmos:** three Saros cycles, after which eclipses repeat at nearly the same time of day; a
  small dial inside the Saros spiral adds 0, 8 or 16 hours.
- **Lunar anomaly:** the Moon's varying speed, fastest at perigee (nearest the Earth) and slowest
  at apogee (farthest); the pin-and-slot on the e3/e4 table reproduces it.
- **Pin-and-slot:** two gears, k1 and k2, on axes 1.1 mm apart; a pin on k1 drives k2 through a
  slot, so k2 runs alternately ahead of and behind k1, by up to about 6.5°.
- **Mean / true:** a mean position moves evenly (the Moon's from the gear ratio alone); the true
  one adds the anomaly. The mechanism's Sun on the back dials and in the phase is the mean Sun.
- **True Sun, eccentre:** the Sun with its uneven speed through the year (slowest at its apogee),
  shown on its own ring by a pin on a gear that keeps its orientation, tracked by a follower on
  the central axis (hypothetical). This copies Hipparchos' eccentre: the Sun moving evenly on a
  circle whose center is off the Earth by 1/24 of its radius.
- **Phase, elongation:** the elongation is the Moon's longitude minus the mean Sun's; the phase is
  what the half-silver sphere on the front shows, 0° new, 180° full. In the 2021 model they are
  equal; Carman & Di Cocco's setting shows the half moon a few degrees before first quarter and after
  last quarter, as Aristarchus held.
- **Egyptian calendar, calendar ring:** the Egyptian civil year of twelve 30-day months and five
  added (epagomenal) days, 365 days with no leap day. It is engraved on a movable ring outside the
  zodiac, set by a peg in one of 365 holes, and moved back a hole every fourth year (the **leap
  step**) so the Date pointer keeps reading the right day.
- **Lunar ring, lunar-day pointer:** Budiselic et al.'s reading of the same ring [BTDR2020]: 354
  days in twelve lunar months of 30 and 29, read by a hypothetical pointer geared to turn once in
  twelve months. An **intercalation** repeats a month's name, 8 or 9 times in 25 years; the ring is
  turned forward a month for it ([lunar-ring.md](features/lunar-ring.md)).
- **Faithful / re-anchored:** faithful runs the gears on from the epoch, keeping the real
  machine's drift; re-anchored sets the dials up again on a chosen date, as they were set up at
  the epoch, so they look right then ([re-anchor.md](features/re-anchor.md)).
- **ΔT:** the difference between the uniform time of the sky's formulas and UT, which follows the
  Earth's slowing turn: about 3.6 hours in 205 BC, about a minute today.
- **Julian day:** days since noon UT on 1 January 4713 BC (Julian calendar), the astronomers'
  continuous count; every moment is one, held as an exact fraction (`Moment`).
- **Spokes A to D:** b1's four spokes, at 1, 4, 7 and 10 o'clock as Fragment A shows them
  [F2021-SI §5.1].
- **Front dial:** rings round b1's axis: in the middle the Moon, then rings for Mercury, Venus,
  the true Sun, Mars, Jupiter, Saturn and the Date (the 2021 display), then the zodiac (360°,
  twelve signs from Krios) and the movable Egyptian calendar ring outside it.
- **Date pointer:** a short pointer on the Date tube, turned by b1 through the Circular Plate,
  reaching out to the calendar ring; it turns with b1, so it shows the mean Sun on the zodiac.
  Re-anchoring sets it on its tube by whole calendar holes.
- **Pillars, Strap, Circular Plate:** b1 carries four short and four long pillars on its rim; the
  short ones hold the Strap, a narrow plate across b1, and the long ones the Circular Plate in
  front of it. The gearing of the mean Sun, the nodes, Mercury and Venus sits between b1 and the
  Strap (step 7c), the true Sun's (step 7d) and the outer planets' (step 7e) on the Circular Plate.
- **Sub-Plate:** a small fixed plate behind the Front Plate; the Circular Plate's fixed 56 is
  riveted to it, and the Date tube turns in it. A bar riveted to the Front Plate's back holds it
  (step 8e, our interpretation).
- **Ring display:** the front's nested rings (the Moon phase cylinder over the center, then the open
  rings of Mercury, Venus, the true Sun, Mars, Jupiter, Saturn and the Date), each ring held by
  arms on its own output tube; `display` in the plates setting shows or hides the rings with
  everything resting on them, `dome` the Earth's dome.
- **Fixed gear, pin gear, follower (front):** each front train starts from a gear fixed at the
  center that b1 carries the train round; for Mercury and Venus the last gear (the pin gear)
  carries a pin on a disk, and a slotted arm pivoted on the center (the follower) tracks the pin
  and turns the planet's ring. Not the back spirals' followers, which ride in the slot.
- **Slot gear, output gear:** for Mars, Jupiter and Saturn, the pin gear's pin runs in a radial
  slot in a slot gear whose axis is a little off the pin gear's; the slot gear turns an equal
  output gear at the center, whose tube turns the ring.
- **Crown (contrate) gear:** a gear with its teeth standing up from its face, meshing a gear whose
  axis is square to its own: a1, which turns b1, and q1, which turns the Moon's phase sphere.
- **Parapegma:** a star calendar inscribed on the plates above and below the front dial.
- **Control channel:** a local socket a running window listens on (`--control`), through which
  `scripts/control.sh` sends it commands.
- **Hypothetical:** a part with no physical evidence, reconstructed from what the dials needed
  (the planet trains, the Dragon Hand, the Callippic gearing).
- **Evidence class:** each drawn part is one of three (`Evidence`): it **survives** (some of it is
  in the fragments), it is **reconstructed** (lost, but the evidence requires it, such as m3, n1
  and n3, or the Strap), or it is **hypothetical**. The evidence view colors parts by class (By Evidence) or hides the hypothetical ones
  ([features/evidence-view.md](features/evidence-view.md)).
- **Connection:** what drives a drawn part (fixed, by hand, a meshing gear, a part it turns with,
  a pin in its slot) and what holds it, by the part's name (`Connections`); where nothing drawn
  does, a gap names the step that adds it ([features/connections.md](features/connections.md)).
- **Train:** everything that turns one output (a pointer, ring or sphere), from the crank's knob:
  its drives and what carries it round, without bearings or fixed holders (`Trains`,
  [features/one-train.md](features/one-train.md)).

## Folders

| Folder | Holds |
|---|---|
| `Sources/Mechanism/` | Exact fractions, moments and calendar dates, the epoch and starting readings (`Epoch`), gear specs (`GearSpec`), each part's evidence class (`Evidence`), what drives and holds each drawn part (`Connections`), what each gear's label says (`GearLabel`) and each plate's and bracket's (`PartLabel`) and each output's train from the crank (`Trains`), b1's motion (`MainDrive`), the crank's a1 (`Crank`), the back arbors' rates (`BackGearing`) and each back gear's angle (`BackGearAngles`, and `LunarTable` for the Moon's uneven train on the e3/e4 table), Carman & Di Cocco's phase gears in the Moon phase cylinder (`MoonPhaseAnomaly`), the gearing on b1's front (`FrontGearing`, `FrontGearLayout`, `FrontGearAngles`, and Fragment D's arbor, pin, rivets and letters in `FragmentD`) and on the Circular Plate (`CircularPlateLayout`), the back face's layout (`BackLayout`, `BackDialLayout`), the spiral pointers' head caps and brackets (`SpiralPointerFixing`), the Main Plate and what holds b1 against it (`Frame`), the bridge over pinion d1 (`BridgeOverD1`), the wooden case, what holds each plate in it and the covers (`Case`), the front face's layout (`FrontLayout`) and its dial (`FrontDialLayout`, and `FrontDials` for where its pointers stand), the back pointers' readings (`BackDials`), the Saros dial's eclipse glyphs (`EclipseGlyphs`) and where their marks go (`GlyphMarks.swift`: `Lettering`, `BackDialLayout.glyphMark`), the back dials' other inscriptions (`BackDialInscriptions.swift`), the dials' words in English (`LetteringLanguage.swift`: `LetteringLanguage`, `EnglishLettering`), the Back Plate Inscription and where its lines go (`BackPlateInscription`), the Back Cover Inscription and where its lines go (`BackCoverInscription`), the Front Cover Inscription and where its lines go (`FrontCoverInscription`), the Parapegma Inscription (`ParapegmaInscription`), the editors' English translations from IAM2016 (CC BY-NC 4.0, kept in `IAM2016Translations` alone), the ring markings' scales (`AgeOfTheMoonScale`, `SynodicScale`), and reading an edition's typed line into letters' places (`InscriptionLetter`), which of the dials' markings survive (`MarkingEvidence`), the reconstruction options (`ReconstructionOptions`) and re-anchoring (`Reanchor`), the text of `--readout` and `--glyphs` (`Readout`), the Sun (`Sun`), the Egyptian calendar and the calendar ring (`EgyptianCalendar`, `CalendarRing`) or the lunar ring (`LunarRing`), and the Metonic calendar and its skipped days (`MetonicCalendar`), the Moon (`Moon`, `PinAndSlot`), the planets (`Planet`) and the Dragon Hand (`DragonHand`), and what an exported picture's credit says: the first line and the departures from the 2021 model (`ReconstructionCredit`), the hypothetical parts' groups (`HypotheticalGroup`) |
| `Sources/ModernSky/` | The modern sky's formulas, for re-anchoring only: ΔT (`DeltaT`), the mean Sun, Moon, anomaly and node (`SunAndMoon`), the planets' places (`PlanetOrbits`), the motion between two moments (`SkyMotion`). Mechanism never imports it |
| `Sources/Geometry/` | No Foundation, only the C library's math, and the standard library's SIMD types with `VectorMath`'s few operations in place of Apple's `simd`. Meshes: `GearShape` (teeth, spokes, holes, rings), gear labels fitted to a face (`GearLabelShape`, also the round plates' labels round their rim) and plates' and brackets' straight labels (`PartLabelShape`), `PlateShape`, `ShaftShape`, the Moon phase cylinder (`MoonCylinderShape`), the back plate with its slot and holes (`BackPlateShape`), the Main Plate, b1's brackets and the spacers (`FrameShape`), the case with its slotted walls, its battens, rails, the Dial Plate's catches, and the covers with the Back Cover's catches and the Front Cover's molding (`CaseShape`), the engraved scales (`BackScalesShape`, `FrontScalesShape`, `EngravingShape`), flat rings and the drilled sink floor (`RingShape`), the little spheres (`SphereShape`), engraved letters (`LetteringShape`, outlines from Aegean baked into `AegeanOutlines.swift` and read back by `BakedFont`, curves cut by `CurvePath`; the labels' Routed Gothic Narrow likewise, as `AntikytheraLabelsOutlines.swift`, and `DrawnLetter` for the four letters drawn in the engraver's forms), the pointers (`PointerShape`) and what carries the spiral ones (`SpiralPointerFixingShape`), Fragment D's arbor, pin and rivets (`FragmentDShape`), Spoke D's block and the pillars' pierced ends (`PiercedLugShape`), the crown gears q1 and a1 (`CrownGearShape`), the Sun's rays (`SunRaysShape`), the mean Sun bar's forked end (`MeanSunBarShape`), lathe-turned parts (`TurnedShape`), the planets' followers (`FollowerShape`), and from Lepine `Outline`, `Triangulation`, `Extrusion`, `Mesh` |
| `Sources/Scene/` | What is drawn, with no platform of its own (step 71): no Foundation, only the C library's math, and not Apple's `simd`. The materials (`Material`), finishes (`Finish`) and the bronze's age (`Age`), the camera's place (`Camera`), a draw item and its mesh's handle (`DrawItem`, `MeshHandle`), every mesh numbered in the order built (`MeshList`), a part's place as sixteen Floats with Apple's turns and products (`Transform`), the cutaway's cut (`Cut`), the plates shown (`Plate`), the cutaway (`Cutaway`), each part drawn with its name, evidence class and gear label and the evidence view (`ScenePart`, `EvidenceView`), and each part's finish (`PartFinish`). Since step 72, every part placed for a moment: the scene (`MechanismScene`), the back pointers (`BackDialPointers`), the front dial (`FrontDial`), the gearing on b1's front with the pillars and Strap (`FrontGearTrains`), the Circular Plate and what it carries (`CircularPlate`), the crank drawn (`CrankParts`), the exploded view (`ExplodedView`), the gear labels (`GearLabels`) and the plates' and brackets' (`PartLabels`), single parts shown or hidden (`PartFilter`), and the design lock's manifest (`DesignManifest`) |
| `Sources/Renderer/` | Metal: `FrameRenderer` (which copies the scene's `MeshList` to the GPU as meshes are added), shaders, the camera's matrices (`CameraMatrices.swift`), Scene's transforms as Apple's `simd` (`Transform+simd`), the meshes on the GPU (`GPUMesh`), the studio light and its `.hdr` image (`StudioEnvironment`), ambient occlusion (`ScreenSpaceOcclusion`), shadows (`ShadowLights`, `ShadowMaps`), finishes (`Finishes.h`) and supersampled stills (`Supersampling`), offscreen images |
| `Sources/AntikytheraApp/` | The window (`MechanismView`), its menus (`AntikytheraApp`), the camera (`OrbitCamera`), the command line (`LaunchOptions`), the commands (`ControlCommand`, run by `Viewer`), the control bar and date keys (`ControlBar`, `DateKeys`), the bar's crank knob (`CrankKnob`), the Settings panel (`SettingsPanel`) and the settings it keeps between launches (`SavedSettings`), typed dates (`DateEntry`), running on (`Running`), the control channel, the camera, the scene as one frame for the renderer (`MechanismFrame`), the single-parts commands' text (`PartFilterText`), the cutaway's text (`CutawayText`) and a 0-to-1 amount over a movie (`Ramp`), the `--connections` text (`ConnectionAudit`), the `--train` text and labels (`TrainListing`), ModernSky's numbers handed to Mechanism for re-anchoring (`Anchoring`), the system clock's date as a moment (`MomentFromClock`), the version and About panel (`AboutPanel`), the `--layout` drawings (`LayoutDrawing` for the back, `FrontLayoutDrawing` for the front, `TrainDrawing` for one train), movies (`Movie`, `MovieWriter`, `DateCaption`, the window's `VideoExport` and `VideoExportSheet`), and every exported picture's credit and record (`ExportCredit`, `ExportRecord`, drawn by `PictureCaption`) |
| `Sources/WebCore/` | What JavaScript calls (step 73): the exports (`Exports.swift`), how answers cross the WebAssembly memory (`Handoff`), a mesh's and the parts' layouts as words (`MeshWords`, `PartWords`), the options as numbers (`OptionCodes`) |
| `Web/` | The web version: `core/`, WebCore built to one WebAssembly file by its own small package, with `core.js` (the exports as JavaScript), its WASI layer, a page, and `check.sh` and `check.mjs` comparing it with the Mac ([web-core.md](features/web-core.md)) |
| `Tests/<Module>Tests/` | `MechanismTests`, `ModernSkyTests`, `GeometryTests`, `SceneTests`, `WebCoreTests`, `AppTests` and `ArchitectureTests` (no `RendererTests` yet); `Tests/AppTests/References/` holds the stored frames, `Tests/SceneTests/References/` the approved design manifest, `Tests/MechanismTests/Data/` NASA's eclipse canon and JPL Horizons' Sun, Moon and planets |
| `scripts/` | `test.sh` (build and test), `make-app.sh` (`build/Antikythera.app`, its icon from `make-icon.swift`), `make-release.sh` and `publish-release.sh` (a notarized zip and a draft GitHub release), `control.sh` (commands to a running window), `check-docs.py` (doc checks), `count-chosen.py` (the count of `chosen` tags, [howto.md](howto.md#docs-for-a-step-1)), `check-tests.py`, `guard.py`, `record-pass.py`, `land.py` and `session-start.py` (the workflow's checks: [howto.md](howto.md#guards)), `fetch-eclipses.py` (NASA's eclipse canon, run once), `fetch-sky.py` (JPL Horizons' Sun and Moon in both windows, run once), `fetch-planets.py` (JPL Horizons' planets, run once), `relight-ptm.swift` (a fragment's PTM relit as a PNG, for measuring), `bake-fonts.sh` with `fonts/` (the fonts' outlines baked into Geometry by our own TrueType reader, [lettering.md](features/lettering.md)), `template.py` (shared template text) |
| `fonts/` | The two fonts the letters are baked from, Aegean and Routed Gothic Narrow, with the labels' font's license; not shipped |
| `reference/` | Papers and other material kept on this machine only (ignored by git); what each item is and its license: the root `ASSETS.md` |

## Layers

Mechanism → Geometry → Scene → Renderer → App, each using only those before it, except that the
Renderer knows meshes, not gears, so it never imports Mechanism (`CLAUDE.md`, "Architecture
(fixed)"; `ArchitectureTests`). ModernSky stands apart: only the App uses it, to re-anchor (WebCore may, from step 77). WebCore sits beside the App: it hands Mechanism's, Geometry's and Scene's results to JavaScript in the WebAssembly build, and no other module imports it. Mechanism and ModernSky import no Foundation, only the C library's math, so they build to WebAssembly; Geometry likewise since step 70, Scene from its start at step 71, and all of them with WebCore make one 3.24 MB file gzipped since step 73 ([web-core.md](features/web-core.md)). A moment flows in at the App (from the command line, the control channel or the window's bar); Mechanism turns it into the angle of every arbor and the reading of every
dial; Geometry's meshes, built once into Scene's `MeshList`, are placed at those angles by Scene; the Renderer copies the list to the GPU and draws them.
