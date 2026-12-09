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
