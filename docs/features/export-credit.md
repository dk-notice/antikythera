# Credit on exports

## What it does

Every picture the app writes says whose reconstruction it shows and what in it is guesswork.
Up to three short lines go in the bottom left corner, under a movie's date:

```
Modern reconstruction (Freeth et al. 2021)
Hypothetical: planets, Dragon Hand, Callippic dial, +2 more
Alternatives: 354-day calendar ring [BTDR2020]
```

- The first line is always there.
- "Hypothetical" names the groups of hypothetical parts the picture actually draws. It is left
  out when none are drawn (`--hypothetical hidden`, say).
- "Alternatives" names each choice that departs from the 2021 model, with its source where it
  has one. It is left
  out for the 2021 model itself.

The same text uncut, plus how to draw the picture again, goes inside the file as its record:

```
Modern reconstruction (Freeth et al. 2021)
Hypothetical: planets, Dragon Hand, Callippic dial, crank knob, dial details
Software: Antikythera 0.6, commit 4d9341f4ccf8
Date: -0204-05-12 00:00:00 UT
Settings: --date "-0204-05-12 00:00:00" --view front --size 1280x800 --plates back,case,… --anchor faithful
```

The pictures that carry it are `--render` stills, `--video` frames (and File → Export Video's),
the window's `capture`, and the three `--layout` drawings. The window itself shows no credit:
its colors and labels already mark what is hypothetical. The text outputs (`--readout`,
`--glyphs`, `--connections`, `--train` on its own) stay plain.

## How to use it

It is on by default. `--credit off` leaves out both the lines and the record. Given when the
window opens, it covers only `capture`: a movie from the window has its own switch (`credit off`
in the `video` command, the checkbox in File → Export Video).

```
.build/release/Antikythera --render front.png --date -204-05-12                 # with the credit
.build/release/Antikythera --render plain.png --date -204-05-12 --credit off    # without
.build/release/Antikythera --video year.mp4 --from -204-05-12 --to -203-05-12 --credit off
.build/release/Antikythera --layout back.svg --credit off
.build/release/Antikythera --control --credit off   # the window's capture without it
scripts/control.sh video /tmp/a.mov from -204-05-12 to -203-05-12 credit off
```

File → Export Video has a "Credit line" checkbox, on by default.

To read the record back:

- A PNG: any tool that reads XMP metadata (exiftool, for one); `strings file.png` shows it too,
  as one XML line with each line break written `&#xA;`.
- A movie: `avmetareadwrite -o "$PWD/file.mp4"`.
- An SVG: the `<metadata>` element near the top of the file.

## How it works

The groups are data kept with the evidence classes. Each hypothetical entry in `Connections`
carries a `HypotheticalGroup`:

| Group | What it covers |
|---|---|
| planets | the gearing on b1 and the Circular Plate (the planets', the true Sun's, the mean Sun's bar and b0), the planet rings, stones and synodic scales, and the true Sun's ring, pointer, golden sphere, rays, eclipse limits and Age of the Moon scale |
| Dragon Hand | the hand and the nodes' train that turns it |
| Callippic dial | its scale and pointer, n2, p1, p2, the dial's own gear and their arbors |
| crank knob | the knob |
| dial details | the Earth's dome, the rod across the Moon phase cylinder, the 354 ring's lunar-day pointer |
| pin-and-slot phase gears | Carman & Di Cocco's gears, pin, stud and bridge, drawn only when chosen |

The line lists the groups in that order. For a still, the groups are taken from the parts the
scene draws, after the plates, the train, the hidden hypothetical parts and `--parts` have
chosen them. For a movie, they are taken once, from the first frame. For a drawing, they come from
what the drawing shows. The back face shows the Callippic gears and dial ("Callippic dial"). The front face shows the
gearing on b1 and the Circular Plate, the nodes' train among it ("planets, Dragon Hand"). A train drawing shows its own train (with its crank
knob), plus every other gear drawn pale on its faces.

The departures come from `ReconstructionCredit.departures`, one per row of the table in
[window-and-commands.md](window-and-commands.md#pure-2021-and-the-alternatives). The manual
pointer reset, the manual leap step and the knob's material don't depart from the 2021 model, so
they get no line; the record's settings still name them.

A line is at most 60 characters. A list that doesn't fit keeps as many items as fit, then
"+N more". Every item is short enough that at least one always fits. In a picture, the date is
drawn at a 40th of the height and the credit at a 60th, white with a soft shadow
(`PictureCaption`). In a drawing, the lines are small gray text under everything else, and the
page is made taller to hold them.

The record (`ExportRecord`) lists every setting as a command-line option, defaults included, in a
form `LaunchOptions.parse` reads back. Where it is kept depends on the file:

- A PNG keeps it in the XMP that ImageIO writes as an `iTXt` chunk: the record as its
  description, the software as its creator tool.
- A movie keeps it as its description and software metadata items.
- An SVG keeps it as plain text in `<metadata>`.

The window's camera, if it isn't one of the three views, can't be a launch option, so it goes on
a `Camera:` line of its own as the control channel's `camera` command, and the settings still
read back. The commit comes from the app's `Info.plist` (`AntikytheraCommit`), which
`scripts/make-app.sh` writes from git, marked `+uncommitted` when the checkout had changes. A
plain `swift build` has no `Info.plist`, so its record says "commit unknown".

## Files

- `Sources/Mechanism/HypotheticalGroup.swift`: the groups and which parts fall in each.
- `Sources/Mechanism/ReconstructionCredit.swift`: the first line and the departures with their
  sources.
- `Sources/Mechanism/Connections.swift`: each entry's group, `Connections.group(of:)`.
- `Sources/AntikytheraApp/ExportCredit.swift`: the lines, fitted and uncut.
- `Sources/AntikytheraApp/ExportRecord.swift`: the record, the settings as arguments, a still's
  record and its PNG.
- `Sources/AntikytheraApp/PictureCaption.swift`: the date and credit drawn in a picture's corner.
- `Sources/AntikytheraApp/Movie.swift`, `MovieWriter.swift`, `LayoutDrawing.swift`,
  `FrontLayoutDrawing.swift`, `TrainDrawing.swift`, `Viewer.swift` (`capture`),
  `AntikytheraMain.swift` (`--render`): where each output adds it.
- `scripts/make-app.sh`: the commit in `Info.plist`.
- Tests: `Tests/MechanismTests/ReconstructionCreditTests.swift`,
  `Tests/AppTests/ExportCreditTests.swift`.

## Known limits

- "Hypothetical" lists the parts drawn, not the parts you can see: a back view still names the
  planets behind the Dial Plate.
- The credit can overlap engraving in the corner (the Parapegma's lines on a front view). The
  shadow keeps it readable.
- A record written by a plain `swift build` says "commit unknown".
- The record of a movie made in the window doesn't hold the window's single parts shown or
  hidden: a movie draws every part, whatever `parts` says.

## Decisions

- Five broad groups (planets, Dragon Hand, Callippic dial, crank knob, dial details), plus one
  for Carman & Di Cocco's gears, so a default picture's line stays short (recommended, owner OK'd,
  2026-12-13, step 56).
- The groups are kept on `Connections`' entries, beside the classes that color parts pale, so a
  new hypothetical part can't be left out of the credit (step 56).
- A one-train picture names its crank knob: one-train view draws the crank, and the knob is
  hypothetical. The plan expected no line for `--train metonic`, but leaving the knob out would
  hide a hypothetical part (step 56).
- Only departures from the 2021 model get a line, the same list as the Settings panel's
  "Alternative reconstructions". The settings that aren't departures are in the record only
  (step 56).
- The record lists every setting, defaults included, so it reads the same whatever later
  versions choose as defaults (step 56).
- `--credit off` drops the record too: off means the file holds nothing but the picture
  (step 56).
- The window shows no credit, and the text outputs get no header (owner, 2026-12-09).
