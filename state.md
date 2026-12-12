# State

Updated: 2026-12-11 (step 42 done, the front pointers and stones; next is step 43)

Last workflow retro: 2026-12-10 (the first; covered 2026-12-06 to 2026-12-10).

<!-- template:start state-rules -->
A current snapshot, rewritten at the end of every step, never appended to. How a feature behaves
belongs on its page in `docs/features/`; working rules are in `CLAUDE.md` and `docs/plan.md`.
Don't repeat those here: point to them.

Keeping it short without losing anything:
- **"Now" covers the current batch only**, and says where it stands and what's next: a finished
  step gets one line at most (its number, its name, anything still open). Its detail (sizes,
  sources, what was tried) is on its feature page and in its merge commit, not here. Finished
  batches are in `docs/plan.md`'s table.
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
  sides, each within 3 mm of its place there and held by a test;
  f's bearing kept in the back plate (owner, 2026-12-10: [layout.md](docs/features/layout.md),
  [frame.md](docs/features/frame.md)). Step 32 done: one central arbor 4.2 mm across from b3 to
  the Moon pointer, b1 and b2 on the fixed tube, every tube hollow, holes in the gears on the
  axis, Spoke B's and C's holes and arbors at their measured sizes. It found Venus's idler 26
  nearer the axis than the 2021 render draws it, so the inner four tubes have 0.35 mm walls
  (owner, 2026-12-11: [front-gearing.md](docs/features/front-gearing.md)). Two research
  passes after it (owner, 2026-12-11; no code): the back half measured on Fragment A's CT and
  Mercury's and Venus's gears on the 2021 figures, then F2021 and its supplement read line by
  line against the model ([research.md](docs/research.md#dimensions-and-rendering-references),
  "Depths and places on the CT", "Mercury's and Venus's gears in the 2021 figures", "The 2021
  text read line by line against the model"). The axes, the layers' order, the Main Plate and
  every count, train and published size hold. What differs the owner agreed on 2026-12-11, and
  it is in `docs/plan.md`: steps 33 and 38, and items in steps 34, 36, 39 and 40 (done) and 42. Step 33 done: each back gear at its own depth from the CT, fitted to the
  published thicknesses, faces 0.02 mm apart; the back plate 16.9 mm behind b1's middle
  (22.95 before; 16.2 ± 0.4 on the CT: the owner kept the published thicknesses over
  thinning gears to reach it, 2026-12-11); e3 and e4 one piece with k2's bridge on a lug;
  b1's spacers and brackets where the CT has them
  ([back-gearing-3d.md](docs/features/back-gearing-3d.md), [frame.md](docs/features/frame.md)).
  It left the exploded view separating the packed back gears in a few groups, which step 44
  takes (owner, 2026-12-11), and a hint for step 38 (the hair between faces). Step 34 done:
  every gear but b1 a solid disc (e3 checked whole on the CT); e4 a ring whose inner edge is
  the CT's, eased 0.3 mm to clear k2; f1 at Table S8's size, its two radii swapped, f 0.9 mm
  nearer e (owner, 2026-12-11: [back-gearing-3d.md](docs/features/back-gearing-3d.md),
  [layout.md](docs/features/layout.md)). It left two parked ideas: k1 and k2 measured on the
  CT, and telling apart gears that lie face to face (`docs/ideas.md`). Step 35 done: each
  spiral pointer on a head cap and bracket as ASCE2014 reconstructs the Metonic one, its tip
  turned down with the arrow pin; the Back Cover 9.1 mm behind the plate, following the
  brackets, so the case is 3.7 mm deeper; all three small pointers' hubs 5.4 mm (owner,
  2026-12-11: [back-dials-3d.md](docs/features/back-dials-3d.md)). It left one bug, for step 44:
  the two spiral pointers drawn through each other where the slots end (`docs/bugs.md`). Step 36
  done: Spoke D's block tapered and pierced, every pillar's end pierced with its retaining pin,
  Fragment D's arbor at the size the 2021 figure draws (5.2 mm round, 3.6 mm square; it was
  1.2 mm) with its cross pin, domed tip and three rivets, a hole in the Strap over its end, "ME"
  on the D-plate's hidden face, and Spoke C's bearing ring where it shows (owner, 2026-12-11:
  [front-gearing.md](docs/features/front-gearing.md),
  [main-drive-wheel.md](docs/features/main-drive-wheel.md)). It left two tweaks
  (`docs/tweaks.md`): no docs picture was re-made (step 38), and one-train view leaves out
  the new pins and rivets (the light session before step 47). Step 37 done: Saros cells 214 and 219 keep their Σ and Η with no index
  line (F2014's "3" and "4" not engraved), and the Saros dial has its four fiducial marks, the
  one at 3 o'clock surviving and three presumed (owner, 2026-12-11:
  [back-dials-3d.md](docs/features/back-dials-3d.md),
  [eclipse-glyphs.md](docs/features/eclipse-glyphs.md)). The Saros scale's last strip was kept:
  Iversen's drawing has it as wide as the others, and its whole dial about 2 mm smaller than the
  model's, so the Back Plate Inscription's lines 20 and 22 stay squeezed (owner, 2026-12-11:
  [research.md](docs/research.md#dimensions-and-rendering-references), "The Saros dial on
  Iversen's drawing"). The back half's check passed: the full `scripts/test.sh` and a look at
  every reference picture. Step 38 done, the first of the front half: r1 over Spoke D and
  Mercury's 20 over Spoke B, Mercury's three gears at module 0.51, the nine tubes evenly spaced
  with 0.5 mm walls, Venus's disk on r1 and the D-plate on the Strap a hair apart, the D-plate
  in Fig. S14's outline, the mean Sun's bar forked and pinned to Spoke D's block, Mercury's
  arbors through the Strap (owner, 2026-12-11:
  [front-gearing.md](docs/features/front-gearing.md)). It left two exploded-view bugs, proposed
  for step 44 and not yet agreed (`docs/bugs.md`, `docs/plan.md`), a note for step 39
  (Mercury's arbor ends stand in the Circular Plate's first layer), and pictures for the light
  session before step 47 (`docs/tweaks.md`). Step 38a done: `parts only|hide|all` over the
  control channel and `--parts` for `--render`, a debugging aid kept out of the window's panels
  and not saved (recommended, owner OK'd, 2026-12-11:
  [single-parts.md](docs/features/single-parts.md)); with it the D-plate was seen whole, its
  letters too. A later step that changes a part others cover looks at it this way
  (`docs/howto.md`, "Checking it works"). Step 39 done: the layers behind the Circular Plate in
  the 2021 model's order as the paper's Video S1 shows it (each pin gear on a hub, nearer the
  plate than its slot gear; Saturn's pair turned round), Jupiter's pin gear on Spoke B, modules
  0.46 to 0.50 (recommended, owner OK'd, 2026-12-11:
  [circular-plate.md](docs/features/circular-plate.md)). It left the studs' pinned ends,
  proposed and not yet agreed (`docs/plan.md`, step 39). Step 40 done: the Moon phase cylinder as Wright found it in Fragment C, the dome a half
  sphere, the moulding 38.3 mm high. Step 41 done: the cylinder's default the 2021 pictures'
  look, Wright's arrangement a setting (owner, 2026-12-11:
  [moon-cylinder.md](docs/features/moon-cylinder.md), [case.md](docs/features/case.md)).
  Step 42 done: the Moon pointer and the Dragon Hand 68.7 mm out [FJ2012 §2.8], larger stones
  and golden sphere, the Sun's rays, the Dragon Hand on a disc, four arms to a ring
  (recommended, owner OK'd, 2026-12-11: [front-dial.md](docs/features/front-dial.md)).
  Steps 39 to 42 left pictures for the light session before step 47 (`docs/tweaks.md`).
  Next: step 43 (Carman & Di Cocco's moon-phase gears drawn); then the rest of batch 6 and
  batch 7 (v1.0), "Ready for release" (`docs/plan.md`).
  Open with the owner: whether the parts audit (step 46) redraws fittings from Price 1974 and
  Wright 2005 (asked 2026-12-11, not yet agreed: `docs/plan.md`, `docs/ideas.md`).
  Step 29 was split into 29–31 at its proposal and the later steps renumbered (owner,
  2026-12-10); batch 6 has eighteen steps before its checks, past the 3–5 rule, kept together as one fidelity
  batch that settles every known parts issue top to bottom. After step 30's finding it was
  reordered to build up (axes, shafts and tubes, gears, pointers, b1's details, markings; then
  the front from the back forwards; then the case, the tags and an audit) and renumbered in
  whole numbers, every later step moving up (owner, 2026-12-10), and again when steps 33 and 38
  were added, and when step 41 was (owner, 2026-12-11: `docs/plan.md`). Every tweak and bug is marked with the step that takes
  it, or with the light session planned before step 47 or the one before step 51, except the
  GPU-error flake, which is watched (`docs/bugs.md`, `docs/tweaks.md`; recommended, owner
  OK'd, 2026-12-11), and step 38's two exploded-view bugs, proposed for step 44, and three
  small matches with FJ2012, proposed for that light session (`docs/tweaks.md`).
- An outside review of fidelity to F2021 (2026-12-10), each finding checked against the papers,
  gave steps 28, 29, 34, 35, 37 and 45; its b1 and Fragment D details are steps 32 and 36.
- A review of every drawn part against the reference set (2026-12-10, not a numbered step; 226
  parts in seven kinds: gears, shafts and tubes, linkages, frame, case and covers, indicators,
  markings): every tooth count, pin distance and surviving gear's size matched its source; what
  it found wrong or open went to step 30 (the shared numbers and the chosen back axes, done) and
  is in steps 31 (the four back axes, moved), 32 (tubes and arbors), 39 (the superior planets'
  gears), 40 (the Moon cylinder, the moulding) and 42 (the front pointers and stones); step 46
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
- Reference set (owner, 2026-12-10; seven ranks since 2026-12-11, recommended, owner OK'd, as
  a side session reported it): a part's shape, size or place comes from F2021 and its
  supplement in words and numbers; else the modern papers 2021 relies on for it, Wright's 2005
  observations among them; else a size scaled from a published CT slice or photograph; else
  Price 1974, pre-CT, for shapes more than sizes; else a 2021 render, for the layout of
  hypothetical parts only; else this project's own CT reading; else chosen. A size that
  follows a render is tagged chosen, and a render's shape is copied only by the owner's
  decision (the Moon phase cylinder's rod; the Sun's rays, the Dragon Hand's disc and four
  arms to a ring: owner, 2026-12-11). All other papers serve only the alternatives and the
  tests ([research.md](docs/research.md#the-reference-set-which-source-settles-a-part)).
- Mechanics settled before building (owner, 2026-12-06), each a setting where it says so, all in
  one options value (`CLAUDE.md`, "Architecture"):
  - Moon phase: the 2021 two-gear differential by default; Carman & Di Cocco's pin-and-slot
    [CDC2016] as a setting, its Earth–Moon : Earth–Sun ratio defaulting to Aristarchus's 19:1.
    Freeth's four-gear version (same output as two gears) is not offered.
  - Zodiac: even 360° scale, as in 2021. Uneven (solar anomaly) is planned as a setting,
    step 75, from the zodiac marks measured in [ECT2010] (in hand).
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
- Only the central arbor and what is fixed on it (b3, the Moon phase cylinder) is solid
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
- The Strap's hole and the D-plate's bearing are cut over r1's axis wherever r1 stands
  (`FrontGearTrains.strapMesh`, `dPlateMesh`; `StrapHoleTests`), and the arbor's tip must end
  inside the Strap (`FragmentDTests`): a step that moves r1 or the Strap's depth keeps both
  passing. The D-plate's lobe follows the idler 26, and the Strap has a hole for each arbor in
  `FrontGearLayout.strapBearings`, whose ends stand in front of it: a part put in the Circular
  Plate's first layer keeps `CircularPlateLayoutTests/nothingCollides` passing. A new pin or rivet on a part in a collision test joins that test's parts
  (`CircularPlateLayoutTests.parts` has the pillars' pins).
- Behind the Circular Plate the superior planets' layers keep the 2021 order and their modules
  the surviving gears' range (`CircularPlateLayoutTests/superiorLayersFollowThe2021OrderAtSurvivingSizes`),
  and Mars's pin gear, in a layer a1 reaches, stays inside a1's teeth
  (`CrankTests/a1ClearsWhatTurnsOnB1`): a part moved into layers 2 to 5 makes room some other way.
- A new back part deeper than the spiral pointers' brackets must move the Back Cover with it:
  the cover's place is `SpiralPointerFixing.reach` and 0.3 mm (`CoverClearanceTests` fails
  otherwise).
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

None.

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
- `/next-step`, step 2: a planned item that rests on a measurement not yet taken ("a width
  measured on the drawing") is measured before the proposal, not during the build. (Step 37's
  measurement showed the item's premise was wrong, so it was dropped at the proposal instead of
  after building; Claude's own reading of it, 2026-12-11.)
- The guard: refuse `git commit` on `main` (a merge commit apart), and `/next-step`, step 3:
  check the branch before the first commit. (In step 39 something switched the shared checkout
  back to `main` a minute after the step branch was made, so two commits landed on local
  `main`; found at the review, when the branch's diff was empty, and repaired by moving the
  branch to them and `main` back to GitHub's. Another program open on the same folder had switched it (owner,
  2026-12-11): no script of the project does. The fix is Claude's own reading, 2026-12-11.)
- `/next-step`, step 2: when a recommended change makes a prominent part look unlike the
  project's reference model, the proposal shows the two side by side (the source's picture
  and a sketch or render of the change) and asks about it as its own question, not as one line
  among the recommended changes. (Step 40 built Wright's arrangement of the Moon phase cylinder
  under the reference-set rule; the owner, seeing it, wanted the 2021 look as the default,
  which became step 41. Claude's own reading of it, 2026-12-11.)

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
