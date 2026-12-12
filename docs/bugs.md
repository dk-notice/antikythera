# Bugs

<!-- template:start intro -->
Known faults that are not fixed yet. A small one can be fixed in a `/light-step` session; a
bigger one gets a `/next-step` session of its own ("Kind of session" there). An entry says what
was seen, where and when, whether it has been reproduced, and a first guess at the cause. A
fixed bug is deleted from here in the commit that fixes it. Limits accepted on purpose are not
bugs: they are under "Known limits" on the feature's page in
[features/](features/).
<!-- template:end intro -->

- **A GPU error once failed two rendering tests** (2026-12-07, `scripts/test.sh` on `main` after
  step 7a's merge, run while another program was building): `ReferenceImageTests` (front-quarter-year)
  and `ControlChannelTests/refusesWhatItCantRunAndKeepsListening` threw "The GPU couldn't finish
  the frame: Discarded (victim of GPU error/recovery)" (`kIOGPUCommandBufferCallbackErrorInnocentVictim`).
  The next run passed all 202 tests; not reproduced. First guess: another process's GPU work faulted
  and macOS reset the GPU, discarding our command buffer. If it recurs, consider having
  `scripts/test.sh` say so plainly, or retrying a frame discarded as an "innocent victim".
- **Plate labels are uploaded in a different order each launch** (**Planned: the light session before step 50**; 2026-12-08, found during the
  cleanup before step 23): `PartLabels.build()` loops over `Dictionary(grouping:)`, whose order
  changes from process to process, so the plate- and bracket-label meshes get different mesh
  handles on each run. Nothing on screen changes; reproduced by dumping the scene's draw items in
  three runs of the same build. It only matters to a check that compares handles across runs. Fix:
  in `build()`, walk `fitted` in order of first appearance and look each group up in the
  dictionary; and in `fit()`, put each part's pieces in a fixed order (they come from a `Set`,
  also unordered), or `fitted` itself still changes order.
- **In the exploded view the Main Plate passes through its battens, and the Back Cover's bolts
  through the walls** (**Planned: step 43**; 2026-12-09, step 24's fresh-eyes review; measured): the case, its battens
  and rails stay with b1 (`ExplodedView.anchors`) while the Main Plate, a layer behind b1, moves
  back, through the battens behind it (x 74 to 85.5 against the plate's edge at 79) and, at the
  end, into the back plate's ledge, which its top and bottom edges overlap. As measured before
  step 33 moved these depths: the plate from −9.25…−7.25 mm assembled to −21.25…−19.25 fully
  apart, the battens at −13.25…−9.25, 1.3 mm into the ledge at −22.95…−19.95; since step 33 the
  plate is at −7.4…−5.4, the battens at −11.4…−7.4 and the ledge at −16.9…−13.9, the
  fully-apart figures not measured again. Moving the battens
  with the plate only takes them into the ledge sooner. The Back Cover's engaged bolts likewise
  go back with the cover through the wood behind their slots, which stay. The test that no part
  passes another skips every part in `anchors`, so none of this fails. To decide: how the case
  should come apart (say, the Main Plate and battens out of the front, or the ledge with the back
  plate, or the bolts drawn back when apart), then extend that test to the anchored parts.
- **Nothing checks the turning parts against the case's walls** (**Planned: step 43**; 2026-12-09, step 24's
  fresh-eyes review; a test gap, no fault seen): `CaseTests/nothingThatTurnsTouchesTheWood` takes
  the back gears only. Since step 23b the walls run on behind the back plate, where the back
  pointers turn (today the spiral pointers' arrow pins reach about 75.2 mm from
  their axes, the nearest wall 85 mm away, so clear), and the
  front's parts are checked against the rails' height only. A longer pointer or a ring moved out
  would reach a wall unnoticed. Fix: check every drawn turning part's box, over the dates and
  option sets `CoverClearanceTests` uses, against the box's inside, the ledge and the battens.
- **The window redraws 120 times a second while nothing moves** (**Planned: the light session before step 50**; 2026-12-10, an outside review,
  checked in the code): `MechanismView.swift` sets `preferredFramesPerSecond = 120` and never
  pauses, so `draw(in:)` rebuilds the scene and renders both passes (4× multisampled, then tone)
  every frame even when the date is stopped and the camera still. Nothing looks wrong; it keeps
  the GPU busy and costs a laptop's battery. Not measured. Fix: `enableSetNeedsDisplay = true`
  and `isPaused = true` when idle; draw continuously only while running, cranking, orbiting or
  while an exploded-view or cutaway ease is under way, and ask for one frame on any other
  change to the viewer. Check that running, dragging and the eases stay smooth.
- **A part label's row can change between runs on a tie** (**Planned: the light session before step 50**; 2026-12-10, an outside review,
  checked in the code): `PartLabelShape.swift:165` tries the rows either side of the middle from
  a `Set`, whose order changes from process to process, so on an exact tie in distance (the
  strict `<` at line 170) the label can sit in a different row from run to run. Not seen on
  screen. Separate from the `PartLabels.build()` ordering entry above. Fix: try
  `[middleRow - step, middleRow + step]` in that order.
- **The two spiral pointers can be drawn through each other** (**Planned: step 43**; 2026-12-11, step 35's review; not
  reproduced in a render, read from the code): the two slots end at one point, and under the
  manual pointer reset a pointer whose cycle has ended stops there until it is reset
  (`BackDialLayout.followerPoint` at a reading of `cells`). With both waiting, the Metonic and
  the Saros pointer's tips, arrow pins and the ends of their bars stand in the same place. So
  before step 35 too (the two bars shared a depth); the turned-down tips make it plainer. With
  the automatic reset it needs both cycles to end within about half a month of each other. To
  decide in step 43's proposal: what the original did there (nothing published says), or leave
  it as a known limit.
- **The D-plate's letters "ME" read mirrored from the front** (proposed for the light session
  before step 46, not yet agreed; 2026-12-11, step 38a's check; seen in a window with `parts
  only D-plate, D-plate letters`, `view front`, `camera 0 0 70 -20 15 0`, `capture`): they are
  on the plate's front face, the one against the Strap, and seen from the front the E's arms
  point left and the M comes second. Not seen before: the Strap covers them. First guess: the
  letters are laid out as for a face read from the back, or turned by `onB1` in a way that
  flips them (`FrontGearTrains`, `FragmentD.letters`). With English lettering ("45") not
  looked at.
- **In the exploded view Mercury's two arbors reach on past the Strap** (fits step 43, proposed
  there, not yet agreed; 2026-12-11, step 38's review; seen the same day in `train mercury`, `explode 1`, from the side): since step 38 the
  40's and the 20's arbors end 1.0 mm in front of the Strap, inside the depth of the Circular
  Plate's first layer, and `ExplodedView` stretches a joining part to every layer its span
  reaches. Fully apart, each end stands about 2.5 to 3 mm in front of the Strap (measured on the
  picture against the tubes, roughly), not the 1.0 mm it has assembled, as if it held
  something in that layer. First guess at a fix: an end that pokes through a plate keeps its
  length beyond it.
- **In the exploded view the first three layers on b1 don't come apart** (fits step 43, proposed
  there, not yet agreed; 2026-12-11, step 38's review; older than step 38; seen the same day in
  `train moon`, `explode 1`: the mean Sun's bar and its fork stay on the spoke, astride the block, while the Moon's tube and gear go forward):
  Spoke D's block is a layer part 5 mm tall, and its depth overlaps the fixed gears', the 49
  and 62's and the mean Sun's bar's, so `ExplodedView` merges them into one layer. The bar's
  fork (step 38) spans the same depths. First guess at a fix: the block and the fork move with
  what they are fixed to (`ExplodedView.anchors`) rather than making a layer.
