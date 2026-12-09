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
- **Plate labels are uploaded in a different order each launch** (2026-12-08, found during the
  cleanup before step 23): `PartLabels.build()` loops over `Dictionary(grouping:)`, whose order
  changes from process to process, so the plate- and bracket-label meshes get different mesh
  handles on each run. Nothing on screen changes; reproduced by dumping the scene's draw items in
  three runs of the same build. It only matters to a check that compares handles across runs. Fix:
  in `build()`, walk `fitted` in order of first appearance and look each group up in the
  dictionary; and in `fit()`, put each part's pieces in a fixed order (they come from a `Set`,
  also unordered), or `fitted` itself still changes order.
- **In the exploded view the Main Plate passes through its battens, and the Back Cover's bolts
  through the walls** (2026-12-09, step 24's fresh-eyes review; measured): the case, its battens
  and rails stay with b1 (`ExplodedView.anchors`) while the Main Plate, a layer behind b1, moves
  back: from −9.25…−7.25 mm assembled to −21.25…−19.25 fully apart, through the battens behind it
  (−13.25…−9.25, x 74 to 85.5 against the plate's edge at 79) and, at the end, 1.3 mm into the
  back plate's ledge (−22.95…−19.95), which its top and bottom edges overlap. Moving the battens
  with the plate only takes them into the ledge sooner. The Back Cover's engaged bolts likewise
  go back with the cover through the wood behind their slots, which stay. The test that no part
  passes another skips every part in `anchors`, so none of this fails. To decide: how the case
  should come apart (say, the Main Plate and battens out of the front, or the ledge with the back
  plate, or the bolts drawn back when apart), then extend that test to the anchored parts.
- **The evidence view shows inferred catches and the whole case as surviving** (2026-12-09,
  step 24's fresh-eyes review; read in the code): `Evidence.part` classes `dialPlateCatch`,
  `backCoverCatch` and `caseWood` as surviving, and all four Dial Plate catches share one name,
  as do the Back Cover's four. One Dial Plate catch survives (lower left) and one Back Cover
  catch, which may belong to another plate [IAM2016 §3.2, §5.2]; of the box, wood from a side
  and the bottom [FJ2012 §1.4.1]. The page's own rule is that a part whose survival no source
  confirms is reconstructed. Fix: name the evidenced catch apart ("Dial Plate catch, lower
  left") with the other three reconstructed, the same for the Back Cover, through `Connections`,
  `ExplodedView.anchors` and the tests; the box is one mesh, so it stays tinted whole (a known
  limit of the evidence view) unless it is split.
- **Nothing checks the turning parts against the case's walls** (2026-12-09, step 24's
  fresh-eyes review; a test gap, no fault seen): `CaseTests/nothingThatTurnsTouchesTheWood` takes
  the back gears only. Since step 23b the walls run on behind the back plate, where the back
  pointers turn (today the spiral pointers' pin ends reach about 72.3 mm from
  their axes, the nearest wall 85 mm away, so clear), and the
  front's parts are checked against the rails' height only. A longer pointer or a ring moved out
  would reach a wall unnoticed. Fix: check every drawn turning part's box, over the dates and
  option sets `CoverClearanceTests` uses, against the box's inside, the ledge and the battens.
