# Window, render and commands

## What it does

The app shows the mechanism in a window, lit by a photographed studio, at a chosen moment. Drag
to orbit, shift-drag or right-drag to pan, scroll or pinch to zoom. Panels float over it in the
web viewer's layout and words ([web-viewer.md](web-viewer.md), step 79c):

- **Top left:** the title, the date while the time bar is hidden, how the dials are set ("As the 2021 model sets them: geared on from 205
  BC, drifting from the sky", or "Set to the sky of …" when re-anchored), and the look's key, By
  Evidence's three colors as swatches; under the manual reset or leap step, a warning when a
  pointer waits for its reset or a ring is off; while one train is shown, a pill naming it, whose
  ✕ shows every part again.
- **Top right:** Guide, Views, Settings and Export Video. Guide, Views and Settings each open
  their drawer down the window's right side (below); Export Video opens File → Export Video's sheet
  ([video.md](video.md)).
- **Bottom left:** Front, Back, Side, ¾ (three-quarter), Explode, Greek | English.
- **Bottom center:** the time bar (below): Live, the date with its steps, Play/Pause, the crank
  ([crank.md](crank.md)), the speed slider and Moments. ⌄ folds it to a pill with the date.
- **Bottom right:** the readings card: the Moon's phase, the Sun's sign and degree, the Metonic
  year and month, the Games year and festivals, the Saros cell, the next eclipse glyph's date,
  and b1's angle when switched on in Settings, in the web's words (Mechanism's `Readings`). ⌄
  folds it to a pill.

When the bottom three don't fit on one line, the side ones step up above the time bar, as on the
web. The drawers (step 79d) float over the mechanism's right side, as the web's: the picture
keeps its size and still turns when dragged beside them, and the time bar and readings card
move into the room left. One is open at a time. **Views** holds how the machine is seen: Explode,
the dial text, the Layers presets and the plates one by one, the evidence look, the cutaway, one
train, the part stamps, and the Mac's own finishes and age. **Settings** holds the
reconstruction options, Display (shadows and ambient occlusion), then folded the calibration and
resets with the switch for b1's angle, About and credits, and Restore Defaults. The View menu has
the same view settings, and the Mechanism menu the date and the machine's own actions (below). What is chosen there, but for the guide, one train, the exploded
view and the cutaway, is kept for the next launch (below, "Saved settings").
Everything it does can also be done without the window, or sent to a running window:

- `--render out.png` draws one frame offscreen and saves it as a PNG;
- `--video out.mp4` writes a movie of a date range, as File → Export Video (⌘E) and the `video`
  command do ([video.md](video.md));
- `--readout` prints the moment, the crank's turns, every dial's reading, the mean and true Sun,
  the Moon and its phase, the planets, the Dragon Hand and the settings in use;
- `--glyphs` lists every eclipse glyph with the dates it predicts ([eclipse-glyphs.md](eclipse-glyphs.md));
- `--layout` writes a flat SVG drawing of a face or of one train ([layout.md](layout.md));
- `--connections` prints what drives and holds every drawn part ([connections.md](connections.md));
- `--train <output>` prints one output's train, or with `--render` or `--video` draws only it
  ([one-train.md](one-train.md));
- `--guide <card>` with `--render` or `--video` spotlights one dial as the Guide drawer does, and
  turns to its face ([guide-mode.md](guide-mode.md));
- `--parts "hide <names>"` with `--render` or `--video` leaves single parts out of the picture or movie, or with `only` draws only them: a
  debugging aid, with a `parts` command for a running window but no control in it
  ([single-parts.md](single-parts.md));
- `--version` prints the version and the credits;
- `--design-manifest` prints every drawn part's place, size, triangles and volume, the design
  lock's manifest ([design-lock.md](design-lock.md));
- `--control` makes the window listen for commands on a local socket, which `scripts/control.sh`
  sends.

Every drawer choice but the guide, one train, Explode and the cutaway (below) is also a command-line option and a control-channel command
of the same name (`--dragon-hand off`, `dragon-hand off`), and each feature's page gives its
own. The window also takes `--date`, `--view front|back|side|three-quarter`, `--run <days a second>` (at most
3652.5, ten years a second, either way), `--views` or `--settings` (that drawer open), `--b1 on` (b1's angle on the readings card), `--no-bar` (the bar
hidden) and `--defaults` (below, "Saved settings"). The full list is the usage text a bad option
prints (`LaunchOptions.usage`).

### The panels and keys

| Control | Does | Command |
|---|---|---|
| Front, Back, Side, ¾ | look at a face, at the right side where the crank comes out, or at the whole case at an angle; pressed while the camera is headed there | `view front\|back\|side\|three-quarter` |
| Explode | take the plates and gears apart, or put them together | `explode 1`, `explode 0` |
| Greek, English | the dials' words | `lettering greek\|english` |
| Live | follow the clock: now, then on a second a second (a red dot shows it); any other move of the date, Play, Pause or the slider ends it | `live` |
| −Y, −M, −D, +D, +M, +Y | step the date a year, a month or a day | `step -1 year` … `step 1 year` |
| the date field | type a date in UT and press Return; Escape or a click elsewhere drops it; a date it can't read turns its border red | `date <date>` |
| Play/Pause | run at the last speed (1 week a second forward at first), or stop | `run <last speed>`, `stop` |
| the crank knob | drag round it, clockwise to go forward: a turn is 78.6 days ([crank.md](crank.md)) | `crank <turns>` |
| the speed slider | Paused in the middle; 1 day, 1 week, 30 days or 1 year a second either way. Its words say the speed, Paused, Live, or Running for a speed off its stops (`run 1/24`) | `run <days a second>`, `stop` |
| Moments | a menu of dates worth seeing (below, "Moments") | `jump <line>` |
| ⌄ on the time bar or the readings card | fold it to a pill; the pill's ⌃ opens it again | none |
| ←, → (⇧ for a month) | step a day (a month) | `step ±1 day`, `step ±1 month` |
| space | run at the last speed, or stop | `run <last speed>`, `stop` |
| Guide (⌃⌘G, View → Show Guide), Views (⌃⌘V, View → Show Views), Settings (⌃⌘I, View → Show Settings) | open that drawer, closing the others, or close it; its ✕ closes it too; closing the Guide drawer runs `guide off` | `guide <card>` opens the Guide drawer; `--views`, `--settings` at launch |
| Export Video (⌘E, File → Export Video) | open the movie sheet ([video.md](video.md)) | `video …` |
| View → Hide Control Bar (⌥⌘B) | hide or show the time bar; the date moves to the top left, the other panels, the menus and keys still work, and the bar comes back at the next launch | none: `--no-bar` at launch |

### The menus

The View menu holds how the machine is seen, in groups; the Mechanism menu, actions on the machine
itself (step 55). Every item runs the command beside it.

| Menu | Items | Commands |
|---|---|---|
| View | Front (⌘1), Back (⌘2), Side (⌘3), Three-Quarter (⌘4) | `view front\|back\|side\|three-quarter` |
| View | Evidence: Bronze, Mark Hypothetical, By Evidence; Hypothetical Parts: Show, Hide ([evidence-view.md](evidence-view.md)) | `colors bronze\|marked\|evidence`, `hypothetical shown\|hidden` |
| View | Plates, Show Train, Part Stamps (⌥⌘L), English Lettering, Ambient Occlusion, Shadows ([lighting.md](lighting.md)), Finishes ([finishes.md](finishes.md)), Age: Freshly Polished, Lightly Toned, Used ([age.md](age.md)) | `plates …`, `train …`, `labels on\|off`, `lettering greek\|english`, `occlusion on\|off`, `shadows on\|off`, `finishes on\|off`, `age polished\|toned\|used` |
| View | Exploded View (⌥⌘X), Cutaway (⌥⌘K), the cut last picked (half at first) | `explode 1\|0`, `cutaway <last kind>\|off` |
| View | Show Guide (⌃⌘G), Show Views (⌃⌘V), Show Settings (⌃⌘I), Hide Control Bar (⌥⌘B) | none |
| Mechanism | Now, Epoch | `now`, `epoch` |
| Mechanism | Day, Month and Year Back and Forward | `step ±1 day\|month\|year` |
| Mechanism | Run or Stop, at the last speed | `run <last speed>`, `stop` |
| Mechanism | Reset Spiral Pointers (⇧⌘R), Step Calendar Ring, each enabled only by hand | `reset`, `step-ring` |
| Moments | the Moments list (below) | `jump <line>` |

The Mechanism menu's steps and Run have no keys of their own: the arrows and space above do them
in the window, and a menu key would take the arrows from the date field.

The keys work whatever was clicked last, except while a text field (the date field, the Sun distance, the Export Video sheet's) is being
typed in. A day
step moves exactly one day; a month or year step keeps the day and time, a day the month lacks
becoming its last (31 January + 1 month is 28 or 29 February, `CalendarDate.adding(months:)`).
The date field shows the moment in historians' form, `205 BC May 12 13:21:00`, and reads that or
the command-line form; it also takes `May 12 205 BC`, `BCE`/`CE`, and month names cut to three
letters (`DateEntry`). Dates run from 4713 BC January 1 to AD 999,999 December 31 23:59:59
(`ShownDates`): a step or crank past either end is refused, and a run stops
there. Far past the latest year the gear trains' 128-bit arithmetic would overflow.

### Moments

The Moments menu, in the menu bar and on the time bar, is the web viewer's list
([web-viewer.md](web-viewer.md)), each found line with its day: Today; the next full moon and new
moon (front); the next lunar and solar eclipse (back); 205 BC, the epoch (front, the time set
Faithful); the next Olympic Games (back); Mars turning retrograde (front, a month before, running
at 1 week a second); the Moon's fast and slow motion (back, with the back plate and case off,
running at 1 day a second). Each "next" counts from the date shown, so picking it again goes to
the one after. The dates are the mechanism's own, found by running it forward (`NotableMoment`),
so Faithful they are days from the real sky. A line with none to go to is grayed out, its day
saying why. Nothing a line changes is kept for the next launch.

| Command | Does |
|---|---|
| `moment <name>` | only the date: the next full-moon, new-moon, lunar-eclipse, solar-eclipse, olympia or mars-retrograde after the date shown, as the web's `moment` |
| `jump <line>` | a whole line, as its menu item does: `today`, `epoch`, `moon-motion`, or a moment's name with its face and run |
| `moments` | the list from the date shown, one line each: `full-moon: Next full moon, AD 2026 Dec 31` |

### The drawers

Views and Settings follow the web's drawers in order and words (step 79d); every control runs the
command beside it, and each section ends with a plain line saying what it does. The Guide drawer
(step 80a) lists a card for each dial and shows the one picked ([guide-mode.md](guide-mode.md));
each card runs `guide <card>`, and closing the drawer runs `guide off`.

| Drawer, section | Choices | Command |
|---|---|---|
| *Views:* | | |
| Explode | Explode; while apart, an Apart slider from 0.1 to 1 ([exploded-view.md](exploded-view.md)); not kept between launches | `explode <0 to 1>` |
| Dial text | Greek or English, the dials' words and the four long inscriptions ([english-lettering.md](english-lettering.md)) | `lettering greek\|english` |
| Layers | Whole, No case, Gears (Scene's `Plate.Layers`, seen from the face in view; pressed while the plates are exactly that preset); folded, Plates one by one, from the outside in from the face in view; which are shown by default: [back-gearing-3d.md](back-gearing-3d.md#decisions) | `plates …` |
| Evidence | Bronze, Mark Hypothetical, By Evidence; Hide hypothetical parts; By Evidence's key ([evidence-view.md](evidence-view.md)) | `colors bronze\|marked\|evidence`, `hypothetical shown\|hidden` |
| Cutaway | None, Half or Quarter; while cut, Facing, 0° to 360° in 15° steps ([cutaway-view.md](cutaway-view.md)); not kept between launches | `cutaway off\|half\|quarter [<angle> [<0 to 1>]]` |
| One train | All parts, or one output's train ([one-train.md](one-train.md)); not kept between launches | `train <output>\|all` |
| Part stamps | Gear, plate and bracket labels ([labels.md](labels.md)) | `labels on\|off` |
| Finish and age | Finishes, on by default ([finishes.md](finishes.md)); Age, Used by default ([age.md](age.md)); the Mac's own, the web has neither | `finishes on\|off`, `age polished\|toned\|used` |
| *Settings:* | | |
| Calendar ring | 365 days, Egyptian (2021 model); 354 days, lunar (correction) | `calendar-ring 365\|354` |
| Moon phase gearing | 2021 differential; Carman & Di Cocco (hypothetical), with the Sun distance (2 to 1000, read on Return) | `moon-phase …` |
| Moon phase cylinder | Rod across the front (2021 model); Arbor behind the disc (Fragment C, Wright 2006) ([moon-cylinder.md](moon-cylinder.md)) | `moon-cylinder 2021\|wright` |
| Dragon Hand | Fitted (hypothetical) | `dragon-hand on\|off` |
| Crank knob | Turned wood; Turned bronze, the same shape, both hypothetical ([crank.md](crank.md)) | `knob wood\|bronze` |
| Display | Shadows, Ambient occlusion, both on by default ([lighting.md](lighting.md)) | `shadows on\|off`, `occlusion on\|off` |
| *Calibration and resets (folded):* | | |
| Time | Faithful (2021 model); Re-anchored (modern sky), anchored to the date shown, with the anchor date and Re-anchor to Date Shown; for a date shown outside 3000 BC to AD 3000, Re-anchored grayed out while faithful and Re-anchor to Date Shown grayed out, with a note | `anchor faithful\|<date>` |
| Planet calibration | Pin gears to a whole tooth (2021 model); Pin gears exactly (idealized) | `planet-calibration whole-tooth\|exact` |
| Spiral pointers' reset | Automatic; By hand, with Reset Spiral Pointers Now | `pointer-reset auto\|manual`, `reset` |
| Leap step | Automatic; By hand, with Set Ring Right Now | `leap-step auto\|manual`, `step-ring` |
| Readings | Show b1's angle on the readings card, off by default | `b1 on\|off` |
| *Then:* | | |
| About and credits (folded) | The credits and license line (Mechanism's `Credits`), and About Antikythera | `about` |
| Restore Defaults | Every setting in the Views and Settings drawers back to its default, the saved ones forgotten, and the guide off | `defaults` |

"Calibration and resets" is closed at each launch; while closed, its row names what in it is off
its default ("· re-anchored, pointers by hand"), so nothing there is on unseen.

A setting changed over the control channel shows in its drawer at once. Switching to Carman & Di
Cocco starts at Aristarchus's 19, and picking it again keeps the distance in use; a Sun distance
outside 2 to 1000 turns the field's border red and isn't used; one typed and left without Return
is dropped, as in the date field.

### Pure 2021 and the alternatives

Every setting's default is the model of Freeth et al. 2021 and its supplement [F2021, F2021-SI]
(sources: [docs/research.md](../research.md#sources)); `ReconstructionOptionsTests/defaultsArePure2021`
fails if one changes. Each other choice departs from that model like this:

| Choice | How it departs from 2021 | Source |
|---|---|---|
| Calendar ring: 354 days | A lunar calendar instead of the Egyptian 365-day year, read by a lunar-day pointer added for it (hypothetical); the hole counts favor it | Budiselic et al. 2020 [BTDR2020], Woan & Bayley 2024 [WB2024] |
| Moon phase: Carman & Di Cocco | Four gears with a pin-and-slot between them in place of the differential's two, showing the half moon where Aristarchus put it | Carman & Di Cocco 2016 [CDC2016] |
| Moon phase cylinder: arbor behind the disc | The piece as it survives in Fragment C: the sphere in a hole at the drum's edge, its arbor in a groove behind the disc, where the 2021 pictures lay a rod across the front | Wright 2006 [W2006 pp.326–328] |
| Planet calibration: exact | Each pin gear set exactly to its planet, which re-meshed gears can't be; 2021 says only that the planets were set to the sky on a chosen date, and whole teeth are what its gearing allows | Idealization (this app); whole teeth from Freeth & Jones 2012 [FJ2012 §3.9] |
| Time: re-anchored | Every pointer set again to the modern sky on a chosen date, not left running from 205 BC | This app, with modern formulas ([re-anchor.md](re-anchor.md)) |
| Dragon Hand: off | The 2021 model is drawn and built with it, though its authors call it "an option" with no physical evidence; off leaves it out | [F2021 Fig. 5b; F2021-SI §6.2.3, §6.2.5] |

Not departures: the leap step and the spiral pointers' reset by hand. The 2021 ring is turned back
by hand every fourth year [F2021-SI §6.4.2], and the spiral pointers' followers are lifted back by
hand [ASCE2014 §2.1]; "automatic" shows the same machine kept up to date,
"by hand" the machine left alone. Nor is the crank knob's material: the 2021 papers describe no
knob, so the wooden one is this project's design (owner, 2026-12-12) and bronze its other
material, not a reconstruction of anyone's ([crank.md](crank.md)). The epoch, 205 BC, isn't a setting: the 2021 papers don't give
one, and it comes from Freeth 2014 [F2014], the same lead author.

### Saved settings

Each reconstruction option, the evidence look and hiding the hypothetical parts, the part stamps, the lettering, the ambient occlusion, the shadows, the finishes, the age, b1's angle on the readings card and the plates are kept for the next
launch, however it was changed (the drawers, the menus or the control
channel). The window opens with them; an option given on the command line replaces its saved
value for that launch only, and isn't saved:

```
.build/release/Antikythera                       # the settings as last left
.build/release/Antikythera --dragon-hand off     # without the Dragon Hand this time; the saved choice stays
.build/release/Antikythera --defaults            # the defaults; nothing changed is saved
scripts/control.sh defaults                      # "settings at their defaults"; the saved ones forgotten
```

Not kept: the date (the window opens at the moment it starts, or `--date`), the camera, running, the guide card, the one train shown, the single parts shown or hidden, the exploded view, the cutaway,
which drawer is open, whether the bar is shown, and a Sun distance typed without Return. The manual
spiral pointer reset and leap step are kept as "by hand", but count as set right at the moment
the window opens, as `--pointer-reset manual` does. Only the window reads the saved settings: `--render`, `--video`, `--readout` and the other
command-line outputs never do: each draws or prints what its command line says, on any Mac.

## How to use it

```
.build/release/Antikythera                                   # the window, now, from the front
.build/release/Antikythera --date -204-05-12T13:21 --view back     # at the epoch, from the back
.build/release/Antikythera --date -204-05-12T13:21 --run 365.25    # at the epoch, b1 turning once a second
.build/release/Antikythera --settings --dragon-hand off      # the Settings drawer open, the Dragon Hand taken off
.build/release/Antikythera --render out.png --date -204-05-12 --view back --plates back --size 1920x1080
.build/release/Antikythera --readout --date -204-05-12 --calendar-ring 354
.build/release/Antikythera --control                         # the window, listening for commands
scripts/make-app.sh && open build/Antikythera.app            # as an ordinary Mac app, with its icon
```

Antikythera → About Antikythera shows the version, what the app is, the credits with links (the
2021 reconstruction, the two editions whose English translations the Lettering setting shows,
the Aegean font, the labels' font from Routed Gothic Narrow, the studio light, Lepine), and the license, with the app's icon when it runs as `build/Antikythera.app` (the bare program has
none). The version is written once, in `AboutPanel.version`: copied into the app's Info.plist,
and a release's tag is checked against it ([releases.md](releases.md)).

With a window started with `--control`:

```
scripts/control.sh date -204-08-11T20:51     # show that moment; "205 BC May 12 13:21" works too
scripts/control.sh step -1 month             # step: a whole number of days, months or years
scripts/control.sh run 30                    # run on at 30 days a second (negative: backwards); stop stops it
scripts/control.sh camera 30 20 400          # orbit and zoom: yaw°, pitch°, distance in mm; three more numbers pan
scripts/control.sh plates back               # which plates to draw
scripts/control.sh capture frame.png         # save the window's frame, with the credit (--credit off at launch: without)
scripts/control.sh readout                   # as --readout prints it
scripts/control.sh defaults                  # every setting back to its default, the saved ones forgotten
```

The commands are the ones in the tables above, plus `now`, `epoch`, `crank <turns>`,
`view front|back|side|three-quarter`, `capture`, `readout`, `video` ([video.md](video.md)),
`guide <card>|off` ([guide-mode.md](guide-mode.md)), `parts`
([single-parts.md](single-parts.md)) and `about`; the
full list is in `ControlCommand`. Each prints the window's reply, one line such as
`date -0204-08-11 20:51:00` (one line per reading for `readout`; `run 30` answers `running 30 days a second from <date>`,
`stop` `stopped at <date>` or `not running; date <date>`), or a line starting `error:`
and exits 1; it exits 1 too when no reply comes (a dropped connection). For `capture` and `video` it makes a relative file name absolute: the channel
itself takes only an absolute path (ending in `.png` for a capture). For a window started with `--control <path>`, add
`--socket <path>` before the command; `--control <path>` refuses a path that holds anything but
a socket nobody is listening on, and leaves it alone. A socket left by a window stopped with
`kill` is replaced by the next `--control`.

An option the command doesn't use, two actions at once (`--render` with `--readout`) and unknown
commands are refused rather than ignored (the rules are in `LaunchOptions`): a bad option
prints the usage and exits 2, a failed `--render`, `--video` or `--layout` exits 1. `--render`
draws 1280 × 800 pixels unless `--size` says otherwise (1 to 16384 a side; `--video`: 1920 ×
1080, at most 8192). Without `--date` the window opens at the moment it was started and stays
there; it doesn't follow the clock.

The views `front` and `back` look at a face, and `side` at the right side (yaw 90), from 20° below, 400 mm from b1's center (enough for the whole back gearing, about 200 mm from the top of p1 to the bottom of h1; 300 mm fitted b1 alone), with a 30°
field of view; dragging turns the view about the vertical and tilts it up to straight above or
below; zooming goes from 40 to 1200 mm. Shift-dragging or right-dragging pans: the mechanism
follows the pointer, the point in the middle of the picture moving exactly with it at any zoom, and the view then turns and
zooms about the point panned to. Panning stops 200 mm from b1's center (`OrbitCamera.panLimit`),
so some of the mechanism is always in view. The named views (`view`: the bottom-left buttons Front, Back,
Side and ¾, and the View menu's four) look at b1's center again, easing there over 0.6 s; a drag, scroll or pan stops the move where it has got to.
The window opens at the web's three-quarter view, `three-quarter`: from the front right (yaw
0.6 rad) and a little above (pitch −0.3 rad), 850 mm away, so the whole case fits; `--render`
and `--video` still look at the front unless `--view` (or a `--guide` card) says otherwise. Explode, and opening a
cut, turn the camera 35° when it looks at a face within 15° of straight on: towards the crank's
side, or for a cut, towards the side the wedge faces ([exploded-view.md](exploded-view.md),
[cutaway-view.md](cutaway-view.md)). In `camera`, yaw 0 is the front and 180 the back; positive pitch puts the camera
below b1, looking up; the three numbers after the distance are the point looked at, in mm from
b1's center (+X right seen from the front, +Y up, +Z towards the front), and the reply adds
`at <x> <y> <z>` once panned. A movie made from the window starts from its camera, panned too,
and orbits about the point panned to.

## How it works

- **Saved settings** (`SavedSettings`): each setting is kept in macOS's preferences
  (`~/Library/Preferences/io.github.dk-notice.antikythera.plist`, the app's bundle identifier,
  so the bare program and the app share it; `defaults read io.github.dk-notice.antikythera`
  shows it) as the command-line option that sets it and its value: `dragon-hand` = `on`,
  `anchor` = `2000-01-01 00:00:00`. At launch, the saved options the command line doesn't name are
  put in front of its own and the whole read by `LaunchOptions.parse`, so a saved value passes the
  same checks as a typed one; one it would refuse is dropped and its default used. `Viewer.perform`
  keeps each settings command that succeeds (`SavedSettings.remember`); `defaults` removes them all.

- **Running** (`Running`): a run keeps where it started, when (on the app's monotonic clock) and
  its speed. Before each frame and each command the window works the moment out afresh as start
  plus speed × time elapsed (`Run.moment`, in Mechanism, which the web viewer shares), timed to
  the millisecond and rounded to the nearest millisecond of the mechanism's time; nothing is
  added up frame by frame. A date change or step while running
  starts the run again from there at the same speed.

- **One path for every action.** Each thing the window does is a `ControlCommand` run by
  `Viewer.perform`: dragging, panning and scrolling send `camera`, and the control channel sends any of
  them. `--render` and the window draw through the same `MechanismScene` and `FrameRenderer`.
- **Drawing** (`FrameRenderer`, adapted from Lepine): each part is lit by the studio image, as
  image-based lighting with Filament's material model, finished as it was made
  ([finishes.md](finishes.md)), darkened by ambient occlusion and shadowed
  from the studio's three brightest lights ([lighting.md](lighting.md)), into a high-range image with 4 samples a pixel; the samples are
  averaged, tone-mapped (Khronos PBR Neutral) and blended over a dark gray background by how much
  of the pixel the parts cover. Stills and movies average several such pictures, the window and
  `capture` draw one, and no part reflects another ([lighting.md](lighting.md)). Lepine's ray
  tracing and depth of field were left out.
- **Materials:** by default the Bronze look and the age Used: every part in bronze, pins of iron,
  wood and stones in their own colors; Mark Hypothetical and By Evidence recolor by class. Each
  material's color and roughness are on [materials.md](materials.md); the label's last line says
  what the colors mean (in Bronze, "Hypothetical parts shown in bronze").
- **Control channel** (`ControlChannel`): a Unix-domain socket, `antikythera.sock` in macOS's
  temporary folder for the user (`getconf DARWIN_USER_TEMP_DIR`, under `/var/folders/`, which
  no other user can open; not the shared `/tmp`), or the path after `--control`. One connection per command: a line in, a reply out. A
  line must arrive whole, newline included, within 5 s of being accepted (one deadline for the line,
  however its bytes trickle in), or it is refused and nothing runs, as is a line cut off by the
  client hanging up; a client that doesn't take its reply within 5 s is dropped; a line over 4,096
  bytes is refused, not run; the socket file is the user's alone (`0600`), whatever the umask; a client that hangs up early can't stop the app; a second window can't take over a socket a window is still listening on.
- **Capture** draws the window's current scene again, offscreen, at the window's size in pixels
  (2560 × 1600 for a 1280 × 800 window on a Retina screen), through the same renderer: the same
  picture as the window, without the floating panels.

## Files

- In App: `AntikytheraMain` (the entry and the command-line outputs), `LaunchOptions`,
  `AntikytheraApp` (the window and the menus), `MechanismView`, `Viewer`,
  `ControlCommand`, `ControlChannel`, `OrbitCamera`, the floating panels (`FloatingPanels`,
  `TitleCorner`, `ViewButtons`, `TimeBar`, `ReadingsCard`, their look in `GlassPanel` and
  `PanelButton`),
  the drawers (`Drawer`, `ViewsDrawer`, `SettingsDrawer`), `MomentsMenu`, `CrankKnob`,
  `SavedSettings`, `DateKeys`, `Running`, `AboutPanel` (the version, the About
  panel, `--version`; the credits are Mechanism's `Credits`); the Settings drawer's words and the
  rules for switching to by hand are Mechanism's (`Setting`), shared with the web's drawer; the
  Moments list is Scene's `MomentLine`, with Mechanism's `NotableMoment`, shared with the web; the scene as one frame for the renderer (an extension of
  `MechanismScene`); the clock's date as a moment (`Moment(Date)`); `--layout` in
  `LayoutDrawing`, `FrontLayoutDrawing` and `TrainDrawing`; `--connections` in `ConnectionAudit`
  ([connections.md](connections.md)).
- In Scene, what is drawn, with no platform of its own: `MechanismScene`, `Material`, `Camera`,
  `DrawItem`, `Transform`, `Cut`, `Finish`, `Age`, and the views' choices (`Plate`,
  `EvidenceView`, `Cutaway`, `PartFinish`, `ScenePart`).
- In the Renderer: `FrameRenderer` and its shaders, the camera's matrices, Scene's transforms as
  Apple's `simd`, `OffscreenImage`, `RenderScene`, `GPUMesh`; the light ([lighting.md](lighting.md)), the finishes
  ([finishes.md](finishes.md)), the age ([age.md](age.md)), and the studio light
  (`StudioEnvironment`, with the `.hdr` file in `Resources/`).
- `scripts/control.sh`, `scripts/make-app.sh` (the icon: [releases.md](releases.md)).
- Tests (what each covers: [docs/testing.md](../testing.md)): `ControlChannelTests`,
  `LaunchOptionsTests`, `SavedSettingsTests`, `SettingsDrawerTests`, `OrbitCameraTests`,
  `RunningTests`, `DateEntryTests` (in MechanismTests), `IdleWindowTests`, `CameraMoveTests`,
  `MomentsCommandTests`, `MomentLineTests` (in SceneTests), `ReadoutTests` (in MechanismTests), `AppReadoutTests` (the clock's date), `ReferenceImageTests`,
  and `ReconstructionOptionsTests` (the defaults pure 2021).

## Known limits

- One window.
- The drawers and the time bar can't be shown or hidden over the control channel, only at launch
  (`--views`, `--settings`, `--no-bar`) and in the window; `capture` shows neither, nor any
  floating panel, and the folds are not kept between launches.
- The web's Copy Link has no place on the Mac, which has no address to share.
- In a window too narrow for the stepped-up bottom row beside an open drawer (under about 950
  points), the time bar runs under the drawer.
- With the manual pointer reset saved, `--last-reset <date>` on its own is refused: the command
  line is checked alone first, so it still needs `--pointer-reset manual` (`--last-leap-step` the
  same, and `--sun-distance` with Carman & Di Cocco saved still needs `--moon-phase
  carman-di-cocco`).
- `--date` takes only the command-line form (`-204-05-12T13:21`): given at launch through `open
  … --args`, `205 BC May 12 13:21` stopped the window opening (step 8a).
- The date field reads the historians' form with the year first or last: `5 May 12` is read as
  AD 5 May 12, not 5 May AD 12. An era must stand next to the year, so `5 May 12 BC` is refused
  rather than read as 5 BC May 12 (step 14).
- While running, the panels' date, readings and slider are redrawn every frame.
- `capture` doesn't include the floating panels. It adds the credit and record of every exported
  picture ([export-credit.md](export-credit.md)), unless the window was started with `--credit off` (which covers `capture` only, not the
  window's movies).
- Not verified by a test, only by hand: the idle window drawing again after a change (checked
  2026-12-13: view, lettering and explode reached the screen); how the drawers look and read, and
  their clicks (checked by screenshot at step 79d: both drawers, Explode and its slider, Gears from
  the front and the back, Half and Facing, the calibration fold and its "pointers by hand", b1's
  switch, Export Video's button, a drag beside an open drawer; Restore Defaults, About and the
  Sun distance not clicked); how dragging, shift-dragging, right-dragging, scrolling and pinching feel (the crank knob
  too), and how a camera move's easing feels; the floating panels' look and clicks (checked by
  screenshot at step 79c: Live, the slider, Play/Pause, folding, the train pill's ✕, Explode,
  the narrow layout; "Reset needed" and "Calendar ring off" not seen); the View, Mechanism and
  Moments menus' items and the time bar's Moments button
  (each runs a command the tests cover); whether the bronze and the studio
  light look right to the eye.

## Decisions

- **The window draws only when its picture changes** (2026-12-13): on every
  display refresh while the date runs or the exploded view or cutaway eases (`Viewer.isMoving`),
  and otherwise once for each change to what the viewer shows, found by observing what each frame
  reads (`MechanismView`). Idle, the window used 33% of a core before and 0% after (M4 Max);
  `IdleWindowTests` checks when the viewer counts as moving. A new animation that changes the
  picture without a command must be counted in `Viewer.isMoving`, or the window stops at its
  first frame.
- Every action runs without the window, from the command line or over the control channel, a
  local socket driven by `scripts/control.sh`; no MCP server (owner, 2026-12-06).
- The named views 400 mm from b1, to fit the gearing.
- **The window opens at the web's three-quarter view, eases between views, and turns for
  Explode and an opening cut** (owner, 2026-12-15, the plan's step 79b): the two apps look
  and move alike. `--render` and `--video` keep the front, so stored pictures and every
  reference image stay as they were. The control channel's `view` eases as a click does, as
  `explode` always has; `CameraMoveTests` drives it with the test's clock.
- **`view three-quarter`** (recommended, owner OK'd, 2026-12-15, step 79b): without it, once
  Front is clicked the opening view is reached only by dragging; the web takes the same word.
- **The web's layout on the Mac** (owner, 2026-12-15; step 79c): the window's panels are the web
  viewer's corners, time bar and readings card, in SwiftUI, every control still a
  `ControlCommand`. The Mac-only controls stay on the panels too (owner, 2026-12-15): Side and ¾
  beside Front and Back, the day, month and year steps beside the date. The web's speed slider
  replaced the speed menu and three play buttons, and Play starts at 1 week a second, as the
  web's (recommended, owner OK'd, 2026-12-15). Now and Epoch left the bar for Live and the
  Moments' 205 BC (both still in the Mechanism menu). The side panels step up by their own
  sizes (SwiftUI's ViewThatFits), not a fixed width as the web's 1440 px, so an open drawer is allowed
  for.
- **The web's drawers on the Mac** (step 79d, in the plan the owner approved, 2026-12-15): the
  two-tab Settings inspector became the web's Views and Settings drawers, floating over the
  picture rather than a column beside it, so the mechanism keeps its size, as on the web. The
  Mac-only Finishes and Age went to Views and Export Video beside the two buttons (owner,
  2026-12-15). The Settings drawer takes the web's order, the machine first and folded how it was
  set, in place of the 2021 model first and Alternative reconstructions folded (recommended,
  owner OK'd, 2026-12-15): the choices still say "2021 model", "correction" or "hypothetical". b1's
  angle on the readings card is a setting, `b1`, off by default as on the web (recommended,
  owner OK'd, 2026-12-15), kept between launches as the web keeps it.
- **Live is a command** (step 79c): `live` shows now and runs a second a second, and any other
  move of the date ends it, as the web's Live; the shared Moments' Today runs it, so Today goes
  Live on both, and the web takes the same word.
- **Moments are lines of commands, shared** (step 79b, from the step-79 review): the list,
  each line's commands as the control channel's words, and the Layers presets' plate sets are
  Scene's (`MomentLine`, `Plate.Layers`, `Plate.fromFront`), so the Mac and the web run the
  same list; `MomentsCommandTests` checks every line's words parse. `moment` moves only the
  date, as the web's does, and `jump` runs a line; a jump's commands are not saved
  (`SavedSettings`), as the web keeps none of them.
- The drawers are in the window, not macOS's separate Settings window: these settings change what
  the machine shows, so it stays in view beside them (owner, 2026-12-07).
- Settings are kept between launches, the command line winning for one launch and never saved, so
  where a setting came from is always plain: the command line, else the last window. Only the
  window reads them, so `--render`, `--video` and `--readout` give the same result on any Mac
(`SavedSettingsTests/onlyTheWindowReadsThem`);
  `--defaults` and Restore Defaults are the ways back (step 12, owner, 2026-12-08). The manual
  reset and leap step don't keep their last moment: restored, it would often show "Reset needed"
  at once, since the window opens at now (owner, 2026-12-08).
- The defaults are pure 2021, the model of Freeth et al. 2021 and its supplement; every other
  choice is an alternative, labeled so in its words (owner, 2026-12-08). Opening a fold is not a
  command or a saved setting, as opening a drawer isn't.
- Opening or closing a drawer is not a command: it changes how the window looks, not what it
  shows, and every setting inside it is one (step 8b). `--views` and `--settings` open one at
  launch, so a drawer can be looked at without clicking. Hiding the time bar is the same kind of
  switch, with `--no-bar` at launch; Settings is also reached by View → Show Settings or ⌃⌘I, the
  shortcut Foldscape uses (owner, 2026-12-07), and Views by ⌃⌘V.
- **Two menus** (owner, 2026-12-10; step 55): the View menu holds how the machine is
  seen, in groups (faces; evidence and hypothetical parts; what is drawn; the ways inside; the
  window's drawers and bar), and a Mechanism menu the actions on the machine (the date, running,
  the hand resets); the drawers split the same way since step 79d. The Mechanism menu gives the steps and Run no keys, so the date field keeps
  its arrows.
- Lepine's studio-lit drawing, its ambient occlusion and its shadow maps are adapted; its ray tracing and depth of
  field are not (owner, 2026-12-06; ray tracing dropped from the plan, owner, 2026-12-16).
- Edges smoothed by 4× multisampling rather than Lepine's temporal antialiasing: it needs no
  history between frames, so a window frame and `capture` are drawn the same way (step 1); a
  still averages 8 shifted passes on top (step 59).
- No keyboard controls for the date in step 1; the control channel was enough until step 8
  (owner, 2026-12-06). Step 8a added ←/→, ⇧←/⇧→ and space (owner, 2026-12-07).
- A run's moment is worked out from its start by `Running.moment(at:)`, never added up, and
  rounded to the millisecond so its fraction's denominator can't grow from run to run until
  Mechanism overflows (`RunningTests`, `ControlChannelTests/stepsRunsAndStops`; step 8a).
- Speeds up to ten years a second either way, so at 120 frames a second b1 moves less than a third
  of a turn a frame (chosen, step 8a). The bar's step "month" is a calendar month, not a lunar one
  (step 8a).
- The keys come through a window-wide key monitor, not the 3D view's own key handling, so they
  work after a click on a bar button; the 3D view takes keyboard focus at launch and on a click,
  or the date field would hold it and stop following the moment (step 8a).
- Panning as in Lepine: shift-drag or right-drag, chosen when the button goes down so pressing
  Shift mid-drag doesn't switch; the view turns about the panned point, and the named views
  recenter it, as the only way back. The limit, 200 mm from b1's center, reaches the back plate's
  bottom corners (about 185 mm) but can't lose the mechanism off screen (chosen; owner asked,
  2026-12-08).
- The named views look from 20° below rather than straight on: straight on, the flat bronze faces
  reflect one patch of the studio and read as a flat disc (step 1).
- The control channel ignores SIGPIPE for the whole process: setting `SO_NOSIGPIPE` on each
  connection didn't stop a hung-up client killing the app (step 1).
