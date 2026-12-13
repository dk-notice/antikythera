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
- **The window redraws 120 times a second while nothing moves** (**Planned: the light session before step 58**; 2026-12-10, an outside review,
  checked in the code): `MechanismView.swift` sets `preferredFramesPerSecond = 120` and never
  pauses, so `draw(in:)` rebuilds the scene and renders both passes (4× multisampled, then tone)
  every frame even when the date is stopped and the camera still. Nothing looks wrong; it keeps
  the GPU busy and costs a laptop's battery. Not measured. Fix: `enableSetNeedsDisplay = true`
  and `isPaused = true` when idle; draw continuously only while running, cranking, orbiting or
  while an exploded-view or cutaway ease is under way, and ask for one frame on any other
  change to the viewer. Check that running, dragging and the eases stay smooth.
