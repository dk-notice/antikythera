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
- **The planet rings' arms are drawn inside-out** (2026-12-13, seen by the owner in the window,
  Colors → Bronze, a three-quarter view from the front: the arms behind the ring display show
  pale gray-white while their rings are bronze). Cause found, not yet fixed: in
  `RingShape.held` (`Sources/Geometry/RingShape.swift`) each arm's outline runs clockwise,
  though its comment says counterclockwise and `Outline` needs the outer loop counterclockwise
  (its signed area is −4·half·length), so the arms' faces point inwards and light wrongly; the
  ring and hub in the same mesh are right, so it shows in every Colors look. Fix: reverse the
  four corners, with a test that every piece of the mesh faces outwards (a closed mesh with
  positive volume). Shapes, sizes and places don't change, but `DesignLockTests` may see the
  mesh change and need re-approval with the owner. Other `bar`-like outlines may share it.
