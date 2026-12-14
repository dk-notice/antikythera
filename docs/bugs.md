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
- **The case's wood grain doesn't follow each board** (2026-12-13, owner, after step 62): the
  grain's direction is picked per face, not per board (`Finishes.h`, wood: along x, or up on
  faces looking along x), and the whole case is one mesh. So a board's edge shows grain at right
  angles to its face (the side walls' front and top edges run along x while their faces run up),
  and the grain doesn't carry round a corner as real boards' does. Reproduced in close-ups. Fix:
  give each board its own grain axis (its longest side), which needs telling the case's boards
  apart, by position or by splitting the mesh (the design manifest counts pieces).
- **The window quit at launch, twice, with no message** (2026-12-13, after step 62's merge):
  `.build/release/Antikythera` from a terminal returned to the prompt at once, exit code 0, with
  no other copy running; the saved settings had Finishes off. A few minutes later the same
  command opened the window every time (4 of 4), and with the same settings given on the command
  line. Not reproduced. First guess: the window failed to restore its saved place (saved tiled
  by the app) and the app quit when no window was left.
