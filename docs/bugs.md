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
- **A date with a huge year can crash the app** (2026-12-07, found by step 8a's review, not
  reproduced): `CalendarDate`'s parser takes any number of digits for the year, so `--date` or
  the `date` command accept years such as 800000000000000000 (and repeated `crank 100000`
  commands, about 21,500 years each, can walk there too, step 8c), and Mechanism's 128-bit fractions,
  which trap on overflow, are then likely to overflow in the gear trains. First guess at a fix:
  refuse years outside a range such as ±1,000,000 in `CalendarDate` (month stepping already
  refuses rather than overflows).
