# Tweaks

<!-- template:start intro -->
Tiny changes noticed while using or reading the project: a default, a label, a range, a stale
comment. They are done together in a `/light-step` session. An entry says what was seen, where and when, and what to do. A finished tweak is deleted from here in the
commit that makes it. Bugs are in [bugs.md](bugs.md); bigger ideas in [ideas.md](ideas.md).
<!-- template:end intro -->

- **The Callippic pointer is pale bronze** (2026-12-08, step 21's outside review):
  `BackDialPointers.swift`, `dial.isHypothetical ? .paleBronze : .darkBronze`, where the front's
  hypothetical pointers (true Sun, Dragon Hand, lunar-day) are `.darkPaleBronze`. Readable as it
  is (rendered at 205 BC August 25, plain and evidence view). To do: `.darkPaleBronze`, and show
  the owner the changed `back-quarter-year` reference image before re-approving it.
- **The cutaway picture is from before the case** (2026-12-09, step 24's docs check):
  `docs/features/cutaway-view.png` was made in step 19b, and its recipe (`train all`, `cutaway
  half 90`, `camera 70 15 110 0 0 15`, `capture`) no longer gives that view: the window's size
  and the camera's pan have changed since. To do: find a recipe that frames the center tubes
  again, with the case shown, re-capture, and write the recipe under the picture.
- **The dome is missing from every list of plates** (2026-12-10, docs tidy, widened by an outside
  review): `Plate.earthDome` (`dome`) works, but the lists typed by hand leave it out:
  `LaunchOptions.swift`'s doc comment and `usage` (`--plates front,back,…|none`),
  `ControlCommand.swift` (two help lines), `scripts/control.sh`'s help, `README.md`'s View
  bullet, `docs/features/case.md`'s sample command, and the "Show" row of
  `docs/features/window-and-commands.md`'s Settings panel table. To do: build the usage and help
  lists from `Plate.allCases` (as `Plate.names` already is), add `dome` to the docs, after
  checking the panel itself shows it.
- **UK spellings to US** (owner, 2026-12-10: fix all, no automated check): about 140 places in
  code, tests and docs: moulding (also the part name "Front Cover moulding" and the identifiers
  `frontCoverMoulding`, `mouldingDepth`…), labelled, cancelled and cancelling (also the replies
  "cancelled …" and "Cancelled: nothing was kept."), greyed, licence, colour; `CLAUDE.md`'s own
  "labelled" too. Leave `docs/research.md` and quotations from the papers (F2021's "centre") as
  they are. A part name is a key in the code: rename with a script over quoted names, as step
  20a did, and run the full tests.
- **q1's comment and research.md say its size isn't published** (2026-12-10, an outside review,
  checked in the PDF): F2006-SN Notes 3 (printed p.14) gives q1's average outer radius as
  5.3 ± 0.2 mm. To do: `FrontGearing.swift`'s q1 and `bevelPitch` comments say the size is
  published and drawn smaller until step 28e; `docs/research.md` line 68's "Notes 3, p.13" to
  p.14 and the q1 row's radius column to 5.3 ± 0.2.
- **Docs after Batch 5** (2026-12-10, an outside review, each checked; for step 27j's audit):
  - `Case.swift`'s and `docs/features/case.md`'s Front Cover clearance note still names q1
    (18.4 mm) as the front's tallest part; the Earth's dome now is, about 0.3 mm under the cover
    (`CoverClearanceTests`; measure the exact figure).
  - `case.md`'s list of surviving case parts says the catches and catch bearings survive; its
    own section above says only three of them do.
  - `README.md`'s status line ("most of the inscriptions come in later versions") against the
    inscriptions now drawn; add the Parapegma, the back plate inscription, the ring markings and
    the Earth's dome.
  - `front-cover-inscription.md`: "two lines a little less" is six lines (7, 9, 13, 15, 16, 29).
  - `releases.md`: every `.bundle` is signed (`make-release.sh`), Geometry's font bundle too.
  - `how-it-works.md`'s Mechanism row: add `ParapegmaInscription`, `AgeOfTheMoonScale`,
    `SynodicScale`; `back-plate-inscription.md` and `back-cover-inscription.md` name all four
    callers of `InscriptionLetter`; `SavedSettings.swift`'s comment on `laterPlates` names the dome.
  - `Evidence.swift` (pillars): four survive, two long and two short [F2021-SI p.31, by Fig. S11],
    not one long and two short.
  - `CircularPlateLayout.swift`: the true Sun on Spoke D is published, "in line with Spoke D"
    [F2021-SI p.49], not chosen.
  - `Evidence.swift` and `evidence-view.md` on Fragment C: add IAM2016 §3.2 (p.74) and W2006
    pp.326–327 for what survives of the Moon Casing.
  - `docs/research.md`: J2020's mean error grows +0.24 h a Saros (0.24, 0.49, 0.73 h), its
    spread 0.67, 1.35, 2.02 h, on PDF p.20 (the PDF has no printed numbers), not "σ ~0.24 h, p.30";
    line 180's "has not been retrieved" is stale (F2014-SI is in hand, Table S3 on PDF p.48);
    printed pages: Table S9 p.29, the Moon sphere p.8 (the code already says p.8), F2008-SI
    Fig. 14 p.22; say once that page numbers are printed ones.
  - Session history in stranger-facing docs: `back-plate-inscription.md` ("checked … by a
    separate agent"), `back-gearing.md` ("so nothing went to the owner"), `ASSETS.md`'s
    "Owner's copy" where it should say where to get the file.
- **Small hardening, from an outside review** (2026-12-10, each checked in the code; none seen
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
- **Credit the Aegean font in the About panel** (2026-12-10, an outside review): it is public
  domain, so no credit is required; the README credits it, and the panel credits the CC0 studio
  light, so for consistency add George Douros's Aegean there.
