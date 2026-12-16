# The design lock

## What it does

Freezes the drawn model. Every drawn part has one line in a stored manifest, and a test fails
when the drawn model and the manifest differ: a part moved, grown, shrunk, re-cut or reshaped,
a part added or gone. A change to the design is then deliberate, approved the way a reference
picture is: a locked item changes only for a blatant error (a collision, a wrong or missing
part) by the owner's dated decision (`CLAUDE.md`, "Fidelity"). The git tag `design-lock` marks
the commit the lock started from. The lock replaced a second fidelity batch: the bar was no
blatant errors, then stop (owner, 2026-12-12), so the remaining guesses stay as drawn, each
tagged `chosen` in the code (`scripts/count-chosen.py` counts them).

- **Locked:** every tooth count, module and arbor; the trains, the epoch and the planets'
  calibration; every arbor's place and every part's depth; every part's size and shape (gears,
  tubes, arbors, spokes, plates, pillars, pins, rivets, bridges, blocks, pointers, the Moon
  phase cylinder, the crank knob); the frame and the case; the dials' scales, spirals, cells,
  glyphs and inscriptions with their letter sizes and places; the hypothetical parts as
  designed; the list of fittings left out (each feature page's "Known limits"); and the
  reconstruction options and their defaults (no option is added or removed). The manifest holds
  the drawn parts; the trains, epoch and options are held by the Mechanism tests and
  `ReconstructionOptionsTests`.
- **Not locked:** materials, finishes, colors, lighting and age; labels, the camera, views, the
  window and its controls; exports, the web version (its core is built and checked against the design manifest, [web-core.md](web-core.md); its renderer is still to come) and everything else that draws the locked
  parts without changing them.

A line of the manifest (`Tests/SceneTests/References/design-manifest.txt`):

```
Callippic pointer | 1 | 21.48 55.44 -20.20 | 27.18 68.76 -19.20 | 192 | 42.67
```

The part's name as `--connections` prints it; how many pieces carry the name; the box round
them, lowest and highest corner (x y z, millimeters); their triangles; their volume (mm³).

## How to use it

```
.build/release/Antikythera --design-manifest > manifest.txt   # the drawn model's manifest
scripts/test.sh DesignLockTests                               # compare it with the stored one
```

`--design-manifest` takes no other option: it always describes the lock's model. When the test
fails it lists each changed part, the stored line and the drawn one, and writes the drawn
model's manifest to `build/design-manifest.txt`. If the change is meant and the owner agrees
(a blatant error fixed by the owner's dated decision, a rename, or a fix that changes only how a part is measured, as when the display rings' inside-out arms were turned the right way out and their volume rose: owner, 2026-12-13), copy that file over the
stored one and commit it with the change. A change shared by every setting is listed once,
under the default.

## How it works

`DesignManifest` draws the scene at the epoch (−204 May 12, 13:21 UT) with every plate, the case,
the Earth's dome and both covers shown and the inscriptions' restored letters on, and groups the drawn parts by name. The
first section, "default, Greek", lists every part. Each later section is a setting that changes
what is drawn: every combination of the 354-day ring, Carman & Di Cocco's gears, Wright's
cylinder and no Dragon Hand (combinations too, as one option can shift another's parts: the
front's stack rises by both the lunar ring's lift and the Dragon Hand's), then English
lettering. Each lists only the lines that differ from the default, or "not drawn".

What each number catches:

- **The box** (the mesh's own box carried to where it stands, its eight corners boxed again): a
  part moved or resized. At the epoch, so a train that turns differently moves its parts' boxes
  too.
- **The triangles:** a part re-cut, a tooth or a hole added or taken away.
- **The volume** (the signed volume of the triangles, exact for a closed mesh facing out, as every drawn
  mesh is: `CutawayTests/everyDrawnMeshIsClosed`): a wall or hole changed inside the same box.

The test reads the stored file back into tables, fills each section in from the default, and
compares part by part: counts exactly, boxes and volume within 0.011 (a hundredth plus a little,
so a number rounding the other way after a compiler update doesn't fail; a large part's volume
within a millionth of itself). It also checks that every entry of `PartLabels.optionSets` has a
section, so a new setting that draws new parts can't stay outside the lock (a new
option is added to the combinations by hand).

Everything is measured from Scene's own meshes, with no GPU (since step 72), so the test runs in
`SceneTests` and the web version can compute the same manifest. The numbers are written as C's
`printf("%.2f")` writes them (`DesignManifest.twoPlaces`), as the stored file was.

## Files

- The settings, the measuring, the text, reading it back and the differences in
  `DesignManifest`, in Scene; `--design-manifest` read by `LaunchOptions` and run by
  `AntikytheraMain`, in App.
- The approved manifest: `Tests/SceneTests/References/design-manifest.txt`.

- Tests: `DesignLockTests` (the drawn model against the approved manifest, each kind of
  difference listed, the numbers written as `printf` wrote them), `LaunchOptionsTests` (the
  option stands alone).

## Known limits

- A change under 0.01 mm isn't caught (the owner's bar: under 1 mm isn't worth a step).
- A part reshaped with the same box, triangle count and volume isn't caught.
- Turning parts are measured at one moment: a train's ratio changed so that every part lands
  where it stood at the epoch isn't caught here (the Mechanism tests hold the ratios).
- Materials, colors, labels and views aren't in it, as they aren't locked.

## Decisions

- One generated line per part name, not a hand-written list of every size with its source tag:
  the tags stay in the code's comments, where the parts audit checked them; the manifest only has
  to notice a change (recommended, owner OK'd, 2026-12-12, step 53).
- The volume added to the box and triangle count, so a thicker wall or a wider hole with the
  same outline fails (recommended, owner OK'd, 2026-12-12, step 53).
- Later settings list only what differs from the default, so the file stays short and a
  change to one setting reads at a glance (step 53).
- **The drawn letters re-approved** (owner, 2026-12-14, step 69): when the project's own font
  reader replaced Core Text and Core Graphics, the four drawn letters (the thousand sign, the 6,
  both thetas) were worked out as closed outlines in code. Eleven lettering lines changed in
  triangle count or volume (by up to 0.02 mm³), no box moved, and the owner approved the new
  manifest after seeing the letters side by side ([lettering.md](lettering.md)).
- **Measured without Foundation or a GPU** (step 72): the manifest moved into Scene with the
  placing, its numbers written by Scene's own exact two-decimal writer in place of Foundation's
  `String(format:)`, rounding exact halves to even as `printf` does
  (`DesignLockTests/numbersAreWrittenAsPrintfWroteThem`). The stored manifest is unchanged:
  `--design-manifest` printed it byte for byte before and after.
- **The back dial scales split by dial** (owner, 2026-12-15, step 80a): one part became the
  Metonic, Saros, Games and Exeligmos Scales, so the guide can light one dial's scale alone. No
  line moved: the four parts' triangles add up to the old 14,364, their volumes to its 65.85 mm³,
  and their boxes fill its box; the manifest re-approved for the names only.

### Rules for changing a locked part

The design lock means no step changes these parts, so these rules matter only when the owner's
dated decision fixes a blatant error in one. Each names the test that holds it.

- Each back arbor has its own width (`BackLayout.shaftRadius(of:)`; `BackLayout.shaftRadius`
  is only the unmeasured ones'): a new hole, stub or label clearance reads the axis's own, and
  a wider arbor keeps `BackLayoutTests/noArborPassesThroughAGearOnAnotherAxis` passing. The
  fixed tube's width is its own too, not the innermost output tube's (`fixedPipeRadius`); a
  gear planted on its square joins `FrontGearLayout.onThePipesSquare`
  (`StrapHoleTests/theFixedGearsSquareHolesSitOnTheTubesSquare`). k2's slot through the rim
  may be no wider than a tooth's root (`GearShape.slotMouth` traps).
- k2 reaches past e4's inner edge, drawn at its measure since step 47, so it stands behind e4:
  a change to the table's depths keeps `BackGearMeshTests/tableGearsHitNothing` passing, and
  the block beside k1 `theBlockBesideK1HitsNothing`; a gear or shaft moved in front of the Main
  Plate near d keeps `FrameTests/bridgeOverD1ClearsWhatTurnsBesideIt` passing.
- A part put inside the Moon phase cylinder, or a change to q1's size, its hole or the rim's
  height, keeps `MoonPhaseAnomalyTests/gearsFitInsideTheCylinder` passing: Carman & Di
  Cocco's lower gears must pass at least 0.1 mm under q1's edge and above the rim's edge
  ([moon-cylinder.md](moon-cylinder.md) has the drawn gaps). A setting
  that draws parts of new names joins `PartLabels.optionSets`, or `parts only` won't know them.
- A new shaft, tube or post no longer than it is wide needs its name's kind in
  `ExplodedView.joiningKinds`, or it becomes a layer and holds layers together in the exploded
  view (nothing fails; look at a side view). A change to the back gears' depths or the spiral
  pointers' pins keeps `ExplodedViewTests/backGearsComeApartInTheDiagramsRows` passing (layers
  form at 0.45 of shared depth; the nearest cases are 0.41 and 0.50). A piece named apart from
  its part only so the exploded view can move it (the bar's fork) is added by hand in
  `Trains.drawn`, or one-train view drops it (`OneTrainTests/nothingInATrainFloats` holds the
  fork); so is a part that keeps another on and carries nothing (the bridge over k2, the
  studs' pins). A new piece of the case's wood joins `CoverClearanceTests.wood`.
- The Strap's hole and the D-plate's bearing are cut over r1's axis wherever r1 stands
  (`FrontGearTrains.strapMesh`, `dPlateMesh`; `StrapHoleTests`), and the arbor's tip must end
  inside the Strap (`FragmentDTests`): a step that moves r1 or the Strap's depth keeps both
  passing. The D-plate's lobe follows the idler 26, and the Strap has a hole for each arbor in
  `FrontGearLayout.strapBearings`, whose ends stand in front of it: a part put in the Circular
  Plate's first layer keeps `CircularPlateLayoutTests/nothingCollides` passing. A new pin or rivet on a part in a collision test joins that test's parts
  (`CircularPlateLayoutTests.parts` has the pillars' pins).
- Behind the Circular Plate the superior planets' layers keep the 2021 order and their modules
  the surviving gears' range (`CircularPlateLayoutTests/superiorLayersFollowThe2021OrderAtSurvivingSizes`),
  and Mars's pin gear, in a layer a1 reaches, stays inside a1's teeth
  (`CrankTests/a1ClearsWhatTurnsOnB1`): a part moved into layers 2 to 5 makes room some other way.
- A new back part deeper than the spiral pointers' brackets must move the Back Cover with it:
  the cover's place is `SpiralPointerFixing.reach` and 0.3 mm (`CoverClearanceTests` fails
  otherwise).
