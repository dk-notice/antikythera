# The pointer reset and the reconstruction options

## What it does

When a spiral pointer's follower pin reaches the outer end of its slot, something has to bring it
back to the inner end for the next cycle. On the original, the user lifted it back by hand: the
whole pointer slid through its bracket [ASCE2014 §2.1]. The app does it one of two ways:

- **Automatic** (the default): the pin jumps back by itself the moment the cycle ends.
- **Manual**: the pin stops at the outer end of the slot, and the pointer with it, until you reset
  it. The readout and the window say "reset needed".

This is the first of the **reconstruction options**: one value holding every choice of
reconstruction a user can switch (`ReconstructionOptions`), passed into Mechanism with the moment.
The others: the calendar ring's leap step ([sun-and-calendar.md](sun-and-calendar.md)), the
Moon phase gearing ([moon.md](moon.md)), the calendar ring, 365 or 354
([lunar-ring.md](lunar-ring.md)), the planets' calibration and the Dragon Hand
([planets.md](planets.md)), the time, faithful or re-anchored ([re-anchor.md](re-anchor.md)),
the Moon phase cylinder's arrangement ([moon-cylinder.md](moon-cylinder.md)) and the crank's
knob, wood or bronze ([crank.md](crank.md)).

## How to use it

```
.build/release/Antikythera --readout --date -185-09-01 --pointer-reset manual --last-reset -204-08-25T12:00
.build/release/Antikythera --render stuck.png --view back --date -185-09-01 --pointer-reset manual --last-reset -204-08-25T12:00
.build/release/Antikythera --view back --pointer-reset manual --control      # the window, in manual
```

The first prints, among its lines:

```
pointer reset: manual, last reset -0204-08-25 12:00:00 UT
metonic: year 19, month XII Apellaios; cell 235 of 235, 1.0000 through; reset needed, stopped at the outer end of the slot
saros: cell 223 of 223, 1.0000 through; reset needed, stopped at the outer end of the slot
saros glyph: none until the pointer is reset
```

`--pointer-reset manual` alone counts as freshly reset at `--date` (`--from` for `--video`) (the pointers stand where
automatic would put them); `--last-reset <date>` says when it was last done. Both work with the
window, `--render`, `--video` and `--readout`; `--glyphs` and `--layout` refuse them.

In a running window:

```
scripts/control.sh pointer-reset manual     # manual, counting as reset at the date shown (from auto;
                                            #   already manual, the last reset is kept)
scripts/control.sh date -185-09-01          # past the cycles' end: both pointers stop
scripts/control.sh reset                    # lift them back: the last reset becomes now
scripts/control.sh pointer-reset auto
```

The replies, in a window started at the epoch: `pointer-reset manual, last reset -0204-05-12 13:21:00 UT`, `pointer-reset
automatic`, `reset spiral pointers at -0185-09-01 00:00:00 UT`, and in automatic `pointer reset
is automatic: nothing to reset`.

In the window, Mechanism → Reset Spiral Pointers (⇧⌘R) does what `reset` does, and an orange line
under the date names the pointers that need it. The Settings panel's "Spiral pointers' reset" group
switches between automatic and by hand, and in manual has a Reset Spiral Pointers Now button
([window-and-commands.md](window-and-commands.md#the-settings-panel)).

## How it works

The window (or the command line) keeps the **moment of the last reset**. Mechanism counts how
many cells each spiral pointer has turned through since the start of the cycle running at the
epoch, without wrapping (`BackDials.metonicCellsSinceStart`, `sarosCellsSinceStart`), and splits
that into a cycle number and the cell within it (`BackDials.spiralReading`):

- the moment is in the same cycle as the last reset: the pointer runs freely, reading exactly as
  automatic;
- in a later cycle: stopped at the outer end, reading exactly 235 (or 223) cells, the end of the
  last cell (`SpiralStop.outerEnd`);
- in an earlier cycle (the date went back before the reset): stopped at the inner end, reading 0
  (`SpiralStop.innerEnd`).

A reset records the moment shown as the last reset. A pointer that wasn't stopped stays where it
was, since its cycle hasn't changed; a stopped one goes to where the gearing puts it now. One
moment serves both spirals.

The follower's place for a reading of exactly 235 or 223 cells is the slot's outer end
(`BackDialLayout.Spiral.followerPoint`), so the 3D pointers and the readout follow without any
change of their own.

## Files

- `Sources/Mechanism/ReconstructionOptions.swift`: the options value and `PointerReset`
- `Sources/Mechanism/BackDials.swift`: `spiralReading`, `SpiralStop`, `metonicStop`, `sarosStop`
- `Sources/AntikytheraApp/LaunchOptions.swift` (`--pointer-reset`, `--last-reset`),
  `ControlCommand.swift` and `Viewer.swift` (`pointer-reset`, `reset`), `AntikytheraApp.swift`
  (the menu item, "Reset needed"), `Sources/Mechanism/Readout.swift` (the `pointer reset` line, "reset needed")

- Tests: `PointerResetTests` (automatic the default; manual free within the reset's cycle,
  stopped at the outer end after it and the inner end before it; a reset back to the gearing),
  `ReadoutTests/theReadoutSaysWhichPointersNeedAReset`,
  `LaunchOptionsTests/pointerResetTakesAModeAndALastReset` (and its misuses refused),
  `ControlChannelTests/pointerResetAndResetCommands`.

## Known limits

- **The rest of the mechanism runs on.** On the original, a pin at the end of its slot would jam
  the gearing, and the crank would stop until the pointer was reset. A date can't be stopped, so
  only the stopped pointer stops: the other spiral pointer, the small dials and the gears carry
  on. So the Exeligmos dial's hours can belong to a different Saros cycle from the stopped Saros
  pointer's, and no glyph dates are given while it is stopped.
- **Both pins at the meeting point.** The two slots meet at their outer ends, so with both pointers
  stopped there the two pins are drawn in the same place; on the original they would have
  collided.
- Not verified by a test: the window's orange "Reset needed" line and the Mechanism → Reset Spiral
  Pointers menu item (enabled only in manual). `capture` leaves out the window's text and menus,
  so these need checking by hand.

## Decisions

- Manual stops the pin at the slot's end, and the pointer with it; the gearing
  behind it runs on, since the date is the input and can't be held (step 5c).
- The window keeps the moment of the last reset, as a field of the options value
  (`PointerReset.manual(lastReset:)`); one moment for both spirals, since resetting a pointer that
  isn't stopped doesn't move it (step 5c).
- Switching to manual counts as a reset at the moment shown, and so does `--pointer-reset manual`
  without `--last-reset`, so turning manual on never moves a pointer (step 5c).
- A stopped Saros pointer gives no glyph dates: which cycle its cell belongs to is lost until the
  reset (step 5c).
- A stopped spiral pointer reads exactly 0 or its cell count (`PointerResetTests`).
