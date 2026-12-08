# State

Updated: 2026-12-07 (step 9a done: video; step 9b, the batch-end checks and v1.0, is next)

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

- Part 1 (`docs/plan.md`), steps 1–9: the whole mechanism, plain look. Steps 0–9a are done
  (step 8 was split into 8a–8e, step 9 into 9a and 9b, owner, 2026-12-07); step 9b (the
  batch-end checks in `docs/howto.md`, what they find dealt with, then the `v1.0` tag) is next:
  start it with `/next-step`.
- What exists: b1 and every back gear, drawn meshing and turning with the date, k1 and k2 riding
  round on e3 with the pin in k2's slot; the back plate with its spirals, scales, small dials,
  glyphs and five pointers; the front dial ([front-dial.md](docs/features/front-dial.md)): the
  zodiac and calendar ring engraved in Greek, the ring in its sink with its peg in one of 365
  holes, the Date ring and pointer, the true Sun's ring, pointer and golden sphere, the Moon
  pointer and phase sphere; the five planets' rings with their stones, and with `--dragon-hand on`
  the Dragon Hand and the eclipse-limit triangles ([planets.md](docs/features/planets.md)); each ring a
  disc on its own output tube, the true Sun's pointer on a post on its ring (step 8e); as a switch, Budiselic et al.'s 354-day lunar ring with its
  hypothetical lunar-day pointer ([lunar-ring.md](docs/features/lunar-ring.md)); on b1's front the
  pillars, the Strap and the gearing between them: the mean Sun's bar, the Dragon Hand's train,
  Mercury's and Venus's trains with pins and followers, b0 and the crown gear q1 at the Moon
  pointer ([front-gearing.md](docs/features/front-gearing.md)); the Circular Plate with the fixed 56
  on its sub-plate (held by a bar riveted to the Front Plate), the true Sun's 52 and 56, pin and follower, Mars's, Jupiter's and Saturn's
  trains (the shared 64, pin gears, slot gears, output gears on stepped studs), and the nested
  output tubes to the rings ([circular-plate.md](docs/features/circular-plate.md)); the front, back and Circular Plates
  shown by default, and the ring display, an entry of the same setting (`--plates`, `plates`,
  View → Plates). k2's bracket and the posts holding e4 to e3 on the back. Movies of any date
  range ([video.md](docs/features/video.md)): `--video`, File → Export Video, the `video` command. Every fixing step 8e
  added is our interpretation, always drawn, pale.
  In a window, from `--render` and over the control channel. The window's control bar
  ([window-and-commands.md](docs/features/window-and-commands.md)): Front/Back/Side, a day, month or
  year either way, a typed date (`205 BC May 12 13:21` too), Now, running forwards or backwards
  from an hour to a year a second; keys ←/→, ⇧←/⇧→, space; commands `step`, `now`, `run`,
  `stop`, `--run`. The crank ([crank.md](docs/features/crank.md)): a1 meshing with b1 at 3
  o'clock, its axle and a hypothetical knob, turned by the bar's knob or `crank <turns>`; the Side
  view (`view side`). Re-anchor ([re-anchor.md](docs/features/re-anchor.md)): time faithful or
  re-anchored to a chosen date (`--anchor`, `anchor`, the Settings panel's Time group), the dials
  set up again as in 205 BC, the sky from the `ModernSky` module. The bar's Settings button (⌥⌘I, `--settings`) opens a side panel with every
  reconstruction option and the plates, each control a command (same page). In `--readout`: the crank's turns, every back
  dial, the Moon's train, the glyphs, the Moon's longitude and phase, the mean and true Sun, the Egyptian date,
  the lunar ring's reading, the five planets' longitudes and synodic angles, the Dragon Hand
  ([planets.md](docs/features/planets.md)). Settings: `--pointer-reset`, `--leap-step`,
  `--moon-phase`, `--calendar-ring`, `--planet-calibration`, `--dragon-hand` (window, `--render`,
  `--readout`).
  The Sun and Moon tested two-sided against JPL Horizons (`SkyTests`), the planets too
  (`PlanetSkyTests`); every glyph with its dates
  (`--glyphs`); both faces' layouts as SVG (`--layout`). Lepine (`dk-notice/lepine`, beside this
  project) is still the source for anything more of its renderer (ray tracing in Part 2);
  Foldscape (`dk-notice/foldscape`) was the model for video export (step 9a).
- The reconstruction options value (`ReconstructionOptions`, passed into Mechanism with the moment;
  the window holds it in `Viewer.options`) has the pointer reset, the leap step (which also sets
  the lunar ring by hand), the Moon phase gearing, the calendar ring, the planet calibration,
  the Dragon Hand and the time (faithful or re-anchored, `Reanchor`).
- Every paper the plan uses is in `reference/papers/` (`ASSETS.md`), except CDC2016 (open access,
  read online) and two books, the Almagest and Meeus's *Astronomical Algorithms* [M1998]; none is
  still wanted.
  The brief in `docs/research.md` was written before the papers were in hand: check each number
  against its paper when it is first used. F2008-SI's PDF has no text layer (`pdftotext` gives
  nothing): read its pages as images. IAM2016 §1.5 ("The Dimensions of the Antikythera
  Mechanism") holds most measured distances of both faces; FJ2012 §2.6–2.7 and §4.2 the
  measurements of b1's spokes and pillars.

### Part 1 is done when (owner, 2026-12-06)

- For any date from 500 BC to AD 2100, every gear and pointer, front and back, sits where the 2021
  model puts it, computed from the date through exact ratios.
- Back: Metonic (with month names), Callippic, Olympiad, Saros with generated eclipse glyphs, and
  Exeligmos dials. Front: zodiac, calendar ring, date pointer, Sun, Moon with its phase, the five
  planets, and the optional Dragon Hand.
- The tests pass: ratio facts, cycle closure, Sun, Moon and planets against JPL Horizons within
  their sourced error bands (two-sided), eclipse glyphs against the surviving ones and NASA's
  canon.
- A plain studio-lit bronze look; front and back views; orbit and zoom; pick a date or crank it.
- Every action also from the command line (`--readout`, `--render`) and the control channel.
- A video of any date range, rendered from the command line or the window.

## Decisions that steer future work

Only what a step in any area must respect, one line each, with who decided and when.

### Project

- macOS app in Swift and Metal, the same stack as Lepine; Lepine's code is copied and adapted
  where it fits, not shared as a package (owner, 2026-12-06).
- Reconstruction: Freeth et al. 2021 front with the 2006/2008 back gearing it adopts (owner,
  2026-12-06).
- Part 1 is the whole mechanism in a plain look; ray tracing, the corroded "as found" look, the
  case and Greek inscriptions are Part 2 (owner, 2026-12-06).
- Every action runs without the window: command-line options and a control channel over a local
  socket (`scripts/control.sh`). No MCP server (owner, 2026-12-06).
- Video through AVFoundation, as in Foldscape; no ffmpeg (owner, 2026-12-06).
- MIT license, public repository, US spelling, no CI (owner, 2026-12-06).
- Defaults agreed with the step-0 proposal (owner, 2026-12-06): time faithful (gears run on from
  the epoch), with Re-anchor as a setting; epoch 205 BC [F2014]; calendar ring 365 holes as the
  2021 model has it, with 354 as a switch labelled a correction to the 2021 model [BTDR2020, WB2024];
  Dragon Hand optional, off by default, labelled hypothetical; planets on the 2021 rings,
  labelled hypothetical; planets calibrated at the epoch in whole-tooth steps, exact as a setting;
  sky tests two-sided wherever the error band is sourced; the case in Part 2.
- Papers and other outside material stay in `reference/` (ignored by git); `ASSETS.md` lists
  them.
- Mechanics settled before building (owner, 2026-12-06), each a setting where it says so, all in
  one options value (`CLAUDE.md`, "Architecture"):
  - Moon phase: the 2021 two-gear differential by default; Carman & Di Cocco's pin-and-slot
    [CDC2016] as a setting, its Earth–Moon : Earth–Sun ratio defaulting to Aristarchus's 19:1.
    Freeth's four-gear version (same output as two gears) is not offered.
  - Zodiac: even 360° scale, as in 2021. Uneven (solar anomaly) only as a parked idea, needing
    the zodiac marks measured in [ECT2010] (in hand).
  - Spiral pointers at the end of their spirals: reset automatically by default; "manual" shows
    "reset needed" and a control, as on the original.
  - Calendar ring in leap years: steps back a day automatically by default; manual as a setting.
  - Teeth: even triangles. No uneven dividing: nobody has published it tooth by tooth.
  - Arbor and dial positions: measured where the evidence is clear, chosen where not, each marked
    (step 3).
  - Plates: each can be shown or hidden, to see the gearing.
- Agreed with the step-1 proposal (owner, 2026-12-06): calendar conversion lives in step 1;
  only Lepine's plain studio-lit drawing is adapted (ray tracing, ambient occlusion and depth of
  field wait for Part 2); no keyboard date controls before step 8.
- Agreed with the step-2 proposal (owner, 2026-12-06): step 2 split into 2a and 2b; the epoch is
  FM1's real time, 13:21 UT; starting conditions are dial readings, with dial orientation and
  b1's angle against the zodiac left to step 3 and intermediate arbors' angles to step 4.
- Agreed with the step-9a proposal (owner, 2026-12-07): step 9 split into 9a (video) and 9b
  (batch-end checks, `v1.0`); four 8-bit formats (H.264, HEVC, ProRes 422, PNG frames), frames
  encoded directly, no PNG frames in between; the date caption on by default
  ([video.md](docs/features/video.md), Decisions).
- Agreed with the step-8e proposal (owner, 2026-12-07): every fixing always drawn, in the
  hypothetical color and described as our interpretation of F2021, not a switch; `display` a
  fourth entry in the plates setting; rivet heads now, holes in Part 2; the Main Plate and frame
  parked for Part 2 with the case (`docs/ideas.md`). Front reference pictures re-approved.
- Agreed with the step-8d proposal (owner, 2026-12-07): re-anchoring repeats the 205 BC setup on
  the chosen date (the Sun, Moon, nodes and back dials by mean motion, the planets by their places
  that day), not exact positions everywhere; the modern formulas in a new module, `ModernSky`,
  that Mechanism may not import. Chosen in the step: the Date pointer and ring by whole holes, k1
  by whole teeth, the panel anchoring to the date shown (no date field of its own)
  ([re-anchor.md](docs/features/re-anchor.md), Decisions).
- Agreed with the step-8c proposal (owner, 2026-12-07): the crank turned by a knob on the
  control bar; a knob, not a crank handle, on the axle (J2017: cranks unknown in Greco-Roman
  machines); a Side view; one read-only screenshot of the bar
  ([crank.md](docs/features/crank.md), Decisions).
- Agreed with the step-8b proposal (owner, 2026-12-07): the Settings panel a side panel in the
  window, not a separate Settings window; the plates in it too; settings not saved between
  launches (parked in `docs/ideas.md`).
- Agreed with the step-8a proposal (owner, 2026-12-07): step 8 split into 8a (date and running),
  8b (Settings panel), 8c (the crank) and 8d (Re-anchor, its proposal first settling where "right"
  comes from); one read-only screenshot to check the bar (a second was taken after a fix).
- Agreed with the step-7e proposal (owner, 2026-12-07): the superior planets' gearing as planned,
  the slot gears on b1's spokes. Chosen in the step, not by the owner: modules 0.38–0.50 (the
  proposal said 0.5, which doesn't fit) and the one layer order of fourteen that fits
  ([circular-plate.md](docs/features/circular-plate.md), Decisions).
- Agreed with the step-7d proposal (owner, 2026-12-07): step 7d split into 7d (the Circular Plate,
  the true Sun, the tubes) and 7e (Mars, Jupiter, Saturn); the gears' places measured on F2021
  Fig. 6a; the Circular Plate a plate in the plates setting, shown by default; four reference
  pictures re-approved.
- Agreed with the step-7c proposal (owner, 2026-12-07): step 7c split into 7c (b1 to the Strap)
  and 7d (the Circular Plate); only the 2021 phase gears (b0, q1) drawn, hidden with Carman & Di
  Cocco's setting; the lunar-day pointer's train not drawn, since it can't share b1 with the 2021
  gearing and has drawn little interest beyond the 354-hole count.
- Agreed with the step-7b proposal (owner, 2026-12-07): the front pointers raised a stone's height
  to clear the stones, the front reference pictures re-approved; the planet rings' synodic marks
  and index letters planned for Part 2's inscriptions batch, with the Parapegma letters and the
  Age of the Moon scale.
- Agreed with the step-7 proposal (owner, 2026-12-07): step 7 split into 7a, 7b and 7c; Mercury
  keeps 1513 in 480 (V2026-FCI's 145 in 46 is a reconstruction of lost text); b1's rim stays at
  56.0 mm [FJ2012 §2.6]; q1 and b0 drawn in 7c; the eclipse-limit triangles promoted into 7b.
- Agreed with the step-6c proposal (owner, 2026-12-06): a lunar month begins at the mechanism's
  mean new moon and takes the name of the civil month it begins in; no one-hole step every 76
  years, since b1's 365¼-day turn already gives Callippus's month
  ([lunar-ring.md](docs/features/lunar-ring.md), Decisions).
- Agreed with the step-6b proposal (owner, 2026-12-06): the 354-hole switch split into step 6c
  (Budiselic et al.'s lunar ring with its own pointer); the sign and month names engraved now;
  the front plate shown by default.
- Agreed with the step-6 proposal (owner, 2026-12-06): step 6 split into 6a (numbers) and 6b (the
  front drawn); the true Sun's pin offset from Hipparchos' solar theory (1/24, apogee 65.5°
  [Almagest III.4]), labelled hypothetical; the 354-hole question raised in 6b's proposal.
- Agreed with the step-5c proposal (owner, 2026-12-06): glyphs marked as their Greek letters;
  the moment of the last reset kept in the options value; a pointer stopped by the manual reset
  stops while the rest of the gearing runs on.
- Agreed with the step-5b proposal (owner, 2026-12-06): 5b split into 5b (the dials drawn) and
  5c (glyph marks, the manual reset); the back plate shown by default once it carries the dials.
- Agreed with the step-5 proposal (owner, 2026-12-06): step 5 split into 5a (eclipse glyphs) and
  5b (the dials drawn); "51 surviving glyphs" corrected to 51 generated, with the surviving ones
  among them.
- Agreed with the step-4b proposal (owner, 2026-12-06): k2's axis straight out from k1's, k1
  26.0 mm from e, since 1.1 mm from k1 and 27.15 mm from e can't both hold.
- Agreed with the step-4 proposal (owner, 2026-12-06): step 4 split into 4a (fixed gears, plates)
  and 4b (pin-and-slot); each gear, not each arbor, gets its own starting angle so the teeth mesh
  and the pointers' starts stay; plates hidden by default until steps 5 and 6 put dials on them.
- New reference pictures, with the back gearing, approved (owner, 2026-12-06).
- Agreed with the step-2b proposal (owner, 2026-12-06): pin-and-slot geometry from F2006 (1.1 mm,
  9.6 mm); the Moon starts opposite the mean Sun at FM1; phase = Moon minus mean Sun (2021); the
  month test checks every surviving month on the dial [J2020 Table 3]; skipped days parked.
- Agreed with the step-3 proposal (owner, 2026-12-06): step 3 split into 3a (back face) and 3b
  (front face); the drawings are SVG files written by the app (`--layout`) from the code's own
  numbers, each number marked measured or chosen.
- b1's reference pictures re-approved at its real angle (owner, 2026-12-06).
- Agreed with the step-3b proposal (owner, 2026-12-06): zodiac and calendar radii from CE2019's
  proportions scaled to IAM2016's 81 mm edge; planet rings measured on F2021 Fig. 7; the zodiac's
  place added to the step; b1 set so the Date pointer reads the mean Sun; the new papers
  (V2026-FCI, V2026-FCI-SM, VAL2025) registered, VAL2025 only with peer-reviewed support.

### Rules a step in any area can break

- Module boundaries and "Mechanism never reads the clock": `ArchitectureTests`.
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
  never cross). Layer depths are `BackLayout.layerMiddles` (`gearsInDifferentLayersAreApartFrontToBack`).
- The Moon's uneven train (k1, k2, e6, e1, b3) is `LunarTable`, reached through
  `BackGearAngles.angle`; b3 must keep matching `Moon.longitude` and the pin must stay in k2's
  slot (`LunarTableTests`); k1 and k2 must hit nothing as the table turns
  (`BackGearMeshTests/tableGearsHitNothing`).
- Glyphs come only from the Eclipse Year Model in `EclipseGlyphs` (`EclipseGlyphsTests`); the
  NASA test expects the one known miss, cell 125 (`EclipseRecordTests`). NASA's canon is
  committed in `Tests/MechanismTests/Data/` and refetched only with `scripts/fetch-eclipses.py`.
- The back scales' lines, the followers' places, the pointers' sizes and the glyph marks' places
  are in `BackDialLayout` (`BackScaleTests`, `GlyphMarkTests`); the 3D plate and the `--layout`
  drawing both draw them from there.
- Re-anchoring reaches Mechanism only as numbers in `ReconstructionOptions.time` (`Reanchor`),
  each correction a shift in days; `ModernSky` holds the modern formulas and only the App imports it
  (`ArchitectureTests`). A change to a train or a starting reading must keep `ReanchorTests` and
  the two-sided `ReanchorSkyTests` passing; JPL's modern Sun and Moon are refetched only with
  `scripts/fetch-sky.py`.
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
  `FrontGearMeshTests` (teeth never cross). On the Circular Plate the same gears' list holds its
  gears, `CircularPlateLayout` their places, layers, studs, the pins, slots and follower and the
  tubes; a change must keep `CircularPlateLayoutTests` passing, the true Sun's follower on its
  pointer and each superior output gear on its ring
  (`FrontGearingTests/trueSunFollowerPointsWhereThePointerDoes`, `superiorOutputPointsWhereTheRingDoes`).
- The front's layers above the discs (stones, Date, Sun with its post, lunar-day, Dragon Hand,
  Moon pointers) come from `FrontDial`'s depths and `FrontDial.lifts`; a new layer or size must
  keep `FrontDialStackTests` passing (each a gap clear of the next, each disc held by its own
  tube, nothing else at the Sun's post's radius). The central parts above the golden sphere.
- What holds the table's parts (k2's bracket, e4's posts) is in `LunarTable`; a change to the
  back layers or e-axis gears must keep `BackGearMeshTests/tableFixingsHitNothing` passing. The
  sub-plate's bar is in `CircularPlateLayout` (`subPlateIsHeldByItsBar`, `nothingCollides`).
- The front dial's marks, names, holes and sizes are in `FrontDialLayout`, each front part's
  angle in `FrontDials` (from `MainDrive`, `Sun`, `Moon`, `CalendarRing`, `LunarRing`): never a
  rate of its own (`FrontDialTests`). The ring's peg must stay in a hole (`pegAlwaysSitsInAHole`,
  `lunarRingSitsInAHoleAndIsRead`).
- Each planet's synodic angle comes only from its train's teeth in `Planet.Train` and b1's turns,
  its ring's direction from that and the mean Sun; calibration only at the epoch, to the JPL values
  in `Planet.Calibration` (`PlanetTests`). A change to a train or to the mean Sun must keep
  `PlanetSkyTests` passing (two-sided drift and equation of center); JPL's planets are refetched
  only with `scripts/fetch-planets.py`. The Dragon Hand's start comes from the Eclipse Year Model
  (`DragonHandTests`).
- A movie's frames come only from `Movie.moment(ofFrame:)` and `camera(ofFrame:)` (exact from the
  range, never added up) and are drawn by the same `MechanismScene` as `--render`; a movie is put
  at its path only once read back whole (`MovieTests`).
- The lunar ring's months come only from `LunarRing`: the pointer from b1 through its train,
  months at mean new moons, the ring at each month's start within half a mark of the pointer
  (`LunarRingTests`).
- Arbor positions, gear layers and the back plate are in `BackLayout`, dial shapes and pointer
  directions in `BackDialLayout`; a moved axis or resized gear must keep `BackLayoutTests`
  passing (meshing distances, no collisions, everything on the plate).

### Owner decided: ask before changing

- Every dated decision under "Project" above is the owner's: none is reopened without a new
  reason. Nothing further is listed here.

## Owner's direction

A real-time, date-driven Metal model of the Antikythera Mechanism built "the Lepine way": every
part positioned from the input date through the real gear ratios, tested against published facts
and the real sky, and honest about what is reconstructed. Later: the "as found" look from the
fragment scans, ray tracing, the case and inscriptions, a keyframed camera for videos.

## Open questions

- None open.

## Known limits

- In 3D: the superior planets' trains run at modules 0.38–0.50, chosen to fit, not published;
  the fixings added in step 8e are our interpretation
  ([circular-plate.md](docs/features/circular-plate.md)); nothing drawn holds b1, the back arbors
  or the plates (no Main Plate: Part 2); the lunar-day pointer is held by nothing drawn
  ([lunar-ring.md](docs/features/lunar-ring.md)); no inscriptions beyond the glyphs and the front scales'
  names (Part 2); the Parapegma Plates are plain slabs. The pin and
  slot are faint at the window's normal size. `--date` takes only the plain form
  ([window-and-commands.md](docs/features/window-and-commands.md), Known limits).
- Re-anchored: the mean Sun to the nearest hole (≤ 0.49°), the anomaly to the nearest tooth of k1;
  b0 and q1 drawn faithfully; the glyphs stay those of the cycles after 205 BC
  ([re-anchor.md](docs/features/re-anchor.md), Known limits).
- Movies are 8-bit; the `video` command's path can't hold a space
  ([video.md](docs/features/video.md), Known limits).
- The Egyptian day is counted from midnight UT, not dawn at Alexandria
  ([sun-and-calendar.md](docs/features/sun-and-calendar.md)).

## Workflow changes to upstream

Changes to how we work that aren't specific to this project, to copy back into
`dk-notice/claude-project-template`. Delete a line once it's been copied.

- `/next-step` step 5: run the test on `main` as a command of its own, never piped (`| tail`) or
  chained into `git push` with `&&`: a pipe takes the last command's exit code, so a failed run
  still pushes (happened in step 7a; the failure was a one-off GPU error and the rerun passed).

## Where things are

| Doc | Holds |
|---|---|
| `docs/plan.md` | Finished steps, the current batch, later batches |
| `docs/history.md` | A timeline of the mechanism's discovery, imaging and decoding, with sources |
| `docs/research.md` | The research brief: the reconstruction, gear tables, epoch, eclipse model, tests, disputes, gaps, and the sources every tag in the code points to |
| `docs/features/` | One page per feature, with its Decisions |
| `docs/how-it-works.md` | Terms, folders, layers |
| `docs/howto.md` | Testing, checking it works, docs for a step, undoing a step, batch-end checks |
| `docs/testing.md` | What's tested and what isn't |
| `docs/ideas.md`, `docs/bugs.md`, `docs/tweaks.md` | Parked ideas, known bugs, tiny changes |
| `ASSETS.md` | Outside material, its license, and where the papers in `reference/` come from |

## Machine setup

- Owner's machine: MacBook Pro, M4 Max, macOS 27.0.
- Xcode 27.2 (Swift 6.4.2) at `/Applications/Xcode.app`, with its Metal toolchain.
- `gh` signed in to GitHub as `dk-notice`.
- `reference/papers/` holds the PDFs listed in `ASSETS.md`; a fresh clone needs them downloaded
  again by hand.
