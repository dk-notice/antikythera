# The front dial in 3D

## What it does

Draws the front dial as the 2021 model has it, moving with the date:

- **The Dial Plate:** a round cutout for the ring display, with the zodiac engraved around it
  (360 degree marks, a divider at each sign, the twelve sign names, in Greek capitals or English, [english-lettering.md](english-lettering.md)).
- **The calendar ring:** lies in a sink round the zodiac, engraved with the Egyptian year (365
  day marks, the twelve months' names, five added days). A peg under it sits in one of 365 holes
  drilled through the sink's floor. The ring steps back one hole every fourth year, or stays put
  until `step-ring` in manual. With `--calendar-ring 354`, the ring has 354 marks and holes and a
  lunar-day pointer reads it ([lunar-ring.md](lunar-ring.md)).
- **The Moon phase cylinder** of Fragment C over the display's middle, carrying the phase sphere
  and the Moon pointer ([moon-cylinder.md](moon-cylinder.md)), and **the Earth's dome** on it
  [F2021 Fig. 7], with its own plates entry, `dome` ([ring-markings.md](ring-markings.md)).
- **The ring display** [F2021 Fig. 7]:
  - the narrow Date ring with its short Date pointer (the mean Sun), reaching over the zodiac to
    the calendar;
  - the true Sun's ring with its "little golden sphere" in a ring of rays and its pointer
    (hypothetical: the ring pale bronze, the pointer gray, the sphere and rays gold);
  - the Moon pointer, on the cylinder's rim, and at the cylinder's edge a phase sphere 6 mm
    across, half silver and half dark, that turns on a rod along the pointer's radius to show
    the phase (or, as a setting, in a hole there, on an arbor behind the disc);
  - the five planets' rings with their stones, and the optional Dragon Hand with the eclipse-limit
    triangles on the Sun's ring ([planets.md](planets.md));
  - the Age of the Moon scale on the Sun's ring and the planets' synodic marks and index letters
    ([ring-markings.md](ring-markings.md));
  - open rings, their faces flush, each held from behind by arms on its own output tube ("nested
    tubes with arms supporting the rings" [F2021], Fig. 6f), and each part that rests on a ring
    held by it (step 28; four arms as [F2021 Fig. 5c, d] draw them, their sizes ours).

![The front dial at the epoch](front-dial.png)

*205 BC May 12, 13:21 UT, the epoch: full moon. The Moon pointer stands in Skorpios with the
sphere's silver half to the front, opposite the golden sphere at 47° (Tauros 17°). The Date pointer's
tip, just past the Sun's, is on Pharmouthi 2. The planets' stones: Mercury's turquoise beyond
the golden sphere, Venus, Mars, Jupiter and Saturn bunched past the Sun; their small opposition
stones on the far side. A flat Moon disc fills the middle, the Earth's dome at its center, the open
rings round it; the narrow bronze Date ring is outermost. (Taken before step 40: the middle is
now the Moon phase cylinder, [moon-cylinder.md](moon-cylinder.md).)*

## How to use it

```
.build/release/Antikythera --render front.png --date -204-05-12T13:21 --view front
.build/release/Antikythera --render front.png --date -194-09-01 --view front --leap-step manual --last-leap-step -204-05-12
.build/release/Antikythera --render front.png --date -204-06-03T06:00 --view front --moon-phase carman-di-cocco
```

The second shows the calendar ring two days behind, as it stands before two missed leap steps
are made. Leaving `front` out of `--plates` hides the Dial Plate and the calendar ring in its sink;
leaving `display` out hides the ring display's rings and everything resting on them (the stones,
the eclipse-limit triangles, the Date and Sun pointers on their posts, the golden sphere and its rays), to
show the gearing; leaving `dome` out hides the dome, to show q1 in the cylinder's disc.
The parts on the central arbor and tubes stay: the Moon phase cylinder with its pointer and phase
sphere, the lunar-day pointer and the Dragon Hand, and q1, with b0 or, as a setting, Carman & Di Cocco's three gears. In a running window, `date`, `leap-step`, `step-ring`,
`moon-phase` and `plates` change what is drawn ([sun-and-calendar.md](sun-and-calendar.md),
[moon.md](moon.md)).

## How it works

**What turns, and by how much** (`FrontDials`): each part takes its angle from the code that
works it out, placed on the dial through the zodiac's place (`FrontLayout.direction(ofLongitude:)`):

| Part | Angle from |
|---|---|
| Date ring and pointer | `MainDrive.datePointerDirection` (the mean Sun), plus the re-anchor's whole holes when re-anchored |
| True Sun's ring, pointer and golden sphere | `Sun.longitude` |
| Moon pointer | `Moon.longitude` |
| Phase sphere, about the Moon pointer | `Moon.phase`: dark half to the front at 0 (new), silver at 180 (full) |
| Calendar ring | `CalendarRing.start` day marks, 365 to the turn (354 ring: `LunarRing.start`, and the lunar-day pointer `LunarRing.pointer`) |
| Planet rings and stones, Dragon Hand | `Planet`, `DragonHand` ([planets.md](planets.md)) |

The phase sphere turns about the pointer's own line. As the Moon waxes, its silver half comes
round from the side towards the Sun, anticlockwise of the Moon; as it wanes, from the clockwise
side.

**The scales** (`FrontDialLayout`). Short strokes are 3 mm (2.9 on the ring, less its play), names 1.8 mm high [IAM2016 §3 (2)].
Both scales' strokes start from the scale's inner edge, with an engraved circle along their
outer ends, where IAM2016 §3 n.7 reports a groove along the strokes' "exterior ends" on both
scales: the zodiac's run 66.54 to 69.54 mm, out from the cutout, and the calendar's out from the
boundary between the scales (73.65 mm). The Date pointer reaches over both. The names lie outside
the strokes, as Fragment C shows them; on the zodiac, outside the index letters too, which
IAM2016 §3.1 puts "outside" the strokes.

- **Zodiac:** sign dividers run right across the scale. The names are Greek capitals by default, English with `--lettering english` or the Lettering
  setting ([english-lettering.md](english-lettering.md)); Χηλαί for
  Libra; Παρθένος, Χηλαί, Σκορπίος and Τοξότης survive [IAM2016 §3]. The Parapegma's 13 surviving
  index letters stand just outside the strokes, each in its degree, and the names outside them
  (`FrontDialLayout.signBand`), so Libra's Β, Γ, Δ, mid-sign, miss ΧΗΛΑΙ
  ([parapegma.md](parapegma.md)).
- **Calendar ring:** month dividers run across the ring. The months, Greek or English likewise, are Θωθ to Μεσορη, with Παχών,
  Παῦνι and Ἐπείφ surviving [IAM2016 §3]. The five added days' sector carries no name: none
  survives, and "epagomenai" wouldn't fit its 7 mm.
- **Reading direction:** all names read clockwise with their tops facing out, as the back dials'
  inscriptions do [IAM2016 p.174]. So those on the lower half are upside down to a reader below.
- **Lettering:** each line is bent round the dial's center (`Lettering(text:around:radius:clockwiseFromTwelve:height:)`; `FrontDialLayout.signLettering` and `monthLettering` take a `LetteringLanguage`)
  and read from the front.

**The holes and the peg.** The sink is half the plate deep, its floor drilled with 365 holes
0.75 mm across [IAM2016 §3 (2)] on the circle of holes (76.19 mm). The holes lie where the ring's
peg can stand: at the ring's setting before any step plus whole day marks, so the peg is always
in one. The peg is under Thoth 1's start. The ring is hidden over the holes, so they show only
from behind with the gearing hidden.

**The cutout and the ring display.** The Dial Plate's cutout is "approximately 132 mm" across
[IAM2016 §3 (2)], taken as the zodiac's inner edge: a 66.54 mm radius, 133.1 mm across. The 2021 display fills it with rings
nested inside one another, inside out Moon, Mercury, Venus, true Sun, Mars, Jupiter, Saturn, Date
[F2021 Fig. 7].

- **Open rings on arms** (step 28): F2021 describes "nested tubes with arms supporting the
  rings" (abstract) and F2021-SI "annular rings" (§6.4.1); Fig. 6f draws them open, arms behind.
  Each ring is 0.3 mm thick, their faces flush, with a 0.2 mm gap between neighbours
  (`FrontDial.ringEdges`). Each hangs on four arms 1.5 mm wide, as [F2021 Fig. 5c, d] draw Venus's and Mercury's (step 42; three until then), from a hub on the end of its own
  tube (`FrontDial.hub`, its hole 0.1 mm clear of the tube passing through). A ring's arms pass
  behind every ring inside it, so they lie at staggered depths: Mercury's, the innermost, in its
  own layer, as thick as the ring and ending at its inside edge; each further ring's a layer
  deeper, 0.2 mm thick with 0.1 mm between layers, ending under its ring's middle in a post up to
  the ring, the Date ring's six layers down (`RingShape.held`). The deepest arms must clear the
  sub-plate just behind the Dial Plate (`CircularPlateLayout.subPlateSpan`) by 0.1 mm, so the faces
  stand 0.2 mm proud of the plate (`FrontDial.ringsProud`). The Date ring is bronze, the others
  pale bronze; each planet's stone (1 mm high) sits on its ring.
- **The Moon phase cylinder** (step 40; a flat disc from step 28): Fig. 7 fills the middle with
  a drum carrying the dome, the Moon pointer coming off it; in Fig. 6f the "Moon position and
  phase mechanism" is that drum. It is drawn at Fragment C's size, 60 mm across, above the
  rings, and Mercury's ring reaches in to it ([moon-cylinder.md](moon-cylinder.md)). The
  central pointers below it (the lunar-day pointer, the Dragon Hand) pass under its rim; the
  Date and Sun pointers start outside it.
- **Above the stones:** a gap clear of the stones, all at one depth on the flush rings, the
  Date pointer, held by a post on the Date ring at its inner end; then the Sun's pointer with the
  golden sphere (5 mm) on it, held by a post under the sphere on the Sun's ring ("the
  true Sun ring has a little golden sphere with pointer" [F2021 Fig. 7]). The pointer starts
  35 mm out, inside the sphere, and round the sphere lie the Sun's rays, a flat gold star of
  16 points in the pointer's layer, 6 mm across at their roots and 10 mm at their tips
  (step 42: "The Sun's rays" under Decisions). Above the sphere, the
  parts that turn on the central axis and so must pass over the Sun's post: with the 354 ring
  the lunar-day pointer, with the Dragon Hand the hand, then the Moon phase cylinder with the
  Moon pointer on its rim and the phase sphere at its edge, 25.2 mm out. The sphere is centered
  on its arbor: by default the rod 2.85 mm above the disc's face, so the sphere stands on the
  face, with q1 across the rod, mostly above the disc; with the arbor behind the disc
  (`--moon-cylinder wright`) it lies half sunk in the disc's inside face, so half the sphere
  shows above the disc through its hole and half of q1 is below. b0 lies below the disc,
  inside the rim, in both (step 16a; step 40; step 41: [moon-cylinder.md](moon-cylinder.md)). The Moon's parts stand so the lowest, the rim, is a gap
  above the golden sphere. Each optional pointer lifts them until the rim clears it by a gap, so
  without them the stack is unchanged.
- **Colors:** the hypothetical pointers that lie over the pale rings (the Sun's, the lunar-day
  pointer, the Dragon Hand) are a darker gray (`darkPaleBronze`), as the back pointers are dark
  bronze against bronze; the window's label says the pale and gray parts are hypothetical or inferred.
- **The center:** the nested output tubes, out to the Date tube's 8.8 mm [F2021-SI §3.4], all hollow, each
  ending in its ring's hub ([circular-plate.md](circular-plate.md)), and the central arbor, 4.2 mm across, comes through them as one shaft from b3 behind the Main Plate to the Moon phase cylinder ([back-gearing-3d.md](back-gearing-3d.md)); the mean Sun's
  tube runs up through the Dragon Hand's disc (36 mm across, on the end of the nodes' tube) on to b0
  inside the Moon phase cylinder, the arbor through a hole in b0 (step 19b) to its squared end in the cylinder's disc, and b0 turns the crown gear q1 in a hole in the
  disc, and q1 the phase sphere's arbor (b0 only with the 2021 phase gearing: Carman & Di Cocco's draws its own three gears and
  turns q1 round; q1 and the axle always) ([front-gearing.md](front-gearing.md)).

## Files

- `Sources/Mechanism/FrontDialLayout.swift` (the scales, names, holes, peg, pointer and sphere
  sizes), `FrontDials.swift` (each part's angle at a moment), `GlyphMarks.swift` (`Lettering`,
  curved and read from the front), `FrontLayout.swift` (`dialPlateHole`)
- `Sources/Geometry/FrontScalesShape.swift`, `RingShape.swift` (rings, the display's rings on
  their arms, the drilled sink floor), `SphereShape.swift`, `PointerShape.swift` (`frontMesh`),
  `MoonCylinderShape.swift`, `LetteringShape.swift` (curved lines);
  the planets' and Dragon Hand's: [planets.md](planets.md)
- `Sources/AntikytheraApp/FrontDial.swift` (the parts placed for a moment, their depths),
  `MechanismScene.swift`, `Plate.swift` (every plate shown by default except the two covers), `LaunchOptions.swift`
- `Sources/Renderer/Material.swift` (`gold`, `silver`, `phaseDark`, `darkPaleBronze`)

## How it was checked

- `FrontDialTests`:
  - the zodiac has a divider at each sign's longitude and a 3 mm stroke at every other degree,
    starting from its inner edge (redefined in step 29: the strokes used to end at the calendar
    scale);
  - the calendar has dividers at days 0, 30, … 360, with Thoth 1 straight up;
  - each name sits in the middle of its sector, inside its scale; Χηλαί and the three surviving
    month names are where they belong;
  - the 365 holes are a day mark apart, and from about 110 years before the epoch to 110 after, the peg
    sits in a hole (in manual, checked at one moment); a leap step moves it back exactly one hole;
  - the Date, Sun and Moon pointers equal the mean Sun, the true Sun and the Moon's longitude, and
    the sphere's turn the phase, with both phase gearings;
  - the Date pointer against the turned ring reads `CalendarRing`'s date, automatic and manual;
  - the pointers reach their scales.
- `FrontDialShapeTests`:
  - the sphere and half sphere are closed and within 2% of a true sphere's volume;
  - the sink floor is a ring less 365 holes, with no material inside any hole;
  - Γ at the top of the dial isn't mirrored and has its top facing out, and a word reads
    clockwise;
  - every name stays inside its scale's strip and fits its sector.
- `FrontDialStackTests`: every layer above the rings (the stones, the Date pointer, the
  Sun's pointer with its sphere, the lunar-day pointer, the Dragon Hand, the Moon phase cylinder with
  everything in it: b0, q1 and the phase sphere) clear of the next by a gap, in all four
  combinations of the optional pointers; none lifted without them. `lunarDayHubRidesOnItsTube`:
  the lunar-day pointer's bore just clear of the tube it rides on, with and without the Dragon Hand;
  b0's and the Dragon Hand's holes clear of what passes through them (the tubes' bores read from the layout) and inside their own tube's
  bore (`b0AndTheDragonHandHaveHolesForWhatPassesThrough`, step 19b).
  `eachRingIsHeldByItsTubeAndClearsTheOnesInside` (step 28; it replaced step 8e's test of the
  whole discs): the faces flush, a gap between neighbours, each tube inside the next one out's,
  each hub on its own tube and clear of what passes through it, each ring's arms behind the rings
  and arms inside it by 0.1 mm, the deepest clear of the sub-plate, and the Date pointer's riser
  wholly on the Date ring. `moonReachCoversEveryPartBelowTheAxle`: the rim is the lowest of the
  Moon's parts, and Mercury's ring starts just outside the cylinder.
  `spacerRunsAHairAboveThePartBelow`: the cylinder's spacer.
  `sunPostStandsWhereNothingElseReaches`: the rings inside the Sun's, every stone and the
  Date pointer clear of the post's radius, the central pointers above the golden sphere.
- `FrontDialTests/pointersReachTheirScales`, `dragonHandReachesTheZodiac`,
  `sunRaysStandRoundTheSphere` and `FrontDialShapeTests/sunRaysAreAClosedStar`: the Moon
  pointer and the Dragon Hand 68.7 mm out, on the zodiac's degree strokes; the rays round the
  sphere, a closed star of 16 points.
  `FrontDialStackTests/sunRaysLieInTheSunsLayerOnFourArmedRings`: the rays a gap above the Date
  pointer and under the sphere's top; behind Venus's ring the mesh lies along four quarter
  directions only.
- `ReferenceImageTests` (its case `front-quarter-year`) and `front-lunar-ring`, the same date with
  the 354 ring ([lunar-ring.md](lunar-ring.md)), re-approved with the planets' rings and stones
  (owner, 2026-12-07); `front-dragon-hand` ([planets.md](planets.md)). All three re-approved
  with step 42's pointers, stones and rays (owner, 2026-12-11).
  The three front cases re-approved with the discs and the Sun's post (owner, 2026-12-07).
  `front-quarter-year` and `front-dragon-hand` re-approved with the phase sphere on its axle,
  where only the Moon pointer changed (owner, 2026-12-08).
  The three front cases re-approved with the Earth's dome and the rings' markings (owner,
  2026-12-09). The three re-approved with the open rings on their arms, the Moon's disc, the
  taller dome and q1 at its measured size (owner, 2026-12-10, step 28).
  The three re-approved with the zodiac turned the right way out, where only the zodiac ring and
  one Parapegma line changed (owner, 2026-12-10, step 29).
  The three re-approved with the Moon phase cylinder, the half-sphere dome and Mercury's wider
  ring (owner, 2026-12-11, step 40). The three re-approved with the rod across the cylinder's
  front (owner, 2026-12-11, step 41).
  `ControlChannelTests/platesCommandShowsAndHidesThePlates` (every plate shown at
  first except the two covers; from the front, hiding the display changes the frame) and `LaunchOptionsTests`
  (`--render` takes `--leap-step` and `--moon-phase`; every plate but the two covers by default).
- Rendered and looked at:
  - the epoch: full moon, silver to the front, the Moon in Skorpios opposite the golden sphere
    at 47°, the Date pointer on Pharmouthi;
  - a new moon (15 days later): dark sphere, Moon pointer about 5° clockwise of the Sun's;
  - first quarter: silver half towards the Sun, with both phase gearings; Carman & Di Cocco's 11°
    more is hard to see on the 6 mm sphere, as F2021-SI §6.2.4 says;
  - an angled view: nothing touches;
  - `plates none` from the front: the gearing shows, the pointers stay (step 6b, before the display
    became a plates entry; now the Date and Sun pointers go with it, the central parts stay);
  - with the Dragon Hand and the 354 ring, at an angle: the hand and the lunar-day pointer pass
    over the Sun's post and golden sphere (one-off, step 8e);
  - the open rings from the front with the dome hidden: the arms and the gearing behind show
    through the middle, as in Fig. 6f; with it shown, the Moon's disc covers them, as in Fig. 7;
    and a side view cut in half: the dome standing over q1 (one-off, step 28);
  - the ring two days behind against set right: it turned back two marks, the zodiac still
    (one-off, step 6b).
- The live window over the control channel: `date`, `camera`, `moon-phase carman-di-cocco 5`,
  `leap-step manual`, `step-ring` and `capture`, each reply and frame as expected (one-off,
  step 6b).

## Not checked

- The scales' layout against Fragment C's images: the strokes' side comes from IAM2016's words
  (the groove at their exterior ends, the index letters outside them); the names' places and
  reading direction were chosen from what the fragment and IAM2016 show, not measured.
- How the dial looks to the eye at the window's normal size: the names are small (1.8 mm).

## Known limits

- **Sizes chosen:** the rings' and arms' thickness and depths, the posts and the spheres'
  places are chosen; F2021 says the rings hang on arms but not how many or how thick (four,
  as its Fig. 5c, d draw them).
- **Sizes that follow a picture.** The stones, the golden sphere, the Sun's rays, the Sun
  pointer's inner end and the Dragon Hand's disc are sized as [F2021 Figs. 6f, 7] draw them,
  by eye: no text gives them, and a render ranks below every written source
  ([research.md](../research.md#the-reference-set-which-source-settles-a-part)). The planets'
  stones are 3.6 mm where the figure has about 3.8, to keep a rim of 0.4 mm on Mercury's band of the figure, 4.4 mm wide.
- **The pointers are flat bars,** 1.6 or 2.0 mm wide and 0.8 mm thick (chosen), where Fig. 7
  draws round rods about 1.5 mm across, the Moon's a silver blade.
- **The Dragon Hand's Tail ends in a fork.** Fig. 7 draws an arrowhead on both ends; the fork
  tells the Tail from the Head (owner, 2026-12-11).
- **The Moon phase cylinder** is Fragment C's 60 mm, where Fig. 7 draws a drum about 69 mm
  across: [moon-cylinder.md](moon-cylinder.md).
- **The lunar-day pointer** (354 ring) rides on the tube passing up through it, but nothing drawn turns it:
  its train isn't drawn ([front-gearing.md](front-gearing.md)).
- **The scales are even,** as in 2021: the uneven zodiac is a parked idea.
- **The 354-day lunar ring** and its pointer: [lunar-ring.md](lunar-ring.md).

## Decisions

- The front plate shown by default, now that it carries the dial (owner, 2026-12-06).
- The sign and month names are engraved in Greek capitals by default (owner, 2026-12-06).
- The Dial Plate's cutout opened to the zodiac's inner edge, 66.54 mm radius [IAM2016 §3 (2)], in place
  of step 3b's 9 mm hole, since the ring display fills it (step 6b).
- Both scales' strokes from the scale's inner edge, the groove along their outer ends, names
  outside them (on the zodiac, outside the index letters): IAM2016 §3 n.7 and §3.1, read by an
  outside review. Until step 29 the zodiac's strokes met the calendar's at the boundary, inside
  out. Names read clockwise, tops out; the added days' sector unnamed (step 6b, step 29).
- The display (the rings on their arms, with everything resting on them) is an entry of its own
  in the plates setting, `display`, shown by default, so hiding the front plate leaves nothing
  floating; not a switch (owner, 2026-12-07).
- Open rings with flush faces, held by arms at staggered depths, replace step 8e's whole discs
  stacked 0.3 mm apart, which were our reading of "turned by"; F2021's abstract and Fig. 6f show
  arms (owner, 2026-12-10, step 28). The arms fit inside the Dial Plate's 2 mm because the
  sub-plate's bar lies just behind it: thicker arms would push the faces further proud.
- The middle is covered, not left open: Fig. 6f's open middle is its exploded view with the drum
  pulled out, and Fig. 7 shows it in place (owner, 2026-12-10, step 28). Since step 40 the cover
  is the Moon phase cylinder at Fragment C's size with Mercury's ring widened to meet it
  ([moon-cylinder.md](moon-cylinder.md)).
- The Date pointer above every ring on a post, the Moon pointer above the golden sphere, so no
  pointer can hit another or a sphere at any date (step 6b); the whole stack raised a stone's
  height to clear the planets' stones (owner, 2026-12-07).
- The Sun's pointer on a post on its ring; the lunar-day pointer and the Dragon Hand moved from
  under it to above the golden sphere, to pass over that post (owner, 2026-12-07).
- **The Moon pointer and the Dragon Hand end 68.7 mm out** (recommended, owner OK'd,
  2026-12-11, step 42), about 2 mm onto the zodiac's 3 mm degree strokes: the length of the
  2012 model's pointers [FJ2012 §2.8], and where [F2021 Fig. 7] draws all three tips (68.3 to
  68.8 mm, by eye). Until then the Moon pointer crossed the zodiac to 73.35 mm, just short of its boundary, and the hand
  ended on the Sun's ring, 49.4 mm, both chosen. FJ2012's width and thickness (2.0 × 1.2 mm)
  were not taken: they are its own model's planetary pointers'. The Sun's pointer keeps its
  reach, to the zodiac's outer boundary.
- **The Sun's rays** (owner, 2026-12-11, step 42): the text names a "ray" apart from the
  pointer [F2021 p.2] and has the Sun "portrayed with a 'ray', as in many mediaeval
  astronomical clocks" [F2021-SI p.9]; Fig. 7 draws a ring of short rays round the sphere. A
  part of its own, "Sun's rays", hypothetical as the sphere; nothing engraved on the Sun's
  ring lies under it (`AgeOfTheMoonScaleTests/scaleStaysInItsPlaceOnTheRing`). Its shape and sizes, the 5 mm
  sphere, the 3.6 and 1.7 mm stones and the 36 mm disc follow the figures and are tagged
  chosen in `FrontDialLayout`.
- Hypothetical pointers over the pale rings drawn darker gray, not pale, since pale on pale
  vanished in the renders (step 7b).
- The phase sphere centered on its arbor, sunk in its hole, not resting on top: an arbor that
  turns the sphere must pass through its center (step 16a). Since step 40 the hole is the
  cylinder's and the arbor lies in the disc's inside face; since step 41 that is the setting
  `--moon-cylinder wright`, and by default the sphere rests on the face, still centered on its
  arbor, the rod across the front.
- The lunar-day pointer's hub rides on the outermost tube passing up through it (the nodes' with
  the Dragon Hand, else the mean Sun's), not on a tube of its own, which would resize every tube
  in the nest; its train stays undrawn (owner, 2026-12-08).
- The front's layers above the rings (stones, Date, Sun with its post, lunar-day, Dragon Hand,
  Moon pointers) come from `FrontDial`'s depths and `FrontDial.lifts`; the Moon's parts hang below
  the cylinder's disc down to `FrontDial.moonReach`, and q1's turn comes from b0's (`FrontDial.q1Spin`,
  `PhaseDeviceTests`); a new layer or size must keep `FrontDialStackTests` passing (each a gap
  clear of the next, each ring held by its own tube, nothing else at the Sun's post's radius; the
  central parts above the golden sphere).
- The front dial's marks, names, holes and sizes are in `FrontDialLayout`, each front part's
  angle in `FrontDials` (from `MainDrive`, `Sun`, `Moon`, `CalendarRing`, `LunarRing`): never a
  rate of its own (`FrontDialTests`). The ring's peg must stay in a hole (`pegAlwaysSitsInAHole`,
  `lunarRingSitsInAHoleAndIsRead`).
