# Single parts shown or hidden

## What it does

A debugging aid: draws only the parts named, or everything but them, so a part that others cover
can be looked at. The D-plate lies under the Strap with r1 and Venus's disk behind it; with
`parts only D-plate, D-plate letters` it is drawn alone.

![The gearing on b1's front with the Strap left out](single-parts.png)

(`--render single-parts.png --date -204-05-12 --plates cylinder --parts "hide Strap" --size 960x640 --credit off`.)

## How to use it

- Over the control channel, to a window started with `--control`:
  - `scripts/control.sh parts only D-plate, D-plate letters` draws only those;
  - `scripts/control.sh parts hide Strap, r1` draws everything but those;
  - `scripts/control.sh parts all` draws every part again.
- For a picture or a movie: `--render out.png --parts "hide Strap, r1"` (one argument, so in
  quotes), or the same with `--video`; `--parts all` is the default. A movie from the window
  draws the parts the window shows.
- The names are the ones `--connections` prints in its first column
  ([connections.md](connections.md)), with commas between. Capitals don't matter (`strap`). A
  name with a comma of its own (`Dial Plate catch, lower left`) is typed as it is.
- A name no part has is refused, with the names that contain what was typed: `parts hide
  d-plat` answers `no part is named "d-plat": did you mean D-plate, D-plate letters?`.
- The reply counts what is left: `parts hide Strap: 212 of 213 pieces drawn` with the plates
  hidden. A name can stand
  for several pieces (every `long pillar`), and all go together.

It works on top of the other view settings: the plates, the one train and the evidence view
choose their parts first, and the filter takes parts away from those. So `parts only Main Plate`
with the plates hidden draws nothing, and the reply says so: `…; not drawn now, whatever this
says: Main Plate`. A gear's label goes with its gear. In the exploded view a hidden part leaves
its gap: the parts left stay where the whole exploded view puts them.

Hiding a part doesn't change the date, the gearing or any reading: the part is only not drawn.

## How it works

- `PartFilter` is one of three values: all, only a set of names, or all but a set of names.
  `MechanismScene.shownParts` applies it last, after the evidence view's own filter, the labels
  and the exploded view, which works out its layers from the parts it is given: filtered
  earlier, hiding a part would move the others.
- Names are checked when the command is read, against every part in `Connections` with each set
  of options that changes which parts there are (`PartLabels.optionSets`), so a name is accepted
  even when the options in use don't draw it.
- A list is split at its commas; from each piece the longest run of pieces that makes a name is
  taken, which is how a name holding a comma is read.
- The window holds the filter in `Viewer.parts`; `capture` draws with it.

## Files

- The filter in `PartFilter`, applied by `MechanismScene`, in Scene; its text and how a list of
  names is read in `PartFilter.text` and the rest of that extension, in App, where `Viewer`,
  `ControlCommand`, `LaunchOptions`, `AntikytheraMain` and `Movie` take it, and `SavedSettings` keeps
  none of it.

- Tests: `PartFilterTests` (only and hide splitting the scene, every drawn part nameable, the
  list read, the command and `--render`, nothing kept between launches); `MovieTests`
  (a window movie draws and records the parts the window shows).

## Known limits

- Not in the window's menus or Settings panel: only the control channel, `--render` and `--video`.
- The flat drawings (`--layout`) and the printed lists (`--connections`, `--train`) don't take
  it: `--parts` is refused with anything but `--render` and `--video`.
- A part is hidden whole, by name: one of several pieces sharing a name can't be hidden alone.
- The cutaway's cut faces and the evidence tint are drawn for what is left; nothing is ghosted.
- Nothing in the window says that parts are hidden; `parts all` or `defaults` draws them again,
  and so does the next launch.

## Decisions

- One command with three forms, `parts only|hide|all`, as `plates` and `train` are, with
  `parts all` as the way back, instead of two commands `hide` and `only` (recommended, owner
  OK'd, 2026-12-11, step 38a).
- A debugging aid, not a window feature: no menu or panel control, not kept between launches,
  cleared by `defaults`. A picker for some 240 names is interface work of its own (recommended,
  owner OK'd, 2026-12-11, step 38a).
- The filter is applied after the exploded view has placed the parts, unlike the one train,
  which explodes on its own layers: a debugging aid must not move what it is used to look at
  (step 38a's review).
- Names are `Connections`' own, so a part that can be drawn can be named, and no second list of
  names exists to fall behind (step 38a).
