# State

Updated: 2026-12-14 (step 76c: Scene tests on Linux; step 77 next)

Last workflow retro: 2026-12-14.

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
- **"Workflow changes to upstream" holds only what the owner changed or agreed**, tagged as
  decisions are: never a session's own lessons (those are for `/workflow-retro`).
<!-- template:end state-rules -->

## Now

- Batch 11, the web version: 75a to 76c done ([ci-and-site.md](docs/features/ci-and-site.md)).
  Next: 77, Settings caught up (`docs/plan.md`).
- Open, not yet agreed (2026-12-15): the web UI shell's design, before 77 and 78. Proposed: a
  new step 76d (the shell: a full-window view, a time bar, a plain-English readings placard,
  one panel that is a side drawer on desktop and a bottom sheet on phones, every control sending
  the Mac's command strings), with 77, 78 and 80 filling that panel. Peel-back as presets of the
  plate list, its order following the face in view. Open questions: panel contents exported by
  WebCore so both apps share the wording; clicking a part for its sources (declined 2026-12-08);
  framing fixed on the Mac too; a Safari blur and pixel-density check first; an Explore/Study
  switch; a scroll-driven story beside the viewer (parked idea or front door). Mock-up (private):
  https://claude.ai/artifact/K5GCoWMAKF7anA4ieToqUn. Settle these with the owner before 77.
- The outside review of Scene, WebCore and `Web/` was put off at 75a (owner, 2026-12-14):
  offer it again at the batch's end.
- Fragment A's CT readings and pictures: `reference/PAK2018-CT/`, outside git ([ASSETS.md](ASSETS.md)).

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
  2021 model has it, with 354 as a switch labeled a correction to the 2021 model [BTDR2020, WB2024];
  planets on the 2021 rings, labeled hypothetical; planets calibrated at the epoch in
  whole-tooth steps, exact as a setting;
  sky tests two-sided wherever the error band is sourced; the case in Part 2.
- Pure 2021 (owner, 2026-12-08): every default is the model of Freeth et al. 2021 and its
  supplement; every other choice is an alternative, under "Alternative reconstructions" in the
  Settings panel, closed by default, and listed with its source in
  [window-and-commands.md](docs/features/window-and-commands.md#pure-2021-and-the-alternatives)
  (`ReconstructionOptionsTests`). So the Dragon Hand is fitted by default, labeled hypothetical,
  and exact planet calibration is an idealization among the alternatives.
- Reference set (owner, 2026-12-10; seven ranks since 2026-12-11, recommended, owner OK'd, as
  a side session reported it): a part's shape, size or place comes from F2021 and its
  supplement in words and numbers; else the modern papers 2021 relies on for it, Wright's 2005
  observations among them; else a size scaled from a published CT slice or photograph; else
  Price 1974, pre-CT, for shapes more than sizes; else a 2021 render, for the layout of
  hypothetical parts only; else this project's own CT reading; else chosen. A size that
  follows a render is tagged chosen, and a render's shape is copied only by the owner's
  decision (the Moon phase cylinder's rod; the Sun's rays, the Dragon Hand's disc and four
  arms to a ring: owner, 2026-12-11). Where this project's CT reading clearly contradicts Price
  1974, the CT's size is drawn, for the parts the owner agreed (a1's socket, b1's hub, the
  bridge over k2; the Main Plate's thickness: owner, 2026-12-12); elsewhere Price still outranks it. Step 49 admitted
  Carman & Di Cocco's CT measurements for the Moon phase cylinder's chosen sizes only, ranked
  with this project's own CT reading (recommended, owner OK'd, 2026-12-12; in `research.md`'s
  ranking since step 49). All other papers serve only the alternatives and the
  tests ([research.md](docs/research.md#the-reference-set-which-source-settles-a-part)).
- Mechanics settled before building (owner, 2026-12-06), each a setting where it says so, all in
  one options value (`CLAUDE.md`, "Architecture"):
  - Moon phase: the 2021 two-gear differential by default; Carman & Di Cocco's pin-and-slot
    [CDC2016] as a setting, its Earth–Moon : Earth–Sun ratio defaulting to Aristarchus's 19:1,
    its gears drawn since step 43.
    Freeth's four-gear version (same output as two gears) is not offered.
  - Zodiac: even 360° scale, as in 2021. The uneven scale as a setting was dropped at the
    design lock (owner, 2026-12-12: `docs/ideas.md`, "Not wanted").
  - Spiral pointers at the end of their spirals: reset automatically by default; "manual" shows
    "reset needed" and a control, as on the original.
  - Calendar ring in leap years: steps back a day automatically by default; manual as a setting.
  - Teeth: even triangles. No uneven dividing: nobody has published it tooth by tooth.
  - Arbor and dial positions: measured where the evidence is clear, chosen where not, each marked
    (step 3).
  - Plates: each can be shown or hidden, to see the gearing.
- Batch order: `docs/plan.md`, "Order" (owner, 2026-12-08 to 2026-12-14).
- License: MIT for the code; the inscription translations' CC BY 4.0 and CC BY-NC 4.0 stated
  as exceptions in `LICENSE`, the About panel and the README (recommended, owner OK'd, 2026-12-13).
- Fidelity's bar (owner, 2026-12-12): no blatant errors, then lock the design. Locked: a
  locked item changes only for a blatant error, by the owner's dated decision (`CLAUDE.md`,
  "Fidelity").
- Tests (owner, 2026-12-10): a full run's tests within 60 s (`scripts/test.sh` warns above it);
  the suite reviewed for duplicate, low-value and slow tests at each batch end (`docs/howto.md`,
  "Tests still lean"); the shared testing workflow lives in the template.

### Rules a step in any area can break

Only the project-wide ones. Each feature's own rules, with the tests that enforce them, are in
its page's Decisions (`docs/features/`); read the page before changing that feature.

- Mechanism, ModernSky, Geometry and Scene import no Foundation, only the C library's math
  (`Darwin`, `Glibc`, `WASILibc`), so the WebAssembly build stays small (owner, 2026-12-14;
  `ArchitectureTests`); Geometry and Scene use `VectorMath` on the standard library's SIMD
  types, not Apple's `simd`, and Scene its own `Transform`, whose turns and products are Apple's
  formulas to the last bit (`TransformTests`): a new turn or product goes through it, or pictures
  shift by a pixel unnoticed. Mechanism's numbers are written out
  by its `Readout`, not `String(format:)`; a Scene type's text for commands stays in the App
  (`Cutaway.text`).
- Dates run from 4713 BC to the end of AD 999,999 (`CalendarDate.latestYear`, `ShownDates`, held by the Mac's
  window and the web viewer alike); a run's moments are on the millisecond and a crank's on `Crank.momentGrid`.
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
  rename runs through every module and test.
- A change to Mechanism, ModernSky, Geometry, Scene or WebCore runs `Web/core/check.sh` before
  merging (`docs/howto.md`, "Checking the portable core"): `scripts/test.sh` doesn't build the
  WebAssembly side, so a Foundation call or a WebCore layout change passes it unseen until the
  Linux CI runs after the push. `core.js` follows Swift's layouts (`CoreLayoutTests`), and
  `Web/core/readouts.txt` the readout's text (`StoredReadoutTests`).
- A test that only reads the scene goes in SceneTests, so the Linux CI runs it; AppTests only
  for rendering, the `Viewer` or the command line ([testing.md](docs/testing.md)).
- The web renderer copies the Metal shaders function for function (`Web/renderer/*.wgsl`): a
  change to a shader, a uniform struct or a look the Mac draws is carried to its WGSL twin in the
  same step, and `Web/renderer/check.py` run before merging (`docs/howto.md`, "Checking the web
  renderer"); `UniformLayoutTests` holds the structs' layouts and the copied settings.
- Every mesh goes into the scene's `MeshList` (`MeshList.add`); the renderer copies the list
  as it grows, so nothing uploads a mesh any other way.
- Every drawn part carries a name from Mechanism's `Connections`, with what drives it and what
  holds it, and takes its evidence class (`Evidence`) from that entry; a new part gets an entry
  (and a source for its class), and the App decides no class of its own. A part with no driver or
  holder drawn beside it lists a gap naming a later step, or no step for an owner's dated
  decision to leave it undrawn (the lunar-day pointer's train, owner, 2026-12-08)
  (`ConnectionAuditTests`); a step that fills a gap deletes it. A surviving part is never held
  by a hypothetical one, but q1 on the 2021 rod
  (`EvidenceTests/noSurvivingPartIsHeldOnlyByAHypotheticalOne`); bronze is never hypothetical
  and pale never surviving (`EvidenceViewTests/paleMeansHypotheticalAndBronzeMeansNot`), so a
  changed class may change the plain material too. The plain look keeps its
  materials (evidence view: [evidence-view.md](docs/features/evidence-view.md)).
- The Renderer uses only Metal features WebGPU also has (`CLAUDE.md`, "Architecture"), so
  step 75 can port it; a new pass or texture keeps to that list
  (`ArchitectureTests/shadersUseOnlyWhatWebGPUHas` reads the shaders and the Renderer's Swift;
  no test covers memoryless targets).
- A part's finish follows its material and its name's last word (`PartFinish`), with its axis
  along its own z: a round part not named rod, arbor, tube or hub, or built crosswise, gets
  the wrong marks, and nothing fails ([finishes.md](docs/features/finishes.md)).
- Every mesh the scene builds must be closed (touching closed pieces allowed), since the cutaway
  draws each cut part's inside as its cut face, and every piece must face out (an outline's
  outer loop counterclockwise), or it lights as if seen from behind: a new shape or part must keep
  `CutawayTests/everyDrawnMeshIsClosed` passing.
- Only the central arbor and what is fixed on it (b3, the Moon phase cylinder) is solid
  on the central axis: a new gear, hub, tube or plate round it needs a hole no narrower than
  the arbor (`FrontGearLayout.centralBore` for a gear), or
  `CutawayTests/onlyTheCentralArborAndWhatIsFixedOnItIsSolidOnTheAxis` fails.
- Every hypothetical part's `Connections` entry carries a `HypotheticalGroup`, the name the
  export credit gives it (`ReconstructionCreditTests/everyHypotheticalPartHasAGroupAndNoOtherDoes`);
  a new picture output adds the credit and record through `ExportRecord`
  ([export-credit.md](docs/features/export-credit.md)), and a new departure from the 2021 model
  gets a line in `ReconstructionCredit.departures`.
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
- Letters come from the baked outlines (`BakedFont`), with no fallback font: a character outside
  the baked ranges stops the app. A new label or engraved character must be baked from Aegean
  (or drawn, `DrawnLetter`) or from Routed Gothic Narrow (`LetteringFontTests`,
  `TrueTypeFontTests/everyLabelCharacterIsInTheLabelsFont`); after changing `fonts/` or
  `scripts/fonts/`, run `scripts/bake-fonts.sh`, and `scripts/bake-fonts.sh --check` before
  merging: no test notices stale baked files ([lettering.md](docs/features/lettering.md)).
- Every word engraved on a dial takes a `LetteringLanguage` and has its English, placed by its
  Greek line (`Lettering.saying`); a new one joins `LetteringFontTests.everyEnglishLine` and the
  placement tests' English runs ([english-lettering.md](docs/features/english-lettering.md)).
  A long inscription's English is its edition's translation line for line, fitted from its Greek
  line's start (`BackPlateInscription.englishLettering`, step 27i), the edition's brackets read by
  `EnglishLettering.typed`, placed by `EnglishLettering.fitted`; the other three likewise from
  `IAM2016Translations` (step 27j), whose CC BY-NC text stays in that file alone.
- A blatant-error fix to a locked part (`CLAUDE.md`, "Fidelity") first reads the geometry rules
  in [design-lock.md](docs/features/design-lock.md#rules-for-changing-a-locked-part): arbor
  widths, k2 behind e4, the Moon phase cylinder's inside, the Strap over r1, the superior
  layers, the Back Cover's depth, short shafts in the exploded view.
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

- None.

## Known limits

Each feature page's "Known limits" holds them; a stranger meets first the chosen sizes
([case.md](docs/features/case.md), [frame.md](docs/features/frame.md),
[circular-plate.md](docs/features/circular-plate.md)) and the limits of
[re-anchor.md](docs/features/re-anchor.md), [releases.md](docs/features/releases.md) and
[web-viewer.md](docs/features/web-viewer.md).

## Workflow changes to upstream

Changes to how we work that aren't specific to this project, to copy back into
`dk-notice/claude-project-template`. Delete a line once it's been copied.

- `/next-step`: when the plan's next item is a light session, start `/light-step` directly
  instead of asking (recommended, owner OK'd, 2026-12-13; here in `CLAUDE.md`, "Steps in this
  project", until the template has it).
- `/light-step` and `/update-from-template`: the `land.py` line says "as a command of its own",
  as `/next-step`'s does (recommended, owner OK'd, 2026-12-13: the guard blocked `land.py | tail`
  in six such sessions in one day).
- `docs/howto.md`, "Outside review": first find which commit the review read and count the
  commits since (recommended, owner OK'd, 2026-12-13; here under "Project additions").
- A worktree session can't land the way `/next-step` says (owner, 2026-12-11: that session
  landed from the main checkout instead): the guard's merge check reads the pass records in the
  main checkout's `build/`, but a worktree's checks write theirs in its own. Either the guard
  also accepts the records of the worktree that has the branch, or the skill says to land from
  the main checkout.
- A project's own count printed by `land.py` beside "Test cost" (recommended, owner OK'd,
  2026-12-12: here, `scripts/count-chosen.py`'s line): a hook in the shared script that runs a project script if one exists.
- `/next-step`, before "Wrap up?": say if the step's findings change later steps, and propose
  the plan change first (recommended, owner OK'd, 2026-12-12; in `CLAUDE.md` for now).
- `CLAUDE.md`, "Testing": `scripts/test.sh` with nothing after it, no `| tail`, `;` or `&&`
  (recommended, owner OK'd, 2026-12-12; in `CLAUDE.md` for now).

- Script gaps from Gemini's review (recommended, owner OK'd, 2026-12-13): `guard.py` passes
  `|| true`, `&`, `xcrun swift test`, and fails open on a `<<\EOF` body with an apostrophe;
  blocks `commit -am "-n"`. `check-tests.py` misses `Suite/test` in docs and
  `.enabled(if: false)`; `check-docs.py`, indented fences; `land.py` doesn't fetch first and
  hides `check_push`'s message.
- Docs cheaper to keep (workflow retro, recommended, owner OK'd, 2026-12-14; here in
  `docs/howto.md`, "Project additions", "Docs for a step", until the template has it):
  `_template.md`'s "Files" names main types and test suites, not paths; facts said once;
  how-it-works by module job, testing.md by test group; the fact-check brief checks claims and
  stale descriptions, not names; a step's record in its merge message and plan row only.
- `check-docs.py`: a capitalized name in backticks must be declared in the code (here in its
  project section; recommended, owner OK'd, 2026-12-14).
- `docs/plan.md`'s numbering: a split step takes a letter, later steps are never renumbered
  (recommended, owner OK'd, 2026-12-14).

## Where things are

| Doc | Holds |
|---|---|
| `docs/plan.md` | How the batches work, the next batch's steps with what each proposal must settle, later batches, tables of finished batches and finished steps (one line each), one note per batch-end check |
| `docs/education/` | An outline for teaching material about the mechanism |
| `docs/history.md` | A timeline of the mechanism's discovery, imaging and decoding, with sources |
| `docs/research.md` | The research brief: the reconstruction, gear tables, epoch, eclipse model, tests, disputes, gaps, and the sources every tag in the code points to |
| `docs/features/` | One page per feature, with its Decisions |
| `docs/how-it-works.md` | Terms, folders, layers |
| `docs/howto.md` | Build and run, testing, writing a test, checking it works, reading by kind of step, docs for a step, checking a cleanup, undoing a step, batch-end checks, project additions |
| `docs/testing.md` | What's tested and what isn't |
| `docs/accuracy.md` | Four estimated scores of how accurate the model is (motion, parts, guesses, coverage), what would raise each and where to stop, with their history; rescored at steps 49 and 50 and each batch's end (owner, 2026-12-12) |
| `docs/ideas.md`, `docs/bugs.md`, `docs/tweaks.md` | Parked ideas, known bugs, tiny changes |
| `ASSETS.md` | Outside material, its license, where the papers in `reference/` come from, and reading them |
| `CHANGELOG.md` | What each version adds; its section is the release's notes |
| Sister projects | Lepine (`dk-notice/lepine`, beside this project): the renderer's source, and for anything more of it (ray tracing). Foldscape (`dk-notice/foldscape`): the model for video |

## Machine setup

- Owner's machine: MacBook Pro, M4 Max, macOS 27.0.
- Xcode 27.2 (Swift 6.4.2) at `/Applications/Xcode.app`, with its Metal toolchain.
- The open-source Swift 6.4.2 (swiftly, not on the shell's path) and its WebAssembly SDK, for
  the web side ([howto.md](docs/howto.md#webassembly-toolchain)). Node 26 (Homebrew) runs
  `Web/core/check.mjs`; Google Chrome runs `Web/renderer/check.py`.
- `gh` signed in to GitHub as `dk-notice`.
- `reference/papers/` holds the PDFs listed in `ASSETS.md`; a fresh clone needs them downloaded
  again by hand.
