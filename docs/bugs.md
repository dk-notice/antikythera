# Bugs

<!-- template:start intro -->
Known faults that are not fixed yet. A small one can be fixed in a `/light-step` session; a
bigger one gets a `/next-step` session of its own ("Kind of session" there). An entry says what
was seen, where and when, whether it has been reproduced, and a first guess at the cause. A
fixed bug is deleted from here in the commit that fixes it. Limits accepted on purpose are not
bugs: they are under "Known limits" on the feature's page in
[features/](features/).
<!-- template:end intro -->

- **The web readings card's "Next eclipse" skips a glyph in the current cell** (2026-12-15, seen in
  the web viewer while building step 78b; reproduced): on AD 2026 Dec 16, re-anchored, the Saros
  pointer is in cell 161, whose lunar glyph's full moon is Dec 24, yet the card says "Solar, AD
  2027 Jun 4" while Moments says the next lunar eclipse is Dec 24. Cause: `Readings` takes
  `EclipseGlyphs.next(after:)`, the first glyph in a later cell, so a glyph the pointer already
  stands in is passed over even before its day. The Mac's readout has no such fault: it names
  the current cell's glyph on a line of its own (`saros glyph:`). A fix touches `Readings` and
  `ReadingsTests` only.

- **A GPU error once failed two rendering tests** (2026-12-07, `scripts/test.sh` on `main` after
  step 7a's merge, run while another program was building): `ReferenceImageTests` (front-quarter-year)
  and `ControlChannelTests/refusesWhatItCantRunAndKeepsListening` threw "The GPU couldn't finish
  the frame: Discarded (victim of GPU error/recovery)" (`kIOGPUCommandBufferCallbackErrorInnocentVictim`).
  The next run passed all 202 tests; not reproduced. First guess: another process's GPU work faulted
  and macOS reset the GPU, discarding our command buffer. If it recurs, consider having
  `scripts/test.sh` say so plainly, or retrying a frame discarded as an "innocent victim".
- **`MovieTests/windowWritesAMovieFromItsCamera` failed once** (2026-12-15, full `scripts/test.sh`
  on the step-76f branch, which changed no Swift, run just after Chrome had been drawing the web
  viewer): its first frame wasn't the same up to noise as the window's picture
  (`GPUNoise.sameUpToNoise`, `MovieTests.swift`). `scripts/test.sh MovieTests` then passed, and so
  did the full run after. Not reproduced. First guess: GPU work from another program, as in the
  entry above, or a timing dependence between the window's frame and the movie's first.
- **A record's manual reset and leap step are rounded to the second** (2026-12-14, fresh-eyes
  review, step 67; read in the code, not run): `ExportRecord` writes `--last-reset` and
  `--last-leap-step` as `CalendarDate(...).description`, while the window's moments sit on a
  finer grid (`Crank.momentGrid`, `Running`). A reset made within half a second after a spiral's
  end can replay as before it, so the replayed picture shows the pointer stopped where the
  original showed it running. The record's own `--date` is rounded the same way. No date the app
  reads carries a fraction of a second (`CalendarDate`, in Mechanism), so the fix teaches that
  format milliseconds (an optional `.sss`), in both directions, and writes every moment in a
  record with them; it changes the date format the command line, the control channel and the web
  version's links share. Left for a step of its own (recommended, owner OK'd, 2026-12-14: only a
  reset within half a second of a spiral's end shows it).
- **With a drawer open, the web viewer's bottom-left controls overlap the time bar** (2026-12-15,
  seen in Chrome at 1400 × 860 while checking step 78): the open drawer moves the time bar's
  center left (`body.drawer-open #timebar`), but the side groups step up above the bar only
  below 1440 px wide (1240 before step 78b's Moments widened the bar), so from there to about
  1800 px the Explode button sits under Live. Not caused
  by step 78; reproduced by opening Views at that width. First guess: the step-up media query
  needs the drawer's 352 px counted, e.g. a `drawer-open` rule that steps them up too.
