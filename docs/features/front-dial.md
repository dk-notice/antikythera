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
- **The Earth's dome** over the Moon pointer's hub, with its own plates entry, `dome`
  ([ring-markings.md](ring-markings.md)).
- **The ring display** [F2021 Fig. 7]:
  - the narrow Date ring with its short Date pointer (the mean Sun), reaching over the zodiac to
    the calendar;
  - the true Sun's ring with its "little golden sphere" and its pointer (hypothetical: the ring
    pale bronze, the pointer gray);
  - the Moon pointer, carrying a phase sphere 6 mm across, half silver and half dark, that turns
    on an axle along the pointer to show the phase;
  - the five planets' rings with their stones, and the optional Dragon Hand with the eclipse-limit
    triangles on the Sun's ring ([planets.md](planets.md));
  - the Age of the Moon scale on the Sun's ring and the planets' synodic marks and index letters
    ([ring-markings.md](ring-markings.md));
  - each ring a disc fixed to its own output tube, the smaller ones in front, and each part that
    rests on a ring held by it: our interpretation of F2021's description, not a switch (step 8e).

![The front dial at the epoch](front-dial.png)

*205 BC May 12, 13:21 UT, the epoch: full moon. The Moon pointer stands in Skorpios with the
sphere's silver half to the front, opposite the golden sphere at 47° (Tauros 17°). The Date pointer's
tip, just past the Sun's, is on Pharmouthi 2. The planets' stones: Mercury's turquoise beyond
the golden sphere, Venus, Mars, Jupiter and Saturn bunched past the Sun; their small opposition
stones on the far side. The pale disc filling the middle is Mercury's, the frontmost ring, with the Earth's
dome at its center; the narrow bronze Date ring is outermost.*

## How to use it

```
.build/release/Antikythera --render front.png --date -204-05-12T13:21 --view front
.build/release/Antikythera --render front.png --date -194-09-01 --view front --leap-step manual --last-leap-step -204-05-12
.build/release/Antikythera --render front.png --date -204-06-03T06:00 --view front --moon-phase carman-di-cocco
```

The second shows the calendar ring two days behind, as it stands before two missed leap steps
are made. Leaving `front` out of `--plates` hides the Dial Plate and the calendar ring in its sink;
leaving `display` out hides the ring display's discs and everything resting on them (the stones,
the eclipse-limit triangles, the Date and Sun pointers on their posts, the golden sphere), to
show the gearing. The parts on the central arbor and tubes stay: the Moon pointer and phase
sphere, the lunar-day pointer and the Dragon Hand, and, with the 2021 phase gearing, b0 and q1. In a running window, `date`, `leap-step`, `step-ring`,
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
The two scales' strokes meet at the boundary between them (73.65 mm), so the Date pointer reads
both at once, and the names lie on the far side of each scale (chosen, as Fragment C shows them).
An engraved circle runs along the strokes' ends away from the boundary, where IAM2016 §3 n.7
reports a groove.

- **Zodiac:** sign dividers run right across the scale. The names are Greek capitals by default, English with `--lettering english` or the Lettering
  setting ([english-lettering.md](english-lettering.md)); Χηλαί for
  Libra; Παρθένος, Χηλαί, Σκορπίος and Τοξότης survive [IAM2016 §3]. The Parapegma's 13 surviving
  index letters stand between the strokes, each in its degree ([parapegma.md](parapegma.md)).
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

- **Depths:** each ring sits 0.3 mm in front of the one outside it, the Date's flush with the
  plate.
- **Each ring a disc on its tube** (step 8e): F2021-SI says only that each ring is "turned by"
  its output tube, so each is drawn as a whole disc fixed to the end of its own tube, its central
  hole 0.1 mm clear of the tube inside it (`FrontDial.discHole`). The rings further out sit
  deeper and their tubes are the outer, shorter ones, so every tube ends in its own disc, behind
  the discs in front. Mercury's disc, frontmost, fills the middle. The Date disc is bronze, the
  others pale bronze; each planet's stone (1 mm high) sits on its ring.
- **Above the stones:** a gap clear of the highest stone (Mercury's, on the frontmost ring), the
  Date pointer, held by a post on the Date ring at its inner end; then the Sun's pointer with the
  golden sphere (3 mm, chosen) on it, held by a post under the sphere on the Sun's ring ("the
  true Sun ring has a little golden sphere with pointer" [F2021 Fig. 7]). Above the sphere, the
  parts that turn on the central axis and so must pass over the Sun's post: with the 354 ring
  the lunar-day pointer, with the Dragon Hand the hand, then the Moon pointer, carrying the phase
  sphere 20 mm out (chosen). The sphere is centered on its axle, which lies half sunk in the
  pointer's front face, so it sits in a ring in the pointer and reaches 3 mm below the axle; q1
  stands in the hub across the axle, half of it below, and b0 lies below the hub (step 16a). The Moon's parts stand so the lowest, b0, is a gap above the
  golden sphere. Each optional pointer lifts them until b0 clears its hub by a gap, so without
  them the stack is unchanged.
- **Colors:** the hypothetical pointers that lie over the pale rings (the Sun's, the lunar-day
  pointer, the Dragon Hand) are a darker gray (`darkPaleBronze`), as the back pointers are dark
  bronze against bronze; the window's label says the pale and gray parts are hypothetical or inferred.
- **The center:** the nested output tubes, out to the Date tube's 8.8 mm [F2021-SI p.19], each
  ending in its ring's disc ([circular-plate.md](circular-plate.md)), and the Moon's central arbor comes through them; the mean Sun's
  tube runs up through the Dragon Hand's hub (a ring on the end of the nodes' tube) on to b0
  under the Moon pointer, the arbor through a hole in b0 (step 19b), and b0 turns the crown gear q1 in an opening in the
  pointer's hub, and q1 the phase sphere's axle (b0 and q1 only with the 2021 phase gearing, not
  Carman & Di Cocco's; the axle always) ([front-gearing.md](front-gearing.md)).

## Files

- `Sources/Mechanism/FrontDialLayout.swift` (the scales, names, holes, peg, pointer and sphere
  sizes), `FrontDials.swift` (each part's angle at a moment), `GlyphMarks.swift` (`Lettering`,
  curved and read from the front), `FrontLayout.swift` (`dialPlateHole`)
- `Sources/Geometry/FrontScalesShape.swift`, `RingShape.swift` (rings, the drilled sink floor),
  `SphereShape.swift`, `PointerShape.swift` (`frontMesh`), `LetteringShape.swift` (curved lines);
  the planets' and Dragon Hand's: [planets.md](planets.md)
- `Sources/AntikytheraApp/FrontDial.swift` (the parts placed for a moment, their depths),
  `MechanismScene.swift`, `Plate.swift` (every plate shown by default except the two covers), `LaunchOptions.swift`
- `Sources/Renderer/Material.swift` (`gold`, `silver`, `phaseDark`, `darkPaleBronze`)

## How it was checked

- `FrontDialTests`:
  - the zodiac has a divider at each sign's longitude and a 3 mm stroke at every other degree,
    ending at the calendar scale;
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
- `FrontDialStackTests`: every layer above the discs (the highest stone, the Date pointer, the
  Sun's pointer with its sphere, the lunar-day pointer, the Dragon Hand, the Moon pointer with
  everything hanging below it: b0, q1 and the phase sphere) clear of the next by a gap, in all four
  combinations of the optional pointers; none lifted without them. `lunarDayHubRidesOnItsTube`:
  the lunar-day pointer's bore just clear of the tube it rides on, with and without the Dragon Hand;
  b0's and the Dragon Hand's holes clear of what passes through them and inside their own tube's
  bore (`b0AndTheDragonHandHaveHolesForWhatPassesThrough`, step 19b).
  `eachDiscIsHeldByItsTubeAndClearsTheOneInside`: each disc in front of the one outside it, its
  tube inside that one's, its hole inside its own tube and clear of what passes through it;
  planting a hole with no clearance made it fail (one-off, step 8e).
  `sunPostStandsWhereNothingElseReaches`: the discs in front of the Sun's, every stone and the
  Date pointer clear of the post's radius, the central pointers above the golden sphere.
- `ReferenceImageTests` (its case `front-quarter-year`) and `front-lunar-ring`, the same date with
  the 354 ring ([lunar-ring.md](lunar-ring.md)), re-approved with the planets' rings and stones
  (owner, 2026-12-07); `front-dragon-hand` ([planets.md](planets.md)).
  The three front cases re-approved with the discs and the Sun's post (owner, 2026-12-07).
  `front-quarter-year` and `front-dragon-hand` re-approved with the phase sphere on its axle,
  where only the Moon pointer changed (owner, 2026-12-08).
  The three front cases re-approved with the Earth's dome and the rings' markings (owner,
  2026-12-09).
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
  - the ring two days behind against set right: it turned back two marks, the zodiac still
    (one-off, step 6b).
- The live window over the control channel: `date`, `camera`, `moon-phase carman-di-cocco 5`,
  `leap-step manual`, `step-ring` and `capture`, each reply and frame as expected (one-off,
  step 6b).

## Not checked

- The scales' layout against Fragment C's images: which side the strokes are on, the names'
  places and reading direction were chosen from what the fragment and IAM2016 show, not measured.
- How the dial looks to the eye at the window's normal size: the names are small (1.8 mm).

## Known limits

- **Sizes chosen:** the discs' thickness and depths, the posts and the spheres' places are chosen;
  each ring a disc on its tube is our interpretation.
- **The lunar-day pointer** (354 ring) rides on the tube passing up through it, but nothing drawn turns it:
  its train isn't drawn ([front-gearing.md](front-gearing.md)).
- **The scales are even,** as in 2021: the uneven zodiac is a parked idea.
- **The 354-day lunar ring** and its pointer: [lunar-ring.md](lunar-ring.md).

## Decisions

- The front plate shown by default, now that it carries the dial (owner, 2026-12-06).
- The sign and month names are engraved in Greek capitals by default (owner, 2026-12-06).
- The Dial Plate's cutout opened to the zodiac's inner edge, 66.54 mm radius [IAM2016 §3 (2)], in place
  of step 3b's 9 mm hole, since the ring display fills it (step 6b).
- The two scales' strokes meet at their boundary, names on the far side; names read clockwise,
  tops out; the added days' sector unnamed (step 6b).
- The display (each ring a disc on its tube, with everything resting on them) is an entry of its
  own in the plates setting, `display`, shown by default, so hiding the front plate leaves
  nothing floating; always drawn and marked as our interpretation, not a switch (owner,
  2026-12-07).
- The Date pointer above every disc on a post, the Moon pointer above the golden sphere, so no
  pointer can hit another or a sphere at any date (step 6b); the whole stack raised a stone's
  height to clear the planets' stones (owner, 2026-12-07).
- The Sun's pointer on a post on its ring; the lunar-day pointer and the Dragon Hand moved from
  under it to above the golden sphere, to pass over that post (owner, 2026-12-07).
- Hypothetical pointers over the pale rings drawn darker gray, not pale, since pale on pale
  vanished in the renders (step 7b).
- The phase sphere centered on its axle, sunk in a ring in the Moon pointer, not resting on top:
  an axle that turns the sphere must pass through its center. The axle lies half sunk in the
  pointer's front face, so it shows; the Moon's parts stand about 2.5 mm higher than before to
  keep b0, the lowest, clear of the golden sphere (step 16a).
- The lunar-day pointer's hub rides on the outermost tube passing up through it (the nodes' with
  the Dragon Hand, else the mean Sun's), not on a tube of its own, which would resize every tube
  in the nest; its train stays undrawn (owner, 2026-12-08).
- The front's layers above the discs (stones, Date, Sun with its post, lunar-day, Dragon Hand,
  Moon pointers) come from `FrontDial`'s depths and `FrontDial.lifts`; the Moon's parts hang below
  its pointer down to `FrontDial.moonReach`, and q1's turn comes from b0's (`FrontDial.q1Spin`,
  `PhaseDeviceTests`); a new layer or size must keep `FrontDialStackTests` passing (each a gap
  clear of the next, each disc held by its own tube, nothing else at the Sun's post's radius; the
  central parts above the golden sphere).
- The front dial's marks, names, holes and sizes are in `FrontDialLayout`, each front part's
  angle in `FrontDials` (from `MainDrive`, `Sun`, `Moon`, `CalendarRing`, `LunarRing`): never a
  rate of its own (`FrontDialTests`). The ring's peg must stay in a hole (`pegAlwaysSitsInAHole`,
  `lunarRingSitsInAHoleAndIsRead`).
