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
- **Gray spokes on the planets in the Bronze look** (2026-12-13, seen by the owner in the
  window with View → Colors → Bronze): the spokes holding the planet discs still show gray.
  Not yet reproduced: `--render --view front --colors bronze` at -204-05-12, with the plates
  and with `--plates none`, showed no gray part (only the ring arms' inner tabs very pale,
  which may be the light). First guess: a part whose material isn't `.paleBronze` or
  `.darkPaleBronze` (`EvidenceView.bronzed` recolors only those two), or one drawn outside
  `EvidenceView.items`; the ring arms (`FrontDial.armCount`) and the Mercury and Venus disks'
  followers (`FrontGearTrains`) are the likeliest. To start: ask which view and zoom, then
  `parts` to name the part.
