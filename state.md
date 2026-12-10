# State

Updated: 2026-12-10 (step 27j done)

Last workflow retro: 2026-12-10 (the first; covered 2026-12-06 to 2026-12-10).

<!-- template:start state-rules -->
A current snapshot, rewritten at the end of every step, never appended to. How a feature behaves
belongs on its page in `docs/features/`; working rules are in `CLAUDE.md` and `docs/plan.md`.
Don't repeat those here: point to them.

Keeping it short without losing anything:
- **"Now" covers the current batch only.** Finished batches are in `docs/plan.md`'s table; a
  finished step's detail is on its feature page and in its merge commit.
- **Nothing here repeats another doc.** A line that would is a pointer instead.
- **Rules are never cut to save space.** A rule leaves this file only to a place every session
  reads, or when a test enforces it (then name the test).
- **Before deleting a line, give it a home** if it holds anything not written elsewhere (a feature
  page, `docs/plan.md`, `docs/ideas.md`, `docs/tweaks.md`).
- At each batch end, a fresh agent lists stale or repeated lines (`docs/howto.md`, "Batch-end
  checks").
<!-- template:end state-rules -->

## Now

- Batch 5 (v0.5), "Inscriptions" (steps 25a–27k; batch 5b, steps 28a–g, ends with v1.0), re-read with the owner (2026-12-09). Step 25a done: the Metonic months, years and
  skipped days, the Games and Exeligmos dials' words
  ([back-dials-3d.md](docs/features/back-dials-3d.md)). Step 25b done: the Back Plate Inscription
  ([back-plate-inscription.md](docs/features/back-plate-inscription.md)); 25 was split into 25b
  and 25c (owner, 2026-12-09). Step 25c done: the Back Cover Inscription on the cover's inside
  face ([back-cover-inscription.md](docs/features/back-cover-inscription.md)). Step 26 split into
  26a–c (owner, 2026-12-09); step 26a done: the Parapegma on both plates and its index letters on
  the zodiac ([parapegma.md](docs/features/parapegma.md)). Step 26b done: the Front Cover
  Inscription on the cover's outside face
  ([front-cover-inscription.md](docs/features/front-cover-inscription.md)); NYU's archive of the
  fragments' PTMs, photographs and models is listed in `ASSETS.md` for measuring, with
  `scripts/relight-ptm.swift`. Step 26c done: the Age of the Moon scale, the planet rings'
  synodic marks with F2021 Fig. 8's index letters (on the rings only, owner, 2026-12-09) and the
  Earth's dome ([ring-markings.md](docs/features/ring-markings.md)).
- Step 27 split into 27a (the back inscriptions placed from the papers' figures), 27b (the front
  ones) and 27c (lettering and evidence); measured on the published figures only, not NYU's
  PTMs (owner, 2026-12-09). Step 27a done: the Back Plate Inscription placed from IJ2019 Fig. 1;
  the Back Cover's height stays its rule, as no figure fixes it. Step 27b done: the Parapegma's
  columns placed from IAM2016's drawings of the front face; the Front Cover's offsets checked
  against F2021 Fig. 1b, IAM2016's join of Fragment 29 kept (owner, 2026-12-09).
- 27c split again into 27c–f (owner, 2026-12-10). Step 27c done: every engraved letter in the
  bundled Aegean font, the hooked alpha, the 6 and both thetas drawn in the engraver's forms
  ([lettering.md](docs/features/lettering.md)). Step 27d done: the Back Plate Inscription's
  ordinary lines as IJ2019 reads them, its index rows IAM2016's
  ([back-plate-inscription.md](docs/features/back-plate-inscription.md)).
- 27e split into 27e–h (owner, 2026-12-10). Step 27e done: with the tint on, the four long
  inscriptions' restored letters in blue, line 0 with IJ2019's restoration, engraving tinted by
  class, the catches' classes fixed ([evidence-view.md](docs/features/evidence-view.md)).
- Step 27f done: the dials' markings split into what the editions read and the reconstructed
  rest, blue with the tint, the plain look unchanged ([evidence-view.md](docs/features/evidence-view.md)).
- Step 27g done, narrowed to the Back Plate Inscription (owner, 2026-12-10): each block at the
  line spacing of Iversen's drawing (2.47 and 2.93 mm) instead of the edition's 3.0 mm mean, so
  line 0 fits its room; bars just over their letters; line 29 without `·ΛΞ`
  ([back-plate-inscription.md](docs/features/back-plate-inscription.md)). The other three
  inscriptions and the plates' sizes unchanged.
- Step 27h done, the dials' words only (owner, 2026-12-10): a Lettering setting, Greek or
  English, the English from the edition's translations, the zodiac by its names' meanings
  ([english-lettering.md](docs/features/english-lettering.md)). The translations' licenses were
  checked that day: IJ2019 CC BY 4.0, IAM2016 CC BY-NC 4.0 (`ASSETS.md`); the CC BY-NC text is in
  its own credited file (owner, 2026-12-10; step 27j).
- 27i split into 27i and 27j (owner, 2026-12-10). Step 27i done: the Back Plate Inscription in
  English, IJ2019's translation line by line, each line fitted in its Greek line's room, restored
  letters blue with the tint, index rows Greek
  ([back-plate-inscription.md](docs/features/back-plate-inscription.md)). Index letters stay
  Greek in English mode everywhere (owner, 2026-12-10).
- Step 27j done: the Back Cover, Front Cover and Parapegma in IAM2016's English, its CC BY-NC text
  in its own file outside the MIT license; untranslated lines keep their Greek (owner,
  2026-12-10); Arcturus as BEAR-GUARD; three misprints corrected to the edition's Greek
  ([english-lettering.md](docs/features/english-lettering.md)).
- Next: 27k (batch-end checks, v0.5). Then
  batch 5b (owner, 2026-12-10): the views reworked, credit on exports, Carman & Di Cocco's gears,
  the case in the exploded view, q1 at its measured size, M1 and M2 Macs (owner, 2026-12-10), v1.0. An outside
  review (2026-12-10) was checked item by item and filed: `docs/bugs.md`, `docs/tweaks.md`, and
  lines under 27k, 28e, 28g, W3 and W4.
- Open from batch 4, in `docs/bugs.md`: how the case comes apart in the exploded view (a choice
  for the owner) and a test of turning parts against the walls; both planned for step 28d.

## Decisions that steer future work

Only what a step in any area must respect, one line each, with who decided and when.

### Project

- macOS app in Swift and Metal, the same stack as Lepine; Lepine's code is copied and adapted
  where it fits, not shared as a package (owner, 2026-12-06).
- Reconstruction: Freeth et al. 2021 front with the 2006/2008 back gearing it adopts (owner,
  2026-12-06).
- Part 1 is the whole mechanism in a plain look; ray tracing, the case and Greek inscriptions are
  Part 2 (owner, 2026-12-06). The corroded "as found" look was later turned down for the evidence
  view and the fragments in place (`docs/ideas.md`, "Not wanted").
- Defaults agreed with the step-0 proposal (owner, 2026-12-06): time faithful (gears run on from
  the epoch), with Re-anchor as a setting; epoch 205 BC [F2014]; calendar ring 365 holes as the
  2021 model has it, with 354 as a switch labelled a correction to the 2021 model [BTDR2020, WB2024];
  planets on the 2021 rings, labelled hypothetical; planets calibrated at the epoch in
  whole-tooth steps, exact as a setting;
  sky tests two-sided wherever the error band is sourced; the case in Part 2.
- Pure 2021 (owner, 2026-12-08): every default is the model of Freeth et al. 2021 and its
  supplement; every other choice is an alternative, under "Alternative reconstructions" in the
  Settings panel, closed by default, and listed with its source in
  [window-and-commands.md](docs/features/window-and-commands.md#pure-2021-and-the-alternatives)
  (`ReconstructionOptionsTests`). So the Dragon Hand is fitted by default, labelled hypothetical,
  and exact planet calibration is an idealization among the alternatives.
- Mechanics settled before building (owner, 2026-12-06), each a setting where it says so, all in
  one options value (`CLAUDE.md`, "Architecture"):
  - Moon phase: the 2021 two-gear differential by default; Carman & Di Cocco's pin-and-slot
    [CDC2016] as a setting, its Earth–Moon : Earth–Sun ratio defaulting to Aristarchus's 19:1.
    Freeth's four-gear version (same output as two gears) is not offered.
  - Zodiac: even 360° scale, as in 2021. Uneven (solar anomaly) is planned as a setting,
    step 40, from the zodiac marks measured in [ECT2010] (in hand).
  - Spiral pointers at the end of their spirals: reset automatically by default; "manual" shows
    "reset needed" and a control, as on the original.
  - Calendar ring in leap years: steps back a day automatically by default; manual as a setting.
  - Teeth: even triangles. No uneven dividing: nobody has published it tooth by tooth.
  - Arbor and dial positions: measured where the evidence is clear, chosen where not, each marked
    (step 3).
  - Plates: each can be shown or hidden, to see the gearing.
- After v1.0: the web version (W1, W2, …), then Explained (E1, E2), then Real light; Real light
  without ray tracing; age a setting, new or used (owner, 2026-12-10: `docs/plan.md`, Batch W
  and Batch 6).

### Rules a step in any area can break

Only the project-wide ones. Each feature's own rules, with the tests that enforce them, are in
its page's Decisions (`docs/features/`); read the page before changing that feature.

- Dates run from 4713 BC to the end of AD 999,999 (`CalendarDate.latestYear`, `Viewer.earliest`,
  `Viewer.latest`); a run's moments are on the millisecond and a crank's on `Crank.momentGrid`.
  A new way of moving the date keeps its moments in range and on a fixed grid: Mechanism's
  128-bit fractions trap on overflow, and a moment ~10⁵ times finer than the crank's grid is the
  finest tested (`FractionTests/fineMomentsAtTheEndOfTheRangeDontOverflow`,
  `ControlChannelTests/computesAtBothEndsAndRefusesPastTheLatest`, `crankAndSideView`).
- Every window action is a `ControlCommand` run by `Viewer.perform` (dragging and zooming send
  `camera`); a new control goes the same way, so the control channel can check it
  (`ControlChannelTests`).
- Published numbers about one gear (teeth, radii, spokes, bearings) go in Mechanism's `GearSpec`;
  the pin-and-slot's two dimensions, which belong to a pair of gears, are in `PinAndSlot`;
  Geometry holds only chosen proportions (`SpokeLayout`).
- A part's name is the papers' where they give one (owner, 2026-12-08: front gears by system and
  teeth, "Mercury 72"; back spindles "arbor e"; 2021's name where sources disagree; named plates
  and scales and the systems capitalized as most papers write them, generic parts lowercase), a plain
  descriptive one for what this project added; the scheme is in
  [connections.md](docs/features/connections.md). A gear label is also its key in the code, so a
  rename runs through every module and test (step 20a did it with a script over quoted names).
- Every drawn part carries a name from Mechanism's `Connections`, with what drives it and what
  holds it, and takes its evidence class (`Evidence`) from that entry; a new part gets an entry
  (and a source for its class), and the App decides no class of its own. A part with no driver or
  holder drawn beside it lists a gap naming a later step, or no step for an owner's dated
  decision to leave it undrawn (the lunar-day pointer's train, owner, 2026-12-08)
  (`ConnectionAuditTests`); a step that fills a gap deletes it. The plain look keeps its
  materials (evidence view: [evidence-view.md](docs/features/evidence-view.md)).
- Every mesh the scene uploads must be closed (touching closed pieces allowed), since the cutaway
  draws each cut part's inside as its cut face: a new shape or part must keep
  `CutawayTests/everyDrawnMeshIsClosed` passing.
- Every reconstruction switch is a field of `ReconstructionOptions`, passed in with the moment
  (`PointerResetTests`, `CalendarRingTests`, `MoonPhaseTests`), with a group in the Settings
  panel (`SettingsPanelTests`); a new option that changes which parts are drawn goes in
  `PartLabels.optionSets`, so the label tests cover it.
- The window keeps every Settings panel choice between launches (`SavedSettings`, kept as the
  command-line option and value); a new setting gets a line in `SavedSettings.remember` and
  `SavedSettings.options`, and a command in
  `SavedSettingsTests/everySettingComesBackAtTheNextLaunch` (nothing fails without it). A new
  plate setting shown by default goes in `SavedSettings.laterPlates`, so lists saved before it
  show it; one hidden by default (the covers) stays out of it.
- Every word engraved on a dial takes a `LetteringLanguage` and has its English, placed by its
  Greek line (`Lettering.saying`); a new one joins `LetteringFontTests.everyEnglishLine` and the
  placement tests' English runs ([english-lettering.md](docs/features/english-lettering.md)).
  A long inscription's English is its edition's translation line for line, fitted from its Greek
  line's start (`BackPlateInscription.englishLettering`, step 27i), the edition's brackets read by
  `EnglishLettering.typed`, placed by `EnglishLettering.fitted`; the other three likewise from
  `IAM2016Translations` (step 27j), whose CC BY-NC text stays in that file alone.
- A new shaft, tube or post no longer than it is wide needs its name's kind in
  `ExplodedView.joiningKinds`, or it becomes a layer and holds layers together in the exploded
  view (nothing fails; look at a side view).
- Reference data is committed in `Tests/MechanismTests/Data/` and refetched only with its script:
  NASA's eclipse canon with `scripts/fetch-eclipses.py`, JPL's Sun and Moon with
  `scripts/fetch-sky.py`, JPL's planets with `scripts/fetch-planets.py`.
- The version is written once, `AboutPanel.version`; a release's tag must be `v` plus it
  (`scripts/make-release.sh` refuses otherwise). Releases are built only from a tag, signed with
  the Developer ID by hash and notarized with the keychain profile `lepine-notary` (owner,
  2026-12-08); nothing secret goes in the repository; a release's notes are its tagged
  `CHANGELOG.md` section, written before tagging ([releases.md](docs/features/releases.md)).

### Owner decided: ask before changing

- Every dated decision under "Project" above is the owner's: none is reopened without a new
  reason. Nothing further is listed here.

## Owner's direction

A real-time, date-driven Metal model of the Antikythera Mechanism built "the Lepine way": every
part positioned from the input date through the real gear ratios, tested against published facts
and the real sky, and honest about what is reconstructed. What comes later: `docs/plan.md`, the
later batches.

## Open questions

- None open.

## Known limits

Each feature page's "Known limits" holds them; the ones a stranger meets first:
[case.md](docs/features/case.md) (sizes chosen),
[frame.md](docs/features/frame.md) (the frame's sizes chosen), [circular-plate.md](docs/features/circular-plate.md)
(modules chosen to fit), [re-anchor.md](docs/features/re-anchor.md),
[evidence-view.md](docs/features/evidence-view.md), [releases.md](docs/features/releases.md)
(Apple silicon and macOS 27 only), [video.md](docs/features/video.md),
[window-and-commands.md](docs/features/window-and-commands.md).

## Workflow changes to upstream

Changes to how we work that aren't specific to this project, to copy back into
`dk-notice/claude-project-template`. Delete a line once it's been copied.

- `docs/howto.md`, "Trimming `state.md`": also list rules a named test already enforces, to move
  to their feature page's Decisions; and a batch-end pass over `docs/plan.md` that cuts finished
  steps to their one-line table row. Without them, both files only grow (here state.md went from
  229 to 403 lines in three batches, plan.md to 1,128).
- `CLAUDE.md`, "Start from GitHub's latest": also list the project's other running sessions
  and stop if one is working in the main checkout; here three did at once (2026-12-10), and only
  a half-finished merge showed it. This project has the rule in "Sessions in this project".
- `/next-step` step 5: give the command that runs the result in its own `bash` block, so it
  gets a Run button; the owner still had to ask for it twice (2026-12-08, 2026-12-09).

## Where things are

| Doc | Holds |
|---|---|
| `docs/plan.md` | How the batches work, the current batch's unfinished steps, later batches, a one-line table of finished steps, one line per batch-end check |
| `docs/education/` | An outline for teaching material about the mechanism |
| `docs/history.md` | A timeline of the mechanism's discovery, imaging and decoding, with sources |
| `docs/research.md` | The research brief: the reconstruction, gear tables, epoch, eclipse model, tests, disputes, gaps, and the sources every tag in the code points to |
| `docs/features/` | One page per feature, with its Decisions |
| `docs/how-it-works.md` | Terms, folders, layers |
| `docs/howto.md` | Build and run, testing, writing a test, checking it works, reading by kind of step, docs for a step, checking a cleanup, undoing a step, batch-end checks, project additions |
| `docs/testing.md` | What's tested and what isn't |
| `docs/ideas.md`, `docs/bugs.md`, `docs/tweaks.md` | Parked ideas, known bugs, tiny changes |
| `ASSETS.md` | Outside material, its license, where the papers in `reference/` come from, and reading them |
| `CHANGELOG.md` | What each version adds; its section is the release's notes |
| Sister projects | Lepine (`dk-notice/lepine`, beside this project): the renderer's source, and for anything more of it (ray tracing). Foldscape (`dk-notice/foldscape`): the model for video |

## Machine setup

- Owner's machine: MacBook Pro, M4 Max, macOS 27.0.
- Xcode 27.2 (Swift 6.4.2) at `/Applications/Xcode.app`, with its Metal toolchain.
- `gh` signed in to GitHub as `dk-notice`.
- `reference/papers/` holds the PDFs listed in `ASSETS.md`; a fresh clone needs them downloaded
  again by hand.
