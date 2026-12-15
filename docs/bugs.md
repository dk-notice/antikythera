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
- **Other tests compare two supersampled renders to the byte** (2026-12-14, found with the
  movie flake; not seen failing): the GPU's rounding noise ([lighting.md](features/lighting.md),
  "Known limits": 1 to 5 pixels one level out, about one render in 200 to 700) can fail an `==`
  between two 8-pass renders, as it failed `MovieTests` (fixed with `GPUNoise`). The 8-pass `==`
  comparisons left, all through `AntikytheraMain.frame`, whose default is 8 passes: in
  `PartFilterTests`, `ExplodedViewTests`, `OneTrainTests` and `EvidenceViewTests`. Fix: the same
  allowance there; the single-pass comparisons (`ShadowTests`, `FinishTests`, `CutawayTests`,
  `AmbientOcclusionTests`) showed no noise in 2,000 renders.
- **A movie from the window ignores the single-parts filter** (2026-12-14, fresh-eyes review,
  step 67; read in the code, not run): after `parts hide Strap`, `capture` leaves the Strap out
  but `video` draws it, and its record says `parts: .all` (`Viewer.startVideo`, `Movie.write`
  takes no filter). Fix: pass the filter through, with the record; it fits "One value for the
  look" in `docs/ideas.md`.
- **A record's manual reset and leap step are rounded to the second** (2026-12-14, fresh-eyes
  review, step 67; read in the code, not run): `ExportRecord` writes `--last-reset` and
  `--last-leap-step` as `CalendarDate(...).description`, while the window's moments sit on a
  finer grid (`Crank.momentGrid`, `Running`). A reset made within half a second after a spiral's
  end can replay as before it, so the replayed picture shows the pointer stopped where the
  original showed it running. Fix: write the moment exactly (milliseconds, as `--date` reads).
