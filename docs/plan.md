# Build plan

What gets built, in order. Each step ends with something the owner can see or try (or a measured
result), committed. Finished steps are listed in the table below. How each feature works now, how
it was checked and why it is built that way (its "Decisions") is on its page in
`docs/features/`; the detail of a step is in its merge commit (`git log --grep "Step 7"`).

**Status:** Part 1 (steps 1–9) done, tagged `v0.1`. Part 2's batch 2, "Shippable" (steps 10–14), done: tagged `v0.2`, the first download. Batch 3, "How it fits together" (steps 15–21), done: tagged `v0.3`. Batch 4, "Frame and case" (steps 21b–24), done: `v0.4`. Batch 5, "Inscriptions" (steps 25a–27i), in progress; it ends with `v0.5`, and `v1.0` ends batch 5b, "Ready for release" (steps 28a–e).

## Finished steps

| Step | What it built |
|---|---|
| 0 | Project set up from the template: architecture, test script and architecture test, Part 1 plan, research brief and asset sources |
| 1 | Skeleton: b1 turning with the date in a window, `--render`, `--readout`, the control channel, calendar dates, `scripts/make-app.sh` |
| 2a | Back trains as exact fractions, the epoch check (FM1 at 13:21 UT), each back pointer's reading in `--readout` |
| 2b | The Moon's pin-and-slot, longitude and phase; every back dial read by name (Metonic year and month, Games, Callippic, Exeligmos) |
| 3a | The back face's layout: every back arbor placed, gear specs and layers, the back plate, both spirals and the small dials, each pointer's direction; the Games year at its tilted dividers; `--layout` drawing |
| 3b | The front face's layout: every front ring's radius, the zodiac's 0° straight up, b1 turned so the Date pointer reads the mean Sun, the pillars, Strap, Circular Plate and front plates; b1's rim and spoke width measured; `--layout --face front` drawing |
| 4a | The fixed back gears in 3D: each layer's depth, each gear fixed to its arbor so its teeth mesh, chosen spokes, shafts, hypothetical gears in pale bronze; the plates shown or hidden (`--plates`, `plates`, View → Plates) |
| 4b | The Moon's uneven train in 3D: k1 and k2 riding on e3 (k2 straight out from k1), the pin in k2's slot, e6, e1 and b3 turning unevenly, b3 matching the Moon's longitude; `moon train` in `--readout` |
| 5a | Eclipse glyphs by the Eclipse Year Model: every Saros cell's lunar and solar predictions and index letters, F2014's table reproduced; the glyph lines in `--readout` and `--glyphs`; NASA's eclipse canon for 210–149 BC, matched by every glyph of the first cycle but cell 125's, as in F2014 |
| 5b | The back dials in 3D: the back plate with both spirals cut through it as one slot, every cell line engraved, the three small dials, the five pointers with the spiral pointers' followers riding in the slot and reset automatically; the back plate shown by default |
| 5c | The eclipse glyphs engraved in their Saros cells as Greek letters (Σ, Η, the index letter, the second alphabet barred), also in `--layout`; the reconstruction options value, its first field the spiral pointers' reset: automatic, or manual with the pointer stopped at its slot's end until `reset` (`--pointer-reset`, `--last-reset`, View → Reset Spiral Pointers) |
| 6a | The mean and true Sun (the 2021 three-gear mechanism with Hipparchos' eccentre); the Egyptian date on the movable calendar ring, stepping back a day every fourth year, automatic or manual (`--leap-step`, `step-ring`); the Moon phase gearing as a setting, the 2021 differential or Carman & Di Cocco's pin-and-slot (`--moon-phase`, `--sun-distance`); JPL Horizons' Sun and Moon for 205–150 BC, matched two-sided against the mechanism's known errors |
| 6b | The front dial in 3D: the Dial Plate's cutout with the zodiac engraved, the calendar ring in its sink with day marks, Greek month names and its peg in one of 365 holes, stepping back a hole each leap step; the Date ring and pointer, the true Sun's ring, pointer and golden sphere, the Moon pointer and half-silver phase sphere; the front plate shown by default; `--render` takes `--leap-step` and `--moon-phase` |
| 6c | Budiselic et al.'s 354-day lunar ring as a switch (`--calendar-ring 354`, `calendar-ring`): 354 marks and holes, twelve months of 30 and 29 days, read by their hypothetical lunar-day pointer (235/228 turns per turn of b1); months from the mechanism's mean new moons, named by the civil month they begin in, the ring turned a month at each intercalation, automatically or by hand; no 76-year step |
| 7a | The planets as numbers: the 2021 trains for Mercury, Venus, Mars, Jupiter and Saturn, each ring's direction from its synodic angle and the mean Sun, calibrated at the epoch to JPL's sky with the pin gears to a whole tooth or exact (`--planet-calibration`); the Dragon Hand's −5/93 train set from the Eclipse Year Model, off by default (`--dragon-hand`); all in `--readout`; JPL's planets in two windows 2,150 years apart, matched two-sided against each planet's drift and missing equation of center |
| 7b | The planets on the front dial in 3D: the five rings in pale bronze with their stones (turquoise, lapis, red onyx, white crystal, obsidian) and small opposition stones on Mars's, Jupiter's and Saturn's; the Dragon Hand (Head and Tail) and the eclipse-limit triangles on the Sun's ring at the glyphs' 20 and 7 units, both only when fitted; the pointers raised to clear the stones, hypothetical ones in gray; `--render` takes `--planet-calibration` and `--dragon-hand` |
| 7c | The gearing from b1 to the Strap in 3D: the pillars and the Strap (now 11° anticlockwise of Spokes B and D, as F2021-SI Fig. S21 draws it), the mean Sun's bar on Spoke D's block, the Dragon Hand's train when fitted, Mercury's and Venus's trains with their disks, pins and slotted followers, Fragment D's r1, disk and D-plate, b0 and the crown gear q1 turning the phase sphere; each gear turning from its teeth, the followers agreeing with the rings; the lunar-day pointer's train not drawn (owner, 2026-12-07) |
| 7d | The Circular Plate in 3D on the long pillars, hidden with the plates setting (`--plates … circular`); the fixed 56 on its sub-plate, the 52 and the true Sun's 56 in front of the plate (module 0.5 and places measured on F2021 Fig. 6a, the 56 on Spoke D's line), the true Sun's crank, pin (Hipparchos' 1/24) and follower behind it, agreeing with the true Sun's pointer; the nested output tubes to their rings in place of one bundle, the Date tube outermost |
| 7e | Mars's, Jupiter's and Saturn's gearing in 3D: the 64 in front of the Circular Plate; behind it each planet's third gear, idler and pin gear, the slot gear on Spokes C, B and A and the equal output gear at the center, on stepped studs; modules 0.38 to 0.50 and the layer order chosen so everything fits; each output gear agreeing with its ring; their tubes to the rings |
| 8a | The window's control bar: Front and Back, a day, month or year back and forward, a date field taking `205 BC May 12 13:21` or `-204-05-12T13:21`, Now, run backwards, stop and run forwards from an hour to a year a second, worked out from the run's start; keys ←/→, ⇧←/⇧→, space; commands `step`, `now`, `run`, `stop` and `--run` |
| 8b | The Settings panel: a side panel opened from the bar's Settings button (⌥⌘I, View → Show Settings, `--settings`) with every reconstruction option, each labelled hypothetical or a correction where it is one, and the plates; each control a command; settings not saved between launches (owner, 2026-12-07) |
| 8c | The crank: a1 (48 teeth) meshing with b1 at 3 o'clock, the axle out of the right side and a hypothetical knob, turning with the date; a knob on the control bar to turn it and `crank <turns>`, 78.6 days a turn; a Side view (`view side`, `--view side`); the crank's turns in `--readout` |
| 8d | Re-anchor: time faithful or re-anchored (`--anchor`, `anchor`, the Settings panel's Time group), the dials set up again on a chosen date as in 205 BC: the Sun, Moon, nodes and back dials by the sky's mean motion since the epoch (the Date pointer and calendar ring by whole holes, k1 by whole teeth), the planets to their places that day; the sky from a new `ModernSky` module Mechanism may not import (ΔT, Meeus's mean motions, Standish's planets; owner, 2026-12-07); checked two-sided against JPL's Sun, Moon and planets for AD 1950–2004 |
| 8e | Every part held, each fixing our interpretation, always drawn in the hypothetical color: each ring a disc fixed to its own output tube, smaller discs in front; the true Sun's pointer on a post on its ring, the lunar-day pointer and the Dragon Hand moved above the golden sphere; `display` a fourth entry in the plates setting, hiding the discs and what rests on them; the Circular Plate's sub-plate held by a bar riveted to the Front Plate's back, rivet heads on it and on the fixed 56; k2's bracket and four posts holding e4 to e3; the Main Plate and frame parked for Part 2 |
| 9a | Video: a movie of any date range from the command line (`--video … --from … --to …`), File → Export Video (⌘E) or the `video` command (`video status`, `video cancel`); H.264, HEVC, ProRes 422 or PNG frames, 8-bit, each frame drawn as `--render` draws it and encoded directly; each frame's date exact from the range, the camera still or orbiting, the date caption on by default; written beside its path and put in place only once read back whole |
| 9b | Batch-end checks for Part 1: the docs read against the code and corrected, a fresh-eyes review (an odd crank fraction no longer overflows, `--control` no longer deletes a file at its path, `Anchoring` and the clock check tested), `state.md` trimmed, Part 1's "done when" audited; dates refused after AD 999,999 (the huge-year crash); tagged `v1.0`, renamed `v0.1` on 2026-12-08 |
| 10 | Cleanup: the re-anchored glyph dates worked out in `EclipseGlyphs` (`cycle`, `fullMoon`, `newMoon` take the options) instead of `Readout`, tested against the re-anchored Saros pointer; `FrontGearingTests`' follower and output gear checks run re-anchored too, from fixed numbers (`ReanchorTests.fixedAnchor`); no fault found, no change on screen |
| 11 | The evidence view: every drawn part classed as surviving, reconstructed or hypothetical in Mechanism's `Evidence`, with sources; tinted bronze, blue steel or pale (`--evidence`, `evidence`, View → Tint by Evidence) and the hypothetical parts hidden (`--hypothetical hidden`, `hypothetical`, View → Hide Hypothetical Parts), both in the Settings panel and for `--render` and `--video`; every part's plain look unchanged; the Exeligmos pointer's surviving hub found in FJ2012 and research.md's "Saros pointer fragment" corrected to the Metonic's |
| 12 | Settings remembered between launches: every Settings panel choice kept in macOS's preferences and restored at the window's next launch, the command line winning for one launch and never saved; `--defaults`, Restore Defaults (`defaults`), `--anchor faithful`; `--render`, `--video` and `--readout` never read them; the manual reset and leap step count as set right at launch (owner, 2026-12-08) |
| 13 | Release pipeline: the app icon (the front dial at the epoch, rendered by the app), the version written once in `AboutPanel`, Antikythera → About Antikythera with credits and license, `--version` and `about`; `scripts/make-release.sh` builds a tag in a scratch worktree, signs it with the Developer ID and the hardened runtime, notarizes, staples, checks the unpacked download with Gatekeeper and zips it; `scripts/publish-release.sh` makes a draft GitHub release; the whole pipeline run on a local tag, Apple accepting it |
| 14 | Batch-end checks for batch 2: the docs read against the code and corrected; a fresh-eyes review (fractions divide out common factors before multiplying, so far finer moments no longer overflow; anchors only from 3000 BC to AD 3000, greyed out in the Settings panel outside it; `5 May 12 BC` refused, not misread; `FrontDials.degrees` never 360; every command sorted in `SavedSettings.remember`); `state.md` trimmed; the README rewritten for a stranger with a Download section; `CHANGELOG.md`, whose section for a version becomes its release notes; tagged `v0.2` and released on GitHub |
| 15 | Connection audit: every drawn part named in Mechanism's `Connections` with what drives it (fixed, by hand, a mesh, a part it turns with, a pin in its slot) and what holds it, each part's evidence class taken from the same entry; `--connections` prints it with the known gaps (steps 16, 22, 23, 34) and the parts held only by hypothetical ones; `ConnectionAuditTests` checks the table and the scene both ways, no loops, b1 driven from the crank |
| 16a | The phase device held and meshed: the phase sphere centered on q1's axle, which lies along the Moon pointer's front face, the sphere in a ring in the pointer and q1 in an opening in its hub, the Moon's parts standing higher to clear the golden sphere; q1's turn set from b0's so their teeth always mesh (`PhaseDeviceTests`); the lunar-day pointer's hub riding on the tube passing up through it, its train an unplanned gap in the audit (owner, 2026-12-08) |
| 16b | The fixings on b1's spokes: Venus's long arbor held at its top by a bracket on Spoke C's raised flat (a post and an arm, shape chosen); Mercury's arbor fixed in Spoke A's depressed flat, now cut 1.1 mm into b1 (owner, 2026-12-08), with 72 + 89 on a pipe turning on it; b1's central disk and a rivet on each spoke; `--connections` lists no step-16 gaps |
| 17 | One train at a time: each output's train worked out in Mechanism's `Trains` from the audit's drives and the holders that carry a part round (not bearings or fixed holders), its turns from the teeth as exact fractions ending at the rate the model gives that output; shown alone in the window (Settings panel, View → Show Train, `train`), for `--render` and `--video` (`--train`), and printed with each part's teeth, turns and period (`--train <output>`); hypothetical trains labelled |
| 18 | A single train on the command line: `--layout <file> --train <output>` draws one train flat on the face its gears are on (the Moon's on both), each gear's pitch circle labelled with name and teeth, pins in slots, the output in red and the `--train` table below; the front layout drawing gains the gearing on b1 and the Circular Plate; `TrainDrawingTests` checks every mesh of every train touches on paper |
| 19a | Exploded view: the layers pulled apart along b1's axis by an amount from 0 to 1 (`ExplodedView`), worked out from the parts drawn (so one train explodes on its own layers): layer parts move a 4 mm gap per layer from b1's, shafts, tubes and pillars stretch to keep joining them, the crank and phase device move with b1 and the Moon pointer; View → Exploded View (⌥⌘X), the Settings panel's slider, `explode`, eased over a second in the window; `--explode` for `--render` and `--video`, ramped over a movie (`0:1`); not kept between launches |
| 19b | Cutaway view: a half- or quarter-section along b1's axis (`Cutaway`, the renderer's `Cut` as data), turned to any angle and eased open by an amount from 0 to 1; cut faces drawn from each closed part's inside, flat red hatched at each part's own angle; View → Cutaway (⌥⌘K), the Settings panel's Cutaway group, `cutaway`; `--cutaway`, `--cut-angle`, `--cut-open` for `--render` and `--video`, opened over a movie; every drawn mesh closed (the crown gears' tooth bands closed); b0 and the Dragon Hand's hub given holes for the central tubes; not kept between launches |
| 20a | The papers' names for every part (`Connections`): gears in front of b1 by system and teeth (`Mercury 72`, `fixed gear 51`, `Nodes output gear 48`), the back spindles as `arbor e`, the Callippic gear as `Callippic 60`, the plates, rings, tubes and fixings as F2021, F2021-SI, F2006 and ASCE2014 name them; each surviving gear's fragment (`Evidence.fragment(ofGear:)`), shown by `--connections` |
| 20b | Gear labels: each gear's name, teeth and source (`Frag. A`, `recon.`, `hyp.`) from `GearLabel`, fitted round its rim on each face in DIN Condensed Bold (`GearLabelShape`: 1 to 0.6 mm letters, shortened where they don't fit; every gear but b0 carries the whole mark), a dark inlay drawn with its gear through one train, the exploded view, the cutaway and the evidence view; View → Gear Labels (⌥⌘L), the Settings panel's Labels group, `labels`, `--labels`; kept between launches; `GearLabelTests` checks each label on its own metal and inside no other part |
| 20c | Labels on plates and brackets: each listed in `PartLabel` with the faces that look onto the gearing, its name and source in DIN Condensed Bold up to 3 mm on plates; straight on a face (`PartLabelShape`, a grid of cells clear of every part touching the face), round the rim on the round plates; placed where nothing in front hides it if it fits; the menu item renamed View → Labels; `PartLabelTests`, and `GearLabelTests` checking these labels too |
| Pan | Shift-drag or right-drag pans the view, as in Lepine (owner asked, 2026-12-08): the point in the middle of the picture moves exactly with the pointer, orbit and zoom then turn about the point panned to, at most 200 mm from b1's center; Front, Back and Side look at b1's center again; `camera` takes the point looked at (`camera <yaw> <pitch> <distance> <x> <y> <z>`); a movie from the window keeps the pan and orbits about it |
| 21 | Batch-end checks and v0.3: an outside fresh-eyes review (the re-anchored lunar ring named by the civil calendar, the manual ring's repeat, the video sheet's limit, the drawings' dashing by evidence class, angles below 360°, the BC years, the elongation line), the control socket in the user's own temporary folder, the docs read against the code; `v0.3` released |
| 21b | The planet rings against JPL's geocentric longitudes in 205–150 BC and AD 1950–2004 (`PlanetRingSkyTests`): each ring's error within 1° of what circles leave out of Kepler's ellipses, set at the epoch, re-anchored on 1977 May 19 and run on faithfully; the review's sign fault and two others now caught |
| 22 | The frame: the Main Plate behind layer 2 [F2008-SI Fig. 14], b1's four brackets and five spacers and d2's spacer placed from F2021-SI Fig. S16, every back arbor in a bearing in the Main Plate (f's in the back plate), the fixed tube standing on the Main Plate, holes for the arbors in both plates, `main` in the plates setting ([frame.md](features/frame.md)) |
| Cleanup | `/simplify` over all of `Sources/` in four areas at once, no behavior change: shared helpers for repeated code (`Outline.hole`, `Outline.rectangle`, `Mesh.moved(byZ:)`, `FrontGearAngles.pin(on:)`, `Trains.connections`, `Arbor.labels`, `LayoutDrawing.document`, `AntikytheraMain.report`), copies of existing functions and two unused declarations removed; outputs, renders and every mesh checked byte-identical with step 22's (`docs/howto.md`, "Checking a cleanup") |
| 23a | The case ([case.md](features/case.md)): a wooden box 4 mm thick round the plates' face [J2017 ch.3], the back plate in a rebate, the Main Plate on battens fixed to the sides [W2006 p.324–325], the Parapegma Plates riveted to rails behind their dial-side edges [IAM2016 §3.9], the Dial Plate's four sliding catches in bearings on the Parapegma Plates [IAM2016 §3.2], the crank's axle through a hole in the right wall; `case` in the plates setting, shown by default (owner, 2026-12-08); every chain of holders now ends at the case; it stays put in the exploded view |
| 23b | The covers ([case.md](features/case.md)): the Back Cover, 2 mm [IAM2016 §5.1], in the case's back 0.3 mm clear of the back pointers, which held it off the plate, on four sliding catches into slots in the walls [FJ2012 §1.4.1]; the walls 7.4 mm deeper behind the back plate; the 2021 Front Cover, a 128.8 mm plate in a moulding standing on the Dial Plate over the dial only [F2021-SI §2.4.2]; `front-cover` and `back-cover` in the plates setting, hidden by default (owner, 2026-12-08); the whole-face front cover parked in ideas |
| 24 | Batch-end checks and v0.4: the case's bottom wall and the Back Cover's bottom catches at the plates' real bottom edge (they had been the top ones mirrored, 14.5 mm too high; `CaseShapeTests`), the Circular Plate's label round its rim again with the case drawn, the plate lists in the app's messages, the docs read against the code; `v0.4` |
| 25a | The back dials' inscriptions ([back-dials-3d.md](features/back-dials-3d.md)): every Metonic cell's month split over lines as the dial splits it, the year numbers, the skipped day of each 29-day month inside the innermost turn (IAM2016's scheme, `MetonicCalendar.skippedDayByRadius`), the Games dial's years and festivals with their tops in, the Exeligmos hours; `metonic day:` in the readout; a line too wide for its cell squeezed to fit; the strip the two spirals share at their junction split between them as IAM2016 Fig. 4.1 draws it; the Callippic dial made 10.5 mm to clear the numerals |
| 25b | The Back Plate Inscription ([back-plate-inscription.md](features/back-plate-inscription.md)): IAM2016's surviving letters, each in its place along its line at the measured 2.1 mm, lines 3.0 mm apart, beside where the spirals meet and in the lower right corner, following the dials' curve; the index rows checked against the solar glyphs the dial draws; plan split into 25b and 25c, IJ2019's edition parked (owner, 2026-12-09) |
| 25c | The Back Cover Inscription ([back-cover-inscription.md](features/back-cover-inscription.md)): IAM2016's surviving letters of Parts I and II on the cover's inside face, read from the front, at the measured 2.2 mm and 3.5/3.7 mm; 2 mm from the cover's edge, Part II's Fragment A lines centered on the Exeligmos dial and Part I straight on above (owner, 2026-12-09) |
| 26a | The Parapegma ([parapegma.md](features/parapegma.md)): IAM2016's surviving letters in its four columns on the two Parapegma Plates, at the measured 3.0 mm pitch and 5.1/5.6 mm spacing from the edition's margins, over-long lines narrowed to fit their half plate; the 13 index letters surviving on Fragment C's zodiac in their degrees between the strokes; plan split into 26a–c (owner, 2026-12-09) |
| 26b | The Front Cover Inscription ([front-cover-inscription.md](features/front-cover-inscription.md)): IAM2016's 43 surviving lines on the 2021 cover's outside face, 49 lines at 2.6 mm centered, each line's first letter where the plate's broken edge was measured on IAM2016 Fig. 6.1, the numerals' bars lowered between the close lines; NYU's archive listed and a PTM relighter in `scripts/`; the whole-face cover not wanted (owner, 2026-12-09) |
| 26c | The display rings' markings ([ring-markings.md](features/ring-markings.md)): the Age of the Moon scale on the true Sun's ring, divided by the mechanism's month; each planet ring's stations and greatest elongations marked where the model puts them, with F2021 Fig. 8's index letters Α to Ω into the Front Cover Inscription's lines; the Earth's dome over the Moon pointer's hub, 12 mm in radius as measured on Fig. 7; index letters on the rings only (owner, 2026-12-09) |
| 27a | The back inscriptions placed from the papers' figures: the Back Plate Inscription's lines where Iversen's drawing puts them ([back-plate-inscription.md](features/back-plate-inscription.md); IJ2019 Fig. 1, scaled by the dial it draws), each block at the edition's 3.0 mm spacing centered on the drawing (owner, 2026-12-09); the Back Cover Inscription's height left to its rule, no figure showing it against a fixed point ([back-cover-inscription.md](features/back-cover-inscription.md)); measured on the figures only, not NYU's PTMs (owner, 2026-12-09) |
| 27b | The front inscriptions placed from the papers' figures: the Parapegma's columns across the plates from IAM2016's drawings of the front face, Figs. 3.1 and 3.10, with Fragment C laid in place for col. ii's start (4.4 mm right of the middle) and col. i's end, and over-long lines narrowed to as tight as 2.69 mm ([parapegma.md](features/parapegma.md)); the zodiac's index letters left as chosen, Fig. 3.2 too coarse; the Front Cover's offsets checked against F2021 Fig. 1b, agreeing on Fragment G, IAM2016's join of Fragment 29 kept (owner, 2026-12-09) ([front-cover-inscription.md](features/front-cover-inscription.md)) |
| 27c | The engraved letters' look: every engraved Greek letter in George Douros's Aegean font, bundled with Geometry and made from the file, not looked up by name; the hooked alpha (the papers' "2", line 29 and Saros cell 213), the 6 as an Ε without its middle stroke, Θ with a central dot and the Back Cover's narrow oval Θ drawn from IAM2016's descriptions (owner, 2026-12-10); a bar rises to clear Aegean's taller Φ, the Front Cover's bars lowered to 0.585 ([lettering.md](features/lettering.md)) |
| 27d | IJ2019's readings: the Back Plate Inscription's ordinary lines as Iversen & Jones 2019 read them (edition and apparatus, pp. 476–483), the plate's own letters where it corrects the engraver; the five index rows kept IAM2016's, line 3's start moved one place for IJ2019's shorter restoration ([back-plate-inscription.md](features/back-plate-inscription.md)) |
| 27e | The evidence view for the inscriptions: with the tint on, the four long inscriptions' restored letters in their places in blue, the Back Plate Inscription's line 0 with IJ2019's restoration; engraving tinted by class; the surviving catches named apart and the rest reconstructed; four Front Cover lines narrowed to fit their restored endings ([evidence-view.md](features/evidence-view.md)) |
| 27f | The evidence view for the dials' markings: the letters the editions read on the back dials and the front dial, Fragment C's zodiac and calendar strokes and its 81 holes, drawn apart from the reconstructed rest, blue with the tint; the plain look unchanged ([evidence-view.md](features/evidence-view.md)) |

## Batch-end checks

One line per check: when, what it covered, how many points came back and where each went.

- **End of batch 4 (step 24, 2026-12-09):**
  - Before the checks, the owner saw the case wrong at the bottom and the back: the bottom wall
    and the Back Cover's bottom catches were the top ones mirrored, and the plates aren't centered
    (150 mm above b1's center, 164.5 below), so they sat 14.5 mm too high. Fixed with
    `CaseShapeTests`, which look at the drawn meshes.
  - Fresh-eyes code review (a fresh agent, code, README and `CLAUDE.md` only): 6 points and one
    suspicion. Fixed (2): the Circular Plate's label had gone straight since step 23a, the case's
    box and rails (one mesh each round the whole plate) leaving the round fit no room, now kept
    out by their own triangles, with a test, and the fit checking only the holes near each point
    so it stays as quick; the plate lists in the `--plates` and `plates` messages. To
    `docs/bugs.md` (3): in the exploded view the Main Plate passes through its battens and into
    the ledge, and the Back Cover's bolts through the walls (how the case comes apart is a choice
    to make); the evidence view classes all eight catches and the whole box as surviving; no test
    checks turning parts against the walls. To "Not taken" in `docs/ideas.md` (2): the mirrored
    front fixings (the Dial Plate is centered by definition), and flicker along the slabs' seams
    (not seen in a cutaway through the slots).
  - Code-only read of the docs: five agents, 34 docs; 48 points, 45 corrected. Not changed: the
    cutaway picture (made before the case; its recipe no longer gives the same view: `docs/tweaks.md`), the phase sphere's axle
    color (it is the Moon pointer's part, on the front dial's page), and releases.md's v0.2
    example. The largest: the evidence view's lists and tint without the case and covers; the
    exploded view's picture and depths from before the frame and case; one-train.md's holders
    without the Main Plate; three pictures re-rendered from before the frame, the case and
    b1's fixings (main-drive-wheel, back-gearing-3d, crank). A sixth agent checked the
    corrections: 13 more points, all fixed (among them two wrong numbers in the new bugs.md
    entries, the cutaway picture's reason, the Re-anchored choice greyed out only while faithful,
    the Date tube in the evidence view's blue list).
  - `state.md`: one name no longer true (`ExplodedView.crosswiseAnchors`, now `anchors`)
    corrected; "Now" rewritten for the batch's end; 314 lines before.

- **End of batch 3 (step 21, 2026-12-08):**
  - Fresh-eyes code review, by an outside reviewer (a different AI model, read-only, at
    `041a287`), with a second reader's verdicts: 11 points, each checked against the code here and
    the cheap reproductions run; the sorting agreed (owner, 2026-12-08):
    - Fixed, each with a test (6): the video sheet traps on a huge Seconds value (`Movie.frameCount` overflows
      `Int` before the frame limit is checked; the command line caps digits, the sheet doesn't);
      the lunar ring marks a month "(repeated)" from the automatic schedule under the manual leap
      step (run: "Phaophi 1 (repeated)" with the ring a month behind); the SVG drawings dash m3,
      n1 and n3 as hypothetical from `GearSpec.isHypothetical` (lost, sizes chosen) while
      `Evidence` classes them reconstructed, and dash the Circular Plate; angles print as 360
      (run: "b1 angle: 360.0000°"; the window's b1 label; `FrontDials.datePointer`, the wrap
      helpers at floating-point edges); the synchronizing eclipses written "207 BC February 16"
      and "206 BC July 17" for F2014's astronomical −207 and −206, which are 208 BC and 207 BC (the
      code is right); `--readout` drops the elongation at exact new or full moon under Carman &
      Di Cocco (compares values instead of the option). Also fixed: the control socket moved
      from the shared `/tmp` to the user's own temporary folder (bug parked in step 14).
    - Decided by the owner (3): the re-anchored lunar ring names its months by the faithful gearing's
      later date, not the civil calendar beside it (run at 2026-12-10, anchored 2026-12-07:
      "Pachon 2" beside civil "Pharmouthi 28"); the re-anchored true Sun's apogee moves with the
      Date pointer's holes (the code models the eccentre riding on b1; re-anchor.md says it stays
      at 65.5°); planet longitudes are never compared with the sky away from the calibration date
      (flipping Mercury's and Venus's synodic sign fails only
      `FrontGearingTests/followerPointsWhereTheRingDoes` and one reference image, no sky test).
      Decided: the ring names months by the real civil calendar (fixed, test rewritten); the
      code keeps the eccentre on b1 and re-anchor.md was corrected; the planets' sky test is
      step 21b, after v0.3.
    - Park (2): the Moon's train loses "(hypothetical)" under Carman & Di Cocco, whose gears
      aren't drawn yet (a line under step 28c); the Callippic pointer in pale bronze where the
      other hypothetical pointers are dark pale bronze (readable; changes a reference image:
      `docs/tweaks.md`).
  - Code-only read of the docs: five agents, 31 docs; 30 points, all corrected but one
    (a backMarkings line in evidence-view.md's bronze list would have contradicted its known
    limit that the markings aren't tinted). The largest: the README listed the Dragon Hand and
    setting by hand among the alternatives, and said every Settings panel choice is kept;
    releases.md still called v0.2 unpublished; the eclipse and pointer-reset BC years a year off.
    The layout pictures regenerated (the front and the Moon train had been drawn at 00:00, not
    13:21 as captioned). A sixth agent checked the corrections: 4 more fixes (the cutaway's fade, wrongly corrected; re-anchoring's rounding, the README's 2021 settings and the Dragon Hand's tubes, made exact).
  - `state.md` trimmed from 289 to 287 lines: "Now" rewritten for the batch's end (the finished
    steps are in this plan's table); the uneven zodiac now planned as step 40; howto.md's
    sections listed in full.

- **End of batch 2 (step 14, 2026-12-08):**
  - Code-only read of the docs: four agents, 26 docs; 28 points, 26 corrected, 2 left as optional
    (a sample readout in pointer-reset.md that says "among its lines", and one data-loading test
    unnamed in eclipse-glyphs.md). The largest: re-anchor.md said q1 turns faithfully, it follows the re-anchored phase; releases.md
    lacked the new `CHANGELOG.md` step. A fifth agent checked the corrections: 5 more fixes, one
    undoing a wrong correction (b1's render is from the front).
  - Fresh-eyes code review: 7 points. 5 fixed with tests: fractions overflowing for moments ~500
    times finer than the crank's grid (now dividing out common factors first), anchors far out
    giving NaN planets drawn at 0° (now 3000 BC to AD 3000 only), `5 May 12 BC` read as 5 BC May
    12, `FrontDials.degrees` returning 360, and the release notes read from the working copy.
    1 half fixed: `SavedSettings.remember` now lists every command; the test comparing a whole
    relaunch went to "Not taken" in `ideas.md`, as did a shared moment grid. 1 parked in
    `bugs.md`: the control socket in the shared `/tmp`.
  - `state.md` trimmed from 263 to 233 lines: finished steps' detail and lines repeating `CLAUDE.md`
    cut; "No MCP server" to window-and-commands.md's Decisions, the owner's verdict on Part 1 to
    Part 1's section here, the sister projects to "Where things are"; Known limits made pointers.

- **End of Part 1 (step 9b, 2026-12-07):**
  - Code-only read of the docs: five agents, 24 feature and general docs; 24 points. 20 corrected
    (one, which settings `--video` takes, also in the usage comment and error text); 4 left: the
    date label's place (would need a look at the window), a caption's "just past" (reads either
    way), the front dial's "What turns" naming the zodiac's place for parts that use
    `datePointerDirection` (the same while `zodiacZero` is 0), and fitted sky values no reader
    could run (`SkyTests` and `PlanetSkyTests` hold them). A sixth agent checked the corrections.
  - Fresh-eyes code review: 6 points. 4 fixed with tests: an odd `crank` fraction overflowing
    the gear trains, `--control` deleting an ordinary file at its path, `Anchoring` tested only
    through a copy, the clock check missing ways to read the clock. 2 parked, then built in step 10:
    re-anchored glyph dates worked out in `Readout`, and the drawn
    gearing untested re-anchored.
  - `state.md` trimmed from 364 to 229 lines: the step proposals' decisions to "Decisions agreed
    with Part 1's step proposals" below, "Part 1 is done when" to Part 1's top, the notes on
    reading the papers to `ASSETS.md`, one reason to `front-gearing.md`'s Decisions.
  - Part 1's "done when" audited (`docs/howto.md`, "Project-specific checks"): each condition
    held by tests or a run; the readout, both faces, the gearing and a movie run at 500 BC and
    AD 2100. The huge-year crash in `bugs.md` fixed first (owner, 2026-12-07).

# Part 1 — a first working version

The whole mechanism, front and back, driven by the date, in a plain studio-lit look. Each step adds its command-line options and control-channel commands for
what it builds (`CLAUDE.md`, "Architecture"). Tag it when Part 1 is done (tagged `v1.0`, renamed `v0.1`: Part 2, "Versions").

Part 1 is done when (owner, 2026-12-06):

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

The owner used Part 1 by hand (2026-12-07): it works and the controls feel good.

### 1 — Skeleton

The app opens a window showing the main drive wheel b1 (223 teeth, its own module [F2021-SI
Table S8]) turning with the date. Lepine's renderer, studio light and orbit camera are adapted in.
`--render` writes a PNG, `--readout` prints the date and b1's angle, and `--control` starts the
control channel, with `scripts/control.sh` sending it `date`, `view` and `capture` (the window
saves its own frame as a PNG). Dates are converted to and from Julian days here (Julian and Gregorian
calendars, BC years included [M1998 ch. 7]), since `--date` needs them (moved from step 2,
owner, 2026-12-06). Only Lepine's plain studio-lit drawing is adapted; its ray tracing,
ambient occlusion and depth of field wait for Part 2 (owner, 2026-12-06). `scripts/make-app.sh` builds `build/Antikythera.app`. The owner sees:
a bronze wheel that turns once a year as the date changes. Tested: b1's angle from the date; calendar
conversions against published dates; one `--render` reference image; a control-channel round trip.

### 2 — The gear engine

Split into 2a and 2b (owner, 2026-12-06): one session each. The epoch moves from 0h UT to the
real time of the first full moon, 13:21 UT [F2014-SI Table S6] (owner, 2026-12-06).

#### 2a — Back trains and the epoch check

Exact fractions for every back train and the Moon's mean rate
([docs/research.md](research.md#back-trains-and-the-moon-rates-in-turns-per-year-b1--1)): every
arbor's turns since the epoch, and each back pointer's position on its dial (Metonic, Callippic,
Olympiad, Saros, Exeligmos), the mean Sun's longitude and the lunar anomaly's mean phase. `--readout` prints the dials'
readings, the mean Sun and the anomaly. Nothing new is drawn.

**Epoch check, before anything else:** every published starting condition (Saros and first full
moon, lunar apogee, mean Sun [F2014]; Metonic year 1 [I2017, J2020]; Metonic and Olympiad
pointers straight down [F2008-SI]; Exeligmos at zero [CE2014]) is turned into the dial reading it
requires and checked against the others through the gearing. Which way each dial's start faces
on the plate, and b1's angle against the zodiac, are layout (step 3); intermediate arbors'
starting angles are chosen in step 4 so the teeth mesh (owner, 2026-12-06); in step 4a, each
gear's angle on its arbor instead (owner, 2026-12-06). The aim is a measured
fit, not a perfect one: a table on the feature page saying which conditions are met exactly, which
are off and by how much, and which are chosen. A conflict larger than the sources' own
uncertainty goes to the owner. Tested: each train's fraction equals its published period
relation; the starting state matches the epoch table; each cycle closes (Saros 223 months,
Metonic 235 months, Callippic 27,759 days).

#### 2b — The Moon and the named readings

The lunar anomaly's pin-and-slot, the Moon's longitude and phase, and every back dial's reading
by name: Metonic year, month (by name) and cell, Callippic, Olympiad year and games, Saros cell,
Exeligmos sector. The pin-and-slot's geometry is F2006's (axes 1.1 mm apart, pin 9.6 mm out); the
Moon starts opposite the mean Sun at FM1, a full moon at apogee; the Moon's phase is the 2021
two-gear one, Moon minus mean Sun (the Carman & Di Cocco setting came in step 6a) (owner,
2026-12-06). Tested: the Metonic calendar closes after 235 months with month IV repeated in the
published years, and every month name surviving on the dial falls in its cell [J2020 Table 3].

### 3 — Layout of both faces

Split into 3a and 3b (owner, 2026-12-06): one session each. The owner approves both drawings in
`docs/features/layout.md` before step 4. The drawings are written by the app itself
(`--layout <file.svg>`, the back face; 3b adds `--face front`), from the same numbers the code uses. Each number is
marked measured (paper and figure, scaled by gears of known size) or chosen.

#### 3a — The back face

Built (step 3a): the position of every arbor behind b1, from the axes IAM2016 §1.5 measures
(b, n, g, m), o from [F2008-SI p.22; J2020 §2] and i from [F2008 Fig. 2], the rest following from
each meshing pair's pitch radii plus a 0.25 mm allowance [F2021-SI p.25]; every back gear's spec
and layer [F2021-SI Table S8; F2008-SI Fig. 14]; the back spirals as half circles from two centers
with IAM2016's pitches (7.5 and 8.2 mm), the Metonic starting at the bottom and the Saros at the
top [J2020 §2]; the Callippic, Olympiad and Exeligmos dials' sizes and places; the back plate's
outline. The Games dial's dividers sit 7.5° past each quarter [J2020 §2], and its named year
changes there. Checked against the two conditions step 2a left: the Saros and Exeligmos pointers
nearly parallel at the start of Metonic year 1 [J2020 §5], and the fragments' setting on
22 February 193 BC [C2017]. Tested: every meshing pair's center distance fits its teeth; each
dial's center is its arbor's axis; no two gears in one layer overlap, shafts pass clear, and
nothing leaves the plate; the Games year changes at the tilted dividers.

#### 3b — The front face

Built (step 3b): the zodiac and calendar rings from CE2019's fit to Fragment C, scaled by
IAM2016's 81 mm dial edge; the planet and Date rings measured on the 2021 display [F2021 Fig. 7];
the zodiac's 0° straight up, measured on the same figure; the Date pointer on b1 along Spoke A
and b1 turned 16.53° at the epoch so it reads the mean Sun; the long and short pillars, the Strap
(11° off Spokes B and D) and the Circular Plate [FJ2012; F2021-SI]; the Dial and Parapegma Plates
[IAM2016 §1.5]; b1's rim (56.0 mm) and spoke width (15.0 mm) [FJ2012 §2.6]. Tested: rings in
the published order without overlap; the Date pointer reads the mean Sun; pillars on b1's rim;
plates inside the front plate.

### 4 — Back gearing drawn

Split into 4a and 4b (owner, 2026-12-06): one session each.

#### 4a — The fixed gears and the plates

Every gear behind b1 that turns about a fixed axis, with even triangular teeth at its own module,
on the axes placed in step 3a, each layer at a depth in millimeters; the meshes spaced loosely as
triangular teeth need [F2021-SI §4.1.1]. Each gear is fixed to its arbor at its own starting
angle, chosen so its teeth sit in the gaps of the gear driving it; the pointers' starts (step 2)
are untouched (owner, 2026-12-06). Spokes as published where a source gives them, else chosen;
small gears solid. The arbors drawn as shafts. Each plate can be shown or hidden (View → Plates,
`--plates`, the `plates` control command); hidden by default until steps 5 and 6 put dials on
them (owner, 2026-12-06). Tested: gears in different layers don't overlap front to back; every
meshing pair has a tip in a gap at every date; the plates switch.

#### 4b — The pin-and-slot on the e3/e4 table

k1 and k2 on the e3/e4 table, turning with it; the pin on k1 and the slot on k2; e6/e1 and b3
turning unevenly, b3's turn agreeing with `Moon`. Tested: no gear on the table hits another as it
turns; the pin stays in its slot through a turn; b3 follows the Moon's longitude.

### 5 — Back dials

Split into 5a and 5b (owner, 2026-12-06), and 5b again into 5b and 5c (owner, 2026-12-06): one
session each.

#### 5a — Eclipse glyphs

Eclipse glyphs generated for every Saros cell by the Eclipse Year Model [F2014], in Mechanism:
lunar (Σ) and solar (Η) predictions and index letters. `--readout` shows the current cell's
glyph and the next one ahead; `--glyphs` lists them all, with the dates they predict. NASA's
eclipse canon fetched once by a script and committed. Tested: the model generates exactly the
51 glyphs (38 lunar, 28 solar predictions) and index letters of [F2014-SI Fig. S10], and every
surviving glyph [F2014-SI Table S2] and index letter among them; every glyph of the dial's first
Saros cycle matches a NASA eclipse within ±1 day, except the lunar glyph in cell 125, which had
none [F2014-SI Note S5]; the two synchronizing eclipses. Glyph times
(the ZigZag Model) stay parked in `docs/ideas.md`.

#### 5b — The dials drawn

The back plate with the Metonic spiral (5 turns, 235 cells) and the Saros spiral (4 turns, 223
cells) cut through it as one slot, their scales' cell lines engraved; the Callippic, Olympiad and
Exeligmos dials; the five pointers, the spiral pointers' followers in the slot at the turn their
reading is in, reset to the inner end automatically. The back plate shown by default (owner,
2026-12-06). Tested: the follower in the slot under the pointer and back on the inner end when a
cycle ends; the cell lines clear of both slots; the plate the rectangle less the slot.

#### 5c — Glyph marks and the pointer reset

The glyphs from 5a shown as marks in their Saros cells (inscriptions in Part 2). The spiral
pointers' reset at the end of their spirals: automatic by default, or manual (`--pointer-reset
auto|manual`): the follower stops at the end of the slot showing "reset needed" until a reset
control moves it back, as on the original; the first field of the reconstruction options value.
Agreed with the proposal (owner, 2026-12-06): the glyphs as their Greek letters; the moment of
the last reset kept in the options value, held by the window; the stopped pointer stops while
the rest of the gearing runs on.

### 6 — Front: Sun and Moon

Split into 6a and 6b (owner, 2026-12-06): one session each.

#### 6a — Sun, calendar ring and Moon phase, as numbers

The true Sun through the 2021 gearing on the Circular Plate (56 ~ 52 ~ 56 and a pin tracked by a
follower), with Hipparchus's solar theory for the pin's offset (eccentricity 1/24, apogee at
65.5° [Almagest III.4; the apogee also F2014-SI Note S5]), which F2021 doesn't publish; labelled hypothetical. The movable
calendar ring set so the Date pointer reads the Egyptian civil date, stepping back a day each
leap year: automatically by default, or by a control (`--leap-step auto|manual`). Moon phase
setting: the 2021 two-gear differential (default) or Carman & Di Cocco's pin-and-slot [CDC2016],
with the half moon shifted from quadrature by an ancient Earth–Moon : Earth–Sun distance ratio
(Aristarchus's 19:1 by default). Each in `--readout`, on the command line and the control
channel; both settings fields of the options value. JPL Horizons' Sun and Moon for 205–150 BC
fetched once by a script and committed. Tested: the Sun and Moon fall within the mechanism's known
error bands against JPL, two-sided; the Date pointer reads the Egyptian date with the automatic
step; with Carman & Di Cocco, the half moon falls before first quarter and after last quarter by
the setting's angle. Nothing new is drawn.

#### 6b — The front drawn

The zodiac ring (360 degree marks, the twelve sign names) and the calendar ring (365 day marks,
the Egyptian month names and the added days) engraved in Greek capitals from Fragment C's modern
readings; the plate's 365 holes with the ring's peg in one, so the ring visibly steps back a hole
every fourth year; the Date pointer, the true Sun's pointer and golden sphere (hypothetical), and
the Moon's pointer with its half-silver phase sphere, turned by the phase setting; in 3D, with
the front plate shown by default. `--render` takes `--leap-step` and `--moon-phase`. The true
Sun's three gears are drawn in step 7 with the Circular Plate they ride on. Agreed with the
proposal (owner, 2026-12-06): the 354-hole switch is a sub-step of its own, 6c; the names engraved
now.

#### 6c — The 354-day lunar ring

The calendar ring as Budiselic et al. read it [BTDR2020], a switch beside the 2021 ring
(`--calendar-ring 365|354`, 365 by default): 354 holes and 354 day marks in twelve months
alternating 30 and 29 days, with the Egyptian month names; read by BTDR2020's hypothetical
lunar-day pointer, geared from b1 (20, 95, 14, 96, 52, 52 teeth) to turn once in twelve of the
mechanism's months, while the Date pointer then reads only the zodiac. The pointer's six gears are
drawn in step 7 with the rest of the front gearing. Owner asked (2026-12-06) for the day marks to
follow the hole setting; this is that. Agreed with the proposal (owner, 2026-12-06):
- A month begins at the mechanism's mean new moon, as the Egyptian lunar month began at the Moon's
  morning invisibility [G2024].
- Each lunar month takes the name of the Egyptian civil month it begins in; one beginning in the
  five added days takes Thoth's (chosen). When two begin in the same civil month the name repeats:
  the ring is turned forward a month (29 and 30 holes in turn), as in Papyrus Carlsberg 9's scheme
  of 309 months in 25 civil years.
- No one-hole step every 76 years: BTDR2020 add it because a train counting 6,940 days in 19
  years runs slow, but b1 turns once in 365¼ days, so the mechanism's month already is Callippus's.
- The ring is set automatically, or by hand with the leap-step setting (`--leap-step manual`),
  as the 365 ring is.

### 7 — Front: planets

The Strap, the Circular Plate, the pillars and the 2021 trains for Mercury, Venus, Mars, Jupiter
and Saturn, with their rings and colored stone markers; the Dragon Hand (off by default); all
labelled hypothetical. Split into 7a, 7b and 7c (owner, 2026-12-07), 7c later into 7c and 7d and 7d into 7d and 7e (owner, 2026-12-07): one session each. Settled
with the proposal (owner, 2026-12-07):
- **Mercury keeps the 2021 relation, 1513 synodic cycles in 480 years.** Mercury's lines of the
  Front Cover text are lost [F2021]; V2026-FCI's 145 in 46 is its reconstruction of them, in a
  preprint, and is the Goal-Year period F2021-SI §3.3.3 weighs and does not use.
- **b1's rim stays at 56.0 mm** [FJ2012 §2.6]: FJ2012 measures Spoke C's flat running to the rim,
  and its 7.8 mm rim [FJ2012 §2.6] gives the same 56.0 from the 63.8 mm root. F2021-SI Fig. S12(c)
  measures the flat shorter (to 52.2 mm) but not the rim, so nothing conflicts; the pillars stay.
- **q1 and b0 are drawn in 7c** with the mean Sun's bar and tube they belong to [F2021-SI §6.2.6].

#### 7a — The planets and the Dragon Hand, as numbers

Each planet's train as an exact fraction from its teeth [F2021-SI Figs. S21, S23]; Mercury and
Venus by pin and slotted follower on b1, Mars, Jupiter and Saturn by pin-and-slot on the
Circular Plate, with Table S9's pin distances; each planet's longitude at a moment. Calibrated at
the epoch by the published procedure [FJ2012 §3.9] to JPL's positions then, the pin gears in
whole-tooth steps (exact as a setting, `--planet-calibration`). The Dragon Hand's train
(−5/93 turns a year), set from the Saros dial's eclipse model so it agrees with the glyphs; off by
default (`--dragon-hand`). Both settings fields of the options value; every output in
`--readout`. Tested: each train's fraction equals its period relation; each planet's drift
against JPL, from two windows about 2,150 years apart, matches its computed size (the period
relation's error [F2021-SI Tables S5–S6] plus the 365¼-day year's, from Meeus's mean motions),
two-sided; at the calibration moment every ring reads JPL with either setting, the whole-tooth
phase within half a tooth of exact. Nothing new
is drawn.

#### 7b — The planets drawn on the dial

The five planet rings with their colored stones [F2021-SI §2.3.2] and the Dragon Hand on the
front dial in 3D, labelled hypothetical; with the Dragon Hand, the eclipse-limit triangles beside
the Sun's pointer [F2021 Fig. 7] (promoted from `docs/ideas.md`, owner, 2026-12-07).
Agreed with the proposal (owner, 2026-12-07): the pointers raised to clear the stones (the front
reference pictures re-approved); the planet rings' synodic scale marks and index letters [F2021
Fig. 7] not drawn now, planned for Part 2's inscriptions batch with the Parapegma letters.

#### 7c — The gearing from b1 to the Strap drawn

Split from the front gearing (owner, 2026-12-07): 7c is what rides on b1's face, 7d the Circular
Plate. In 3D: the long and short pillars and the Strap; the mean Sun's bar on Spoke D's block and
its tube out to b0, which turns q1 at the Moon pointer [F2021-SI §6.2.6] (with the 2021 phase
gearing; with Carman & Di Cocco's setting they are hidden, their four-gear device parked in
`docs/ideas.md`); the Dragon Hand's train (49, 62 + 64 in Spoke B's bearing, 48), drawn when the
hand is fitted; Mercury's (51, 72 + 89 on Spoke A, 40, 20 on the Strap, pin and follower) and
Venus's (51, 44 + 34 in Spoke C's bearing, 26, 63 on the D-plate, pin and follower). The 354
ring's lunar-day pointer train [BTDR2020 part 2] is not drawn (owner, 2026-12-07): its platform
sits on Spoke D's block, which the 2021 mean Sun's bar uses, and it needs about three more layers
in a space the 2021 trains fill. Every gear's angle from its teeth as exact fractions, in
Mechanism. Tested: teeth never cross, no part hits a pillar or another part it shouldn't, the
layers fit between b1 and the Strap; each follower, worked out from its pin, points where its planet's
ring does. The Pitfalls in `docs/research.md` cover Mercury's last gear (20, not 24) and the
front gears' modules.

#### 7d — The Circular Plate and the true Sun drawn

Split from the Circular Plate's gearing (owner, 2026-12-07): 7d is the plate, the true Sun and the
tubes, 7e the superior planets. The Circular Plate on the long pillars, hidden with the plates
setting (`--plates front,back,circular`, all three by default); on its front the fixed 56,
riveted to a fixed sub-plate behind the Front Plate, and the true Sun's 52 and 56; behind it the
true Sun's pin and its follower, which turns the Sun's ring [F2021-SI §6.3, Fig. S23; F2021 Fig.
6]; the nested output tubes up to the dials in place of the one 8.8 mm bundle, the
Date tube outermost, fixed to the plate. The axes measured on F2021 Fig. 6, fitted to the meshing
distances and the outputs lined up with b1's spokes [F2021-SI p.51]; the 52 placed now, since
Saturn shares it. Tested as 7c's: the follower, worked out from its pin, agreeing with the Sun's
ring; the true Sun's pin gear keeping one direction; teeth, collisions and layers.

#### 7e — The superior planets' gearing drawn

Mars's, Jupiter's and Saturn's seven-gear trains (the shared 64; 38, 45 and 61; the idlers 40;
the pin gears 71, 43, 68; the slot and output gears 80, 65, 86) with their pin-and-slot devices,
between the Strap and the Circular Plate and in front of it [F2021-SI §6.3, Fig. S23; F2021 Fig.
6], and their tubes. Tested as 7c's, each pin-and-slot's output agreeing with its planet's ring.

### 8 — Using it

A date picker (BC dates included), cranking (by a knob on the bar, 8c), speed for running it,
front, back and side views, orbit and zoom, and the Re-anchor setting (set the dials to look right for a chosen
date; faithful by default), and one Settings panel for every reconstruction option (see
`state.md`, "Decisions"). Every control also a command-line option and a control-channel command.
Tested: the commands, through the control channel. Split into sub-steps 8a–8d (owner, 2026-12-07); 8e added by the owner the same day. Done.

#### 8a — Date and running

A control bar along the window's bottom: a date field taking BC dates (`-204-05-12` or `205 BC
May 12`) and the time in UT; back and forward a day, a month or a year; Now; play and pause at a
speed from an hour to a year a second, forwards or backwards, the moment computed from the start
and the time elapsed, never added up frame by frame; Front and Back. Keys: ←/→ a day, ⇧←/→ a
month, space play or pause. Commands `step`, `run`, `stop`, `now`. Tested through the control
channel; the bar checked with a read-only screenshot (owner, 2026-12-07).

#### 8b — Settings panel

One panel for every reconstruction option, each labelled hypothetical or a correction where it is
one. Agreed (owner, 2026-12-07): a side panel in the window, the plates in it too, nothing saved
between launches.

#### 8c — The crank

The crank's gear a1 (48 teeth, surviving [F2021-SI Table S8]) and its axle drawn, turning with
the date; a `crank` command. Agreed (owner, 2026-12-07): turned by a knob on the control bar
rather than by grabbing the 3D part; a knob, not a crank knob, drawn on the axle's end; a Side
view to watch it.

#### 8d — Re-anchor

The Re-anchor setting: set the dials to look right for a chosen date, faithful by default. Agreed
(owner, 2026-12-07): "right" repeats the 205 BC setup on the chosen date (mean motions for the
Sun, Moon and back dials, real places for the planets), from modern formulas in a separate
`ModernSky` module that Mechanism may not import. Done: [re-anchor.md](features/re-anchor.md).

#### 8e — Every part held

Added by the owner (2026-12-07), before step 9 so videos show a machine held together. Agreed
with the proposal (owner, 2026-12-07): each part now joined to nothing gets a fixing, always drawn
(no switch), in the hypothetical color and described as our interpretation of F2021's words.
Each planet's and the Sun's ring a disc fixed to its own output tube, smaller discs in front
(F2021-SI says only that each ring is "turned by" its tube); the true Sun's pointer on a post on
its ring ("the true Sun ring has a little golden sphere with pointer" [F2021]), the lunar-day
pointer and the Dragon Hand moved above the golden sphere to clear that post; the plates setting
hiding the plates only, with `display` a fourth entry in it that hides the discs and everything
on them; the Circular Plate's sub-plate held by a bar riveted to the Front Plate's back; k2's
bracket and the posts holding e4 to e3; rivet heads where this step rivets something, holes in
the plates in Part 2. The Main Plate and frame: Part 2, with the case (built in step 22, [frame.md](features/frame.md)). Done:
[front-dial.md](features/front-dial.md), [circular-plate.md](features/circular-plate.md),
[back-gearing-3d.md](features/back-gearing-3d.md).

### 9 — Video and v0.1

Split into 9a and 9b (owner, 2026-12-07).

#### 9a — Video

Render a movie of any date range: AVFoundation writing H.264, HEVC or ProRes 422, or a PNG
sequence, each frame drawn and encoded directly (no PNG frames in between, as Foldscape needs);
8-bit, as the renderer draws (owner, 2026-12-07). From the command line (`--video out.mp4 --from …
--to … --duration … --view …`), from File → Export Video, and as a control-channel command; the
camera fixed or orbiting; the date as a caption in a corner, on by default (owner, 2026-12-07).
Tested: a short movie's frame count, size and codec; the first and last frames at the start and
end dates; a frame matches `--render` at the same moment.

#### 9b — Batch-end checks and v0.1

The batch-end checks (`docs/howto.md`), what they find dealt with, then the tag (`v1.0`, now `v0.1`).

### Decisions agreed with Part 1's step proposals

Moved from `state.md` at the end of Part 1 (step 9b); each is also on its feature page's
Decisions. Step 0's and the mechanics settled before building stay in `state.md`.

- Agreed with the step-9b proposal (owner, 2026-12-07): the huge-year crash fixed before tagging
  (dates refused after AD 999,999); a "Part 1 is done" audit added to the batch-end checks.
- Agreed with the step-1 proposal (owner, 2026-12-06): calendar conversion lives in step 1;
  only Lepine's plain studio-lit drawing is adapted (ray tracing, ambient occlusion and depth of
  field wait for Part 2); no keyboard date controls before step 8.
- Agreed with the step-2 proposal (owner, 2026-12-06): step 2 split into 2a and 2b; the epoch is
  FM1's real time, 13:21 UT; starting conditions are dial readings, with dial orientation and
  b1's angle against the zodiac left to step 3 and intermediate arbors' angles to step 4.
- Agreed with the step-9a proposal (owner, 2026-12-07): step 9 split into 9a (video) and 9b
  (batch-end checks, `v0.1`); four 8-bit formats (H.264, HEVC, ProRes 422, PNG frames), frames
  encoded directly, no PNG frames in between; the date caption on by default
  ([video.md](features/video.md), Decisions).
- Agreed with the step-8e proposal (owner, 2026-12-07): every fixing always drawn, in the
  hypothetical color and described as our interpretation of F2021, not a switch; `display` a
  fourth entry in the plates setting; rivet heads now, holes in Part 2; the Main Plate and frame
  parked for Part 2 with the case (built in step 22). Front reference pictures re-approved.
- Agreed with the step-8d proposal (owner, 2026-12-07): re-anchoring repeats the 205 BC setup on
  the chosen date (the Sun, Moon, nodes and back dials by mean motion, the planets by their places
  that day), not exact positions everywhere; the modern formulas in a new module, `ModernSky`,
  that Mechanism may not import. Chosen in the step: the Date pointer and ring by whole holes, k1
  by whole teeth, the panel anchoring to the date shown (no date field of its own)
  ([re-anchor.md](features/re-anchor.md), Decisions).
- Agreed with the step-8c proposal (owner, 2026-12-07): the crank turned by a knob on the
  control bar; a knob, not a crank knob, on the axle (J2017: cranks unknown in Greco-Roman
  machines); a Side view; one read-only screenshot of the bar
  ([crank.md](features/crank.md), Decisions).
- Agreed with the step-8b proposal (owner, 2026-12-07): the Settings panel a side panel in the
  window, not a separate Settings window; the plates in it too; settings not saved between
  launches (parked in `docs/ideas.md`).
- Agreed with the step-8a proposal (owner, 2026-12-07): step 8 split into 8a (date and running),
  8b (Settings panel), 8c (the crank) and 8d (Re-anchor, its proposal first settling where "right"
  comes from); one read-only screenshot to check the bar (a second was taken after a fix).
- Agreed with the step-7e proposal (owner, 2026-12-07): the superior planets' gearing as planned,
  the slot gears on b1's spokes. Chosen in the step, not by the owner: modules 0.38–0.50 (the
  proposal said 0.5, which doesn't fit) and the one layer order of fourteen that fits
  ([circular-plate.md](features/circular-plate.md), Decisions).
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
  ([lunar-ring.md](features/lunar-ring.md), Decisions).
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

# Part 2 — improving a working version

How it works (keep this; adjust with the owner):
- **Batches:** work in themed batches of 3–5 steps, chosen with the owner from `docs/ideas.md`
  and written here before they're built. Finish a batch, the owner uses the result for a while,
  then re-read the next batch's outline with them and adjust it. Step numbers carry on from
  Part 1.
- **Kinds of session:** feature steps, bugs and a cleanup every few steps run through
  `/next-step` ("Kind of session"); tweaks and small bugs run through `/light-step`.
- **Versions:** tag `main` at the end of each batch, as each batch below names it. Part 1 is
  `v0.1`; `v1.0` is the first public release: the whole machine, frame, case and inscriptions
  included, downloadable as a signed app (owner, 2026-12-08). Part 1 was first tagged `v1.0`;
  the tag was renamed `v0.1` so that `v1.0` names only that release.
- **Releases:** from batch 2 on, each batch's tag is also published as a GitHub release with the
  signed, notarized app (step 13).
- **End of a batch:** before tagging, the batch-end checks in `docs/howto.md`. What each found is
  noted under "Batch-end checks" above.
- Start a step's session with `/next-step`.

Batches are chosen from the owner's wishes and `docs/ideas.md` (marked "Planned: step N" there;
the details stay in that file). The batches after the current one are outlines: before starting
each, re-read it with the owner after they've used the result, and adjust.

Order agreed (owner, 2026-12-08, replacing the order of 2026-12-07): ship early, then show how
the parts work together (added 2026-12-08), then finish the machine, then make it look real, film it, compare it with the sky, and explain it last. The web version
comes after v1.0, then Explained, then Real light (owner, 2026-12-10). Why this
order: the release pipeline is the riskiest unknown and every later batch ships through it; the
frame moves every depth on the back, so what depends on where parts sit (the fragments' scans,
the lighting, the guide's spotlights) comes after it; guide mode describes dials, the Parapegma
among them, that the inscriptions batch draws; the guided tour needs the keyframed camera.

## Batch 2 (v0.2) — Shippable

The app a stranger can download, open and come back to.

### 10 — Cleanup: re-anchoring checked in Mechanism

Done (2026-12-07). Both parked items from step 9b's review: the
re-anchored glyph dates worked out in `EclipseGlyphs` (an `options:` on `cycle`, `fullMoon`,
`newMoon`) instead of `Readout`, tested against `BackDials`; and a re-anchored case for the drawn
gearing's followers and output gears (`FrontGearingTests`). No change on screen. No fault found.

### 11 — Evidence view

Done (2026-12-07). A switch that tints every part by its evidence class (survives, reconstructed,
hypothetical) and an evidence-only preset that hides every hypothetical part
([evidence-view.md](features/evidence-view.md)). Agreed with the proposal (owner, 2026-12-07): a
view setting beside the plates, not a field of the options value, as it moves nothing; the
classes in Mechanism with their sources. Inscriptions and markings join it in step 27.

### 12 — Settings remembered between launches

Done (2026-12-08). The Settings panel's choices kept for the next launch, the command line
winning for that launch only ([window-and-commands.md](features/window-and-commands.md#saved-settings)).
Agreed with the proposal (owner, 2026-12-08): a Restore Defaults button and `--defaults` added;
the manual reset and leap step count as set right at launch.

### 13 — Release pipeline

Done (2026-12-08). The app icon, the version and an About window; `scripts/make-release.sh`
(sign, notarize, staple, check, zip) and `scripts/publish-release.sh` (a draft GitHub release)
([releases.md](features/releases.md)). Agreed with the proposal (owner, 2026-12-08): no GitHub
release in this step, the first is step 14's `v0.2`, and the README's Download section moves
there with it; the icon is the front dial; the notary login is Lepine's `lepine-notary`.

### 14 — Batch-end checks and v0.2

Done (2026-12-08). Agreed with the proposal (owner, 2026-12-08): the README's step-by-step status
paragraph rewritten as a short status and a list of what the app shows; release notes saying what
the version is, kept in `CHANGELOG.md` (one section per version) so the script's own text stays
the same for every release. As planned: `docs/howto.md`, "Batch-end checks"; tag `v0.2` and publish it as the first public preview:
`scripts/make-release.sh v0.2`, push the tag, `scripts/publish-release.sh v0.2`, look at the
draft, publish it ([releases.md](features/releases.md)). A "Download" section in the README,
pointing at the release, in the same step.

## Later batches (outlines)

Re-read each with the owner before starting it, after they've used the batch before. Step
numbers are the expected ones; a batch's outline may change them when it is written out.

### Batch 3 (v0.3) — How it fits together

Added by the owner (2026-12-08), before the frame: to understand how the parts work together, and
the core of the educational version later. Order agreed (owner, 2026-12-08): every part driven
and held first, since the audit's "what drives it" is the chain the train steps follow; then the
chains; the drawing next, as a cheap check of the chains on paper; labels last, as they read best
on an exploded single train. Seven steps, kept as one batch (owner, 2026-12-08).

- **15 — Connection audit:** done (2026-12-08). Every drawn part named, with what drives it and
  what holds it, in Mechanism's `Connections`; `--connections` prints it; `ConnectionAuditTests`
  ([connections.md](features/connections.md)). Agreed with the proposal (owner, 2026-12-08): the
  driver links are the chains step 17 follows; the test checks both ways. The gaps it found are
  the ones listed under step 16, no others.
- **16 — Connection fixes before the frame:** the gaps the audit finds that don't depend on the
  frame, in two sub-steps (owner, 2026-12-08). Left to later steps, each listed in the audit:
  holes in every plate for arbors, studs, the pillars' tenons and rivets, and what holds b1 and
  the back arbors (step 22, the frame, which moves the back depths); the crank axle's bearing
  (step 23, the case); the mean Sun's tube ending bare under Carman & Di Cocco's phase setting
  (step 28c, their gears drawn).
  - **16a — The phase device and the lunar-day pointer held:** q1's axle along the Moon pointer
    out to the phase sphere [W2006; F2021-SI §6.2.4], the sphere centered on it, sitting in an
    opening in the pointer (an axle turning the sphere must pass through its center), so the
    Moon's parts stand higher; q1's opening cut in the pointer's hub; b0's and q1's teeth set to
    mesh, with a test. The lunar-day pointer (354 ring) rides on the central tube passing up through it, and
    its train is listed in the audit as not planned (owner, 2026-12-08, keeping the decision of
    2026-12-07 not to draw it).
  - **16b — The fixings on b1's spokes:** done (2026-12-08). Venus's long-arbor bracket on Spoke C's raised flat
    [F2021-SI §5.4, Fig. S12c]; Mercury's 72 + 89 joined by a pipe turning on a fixed arbor, with
    no bracket, as F2021-SI §6.2.8 has it; Spoke A's depressed flat cut into b1 (owner,
    2026-12-08); b1's central disk
    and the rivet holding each spoke to it [F2021-SI Fig. S12, §6.2.2]. Spoke A's countersink,
    whose purpose F2021-SI §6.2.8 calls unclear, stays undrawn, a known limit (owner,
    2026-12-08).
- **17 — One train at a time:** done (2026-12-08) ([one-train.md](features/one-train.md)).
  Agreed with the proposal (owner, 2026-12-08): the rest hidden, not dimmed (a see-through look
  parked in `docs/ideas.md`); turns per turn of b1 with the period in days; the train not kept
  between launches; the Moon's train ending at the phase sphere. As planned: each output's chain from b1 to its pointer or ring, as data in
  Mechanism: each planet, the true Sun, the Moon, the nodes, each back dial. Pick an output and
  only its chain is shown, everything else hidden or dimmed: a setting in the Settings panel, a
  View menu item, a control command, and `--train <output>` for `--render` and `--video`.
  `--train <output>` on its own prints the chain as text, crank to pointer, with the running
  ratio at each step, from the model's own data. The chains are `Connections`' drive links
  (step 15); a front gear's links end at the fixed gear it rolls round, and what carries it round
  (b1, the Circular Plate) is found through its holders, so the chain follows both.
- **18 — A single train on the command line:** done (2026-12-08) ([layout.md](features/layout.md#how-it-works-one-train)).
  Agreed with the proposal (owner, 2026-12-08): the face picked from the train, the Moon's both
  side by side, `--face` refused; each gear labelled with name and teeth, the running ratio in the
  table below; a test that every mesh in every train touches on paper. As planned: `--layout`
  gains `--train <output>`, and the front layout draws the front gearing it lacked.
- **19 — Seeing inside:** two sub-steps, the exploded view first (owner, 2026-12-08).
  - **19a — Exploded view:** done (2026-12-08) ([exploded-view.md](features/exploded-view.md)).
    Agreed with the proposal (owner, 2026-12-08): shafts, tubes and pillars stretch to keep
    joining their layers; the layers come from the parts shown, so one train explodes on its own;
    not kept between launches. As planned: an amount from 0 to 1, animated, worked out from each
    part's layer, not fixed depths; works with one train.
  - **19b — Cutaway view:** done (2026-12-08) ([cutaway-view.md](features/cutaway-view.md)).
    Agreed with the proposal (owner, 2026-12-08): each part's cut face hatched at its own angle,
    not one flat color, so the nested tubes stay apart; b0's and the Dragon Hand's missing holes
    (a bug) fixed here, since the cut shows them; working with labels moved to step 20. As
    planned: a half- and a quarter-section turned to any angle round the axis and animated open
    and closed with a 0-to-1 amount; the cut defined once, as data, for step 29; a test first that
    every drawn mesh is closed; works with one train and the exploded view.
- **20 — Names and labels:** two sub-steps (owner, 2026-12-08): the papers' names first, so an
  expert recognizes each piece, then the labels that show them.
  - **20a — The papers' names:** done (2026-12-08) ([connections.md](features/connections.md)).
    Agreed (owner, 2026-12-08): the back spindles are arbors ("arbor e"); where sources disagree,
    2021's name; each surviving gear's fragment added as data.
  - **20b — Gear labels:** done (2026-12-08) ([labels.md](features/labels.md)). Agreed with the proposal (owner, 2026-12-08): every gear labelled
    on both faces, round its rim like a modern maker's mark, in DIN Condensed Bold (plain,
    industrial, unlike the Greek lettering's Helvetica), a thin inlay in a darker shade of the
    gear's own metal, turning with it. The text from the model's data, never typed separately:
    the gear's name, its teeth where the name doesn't already give them, and where it comes from
    (its fragment if it survives, "recon." or "hyp." if not): `e3 · 223 · Frag. A`,
    `Mercury 72 · hyp.`. Shortened where it can't fit (name and teeth, then name, then none). One
    switch, off by default, kept between launches; no clicking on parts (owner, 2026-12-08).
    Works with one train, the exploded view and the cutaway (its meshes closed, as
    `CutawayTests/everyDrawnMeshIsClosed` requires). Tested by label tests (one label per face,
    text from the data, on the gear's face, clear of its neighbors), replacing the first plan's
    test that every part has a name, a train and a source (plates belong to no train, and no
    part holds sources). Screen callouts with leader lines parked in `docs/ideas.md`.
  - **20c — Labels on other parts:** done (2026-12-08) ([labels.md](features/labels.md)). Agreed
    with the proposal (owner, 2026-12-08): plates and long flat brackets, on the faces that look
    onto the gearing only; up to 3 mm letters on the plates; the back pointers' round hubs left
    out. The owner then asked for the round plates' labels round the rim, like a gear (done).
- **21 — Batch-end checks and v0.3:** done (2026-12-08). The outside fresh-eyes review, the
  docs read, the `/tmp` socket bug, version 0.3 and its `CHANGELOG.md` section; tagged and
  published ("Batch-end checks" above).

### Batch 4 (v0.4) — Frame and case

- **21b — Planets against the sky:** done (2026-12-08) ([planets.md](features/planets.md#how-it-was-checked)).
  From step 21's outside review: no test compared where the rings point with the sky away from
  the calibration date. Agreed with the proposal (owner, 2026-12-08): each ring's error tested
  against a prediction (circles less Kepler's ellipses, worked out in the test) within 1°, not
  against a band per planet, since Mars's error alone swings from 0° to 36°. As planned: JPL's
  geocentric longitudes in both windows from `scripts/fetch-planets.py`; faithful, and
  re-anchored on 1977 May 19.

- **22 — The frame:** done (2026-12-08) ([frame.md](features/frame.md)). The Main Plate between b1 and the back gearing; the four brackets riveted
  to it holding down b1's rim and the five strip spacers b1 slides on, and the horseshoe spacer
  under d2 (F2021-SI §5.5.2, Fig. S16); each back arbor in a bearing in the Main Plate (f's in
  the Back Plate), holes where arbors pass through; the fixed tube fixed to the Main Plate (F2021-SI p.49); its own View → Plates
  checkbox. Moves every depth on the back (`BackLayout.layerMiddles`), so it comes first.
  Agreed with the proposal (owner, 2026-12-08): no metal pillars join the plates, as no source
  shows any; the wooden case held them (IAM2016 §1.1, §2), so their holders are step 23's.
  Found while building: the plate stands behind layer 2, not right behind b1 (F2008-SI Fig. 14,
  F2021-SI Fig. S16f), and f's arbor is held by the back plate, as d2 turns in front of it.
- **23 — The case and its covers,** and with them what holds the Main, Back, Dial and Parapegma
  Plates (owner, 2026-12-08). Split in two with the proposal (owner, 2026-12-08):
  - **23a — The case:** the simple box of the 2021 model, the front and back faces the plates'
    size [IAM2016 §1.5 (9)], in a wooden frame about 4 mm thick [J2017 ch.3]. The back plate in
    a rebate; the Main Plate on wooden battens fixed to the sides [W2006 p.324–325]; the
    Parapegma Plates riveted to the frame [IAM2016 §3.9]; the Dial Plate held by four sliding
    catches, a thumb button in front and a bolt into a bearing on a Parapegma Plate's back
    [IAM2016 §3.2, §3.9]; a hole in the right wall for the crank's axle. Shown by default, one
    more item under View → Plates (owner, 2026-12-08); the case gaps in `--connections` filled.
  - **23b — The covers:** done (2026-12-08) ([case.md](features/case.md)). Agreed with the
    proposal (owner, 2026-12-08): hidden by default, one View → Plates item each; the Back Cover
    in the case's back, the walls running on behind the back plate to hold it, on sliding catches
    (Fragment F), not hinges; the whole-face front cover not offered, parked in `docs/ideas.md`
    for step 26 (not wanted, step 26b).
- **24 — Batch-end checks and v0.4:** done (2026-12-09); the findings are under "Batch-end checks" above.

### Batch 5 (v0.5) — Inscriptions

Batch re-read with the owner (2026-12-09): the Games names, the Exeligmos numbers and the Back
Plate Inscription join step 25, which is split in two; step 26 is expected to split when it is
proposed; the evidence view's catches bug (`docs/bugs.md`) is folded into step 27; step 27 split
into 27a (back inscriptions placed from the figures), 27b (front) and 27c (lettering and
evidence) (owner, 2026-12-09), 27c into 27c–f, and 27e into 27e–h (owner, 2026-12-10); the batch then split, steps 28a–e becoming Batch 5b (v1.0),
with 27i its batch-end checks (owner, 2026-12-10).

- **25 — Back inscriptions,** in two sub-steps (owner, 2026-12-09):
  - **25a — The dials' inscriptions:** done (2026-12-09) ([back-dials-3d.md](features/back-dials-3d.md)).
    Found while building: the dial splits a name over two or three lines rather than abbreviating
    it, so the names are split as it does, and squeezed along the line where a cell is narrow.
  - **25b — The Back Plate Inscription:** done (2026-12-09) ([back-plate-inscription.md](features/back-plate-inscription.md)). The index letters' eclipse descriptions beside the
    Saros spiral, each surviving line in its place from IAM2016's readings. Split from the Back
    Cover Inscription, and IAM2016's edition kept over IJ2019's (owner, 2026-12-09): IJ2019 reads
    a barred Ω in an index row, a lunar-only glyph in F2014's scheme that the dial draws.
  - **25c — The Back Cover Inscription:** done (2026-12-09) ([back-cover-inscription.md](features/back-cover-inscription.md)).
- **26 — Front inscriptions,** in three sub-steps (owner, 2026-12-09):
  - **26a — The Parapegma:** done (2026-12-09) ([parapegma.md](features/parapegma.md)).
  - **26b — The Front Cover Inscription:** done (2026-12-09) ([front-cover-inscription.md](features/front-cover-inscription.md)).
    NYU's archive listed in `ASSETS.md` and `scripts/relight-ptm.swift` added first (owner,
    2026-12-09). Found while building: the PTMs show Fragment G's lines too faintly to tell them
    apart, so the lines were measured on IAM2016 Fig. 6.1; the whole-face cover is not wanted.
  - **26c — The display rings' markings:** done (2026-12-09) ([ring-markings.md](features/ring-markings.md)).
    The index letters on the rings only, not at the cover's lost line starts (owner, 2026-12-09).
    Found while building: F2021 Fig. 8 prints the whole letter scheme; the dome is lower than
    Fig. 7's to fit under the Front Cover.
- **27 — The inscriptions placed from the published figures, then lettering and evidence,** in
  three sub-steps (owner, 2026-12-09: split into 27a–c; measured on the papers' figures and
  drawings only, not NYU's PTMs, photographs or models: the editors' CT composites are better
  evidence, and the readings stay theirs):
  - **27a — The back inscriptions placed from the figures:** done (2026-12-09)
    ([back-plate-inscription.md](features/back-plate-inscription.md)). Found while building:
    IJ2019 Fig. 1 is to scale with the dial, but its lines on Fragment A are 2.3–2.7 mm apart
    against the edition's 3.0 (the edition's kept, owner, 2026-12-09); IAM2016 Fig. 4.4 is too
    coarse to measure; no published figure fixes the Back Cover text's height, so its rule stays
    ([back-cover-inscription.md](features/back-cover-inscription.md)).
  - **27b — The front inscriptions placed from the figures:** done (2026-12-09)
    ([parapegma.md](features/parapegma.md)). Found while building: Figs. 3.7, 3.8 and 3.11 show
    none of the plates' outer edges, so the columns were placed from Fig. 3.1 (the whole face, the columns as
    boxes) and Fig. 3.10 (the fragments' outlines in place); the boxes are schematic, and
    Fragment C laid in place puts col. ii's start at 4.4 mm, not 2.1 (owner, 2026-12-09: follow
    the drawing, checked against the fragments). Fig. 3.2 is too coarse to show the index letters,
    which stay as chosen. F2021 Fig. 1b confirms step 26b's Front Cover offsets on Fragment G but
    joins Fragment 29 about 4 mm further right; IAM2016's kept (owner, 2026-12-09)
    ([front-cover-inscription.md](features/front-cover-inscription.md)).
  - Split again into 27c–f (owner, 2026-12-10): the letters' look first, so every reference
    picture changes once and the later sub-steps build on the final letters.
  - **27c — The engraved letters' look:** done (2026-12-10) ([lettering.md](features/lettering.md)).
    Found while building: Aegean's Φ stands 7% above and below the capitals, so a bar over it
    rises (owner, 2026-12-10); IAM2016 §2.4 also describes the 6 and both thetas, drawn in this
    step too (owner, 2026-12-10). As planned (owner, 2026-12-09):
    - **The Aegean font** (George Douros; in `reference/aegean-font/`, whose note says "Public
      Domain") for every engraved Greek letter, on the dials and in all the inscriptions, in
      place of Helvetica: bundled with Geometry, credited in `ASSETS.md` (owner's OK for the
      outside font given 2026-12-09). It has the capitals, Ϲ, Ϛ and ω; bars stay drawn by
      `LetteringShape`. The `--layout` SVG drawings keep Helvetica (owner, 2026-12-10). Every
      reference picture changes and is re-approved with the owner.
    - **The "2" symbol drawn as a hooked alpha**, the numeral 1000 [IAM2016 §4.4 vi, comment to
      line 29; IJ2019 pp. 487–488], in the Back Plate Inscription's line 29 and on the Saros
      dial's cell 213, not as the digit. Freeth 2014's "3" and "4" stay digits: their shapes are
      unknown.
  - **27d — IJ2019's readings:** done (2026-12-10) ([back-plate-inscription.md](features/back-plate-inscription.md)).
    The ordinary text lines brought to IJ2019's readings (owner, 2026-12-09); the index rows
    (lines 4, 9, 18, 29, 36) stay IAM2016's and IJ2019's new line 20 isn't added, as they name the
    dial's glyphs (`docs/ideas.md`). Found while building: the edition itself is printed as a
    picture on pp. 476–477 (the apparatus on pp. 477–483); line 4 is an index row too, unchanged
    as both read only its Ω; IJ2019 corrects the engraver in lines 10 and 15, where the plate's
    letters are drawn; line 0's restoration is left for step 27e (owner, 2026-12-10).
  - Split again into 27e–h (owner, 2026-12-10): the long inscriptions' restorations first, as
    their data is in hand; the dials' markings need research into which survive.
  - **27e — The evidence view for the inscriptions:** done (2026-12-10)
    ([evidence-view.md](features/evidence-view.md)). The four long inscriptions' restored
    letters drawn in their places with the tint on only (owner, 2026-12-10: the plain look
    unchanged), the Back Plate Inscription's lost line 0 with IJ2019's restoration, ἀπ' Ἀπηλιώτου
    περιίσταν- (step 27d), at the block's 3.0 mm spacing (owner, 2026-12-10), the hypothetical
    markings tinted, and the catches' classes fixed (`docs/bugs.md`). The Front Cover's lines
    whose restored endings would pass the cover's margin are narrowed to fit, by 3 to 8%: kept,
    as the narrowing doesn't show (owner, 2026-12-10).
  - **27f — The evidence view for the dials' markings:** done (2026-12-10)
    ([evidence-view.md](features/evidence-view.md)). Each marking classed by what survives, letter
    by letter from IAM2016 §3.4 and §4.4 rather than J2020 Table 3's cells, and the front's
    stretches from CE2019's X-ray figures (owner, 2026-12-10: the plain look keeps the dials
    complete). Found while building: no source lists the spirals' surviving cells, so their grooves
    stay whole; Fragment C keeps 81 holes, placed from hole 3 under day mark 3 [CE2019; ECT2010].
  - **27g — Every inscription re-set as a whole** (owner, 2026-12-10): each inscription laid out
    from its surviving and restored letters together, so every line fits its plate with even
    spacing. Found in step 27e: the Back Plate's line 0 stands 5.8 mm above IJ2019 Fig. 1's room
    for it. Front Cover lines 7, 9, 13 and 29 were narrowed in 27e to fit their restored endings,
    which doesn't show; not an issue for this step (owner, 2026-12-10). To
    settle in its proposal: how far surviving letters may move from the places measured on the
    papers' figures (steps 27a, 27b, 26b), and whether, where a text doesn't fit, a plate's size
    is what should change. Before 27h, so the letters' places change once.
  - **27h — Greek capitals or English, as a setting.** To settle in its proposal: English names
    for the dials' words; for the long inscriptions a letter-for-letter Latin transliteration
    is suggested, since the editions' translations are copyrighted.
- **27i — Batch-end checks and v0.5:** a docs audit and a fresh-eyes review of the inscriptions.

### Batch 5b (v1.0) — Ready for release

Split from Batch 5 (owner, 2026-12-10): what's left before strangers use it, after the
inscriptions are finished: clearer views, honest exports, no half-built setting, the case's
known faults fixed, then the checks and the first public release.

- **28a — The views reworked** (owner, 2026-12-10), after 27h so it groups every view and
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
- **28b — Credit and disclosure on exports** (owner, 2026-12-09; moved from the Film batch's
  step 35, owner, 2026-12-10: the Bronze look of 28a shows hypothetical parts unmarked, so a
  v1.0 export needs the credit): a credit line under the date
  caption on `--render` stills and `--video` frames, up to three short lines, all generated from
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
  credit by default and drops it with `--credit off`.
- **28c — Carman & Di Cocco's moon-phase gears drawn** (moved from the Film batch's step 34,
  owner, 2026-12-10: their setting exists, so v1.0 shouldn't ship it with no gears drawn). With
  them in the Moon's train, check
  that `--train moon --moon-phase carman-di-cocco` is titled "(hypothetical)" again: today the
  train ends at the sphere with "nothing drawn turns it" and no hypothetical gear (step 21's
  outside review, parked here).
- **28d — The case in the exploded view** (owner, 2026-12-10: the two case bugs in `docs/bugs.md`,
  from step 24's review): how the case comes apart, decided in the proposal, so the Main Plate no
  longer passes through its battens nor the Back Cover's bolts through the walls, and the test that
  no part passes another extended to the case's parts; and every turning part checked against the
  case's walls, ledge and battens over `CoverClearanceTests`' dates and options.
- **28e — Batch-end checks and v1.0:** a full docs audit, a fresh-eyes review, and the downloaded
  app checked on a Mac that never built it; tag `v1.0`, the first public release. Two rules for
  the web version first (owner, 2026-12-10), with the architecture table's change in `CLAUDE.md`:
  - `ArchitectureTests` fails when Mechanism, ModernSky or Geometry uses an Apple-only framework
    (Foundation is fine). Today's uses are named exceptions, so the test passes: Core Text and
    Core Graphics in `LetteringShape` and `DrawnLetter`, and `simd` in seven Geometry files.
    Step W2 empties the list.
  - A `CLAUDE.md` rule for the Renderer: only Metal features WebGPU also has (no tile shaders or
    imageblocks, memoryless targets, programmable blending, mesh shaders, MetalFX or MPS).

### Batch W (v1.1) — The web version

Decided (owner, 2026-12-10): a web version of the same mechanism, in this repo (a `Web/` folder
and a small Swift module exposing Mechanism and Geometry to JavaScript), not a branch or a second
repo. The Mac app stays the main product and stays dependency-free, C libraries included; the web
side uses no JavaScript libraries either. Its steps are W1, W2, … so no other step is renumbered.
The first release is a viewer; the batch ends with the web version doing everything the Mac app
does except video, before Real light starts. From then on a step is done when it works in both,
and every merge builds and tests both. A Linux-only GitHub Actions check builds the web side on
every push and publishes it to GitHub Pages on each merge to `main`; the Mac side keeps no CI.
Outlines; the batch's proposal settles the details.

- **W1 — Toolchain test:** the open-source Swift toolchain through swiftly with the Swift SDK for
  WebAssembly (with Foundation, not Embedded Swift), versions matching Xcode's Swift and pinned in
  `docs/howto.md`. Mechanism built to WebAssembly, `--readout`'s readings shown in a browser and
  compared with the Mac app's. The download's size measured. If it fails, stop and report: the
  rest of the batch depends on it.
- **W2 — Portable Geometry:** our own TrueType reader in Geometry for the bundled Aegean font
  (cmap, loca/glyf with composite glyphs, hmtx, head, OS/2 cap height), replacing Core Text and
  Core Graphics; the fallback-font rescaling in `LetteringShape` removed (Aegean has every
  letter). Small helpers on the standard library's SIMD types in place of Apple's `simd`. Every
  reference picture with letters re-approved with the owner. Step 28e's exception list emptied.
- **W3 — The core in the browser:** an exports file (`@_expose(wasm)`) passing meshes and readings
  as plain number arrays, and our own small WASI shim in JavaScript (no JavaScriptKit).
- **W4 — The renderer in WebGPU:** our Metal renderer ported by hand to WGSL (not Three.js), so
  both look the same: checked against the Mac reference pictures within a stated tolerance, as
  two GPUs never match pixel for pixel. Our own mipmap pass, the studio image at 16-bit float,
  4× multisampling; a clear message where the browser has no WebGPU (no WebGL fallback).
- **W5 — The viewer, published:** the mechanism with the date field, the crank, Front, Back and
  Side, orbit, zoom and pan, in HTML matching the Mac app's bar. The Linux CI and GitHub Pages
  publishing set up, and `CLAUDE.md`'s "No CI" rule rewritten to match.
- **W6 onward — Catching up:** the Settings panel, the views (plates, evidence, one train,
  exploded, cutaway, labels) and the rest of the commands, split into steps when proposed. Video
  stays Mac-only (`docs/ideas.md`).
- **Last — Batch-end checks and v1.1:** the two tracks written into `CLAUDE.md`'s project
  sections and `docs/howto.md` (not into `/next-step`, which comes from the template).

### Batch E (v1.2) — Explained

Moved up from the last batch to follow the web version, so the public site explains its dials
from early on (owner, 2026-12-10); labelled E1, E2 so no other step is renumbered.

- **E1 — Guide mode:** a spotlight and cards (owner, 2026-12-08, replacing "each dial region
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
- **E2 — Gear-train schematic:** every train from b1 to each output as a flat diagram, from the
  same tooth counts as the model, in a panel and as an SVG from the command line. Builds on step
  18's single-train layout and step 17's text rather than doing them again.
- **E3 — Batch-end checks and v1.2.**

### Batch 6 (v1.3) — Real light

Without ray tracing, so the Mac and web versions light the same (owner, 2026-12-10): WebGPU has
no hardware ray tracing, and Lepine's ray tracer moved to "Not scheduled" as a possible Mac-only
extra. Materials stay the renderer's color, metallic and roughness values, which both renderers
share. Each step built on both versions.

- **29a — Materials research:** what the parts were made of and how, added to
  `docs/research.md` with source tags: the alloy (to check: Price 1974, a simple tin bronze,
  cold-worked; Voulgaris et al. 2018, three alloys of copper, tin and lead, and which parts of
  Fragment A differ), how plates and teeth were worked, the case's wood. The papers named here
  come from a planning chat and are checked before anything relies on them.
- **29b — Lighting:** ambient occlusion with specular occlusion; a key light found from the
  studio image, with a soft shadow map (then `darkBronze`, which exists only because nothing
  casts shadows, reconsidered); a reflection capture from the mechanism's center, so bronze
  reflects bronze; many shifted frames combined for `--render` and video.
- **29c — Materials:** the bronze's color from published optical constants for 29a's alloy, not
  chosen by eye; finishes drawn by the shaders from how each part was made (plates hammered then
  scraped, teeth filed, oiled wood grain, lapis's gold veins, turquoise's matrix), in coordinates
  that turn with the part; no lathe marks, as the evidence is cold-worked sheet and hand-cut
  teeth; small per-part variation seeded from the part's name, stable for tests. No image files.
- **30 — Age as a setting:** new (the default) and used: slight darkening in recesses and wear on
  edges, as a working instrument would have. Not "as found" (owner, 2026-12-06, confirmed
  2026-12-10: `docs/ideas.md`, "Not wanted").
- **31 — The fragments' scans in place,** last so they are fitted to the final model and lit as
  it is.
- **32 — Batch-end checks and v1.3.**

### Batch 7 (v1.4) — Film

Video files are Mac only: the web version gets none unless asked (owner, 2026-12-10;
`docs/ideas.md`). The timeline and the guided tour run in both versions. The guided tour moved
here from the Explained batch, as it is built on step 33 (owner, 2026-12-10).

- **33 — A keyframed camera and date timeline** for videos.
- **44 — The guided tour:** on step 33's timeline, the camera moving to each of step E1's
  spotlit dials and the date run to show it working, also written as a movie (owner,
  2026-12-08).
- **36 — Batch-end checks and v1.4.**

### Batch 8 (v1.5) — The real sky

- **37 — True-sky overlay** (owner, 2026-12-10: wanted): ghost markers for where the Sun, Moon and
  planets really were, beside the machine's pointers, labelled modern. From `ModernSky`'s formulas
  (Standish's planets, good to under 0.3° over 3000 BC to AD 3000 [S1992]) plus the Sun's and
  Moon's main periodic terms [M1998 ch.25, ch.47], not VSOP87 or ELP: the machine's errors are
  whole degrees. On both versions.
- **38 — Eclipse glyph times by the ZigZag Model.**
- **39 — Modern aids for the viewer's location;** needs 37 (visibility) and 38 (glyph hours).
- **40 — The uneven zodiac as a setting.**
- **41 — Batch-end checks and v1.5.**

### Not scheduled

- Ray tracing from Lepine, as a Mac-only extra (owner, 2026-12-10: moved from step 29, since
  WebGPU has none): bronze reflecting bronze, the stones' sparkle; it would honor the cutaway
  defined in step 19b.
- The education piece: writing, not the app.
- Switchable reconstructions: blocked by data.
