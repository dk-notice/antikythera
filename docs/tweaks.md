# Tweaks

<!-- template:start intro -->
Tiny changes noticed while using or reading the project: a default, a label, a range, a stale
comment. They are done together in a `/light-step` session. An entry says what was seen, where and when, and what to do. A finished tweak is deleted from here in the
commit that makes it. Bugs are in [bugs.md](bugs.md); bigger ideas in [ideas.md](ideas.md).
<!-- template:end intro -->

- **The About panel doesn't credit the English translations** (**Planned: step 35**; 2026-12-10, step 27k, seen in
  v0.5's `--version`): it names the reconstruction, the studio light and Lepine, but not IJ2019's
  (CC BY 4.0) or IAM2016's (CC BY-NC 4.0) translations the Lettering setting shows. To do: a line
  for each in `AboutPanel`, as `ASSETS.md` credits them.
- **The full test run takes about 4½ minutes, mostly in a few App tests** (**Planned: the light session before step 37**; 2026-12-10, seen in
  the template update's two runs): in `build/test.log`, `renderAndVideoTakeTheAmount`
  (`ExplodedViewTests`, 187 s), `renderAndVideoTakeTheCut` (`CutawayTests`, 189 s) and
  `sceneMatchesItsReferenceImage` (`ReferenceImageTests`, 196 s) set the pace; the movie-writing
  tests take 2–5 s each. The two `renderAndVideo…` tests mostly parse options, so the time is
  probably in building a `FrameRenderer` and `MechanismScene` while other suites do the same in
  parallel (a guess: not measured). To do: time where those tests spend it, then share one
  scene between tests or render smaller, without weakening what they check; compare the run's
  total before and after.
- **The Callippic pointer is pale bronze** (**Planned: step 34**; 2026-12-08, step 21's outside review):
  `BackDialPointers.swift`, `dial.isHypothetical ? .paleBronze : .darkBronze`, where the front's
  hypothetical pointers (true Sun, Dragon Hand, lunar-day) are `.darkPaleBronze`. Readable as it
  is (rendered at 205 BC August 25, plain and evidence view). To do: `.darkPaleBronze`, and show
  the owner the changed `back-quarter-year` reference image before re-approving it.
- **The cutaway picture is from before the case** (**Planned: the light session before step 37**; 2026-12-09, step 24's docs check):
  `docs/features/cutaway-view.png` was made in step 19b, and its recipe (`train all`, `cutaway
  half 90`, `camera 70 15 110 0 0 15`, `capture`) no longer gives that view: the window's size
  and the camera's pan have changed since. To do: find a recipe that frames the center tubes
  again, with the case shown, re-capture, and write the recipe under the picture.
- **The dome is missing from some lists of plates** (**Planned: step 34**; 2026-12-10, docs tidy, widened by an outside
  review; the app's usage and help and the Settings table got it in step 27k): `Plate.earthDome`
  (`dome`) works, but `scripts/control.sh`'s help, `README.md`'s View bullet and
  `docs/features/case.md`'s sample command still leave it out. To do: add it there; better, build
  the usage and help lists from `Plate.allCases` (as `Plate.names` already is).
- **UK spellings to US** (**Planned: the light session before step 37**; owner, 2026-12-10: fix all, no automated check): about 140 places in
  code, tests and docs: moulding (also the part name "Front Cover moulding" and the identifiers
  `frontCoverMoulding`, `mouldingDepth`…), labelled, cancelled and cancelling (also the replies
  "cancelled …" and "Cancelled: nothing was kept."), greyed, licence, colour; `CLAUDE.md`'s own
  "labelled" too. Leave `docs/research.md` and quotations from the papers (F2021's "centre") as
  they are. A part name is a key in the code: rename with a script over quoted names, as step
  20a did, and run the full tests.
- **q1's comment and research.md say its size isn't published** (**Planned: step 28**; 2026-12-10, an outside review,
  checked in the PDF): F2006-SN Notes 3 (printed p.14) gives q1's average outer radius as
  5.3 ± 0.2 mm. To do: `FrontGearing.swift`'s q1 and `bevelPitch` comments say the size is
  published (and, with step 28, drawn at it); `docs/research.md` line 68's "Notes 3, p.13" to
  p.14 and the q1 row's radius column to 5.3 ± 0.2.
- **Small hardening, from an outside review** (**Planned: the light session before step 37**; 2026-12-10, each checked in the code; none seen
  failing):
  - `Shaders.metal`: `max(fwidth(c), 1e-6)` before the cut-face `smoothstep` (undefined when its
    edges are equal) and `1 / max(dfg.y, 1e-4)`.
  - Typed dates: `CalendarDate` accepts "T2026-12-06" and "2026-12-06TTT" as midnight (empty
    pieces dropped), and `DateEntry` takes "+5:+3" as 05:03 and "+6" as a day (`Int("+5")`):
    refuse them.
  - `ControlChannel`: a line over `maxLineLength` is cut and still run; refuse it instead. Add a
    send timeout (`SO_SNDTIMEO`) so a client that never reads can't tie up a thread.
  - `VideoExportSheet`'s save panel offers only .mp4 for H.264 and HEVC, though `Movie` writes
    .mov too.
  - Tests: `CutawayTests` (an `Issue.record` in the `guard case .video` else, and wait for the
    cancelled video's task), `try!` to `try` in `FrontDialTests` and `CutawayTests`,
    `MovieTests` removes its temp folder, `ModernSkyTests` `#require`s rows before indexing,
    `ControlChannelTests`' fixed 200 ms sleep.
  - Scripts: `relight-ptm.swift` checks the file's length against its header and the result of
    `CGImageDestinationFinalize`; `control.sh` refuses `--socket` without a value and makes
    `video`'s path absolute as `capture`'s is; `make-release.sh` removes its temporary files in
    the `EXIT` trap.
- **Credit the Aegean font in the About panel** (**Planned: step 35**; 2026-12-10, an outside review): it is public
  domain, so no credit is required; the README credits it, and the panel credits the CC0 studio
  light, so for consistency add George Douros's Aegean there.
