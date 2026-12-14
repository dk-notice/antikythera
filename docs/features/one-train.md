# One train at a time

## What it does

Picks one output, a pointer, ring or sphere, and shows only the parts that turn it, from the
crank's knob onwards, with the shafts and tubes they turn on. Everything else is hidden. Inside
a planet's, the true Sun's or the nodes' tube that means the central arbor too, standing up past their
rings to the Moon pointer, as it does in the machine. `--train <output>` on its own prints the same
train as a list, crank first, with each part's teeth, what drives it, what holds it and how fast it
turns.

![The Saros dial's train from the back: the crank, b1, the l, m, e3/e4, f and g arbors and the
Saros pointer](one-train.png)

(`--render one-train.png --date -204-05-12 --view back --train saros --size 960x640 --credit off`.)

The outputs: `sun` (the true Sun's golden sphere and its rays), `date` (the Date pointer), `moon` (the Moon
pointer and its phase sphere), `nodes` (the Dragon Hand, when fitted), `mercury`, `venus`, `mars`,
`jupiter`, `saturn` (each ring with its stones), and the back dials `metonic`, `saros`, `exeligmos`,
`games` and `callippic`. A train with a hypothetical gear is labeled "(hypothetical)": the planets',
the nodes', the true Sun's, the Callippic dial's and the Moon's, whose phase device starts at b0 or at Carman & Di Cocco's
input gear.

```
$ .build/release/Antikythera --train mars
Mars (hypothetical): its train from the crank (docs/features/one-train.md)
Turns a year: for one turn of b1 (365¼ days), positive clockwise seen from the front.

Part                   Teeth  Driven by                       Held by               Turns a year      Days a turn
crank knob                    by hand                         crank axle            223/48 (4.6458)   78.62        about its own axle
…
b1                     223    meshes with a1                  fixed tube            1                 365.25
long pillar                   turns with b1                   b1                    1                 365.25
Circular Plate                turns with long pillar          long pillar           1                 365.25
…
fixed gear 56          56     fixed                           Sub-Plate             0                 fixed
gear 64                64     meshes with fixed gear 56       gear 64 arbor         15/8 (1.8750)     194.80
…
Mars 80                80     pin and slot: Mars pin          Mars stud             417/284 (1.4683)  248.76       on average
Mars output gear 80    80     meshes with Mars 80             Mars output tube      151/284 (0.5317)  686.96       on average
…
Mars stone                    turns with Mars ring            Mars ring             151/284 (0.5317)  686.96       on average
Mars opposition stone         turns with Mars ring            Mars ring             151/284 (0.5317)  686.96       on average
```

The ring's 151/284 turns a year is Mars's mean motion: one turn less its 133 synodic cycles in 284
years.

## How to use it

- In the window: the Settings panel's **One train** group, or View → Show Train. "All parts"
  shows the whole machine again. The label in the window's corner names the train shown.
- Over the control channel: `scripts/control.sh train saros`, `… train all`.
- Pictures and movies: `--render out.png --train moon`, `--video … --train venus`; `--train all`
  draws every part.
- As text: `--train <output>`, with `--moon-phase` (and `--sun-distance`), `--calendar-ring`,
  `--dragon-hand` and `--moon-cylinder`, the only options that change which parts there are.
- As a flat drawing: `--layout <file.svg> --train <output>`, each gear's pitch circle where it
  stands, labeled with its name and teeth, and the same table below
  ([layout.md](layout.md#how-it-works-one-train)).

The train chosen in the window isn't kept between launches: the window opens on the whole machine.
`nodes` needs the Dragon Hand fitted; taking the hand off while its train is shown shows every
part again.

The mean Sun's bar is drawn with its forked end, a piece named apart for the exploded view
(`Trains.drawn`). The other view settings still apply to what's shown, and the exploded view pulls the train's own
layers apart ([exploded-view.md](exploded-view.md)). A planet's gears stand between the Circular
Plate and its ring, so from either face the plate or the ring covers them: hide the plates
(View → Plates, `--plates none`) or look from the side.

## How it works

- **A train is worked out from the connection audit** ([connections.md](connections.md)), never
  typed in: Mechanism's `Trains` starts at the output's parts and walks back. From each part it
  follows what drives it (the gear it meshes with, the part it turns with, the pin in its slot) and
  what carries it round. The front trains are epicyclic: Mercury's 72 turns because b1 carries it
  round the fixed 51, so b1 is in Mercury's train though nothing meshes with it. A holder is
  followed only when it moves and carries the part round:
  - **Fixed holders** (the plates, the fixed tube, the sub-plate) are left out: they hold the
    train but don't move it.
  - **Bearings** are left out: the nested tubes on the central axis (Venus's tube turns on
    Mercury's) and the back arbors (e3 turns on arbor e, e2's). Following them would bring in another
    output's train.
- **The order** is a walk back from the output, so each part comes after what carries it and what
  drives it, one branch at a time: the crank first, a fixed gear just before the gear that rolls
  round it, an arbor just after the gear fixed to it.
- **The turns** come from the teeth as exact fractions, per turn of b1 (a year). A mesh between two
  gears whose axes stand still in some frame turns the driven gear −(driver / driven) times the
  driver relative to that frame [F2021-SI §4.1.3]. The frame is b1 for every gear on b1's front and
  on the Circular Plate, the e3/e4 table for k1 and k2, the Moon phase cylinder for Carman &
  Di Cocco's pin gear, and the fixed frame for the rest.
  - **The crank** turns 223/48 of a turn per turn of b1, about its own axle, which lies across
    b1's.
  - **q1** is a crown gear on an axle along the Moon pointer. It turns by b0's turns relative to
    the pointer, 20 teeth to 20, so the phase sphere turns once a synodic month relative to the
    pointer. Under Carman & Di Cocco's gearing their slot gear turns it from the other side,
    to the same turns.
  - **A pin in a slot** passes the turns on unevenly, so every part after one is marked "on
    average". Where the slot's axis stands inside the pin's circle (k2 beside k1, each superior
    planet's slot gear beside its pin gear, Carman & Di Cocco's slot gear over theirs), the slot keeps the pin gear's mean turns. A follower
    on the central axis, with the pin's gear carried round it (Mercury's, Venus's, the true
    Sun's), only swings to and fro about b1, so on average it turns with b1.
- **The window, `--render` and `--video`** draw the scene as usual, then keep only the train's
  parts and the shafts and tubes they turn on (`Trains.drawn`, `MechanismScene.parts(at:…train:)`),
  so no gear floats: shaft l joins the Metonic train's l1 and l2, the fixed tube holds the 51
  and b1 and b2, which turn on it (so it is drawn with every train),
  and each nested output tube is drawn with the tubes inside it, in to the central arbor, which
  is one shaft from b3 to the Moon phase cylinder and is drawn whole. Only holders
  are followed there, never drives, so what else turns on a shaft isn't drawn. The plates and
  the case that hold a part (the back plate, the Main Plate under the arbors and the fixed tube, the sub-plate, the case
  round the crank's axle)
  aren't drawn with a train, whatever the plates setting. The name set is worked
  out once per train and options, not every frame.

## Files

- `Sources/Mechanism/Trains.swift`: the outputs, each train's parts in order, their turns, and
  which trains are hypothetical.
- `Sources/AntikytheraApp/TrainListing.swift`: the `--train` text, its rows (which the flat
  drawing reuses) and the labels.
- `Sources/Scene/MechanismScene.swift`, `Sources/AntikytheraApp/Viewer.swift`, `Sources/AntikytheraApp/ControlCommand.swift`,
  `Sources/AntikytheraApp/LaunchOptions.swift`, `Sources/AntikytheraApp/AntikytheraMain.swift`, `Sources/AntikytheraApp/Movie.swift`, `Sources/AntikytheraApp/SavedSettings.swift` (the train
  not kept), `Sources/AntikytheraApp/SettingsPanel.swift` (`TrainPicker`), `Sources/AntikytheraApp/AntikytheraApp.swift` (View →
  Show Train).

- Tests: `TrainsTests` (`endsAtTheRateTheModelGives`: each output's turns, link by link, at the
  model's rate; `startsAtTheCrankAndFollowsTheDrives`, `carriersAreInTheTrain`,
  `bearingsAndFixedHoldersAreLeftOut`, `crankAndPhaseSphereTurnAboutTheirOwnAxles`,
  `dependsOnTheOptions`, `hypotheticalTrains`), `OneTrainTests` (`eachTrainDrawsExactlyItsParts`
  with every set in `OneTrainTests.optionSets`, `nothingInATrainFloats`, `trainCommand`,
  `renderDrawsTheTrainAskedFor`, `launchOptions`, `printsEachPartOfTheTrain`,
  `trainIsNotKeptBetweenLaunches`).

## Known limits

- Some parts are drawn with a train but `--train` doesn't list them: they drive and carry
  nothing, so no chain reaches them, and `Trains.drawn` adds them by hand. With the mean Sun
  bar, its fork; with k2, the bridge over k2, its lug, e4's ring and the piece that closed k2's
  slot; with d1, the bridge over d1 (support and top); with e3, the block beside k1 and its peg;
  with each superior planet's stud, the pin across its end.
- Parts not in the train are hidden, not dimmed: the renderer draws nothing see-through. A ghosted
  look is step 82 in [plan.md](../plan.md).
- A back pointer is shown without its dial's scale: the back scales are one part on the back plate,
  which no train carries. The same holds for the front dial's scales.
- From the front, a planet's ring (and from either face, the Circular Plate) covers its gears; hide
  the plates or look from the side.
- The plates and the case, which hold some of a train's parts, aren't drawn with it.
- Not verified: how the picker and the View menu look and feel in the window.
- The train tests don't check that a train's parts touch where they meet in 3D: that is the
  layout tests' business, as for the connection audit.

## Decisions

- The trains are the audit's drive links plus the holders that carry a part round, so a train
  can't disagree with `--connections` and is never typed in twice (owner, 2026-12-08, with the
  step 15 proposal).
- The rest is hidden, not dimmed: dimmed opaque parts would still block the view, and see-through
  parts need renderer work, parked as an idea (owner, 2026-12-08, step 17 proposal).
- Turns are per turn of b1 (a year) with the period in days, not per crank turn, which would mix
  in the crank's arbitrary 223/48 (owner, 2026-12-08).
- The train shown isn't kept between launches (owner, 2026-12-08).
- The Moon's train ends at the Moon pointer and the phase sphere, so it holds both the pointer's train and the phase
  device's (owner, 2026-12-08).
- Shafts and the nested tubes are bearings, not carriers: following them brought the Moon's input
  (e2, d, c) into the Saros train (step 17). They are still drawn under the train's gears, so
  pulled apart a fixed pair (l1, l2) stays joined (owner, 2026-12-08, after step 19a).
- Each output's train is worked out by `Trains` from `Connections` (drives, plus holders that
  carry a part round; bearings, the back shafts and nested tubes, and fixed holders left out),
  never typed in; its turns come from the teeth and must end at the rate the model gives that
  output (`TrainsTests/endsAtTheRateTheModelGives`). A new part or holder must keep each train
  drawing exactly its parts and the shafts and tubes they turn on (`Trains.drawn`,
  `OneTrainTests/eachTrainDrawsExactlyItsParts`, `nothingInATrainFloats`).
