# State

Updated: 2026-12-11 (places checked against the CT and the 2021 figures, then the 2021 text read line by line: nine questions wait for the owner)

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

- Batch 5 (v0.5), "Inscriptions" (steps 25a–27k), done and released: what each step built is in
  `docs/plan.md`'s finished-steps table and on the feature pages; the batch-end checks under
  "Batch-end checks" there.
- Batch 6 (v0.6), "Fidelity", under way: step 28 done (q1 at its measured size, open planet rings
  on arms, the Moon's central disc, the Front Cover 2 mm out); step 29 done (the zodiac scale the
  right way out, no editorial bars on the Front Cover, Parapegma col. ii x+8's blank); step 30
  done (research and decisions, no code): the central arbor 2.1 mm in radius, the Moon cylinder
  at Wright's 60 mm, the moulding standing 38.3 mm (owner, 2026-12-10, the last two), the 2021
  model's layers only partly known (the paper's videos, in hand since 2026-12-11, are not yet
  read for them), and, measured on
  Fragment A's CT, back axes e, c, d and f on the wrong side or off. Each number is in
  `docs/research.md` and in the step that uses it. Step 31 done: e, c, d and f moved to the CT's
  sides, each within 3 mm of its place there and held by a test; f1 at the 2006 table's size;
  f's bearing kept in the back plate (owner, 2026-12-10: [layout.md](docs/features/layout.md),
  [frame.md](docs/features/frame.md)). Step 32 done: one central arbor 4.2 mm across from b3 to
  the Moon pointer, b1 and b2 on the fixed tube, every tube hollow, holes in the gears on the
  axis, Spoke B's and C's holes and arbors at their measured sizes. It found Venus's idler 26
  nearer the axis than the 2021 render draws it, so the inner four tubes have 0.35 mm walls
  (owner, 2026-12-11: [front-gearing.md](docs/features/front-gearing.md)). The research
  session after it (owner, 2026-12-11; no code) measured the back half on Fragment A's CT and
  Mercury's and Venus's gears on the 2021 figures
  ([research.md](docs/research.md#dimensions-and-rendering-references), "Depths and places on
  the CT", "Mercury's and Venus's gears in the 2021 figures"). The axes, the layers' order and
  the Main Plate hold; four things differ, each a "Claude proposed, not yet agreed" line in
  `docs/plan.md` after step 32 and a question below: the back half is drawn 6.7 mm too deep;
  b1's spacers stand in one ring further in, and lower; f1 is the smaller gear; and the 2021
  model has both inferior planets' pin gears over their spokes, not on the Strap's line. A
  second pass (owner, 2026-12-11; no code) read F2021 and its supplement line by line against
  the model ("The 2021 text read line by line against the model", same place): every count,
  train and published size agrees; the front stack is looser than the text's (the disk
  riveted to r1, the D-plate soldered to the Strap, nine close-packed layers where eleven are
  drawn), Jupiter's pin gear stands off its spoke, the Sun's "ray" is named apart from its
  pointer, and a few small parts in the text aren't drawn: proposals under the research items
  and steps 35, 37, 38 and 39 in `docs/plan.md`, two entries in `docs/tweaks.md`, and
  questions below. Both passes are on the branch `research-places-on-ct`, committed and not
  merged: the owner hasn't seen the result. Next: the owner's answers, then step 33 or the
  new step before it. Then
  batch 7 (v1.0), "Ready for release" (`docs/plan.md`).
  Step 29 was split into 29–31 at its proposal and the later steps renumbered (owner,
  2026-12-10); batch 6 has fourteen steps before its checks, past the 3–5 rule, kept together as one fidelity
  batch that settles every known parts issue top to bottom. After step 30's finding it was
  reordered to build up (axes, shafts and tubes, gears, pointers, b1's details, markings; then
  the front from the back forwards; then the case, the tags and an audit) and renumbered in
  whole numbers, 31 to 44, every later step moving up (owner, 2026-12-10: `docs/plan.md`). Every tweak and bug is marked with the step that takes
  it, or with the light session planned before step 48, except the GPU-error flake, which is
  watched (`docs/bugs.md`).
- An outside review of fidelity to F2021 (2026-12-10), each finding checked against the papers,
  gave steps 28, 29, 33, 34, 36 and 42; its b1 and Fragment D details are steps 32 and 35.
- A review of every drawn part against the reference set (2026-12-10, not a numbered step; 226
  parts in seven kinds: gears, shafts and tubes, linkages, frame, case and covers, indicators,
  markings): every tooth count, pin distance and surviving gear's size matched its source; what
  it found wrong or open went to step 30 (the shared numbers and the chosen back axes, done) and
  is in steps 31 (the four back axes, moved), 32 (tubes and arbors), 37 (the superior planets'
  gears), 38 and 39 (the Moon cylinder, the moulding, the front pointers and stones); step 43
  repeats the review as an audit.
- A test-suite review (2026-12-10, not a numbered step): a full run's tests 253.6 s to 19.7 s
  (one shared scene for the App tests, a faster label test), eight duplicate tests removed,
  `scripts/test.sh` with its own build folder, one run at a time and a 60 s budget
  (`docs/testing.md`, "Keeping the suite lean"). The workflow half (when to run what, the guard
  accepting a push when nothing tested changed, the "Tests still lean" batch-end check) came in
  with the template update of 2026-12-10.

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
- Reference set (owner, 2026-12-10): a part's shape, size or place comes from F2021 and its
  supplement in words and numbers, else the paper 2021 cites for it, else a measurement on a
  2021 figure, else chosen; renders are never copied for shapes the text doesn't describe; all
  other papers serve only the alternatives and the tests
  ([research.md](docs/research.md#the-reference-set-which-source-settles-a-part)).
- Mechanics settled before building (owner, 2026-12-06), each a setting where it says so, all in
  one options value (`CLAUDE.md`, "Architecture"):
  - Moon phase: the 2021 two-gear differential by default; Carman & Di Cocco's pin-and-slot
    [CDC2016] as a setting, its Earth–Moon : Earth–Sun ratio defaulting to Aristarchus's 19:1.
    Freeth's four-gear version (same output as two gears) is not offered.
  - Zodiac: even 360° scale, as in 2021. Uneven (solar anomaly) is planned as a setting,
    step 72, from the zodiac marks measured in [ECT2010] (in hand).
  - Spiral pointers at the end of their spirals: reset automatically by default; "manual" shows
    "reset needed" and a control, as on the original.
  - Calendar ring in leap years: steps back a day automatically by default; manual as a setting.
  - Teeth: even triangles. No uneven dividing: nobody has published it tooth by tooth.
  - Arbor and dial positions: measured where the evidence is clear, chosen where not, each marked
    (step 3).
  - Plates: each can be shown or hidden, to see the gearing.
- After v1.0: the web version, then Explained, then Real light; Real light without ray
  tracing; age a setting, new or used (owner, 2026-12-10: `docs/plan.md`, batches 8–10).
- Tests (owner, 2026-12-10): a full run's tests within 60 s (`scripts/test.sh` warns above it);
  the suite reviewed for duplicate, low-value and slow tests at each batch end (`docs/howto.md`,
  "Tests still lean"); the shared testing workflow lives in the template.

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
- Only the central arbor and what is fixed on it (b3, the Moon pointer, the Moon disc) is solid
  on the central axis: a new gear, hub, tube or plate round it needs a hole no narrower than
  the arbor (`FrontGearLayout.centralBore` for a gear), or
  `CutawayTests/onlyTheCentralArborAndWhatIsFixedOnItIsSolidOnTheAxis` fails.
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

For the owner, from the research session of 2026-12-11 (each is a proposal in `docs/plan.md`,
after step 32):

1. The back layers at the fragment's depths, 6.7 mm shallower, or left as drawn? The fragment
   and the 2021 text have the gears packed face to face; the 2021 animation spaces them more
   loosely than the app does. If moved: a new step before step 33, and does step 33's second
   item (e3 and e4 one piece, k2's bridge) move into it, since the
   tighter layers hit the lunar table's bracket that item replaces?
2. b1's spacers and brackets redrawn as measured, in that same step?
3. f1 back to Table S8's size (tips 13.6 mm), reopening step 31's choice of the 2006 size, in
   step 33?
4. Mercury's and Venus's pin gears over their spokes, Mercury's three gears at module 0.51 and
   the nine tubes evenly spaced with 0.5 mm walls: a new step before step 37?
5. Merge `research-places-on-ct` (docs only) into `main`?

From the line-by-line reading of the 2021 text (2026-12-11):

6. In question 4's step, the front stack joined as the text has it: Venus's disk on r1, the
   D-plate on the Strap and asymmetrical, Mercury's arbors through the Strap, the mean Sun's
   bar pinned at the block's hole? And do the other 0.175 mm gaps close too?
7. Jupiter's pin gear straight out along Spoke B, in step 37?
8. In step 39: a ring of rays round the golden sphere, or none; four arms to a ring; the
   Dragon Hand on a disc?
9. The small parts in the text: r1's pin and domed tip, the disk's rivets and the D-plate's
   "ME" in step 35; the spacer behind the Moon phase cylinder in step 38; the curved plate
   behind the Zodiac scale, drawn at all?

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

- `/next-step`, step 5, before "Wrap up this session?": ask "Is there a better way?" again, of
  the plan. If the step's findings change the order or size of later steps, say so in the
  report and propose the change first. (Step 30 filed its finding into the old steps and offered
  to wrap up while the order no longer held; owner, 2026-12-10.)
- `scripts/check-tests.py` isn't marked executable, here and probably in the template
  (`docs/tweaks.md`).
- `/next-step`, steps 3 and 5: a step that re-makes docs pictures first searches
  `docs/tweaks.md` and `docs/bugs.md` for parked entries naming them, and updates or closes
  those entries in the same commit; and the second "Is there a better way?" of the plan comes
  with the request to approve the result, not after the merge. (Step 31 re-made two pictures
  with parked entries unnoticed, and had left the plan check for the end, until the owner
  asked; Claude's own reading of it, 2026-12-11.)

- `/next-step`, step 2: a recommended change that sets a size or a place is tried before it is
  proposed (the number put in, the tests that check fit run, then undone), and the proposal
  says what the trial showed. (Step 32's proposal recommended a tube spacing that the
  collision test refused once built, so the owner had to decide twice; Claude's own reading of
  it, 2026-12-11.)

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
