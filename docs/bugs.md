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
- **Dimmed metal looks lit from the side in guide mode** (2026-12-15, review of step 80a; seen in
  a render): `--render x.png --guide zodiac --view side` draws the dimmed Back Plate's face as
  pale and bright as the lit Dial Plate; from `--view back` it is dark as meant. First guess:
  `Spotlight.dimmed` only scales the base color and reflectance, and a metal's mirror reflection
  rises to full at a grazing angle whatever its color. A per-item light scale in the shader
  would dim it at any angle; in both renderers once the web has the guide (step 80b).
- **The Calendar card says 365 days under the 354-day ring** (2026-12-15, review of step 80a;
  read in the code, not run): the card's paragraph in `guide.md` is fixed text, while its reading
  and what it lights follow `options.calendarRing`. With `calendar-ring 354` the card reads "365
  in all, with no leap day" above "(lunar ring, hypothetical pointer)". A line `GuideCard` adds
  under that option would fix it.
- **A cards file with Windows line endings reads as empty** (2026-12-15, review of step 80a; read
  in the code, not run): `GuideText` splits on `"\n"`, and Swift takes `"\r\n"` as one character
  that isn't `"\n"`, so nothing splits and no card is found; the `\r` trimming beside it never
  runs. `cardsFileHasOneParagraphForEveryCard` would fail without pointing at the cause. Split
  with `whereSeparator: \.isNewline` and add a CRLF case to `readsOnlyTheCardsParagraphs`.
- **`--guide` with `--explode` or `--cutaway` draws the face straight on** (2026-12-15, review of
  step 80a; read in the code, not run): the window turns a card to Explode's angle while apart
  or cut (`GuideCommandTests/guideCommand`), but `LaunchOptions.parse` sets the plain face, so
  the picture's layers hide one another. Use `angledFromFace` there, or say on
  [guide-mode.md](features/guide-mode.md) that pictures stay straight on.
- **With Part Stamps on, the window is blank for seconds at launch** (2026-12-15, seen by the
  owner and reproduced): the window opens blank with a beachball until `PartLabels` has fitted
  every stamp clear of the engraved lettering, which builds all four long inscriptions in both
  languages for each of `PartLabels.optionSets`, on the main thread, before the first frame.
  The app built by `scripts/make-app.sh` took about 8 s; the unoptimized `swift run` copy was
  still fitting after more than 3 minutes (sampled: `PartLabels.fit` → `MechanismScene.inscription`
  → `LetteringShape` and `Triangulation`). With Part Stamps off the window draws at once. First
  guess at a fix: fit the stamps off the main thread and draw without them until they are ready,
  or cache the fit.
