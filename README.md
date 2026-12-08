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
planet gearing, the Dragon Hand) are labelled hypothetical, and the evidence view tints every part
by whether it survives, is reconstructed from the evidence, or is hypothetical, or hides the
hypothetical ones ([evidence view](docs/features/evidence-view.md)). Every part is generated from code; no
outside models or images of the mechanism are included.

**Status:** being built. So far: b1 and every gear behind it, the Moon's pin-and-slot on the
turning e3 table included, drawn in 3D with their teeth meshing, turning with the date, in a window, from the command line,
and over a control channel, with the plates shown or hidden; the back plate with both spirals cut
through it, every cell line engraved, the eclipse glyphs engraved in their cells, the three small
dials, and the five back pointers, the spiral pointers' pins following the slot and reset
automatically or by hand (`--pointer-reset manual`); the front dial, with the zodiac and the
movable calendar ring engraved in Greek, the Date pointer, the true Sun's pointer and golden sphere,
the Moon pointer with its half-silver phase sphere, and the five planets' rings with their
colored stones and the optional Dragon Hand, each ring a disc on its own output tube; on b1's front, the pillars, the Strap and the
gearing between them: the mean Sun's bar, the Dragon Hand's train, and Mercury's and Venus's
trains with their pins and slotted followers, and the crown gear that turns the Moon's phase
sphere; the Circular Plate on the long pillars, with the true Sun's gearing, pin and follower,
Mars's, Jupiter's and Saturn's trains with their pin-and-slot devices, and the nested output tubes,
and its fixed sub-plate held by a bar riveted to the Front Plate; the crank's gear a1 meshing with b1, with its axle and a
hypothetical knob; and, worked out from the gearing in `--readout`, every back
dial's reading by name (the Metonic calendar's year and
month, the Saros cell, the Callippic period, the Games dial's year and festivals, the Exeligmos
hours, and the Saros cell's eclipse glyph), the Moon's longitude and phase, with the pin-and-slot's lunar anomaly
(the phase by the 2021 gearing or Carman & Di Cocco's, `--moon-phase`), the mean and true Sun,
and the Egyptian date on the calendar ring, which steps back a day every fourth year by itself or
by hand (`--leap-step manual`), or, as a switch (`--calendar-ring 354`), Budiselic et al.'s 354-day
lunar ring read by their hypothetical lunar-day pointer; the five planets on the 2021 model's
hypothetical trains, calibrated at the epoch (`--planet-calibration`), and the optional Dragon Hand
(`--dragon-hand on`); the dials run faithfully from 205 BC, drifting as the real machine would, or
re-anchored to the sky on a chosen date (`--anchor`); the Sun, Moon and planets checked against NASA JPL's ephemeris; and the layout
of both faces as flat drawings, `--layout`: on the back every arbor, the spirals and small dials
and the pointers at a date; on the front the dial's rings and zodiac, the pillars and plates, and
the Date pointer at a date. The plan is in [docs/plan.md](docs/plan.md).

![The back dials, from the back](Tests/AppTests/References/back-quarter-year.png)

## Requirements

- A Mac with Apple silicon, macOS 27 or later.
- Xcode 27 with its Metal toolchain (Xcode → Settings → Components).

## Build and run

From the repository root:

```
swift build -c release
.build/release/Antikythera                                 # the window, at the moment it starts
```

Or `scripts/make-app.sh`, then `open build/Antikythera.app`, for an ordinary Mac app.
Tests: `scripts/test.sh` ([docs/testing.md](docs/testing.md)).

## Using it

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
.build/release/Antikythera --control                       # the window, listening for commands
scripts/control.sh date 2026-12-06T18:30                   # ...sent to it from a terminal
```

The bar along the window's bottom picks the face (Front, Back) or the Side, where the crank comes
out, steps the date a day, a month or a
year either way, takes a typed date (`205 BC May 12 13:21` or `-204-05-12T13:21`), jumps to Now,
turns the crank (drag round its knob: a turn is 78.6 days, `crank <turns>` from a script),
and runs the mechanism on, forwards or backwards, from an hour to a year a second. Keys: ←/→ a
day, ⇧←/⇧→ a month, space runs or stops. Drag to orbit, scroll or pinch to zoom. View → Plates shows or hides the front and back plates,
the Circular Plate and the front's ring display (all four are shown at first). View → Tint by
Evidence colors each part bronze (survives), blue (reconstructed) or pale (hypothetical), and View →
Hide Hypothetical Parts leaves only what the evidence supports (`--evidence on`,
`--hypothetical hidden`). File → Export
Video (⌘E) makes a movie of a date range ([Video](docs/features/video.md)). View → Hide Control Bar (⌥⌘B, or `--no-bar` at launch) clears the view. The bar's Settings button (⌃⌘I) opens a panel with every reconstruction option (the calendar
ring, the leap step, the spiral pointers' reset, the Moon phase gearing, the planets' calibration,
the Dragon Hand, faithful or re-anchored time), the evidence view and the plates, each labelled hypothetical or a correction where it is one; the
same settings for the readout and the picture are `--calendar-ring`, `--leap-step`,
`--pointer-reset`, `--moon-phase`, `--planet-calibration`, `--dragon-hand` and `--anchor`
([commands](docs/features/window-and-commands.md)). The window keeps these settings for the next
launch; options given at launch count for that launch only, `--defaults` opens with the defaults,
and the panel's Restore Defaults puts them back. Dates are UT, on the Julian calendar before
15 October 1582; years are astronomical (205 BC is −204). Details:
[Window, render and commands](docs/features/window-and-commands.md),
[Dates and time](docs/features/dates-and-time.md).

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
project. The studio light is "Studio Small 09" by Sergej Majboroda (Poly Haven, CC0). Built with
[Claude Code](https://claude.com/claude-code).

Code: MIT license ([LICENSE](LICENSE)).
