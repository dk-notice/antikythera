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
- **The control socket's default path is in the shared `/tmp`** (2026-12-08, fresh-eyes review
  in step 14; not reproduced): `/tmp/antikythera-<user id>.sock` (`ControlChannel.swift`,
  `scripts/control.sh`). Another local user could create and listen on it first: the window then
  refuses `--control` as already in use, and `control.sh` talks to the impostor. Local only, low
  severity. First guess at a fix: the per-user `$TMPDIR` in both places (mind the 103-byte socket
  path limit), or check the existing socket file's owner.
- **b0 and the Dragon Hand's hub are drawn solid round the central tubes** (2026-12-08, review in
  step 16a; seen in the code, not in a picture): the Moon's arbor passes up through b0, and it and
  the mean Sun's tube through the Dragon Hand's hub, but neither part has a hole
  (`FrontDial.swift`). Hidden at normal sizes, since each part sits on its own tube. Fix: a
  central hole sized to the tube each sits on, as the lunar-day pointer's hub has (step 16a).
