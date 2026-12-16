# Antikythera

A Mac app that shows the Antikythera Mechanism, the ancient Greek astronomical calculator, as a
working 3D model. Pick a date, or turn the crank, and every gear, pointer and dial moves to where
the real machine would put it: the Sun and Moon with the Moon's phase, the five planets known
then, the Egyptian and Greek calendars, the Olympic Games cycle, and the eclipse predictions on
the back. It's for anyone curious about the mechanism, and for checking a reconstruction against
the sky.

It follows the 2021 reconstruction by Freeth, Higgon, Dacanalis, MacDonald, Georgakopoulou and
Wojcik ("A Model of the Cosmos in the ancient Greek Antikythera Mechanism", *Scientific Reports*
11:5821), with the back-dial gearing of Freeth et al. 2006 and 2008 that it adopts. Every
position is computed from the published tooth counts as exact fractions, so the model is wrong in
exactly the ways the original was, no more and no less. Parts with no surviving evidence (the
planet gearing, the Dragon Hand) are labeled hypothetical, and the evidence view tints every part
by whether it survives, is reconstructed from the evidence, or is hypothetical, or hides the
hypothetical ones ([evidence view](docs/features/evidence-view.md)). Every part is generated from code; no
outside models or images of the mechanism are included.

![The back dials, from the back](Tests/AppTests/References/back-quarter-year.png)

## Download

**[Antikythera v1.1](https://github.com/dk-notice/antikythera/releases/tag/v1.1)**: download
`Antikythera-v1.1.zip`, open it, and move `Antikythera.app` to Applications. It runs on any Mac
with Apple silicon (M1 and later) and macOS 15 or later. The app is signed and notarized by
Apple, so macOS asks once, the first time, whether to open an app downloaded from the internet.
What each version adds: [CHANGELOG.md](CHANGELOG.md).

**In a browser:** [dk-notice.github.io/antikythera](https://dk-notice.github.io/antikythera/), the
web version, in a browser with WebGPU (checked in Chrome): the same mechanism,
opening live at today and set to today's sky, with a time bar, Moments (the next full moon,
eclipse, Olympic Games, Mars turning back, as the mechanism predicts them), a readings card, a phone layout,
every reconstruction setting, kept between visits and shared by link, and the views: the
plates peeled back, the evidence colors, one train, the exploded view, the cutaway and the part
stamps ([the web viewer](docs/features/web-viewer.md)).
The website counts visits with [GoatCounter](https://www.goatcounter.com), with no cookies: it
receives the page's address, title, the referring site, screen size, browser and rough
country. The Mac app sends nothing.

**Status:** the first full release with its web version (v1.1). The whole mechanism works, front and back, and the
inscriptions are drawn: the Front Cover, Back Cover, Parapegma and Back Plate inscriptions, the
dials' words and the planets' ring markings, with the Earth's dome on the Moon phase cylinder.
Every part has been checked against the published evidence, and the design is locked.
What comes next: [the plan](docs/plan.md).

## What you'll see

- **The back:** both spiral dials cut through the plate, with every cell line and the eclipse
  glyphs engraved in Greek; the Metonic calendar with every month's name, the year numbers and the
  skipped days engraved (and the day within the month in the readout), the Saros eclipse dial, and
  the small Callippic, Games and Exeligmos dials, the Games dial's festivals engraved round it,
  their pointers following the spiral slots.
- **The front:** the zodiac and the movable Egyptian calendar ring; the Date pointer; the true
  Sun's pointer and golden sphere in its ring of rays; the Moon's pointer with its half-silver sphere showing the
  phase; the five planets' rings with their colored stones; the optional Dragon Hand.
- **The gearing:** b1, the main drive wheel, and every gear behind and in front of it, the Moon's
  pin-and-slot on its turning table, the planets' trains and the Circular Plate, all meshing as
  they turn, planted on the Main Plate, with the brackets and spacers that hold b1 to it
  ([the frame](docs/features/frame.md)), all in a wooden case that holds the plates, the crank's
  axle through its side ([the case](docs/features/case.md)), with bronze covers front and back
  to put on, each engraved with what survives of its inscription
  ([Front Cover](docs/features/front-cover-inscription.md), [Back Cover](docs/features/back-cover-inscription.md)). The plates and the case can be hidden to see it, and the crank turns it all by
  hand.
  `--connections` lists what drives and what holds every part, and what isn't joined up yet
  ([connection audit](docs/features/connections.md)). One output's train, from the crank to its
  pointer or ring, can be shown alone, or printed with each gear's teeth and turns
  ([one train at a time](docs/features/one-train.md)). The layers can be pulled apart along the
  main axis to see each part at its own depth ([exploded view](docs/features/exploded-view.md)),
  and a half or a quarter cut away along it to see the nested tubes from their gears to their
  rings ([cutaway view](docs/features/cutaway-view.md)). Each gear can carry its name, teeth and
  source stamped round its rim, like a modern maker's mark: `e3 · 223 · Frag. A`, and each plate
  and long bracket its name and source: `Circular Plate · recon.` ([labels](docs/features/labels.md)).
- **The readings as text** (from the command line, `--readout` and `--glyphs`): every dial read by
  name, the Sun, Moon and planets' longitudes, the Moon's phase, and the eclipse each glyph
  predicts.
- **The reconstruction's open questions as settings:** the defaults are the 2021 model of Freeth
  et al. ([the list of alternatives](docs/features/window-and-commands.md#pure-2021-and-the-alternatives)),
  and the alternatives are choices in the Settings drawer: the 354-day lunar calendar ring instead of
  the 365-day one, Carman & Di Cocco's Moon phase gearing, the Moon phase cylinder as it survives in Fragment C, the planets' calibration, and the dials
  running on from 205 BC (drifting as the real machine would) or re-anchored to the sky on a date
  you pick. Beside them are the 2021 model's own: the Dragon Hand (fitted by default), and whether
  the spiral pointers and the calendar ring are reset automatically or by hand, as on the original.
- **Checked against the real sky:** the Sun, Moon and planets against NASA JPL's ephemeris, and
  the eclipse glyphs against NASA's eclipse canon, each wrong by exactly the mechanism's known
  errors ([testing](docs/testing.md)).

## Using it

The window has the web version's panels. At the top left, how the dials are set and the look's
key; at the bottom left, the face (Front, Back, the Side where the crank comes out, or ¾ for the
whole case at an angle), Explode, and Greek or English on the dials; at the bottom right, the
readings card (the Moon's phase, the Sun's sign, the Metonic, Games and Saros dials, the next
eclipse, and b1's angle if switched on in Settings). The time bar along the bottom follows the clock (Live); steps the date a
day, a month or a year either way; takes a typed date (`205 BC May 12 13:21` or
`-204-05-12T13:21`); jumps to a moment worth seeing (Moments, below); turns the crank (drag
round its knob: a turn is 78.6 days); and plays or pauses, its slider running the mechanism on,
forwards or backwards, from a day to a year a second. The bar and the card each fold to a pill. Keys:
←/→ a day, ⇧←/⇧→ a month, space runs or stops. The window opens at a three-quarter view of the
whole case; drag to orbit, shift-drag or right-drag to pan, scroll or pinch to zoom.

- **Moments:** the bar's Moments button or the Moments menu, as on the web: Today (Live), the next full
  and new moon, the next lunar and solar eclipse, 205 BC, the next Olympic Games, Mars turning
  retrograde, and the Moon's fast and slow motion, each found by running the mechanism forward
  and shown from the face it is seen on.

- **Guide:** the Guide button at the top right (or View → Show Guide, ⌃⌘G) lists a card for each
  dial. Pick one and its dial is spotlit, the rest of the machine dimmed, the view turns to its
  face, and a short paragraph explains it with its live reading for the date shown
  ([guide mode](docs/features/guide-mode.md)). On the Mac for now; the web version gets it next.

- **Views and Settings:** the buttons at the top right (or View → Show Views, ⌃⌘V, and Show
  Settings, ⌃⌘I) open the web's Views and Settings drawers down the window's right side, floating over the
  mechanism, which still turns beside them. Views: Explode, the dial text, the Layers presets
  (Whole, No case, Gears) and the plates one by one, the evidence look and hiding the
  hypothetical parts, the cutaway, one train shown alone, Part stamps, and the Mac's finishes and
  bronze age. Settings: every reconstruction option (the calendar ring, the Moon phase gearing and
  cylinder, the Dragon Hand and the crank knob), each labeled 2021 model, hypothetical or a
  correction; shadows and ambient occlusion; then, folded, the time (faithful or re-anchored), the
  planets' calibration, the spiral pointers' reset, the leap step and b1's angle on the readings
  card; About and credits. Export Video, beside them, writes a movie. The window keeps the
  reconstruction options and the view and display choices for the next launch (the train, the
  exploded view and the cutaway open fresh); Restore Defaults puts them back.
- **Mechanism menu:** Now, Epoch, a day, month or year back or forward, Run or Stop. With the
  spiral pointers' reset or the calendar ring's leap step set to manual, Mechanism → Reset Spiral
  Pointers (⇧⌘R) and Mechanism → Step Calendar Ring do what the original's user did; the top
  left says when one is due.
- **View menu:** Front, Back, Side and Three-Quarter (⌘1–⌘4), each eased to. View → Evidence picks Bronze (every metal part in bronze, the pins iron,
  as the machine might have looked new, with the inscriptions' restored letters; the default), Mark
  Hypothetical (hypothetical parts pale) or By Evidence (bronze survives, blue is
  reconstructed, pale is hypothetical, the restored letters in blue); View → Hypothetical Parts →
  Hide leaves only what the evidence supports. View → Plates shows or hides the front and back
  plates, the Circular Plate, the Main Plate, the front's ring display, the case, the Earth's
  dome and the Moon phase cylinder (to see the phase gearing under it), and puts on the Front and Back Covers; View → Show Train shows one output's train alone,
  from the crank; View → Part Stamps (⌥⌘L) stamps each gear's name, teeth and source on it, and each
  plate's and bracket's name and source; View → English Lettering engraves the dials' words and
  the four long inscriptions in English, as the editions translate them
  ([lettering](docs/features/english-lettering.md)); View → Ambient Occlusion darkens the light
  where nearby parts close a point in, and View → Shadows casts soft shadows from the studio's
  three brightest lights, both on by default ([lighting](docs/features/lighting.md)); View →
  Finishes draws the marks of how each part was made: hammered and scraped plates, filed teeth,
  turned arbors, the case's grain ([finishes](docs/features/finishes.md)); View → Age shows the bronze
  freshly polished, lightly toned or used, the default ([age](docs/features/age.md)); View → Exploded View (⌥⌘X) pulls the layers
  apart; View → Cutaway (⌥⌘K) cuts a wedge away (half at first); View → Hide Control Bar (⌥⌘B)
  hides the time bar.
- **Movies:** File → Export Video (⌘E) makes a movie of a date range ([Video](docs/features/video.md)).

Dates are UT, on the Julian calendar before 15 October 1582; years are astronomical (205 BC is
−204). Details: [Window, render and commands](docs/features/window-and-commands.md),
[Dates and time](docs/features/dates-and-time.md).

### From the command line

Everything the window does also runs without it. With the downloaded app, the program is
`/Applications/Antikythera.app/Contents/MacOS/Antikythera`; built from source, it is
`.build/release/Antikythera`, as in these examples. `scripts/control.sh` comes with the source:

```
.build/release/Antikythera --date -204-05-12               # the window at 205 BC May 12 (UT)
.build/release/Antikythera --date -204-05-12 --run 1       # ...running on at a day a second
.build/release/Antikythera --render back.png --date -204-08-12T13:21 --view back
.build/release/Antikythera --render gears.png --view back --plates none      # with every plate hidden, to see the gearing
.build/release/Antikythera --video year.mp4 --from -204-05-12 --to -203-05-12 --orbit 1   # a 10-second movie of a year
.build/release/Antikythera --readout --date -204-05-12     # the date and every reading, as text
.build/release/Antikythera --glyphs --date -204-05-12      # every eclipse glyph on the Saros dial, with its dates
.build/release/Antikythera --layout back.svg --date -204-08-25   # the back face's layout, as an SVG drawing
.build/release/Antikythera --layout front.svg --face front --date -204-05-12   # the front face's layout, as an SVG drawing
.build/release/Antikythera --layout moon.svg --train moon --date -204-05-12    # one train's gears drawn flat, labeled, with its table
.build/release/Antikythera --connections                   # what drives and holds every part, and what isn't joined yet
.build/release/Antikythera --train saros                   # the Saros dial's train from the crank, each gear's teeth and turns
.build/release/Antikythera --render saros.png --view back --train saros   # ...drawn alone
.build/release/Antikythera --render gearing.png --plates none --parts "hide Strap"   # a picture without one part (a debugging aid)
.build/release/Antikythera --control                       # the window, listening for commands
scripts/control.sh date 2026-12-06T18:30                   # ...sent to it from a terminal
```

The settings for the readout, pictures and movies are `--calendar-ring`, `--leap-step`,
`--pointer-reset`, `--moon-phase`, `--planet-calibration`, `--dragon-hand` and `--anchor` (with their
companions `--last-leap-step`, `--last-reset` and `--sun-distance`);
pictures and movies also take `--moon-cylinder`, `--knob`, `--plates`, `--train`, `--explode`, `--cutaway`, `--colors`, `--hypothetical`, `--labels`, `--lettering`, `--occlusion`, `--shadows`, `--finishes`, `--age` and `--parts` ([single parts](docs/features/single-parts.md)). Every picture, movie
and drawing carries a short credit (whose reconstruction, which parts shown are hypothetical) and
its full settings in the file; `--credit off` leaves them out ([credit on exports](docs/features/export-credit.md)). Options given at launch count for that launch only;
`--defaults` opens the window with the defaults and keeps nothing
([commands](docs/features/window-and-commands.md)).

## Build from source

Needs a Mac with Apple silicon and Xcode 27 with its Metal toolchain (Xcode →
Settings → Components); the app it builds runs on macOS 15 or later. From the repository root:

```
swift build -c release
.build/release/Antikythera                                 # the window, at the moment it starts
```

Or `scripts/make-app.sh`, then `open build/Antikythera.app`, for an ordinary Mac app.
Tests: `scripts/test.sh` ([docs/testing.md](docs/testing.md)). Making a signed release:
[releases](docs/features/releases.md).

The web version is published from `main` by a Linux CI on GitHub, which also runs the portable
modules' tests on every push ([the CI and the site](docs/features/ci-and-site.md)); to run it
from a checkout, build its core and serve `Web/` ([the web viewer](docs/features/web-viewer.md)).

## Documentation

- [Features](docs/features/README.md): one page per feature
- [How it works](docs/how-it-works.md): terms and how the code is laid out
- [Testing](docs/testing.md): what is tested and what isn't
- [Research](docs/research.md): the reconstruction, its gear trains, dials, open questions and
  every source the code cites
- [History of the discoveries](docs/history.md): how the mechanism was found, imaged and decoded,
  from the wreck to the 2021 model and after
- [Assets and sources](ASSETS.md): outside material and its licenses

## Credits and license

The reconstruction and its numbers come from the papers listed in
[docs/research.md](docs/research.md#sources), above all the work of Tony Freeth and the
Antikythera Mechanism Research Project and of the UCL Antikythera Research Team. The rendering
and gear-engine approach come from [Lepine](https://github.com/dk-notice/lepine), a sister
project. The studio light is "Studio Small 09" by Sergej Majboroda (Poly Haven, CC0). The engraved
Greek letters are cut in George Douros's Aegean font ("free for any use"); the labels are in
Darren Embry's Routed Gothic Narrow, shipped as "Antikythera Labels" (SIL Open Font License 1.1).
Both fonts are in [fonts/](fonts/README.md), baked into the code by `scripts/bake-fonts.sh`. Built with
[Claude Code](https://claude.com/claude-code).

Code: MIT license ([LICENSE](LICENSE)), except the editors' English translations of the
inscriptions, each under its own license and credited where it is: the Back Plate's, by Iversen &
Jones (2019), CC BY 4.0, in `BackPlateInscription.english`
(`Sources/Mechanism/BackPlateInscription.swift`); the Back Cover's, Front Cover's and Parapegma's,
from IAM2016, CC BY-NC 4.0, in `Sources/Mechanism/IAM2016Translations.swift` (two test files quote
a few of its lines, with the same notice at their top); and the labels' outlines, under the SIL
Open Font License 1.1 (`fonts/routed-gothic-LICENSE.md`). All are listed in [ASSETS.md](ASSETS.md).
