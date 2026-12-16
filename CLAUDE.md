# Antikythera — instructions for Claude Code

Antikythera is a macOS app (Swift and Metal) that shows the Antikythera Mechanism as Freeth et
al. reconstructed it in 2021: pick a date, and every gear, pointer and dial, front and back, moves
to where the ancient machine would put it, computed from the published tooth counts. Open source
(code under the MIT license; the inscriptions' translations keep their own, `LICENSE`), in a
public GitHub repository. The research behind it, with every
source tag the code cites, is [docs/research.md](docs/research.md).

<!-- template:start rules -->
<!-- Shared by every project made from dk-notice/claude-project-template; /update-from-template
replaces this block. Don't edit it here: this project's own rules go below the block, and a change
meant for every project goes under "Workflow changes to upstream" in state.md. -->

The owner does not read or review the code. They decide *what* gets built and check results by
using it. Claude owns *how*. So the code's real reader is the next Claude session: keep the project
organized enough that a fresh session can pick it up cleanly.

Start every session from GitHub's latest (below, "How we work"), then read `state.md`. Start a step with `/next-step`
(`.claude/skills/next-step/`): it holds the whole process, from reading to merging. The rules below
hold in every session, with or without it. Small work (tweaks, small bugs) starts with
`/light-step` instead: Claude reads, offers a menu, and the owner picks. A new project starts with
`/start-project`; an existing project being taken over (`TAKEOVER.md` exists), with
`/takeover-project`.

## How we work

- **Start from GitHub's latest.** Other sessions (on another computer, or in the cloud) push to
  GitHub too. A session-start hook (`scripts/session-start.py`) fetches and reports where `main`
  stands and the last CI run; it changes nothing. Before reading `state.md`, act on it: behind,
  `git pull --ff-only` on `main` (the guard refuses a new branch from a `main` that's behind);
  diverged or uncommitted changes, stop and tell the owner; CI
  failed, tell the owner, and fixing it comes before anything else. No report in the context:
  do the check by hand (`git fetch`, `gh run list --branch main --limit 1`). Then list the
  project's other running sessions (the app's session list, if the session has one): if one is
  working in the main checkout (a step branch, a merge), tell the owner before starting anything
  there. Several sessions sharing one checkout show up otherwise only as a half-finished merge.
- **One step or sub-step** from `docs/plan.md` per session. Never start the next one unasked.
- **Plan first:** before writing code, explain in plain language what will change and what the
  owner will see when it's done, then wait for approval. Code-level details are Claude's call.
- Keep commits small, so any bad change can be undone cleanly.
- **Worktrees only for parallel work.** One session at a time works in the main checkout on a step
  branch. In parallel work, the orchestrating session gives each file-editing subagent its own
  worktree and merges their branches. Read-only agents don't need one. While a step is in
  progress the main checkout is on the step branch, so the owner shouldn't build or run the
  project from it until the merge.
- **Side sessions** (a `/btw` side chat or a fork beside a step session) don't edit `.claude/`,
  `CLAUDE.md`, code or docs: they share the checkout, and `.claude/` edits are blocked there. They
  send what they found or decided (ideas, bugs, tweaks, research, a workflow change, written out
  exactly) to the step session with SendMessage, and the step session commits it. Don't ask the
  owner which.
- **A step is done when** it works the way a user would use it (checked by Claude: `docs/howto.md`,
  "Checking it works"), the tests pass, it has had a review, and the docs are current (below).
  Then tell the owner what changed and what to try.
- **Review before merging:** no human reviews the code, so every step's changes get a review
  (`/code-review` for bugs, `/simplify` for messy or duplicated code; which level: `/next-step`,
  step 5) and what's real is fixed.
- **Nothing outside the step gets built.** Ideas in `docs/ideas.md` are not part of the plan: don't
  build them unasked; if one fits the current step well, suggest promoting it. A bug noticed in
  passing goes in `docs/bugs.md`, a tiny change in `docs/tweaks.md`; neither is fixed mid-step
  unasked. When the owner raises a new idea, say which planned step or batch it would fit (or
  that it fits none, and why), and let the owner choose between a line in `docs/plan.md` and
  `docs/ideas.md`. A request from the owner that belongs to a later planned step is not built now and
  doesn't change that step yet: add one line under that step in `docs/plan.md`, "Owner asked
  (date), not yet agreed: …", with what is still to settle, and tell the owner in one line that
  it was noted and where. That step's proposal asks about it as an open question, not as part of
  the plan; agreed, the line is rewritten into the step; declined or not taken up, it is deleted.
- **New exposure is the owner's call.** A change that makes the project read files or data other
  people made, accept connections (even a local server or socket), store a secret or personal
  data, or run outside code (plugins, scripts, downloaded models) needs the owner's OK, even
  inside an agreed step: say so in plain words, name the maintained library that handles the
  hard part, and once agreed add a line to "Exposure" below. Never write our own cryptography,
  login or session handling, or decoder for a format that comes from outside (images, archives,
  documents).
- **Git:** `main` plus one branch per step, deleted after its merge (`git branch -d`). The guard
  (`scripts/guard.py`, `docs/howto.md`, "Guards") blocks force-push, `-D`, `--no-verify`, a
  push to `main` that no full `scripts/test.sh` pass covers, a merge into `main` before the
  branch's checks and tests passed, and a commit that holds a key or token. Beyond it: an unmerged branch
  the owner agreed to drop is tagged (`git tag dropped/<branch> <branch>`), the tag pushed, and
  the owner given the `git branch -D` line to run; if GitHub refuses a push (secret scanning,
  say), stop and tell the owner, never work around it. The merge commands and their order:
  `/next-step`, step 5.
- **Report only what happened.** Tell the owner which checks ran and which didn't; never report a
  check that didn't run as passed. Never present partial or placeholder behavior as working, in
  the app or in a report.
- **Two tries, then stop.** If two different fixes for the same failing test or check haven't
  worked, stop and tell the owner what fails and what was tried.
- **Buttons for choices.** When the owner has to approve, choose, or pick what comes next, ask
  with the question tool (clickable options) if the session has one: two to four options, the
  recommended one first and marked "(Recommended)", each a short label with a one-line effect.
  The box can hide what was written before it, so explain first and make each question and its
  options make sense on their own. Buttons are for a quick pick between things already explained:
  when the owner asks a question or needs a recommendation, answer it in the reply, and ask in
  plain text. Ask in plain text too when there's no such tool or the answer is open-ended (a
  name, a description). Don't hand the owner a prompt to copy unless it's meant for a different
  session.
- **Look facts up; ask for decisions.** When a fact is uncertain (a spec, an API, a measurement),
  look it up online first and use it if a source is convincing, saying where it came from. Ask the
  owner for decisions `state.md` doesn't settle (never guess one), or when sources conflict.
- Record the owner's decisions with a date where they're kept, so a later session knows not to
  reopen them without a new reason, and say how each was made: "owner, 2026-12-04" only for what
  the owner chose or said themself; "recommended, owner OK'd, 2026-12-04" for a recommendation
  they accepted. A decision the owner doesn't remember making is open again if they ask.

## Code style

- Plain over clever. No abstractions (interfaces, generics, plugins) until a second concrete case
  exists. Duplicating once is fine; abstract on the third copy.
- One concept per file, named in domain terms. No `Manager`, `Helper` or `Utils`.
- Comments explain *why* and what the logic *means*, not what each line does. Note where a
  technique came from when it was borrowed.
- Debugging aids (debug views, verbose modes, inspection commands) are first-class: keep them
  working.

## Documentation

- The docs are for a stranger reading on GitHub first, organized by feature; a fresh Claude
  session is the second reader. Update a doc in the same commit as the change that would make it
  wrong.
- Which doc a step must update, how decisions are recorded, and the fact-check before merging:
  `docs/howto.md`, "Docs for a step". There are no per-step notes: a step's record is its row in
  `docs/finished.md` and its merge commit's message. `docs/plan.md` holds only the work ahead.
- Name only tests that exist (`scripts/check-tests.py` catches a removed or renamed one still
  named), and label guesses as guesses.
- Writing style: short, plain language, an example instead of a paragraph. Delete out-of-date text
  instead of adding caveats. No filler, no marketing tone.

## Testing

- Build and test: **always `scripts/test.sh`** (one group or one test: see its header), as a
  command of its own. It prints a short summary, keeps the full log in `build/test.log`, and
  guards against the traps listed in its header; the guard blocks running the tool by hand.
- A failed snapshot or reference comparison means "look at it", not "it's broken". Re-approve a
  stored reference only after showing the owner.
- **Never delete, weaken, skip or mark as expected-to-fail a test to make a check pass.**
  `scripts/check-tests.py` catches a removed or newly skipped test; a weakened one only a review
  catches. Removing a test is a change of its own, agreed with the owner, that names each test
  removed in `docs/testing.md`; a renamed test is listed there under "Renamed".
- How to write a good test: `docs/howto.md`, "Writing a test". What is tested and what isn't:
  `docs/testing.md`.
- **CI, if the project has it** ("Testing in this project" says whether): every push and pull
  request on GitHub runs `scripts/test.sh`, `scripts/check-tests.py` and `scripts/check-docs.py`
  (`.github/workflows/ci.yml`), on GitHub's machines: an independent check that the tests pass.
  Sessions don't wait for it (it's slow); the next session looks at the result when it starts
  ("Start from GitHub's latest"). A red run on `main` is fixed before anything else. Without CI,
  the full `scripts/test.sh` pass that covers each push to `main` (`docs/howto.md`, "Guards")
  is the check.

## Where things are

`state.md` ("Where things are") lists the main docs and what each holds. Read before the work it
covers:

- `docs/plan.md` (the step's own section) before a step; `docs/how-it-works.md` before a step that
  touches code you haven't read. `/next-step` lists the reading by kind of step.
- `docs/howto.md`: before testing, checking it works, or extending the project in a way it
  documents.
<!-- template:end rules -->

<!-- Everything below is this project's own: /update-from-template never changes it. -->

## Architecture (fixed)

Fixed means a session doesn't change it without the owner's OK. One Swift package, seven modules.
Each may import only the modules above it in this table, and only the frameworks its row allows,
except ModernSky: it imports no module, and within the package only App imports it, and WebCore may (step 77's Re-anchor).

| Module | Folder | Rules |
|---|---|---|
| Mechanism | `Sources/Mechanism/` | The reconstruction as numbers: every gear's tooth count, module and arbor; the trains as exact fractions; the epoch and calibration; and, for a given moment, the angle of every arbor and the reading of every dial (Metonic month, Saros cell and eclipse glyph, Moon phase, planet longitudes), and the readout's text. No Foundation, only the C library's math (`Darwin`, `Glibc`, `WASILibc`), so its WebAssembly build stays small (owner, 2026-12-14); no Metal, AppKit or SwiftUI. Never reads the system clock: the moment is an input. The single source of truth for what turns and how far. |
| ModernSky | `Sources/ModernSky/` | The modern sky's formulas, for Re-anchor only: ΔT, the mean Sun and Moon, the planets' orbits (owner, 2026-12-07). No Foundation, only the C library's math, as Mechanism; imports no module. Mechanism never imports it, so the sky tests can still catch a modern ephemeris slipped into the model; the App turns its numbers into Mechanism's options. |
| Geometry | `Sources/Geometry/` | Turns Mechanism's specs into triangle meshes: triangular teeth, plates, pillars, dial rings, spirals, pointers. No Foundation, only the C library's math, as Mechanism, so the web version builds it (owner, 2026-12-10; Foundation and `simd` out since step 70). Letter outlines are baked from the fonts in `fonts/` by `scripts/bake-fonts.sh`, not read from a font file or Core Text (step 70). Meshes are built once, not per frame. |
| Scene | `Sources/Scene/` | What is drawn, with no platform of its own (step 71): materials, finishes, the bronze's age, the cut, the camera, the draw items and their transforms, and the views' choices (plates shown, the evidence view, the cutaway, each part's finish); every mesh in one numbered list (`MeshList`) that a renderer copies to its GPU, and every part placed for a moment (step 72). No Foundation, only the C library's math, as Mechanism, and not Apple's `simd` (its own `Transform`, Geometry's `VectorMath`), so the web version builds it. |
| Renderer | `Sources/Renderer/` | Metal: GPU buffers, shaders, lighting, drawing Scene's draw items, rendering offscreen to an image. Adapted from Lepine's renderer. Knows meshes, transforms and materials, and no gear by name. Imports only Foundation, Metal, `simd`, Geometry, Scene, and Core Graphics, ImageIO and UniformTypeIdentifiers for writing images. |
| WebCore | `Sources/WebCore/` | What JavaScript calls (step 73): the readout, the meshes, the parts placed for a moment and the design manifest, and the web viewer's date and its moves (step 76a), as plain numbers and text through the WebAssembly memory, each input range-checked. Imports Mechanism, Geometry and Scene, and may import ModernSky; no Foundation, only the C library's math. Built to WebAssembly by `Web/core/`; on the Mac it builds and does nothing. No other module imports it. |
| App | `Sources/AntikytheraApp/` | The window, the date and crank controls, the camera, the command-line options (`--render`, `--readout`, `--video`, `--control`) and the control channel, and movie writing (AVFoundation). Connects the others; holds no astronomy of its own. |

- **Every action runs without the window** (owner, 2026-12-06). Each thing a user can do in the
  window is a command in the App module that the window calls, and the same command can be run
  from the command line or sent to a running window over the control channel (a local socket,
  `--control`, driven by `scripts/control.sh`). So a feature is checked by running it, and tests
  drive the same code a user's action does.
- **Exact arithmetic.** Every train's ratio is an exact fraction, and every angle is computed
  from the moment through those fractions with 128-bit integers, then turned into a floating-point
  angle last. Nothing is added up frame by frame, so no dial can drift from the gearing.
- **Reconstruction options are data** (owner, 2026-12-06). Every choice the user can switch (Moon
  phase gearing, Dragon Hand, calendar ring holes, pointer reset, leap-year step, time faithful or
  re-anchored, planet calibration) is a field of one options value passed into Mechanism with the
  moment; Mechanism never reads a setting any other way. A test covers each option wherever its
  output differs from the default.
- **Time.** The input is a moment in Julian days (UT). Dates before 15 October 1582 are Julian
  calendar dates; years are astronomical (205 BC is year −204). The main drive wheel b1 turns once
  per 365¼ days [F2021-SI p.53].
- **Sign convention:** a positive angle is clockwise seen from the front [F2021-SI §4.1.2]. Back
  dials are seen from the back, so their pointers' signs flip there.
- **Units:** millimeters for lengths, radians for angles in code, days for time. The center of b1
  is the origin; +Z points from the back face towards the front face.
- Platform: macOS 15 or later on Apple silicon, M1 included (owner, 2026-12-10; macOS 15 since owner, 2026-12-13, to test on an M1 running it; the studio light in half floats since step 57; no API newer than macOS 15 without the owner's OK), Swift 6 language mode with strict concurrency.
  Metal 3 API, as in Lepine. The Renderer uses only Metal features WebGPU also has, so the web
  version can port it (step 75): no tile shaders or imageblocks, programmable blending, mesh
  shaders, MetalFX or MPS; a memoryless target only where an ordinary texture gives the same
  picture (recommended, owner OK'd, 2026-12-13). No third-party dependencies without the owner's OK: Apple frameworks
  only (video through AVFoundation, no ffmpeg).
- Outside material: see `ASSETS.md`. Published numbers go into the code with their source tag;
  figures, photographs and videos from the papers are never copied in. The papers stay in
  `reference/` (ignored by git).

The table's rules are enforced by `Tests/ArchitectureTests/ArchitectureTests.swift`: it fails when
a module imports a module or framework its row doesn't allow, when Mechanism reads the system clock, when a shader uses a feature WebGPU lacks, or
when a folder under `Sources/` isn't in the table. A failure there means the change is in the wrong
place, not that the test is wrong. A new folder or layer is added to the table and to the test in
the same commit, with the owner's OK.

## Exposure

Where the project meets the outside world (recommended, owner OK'd, 2026-12-12). No third-party
packages, so there is nothing for a dependency audit.

- **Control channel** (`--control`, `Sources/AntikytheraApp/ControlChannel.swift`): a
  Unix-domain socket in the user's own temporary folder, not the shared /tmp; nothing listens on
  the network; the socket file is the user's alone (`0600`). A line over 4,096 bytes, or one not
  whole (newline included) within 5 s of being accepted, is refused and not run, and a connection that
  doesn't read its reply is dropped after 5 s.
- **Local probe page** (step 68; `Web/` since step 75a): `python3 -m http.server 8765 --bind 127.0.0.1`, run by hand
  (or as `.claude/launch.json`'s "web", for the desktop app's browser) to view `Web/`, and stopped
  after use; loopback only, not part of the app (in the step-68 plan the owner approved,
  2026-12-14). `Web/renderer/check.py` serves `Web/` the same way for the check's length only,
  and drives Chrome over its DevTools pipe, which opens no port (step 75a).
- **Reference data** (`scripts/fetch-sky.py`, `fetch-planets.py`, `fetch-eclipses.py`): JPL
  Horizons and NASA's eclipse pages, fetched by hand with Python's standard library; the output
  is committed after a look, and tests never touch the network.
- **PTM reader** (`scripts/relight-ptm.swift`): our own reader for NYU's polynomial texture maps,
  run by hand on files from that archive. An accepted exception to "no decoder of our own"
  (recommended, owner OK'd, 2026-12-12): a research tool, not part of the app.
- **Fonts:** our own TrueType reader (`scripts/fonts/TrueTypeFont.swift`, step 69) reads the
  two fonts in `fonts/`, Aegean and the labels' Routed Gothic Narrow, allowed (owner, 2026-12-12:
  "it's a font, let's be realistic about the risks"; the labels' font, owner, 2026-12-14). Since
  step 70 it runs only in `scripts/bake-fonts.sh`, by hand, on those two files in the
  repository: the app and the website ship baked outlines and read no font file (owner,
  2026-12-14).
- **Studio light on the web** (step 75): our own RGBE decoder in JavaScript for the bundled
  `studio_small_09_2k.hdr`, accepted as the font reader is (recommended, owner OK'd,
  2026-12-14): the file ships with the site and never comes from a user.
- **The Linux CI and GitHub Pages** (step 76b; `.github/workflows/ci.yml`): runs on GitHub's
  machines only, with Apple's official Swift image, swift.org's WebAssembly SDK checked by its
  checksum, and GitHub's own actions pinned to a commit (Node among them); no secret stored, and
  only the deploy job may write to Pages (in the step-76b plan the owner approved, 2026-12-14).
  The published site is `Web/`'s files as they run locally.
- **URL parameters on the web** (step 77b, `Web/kept-settings.js`; step 76d's test settings,
  `Web/bench.js`, read the address the same way): a shared link's settings are input someone else
  wrote. Each value is range-checked as the control channel's are, unknown keys are ignored,
  and nothing from the URL is inserted into the page as HTML (recommended, owner OK'd,
  2026-12-14).
- **Settings kept in the browser** (step 77b, `localStorage`, in the plan the owner approved,
  2026-12-15): the visitor's own Settings choices, nothing personal, read back through the same
  checks as a link's; damaged or refused values fall back to the default.
- **Visit counts on the website** (`Web/index.html`, owner, 2026-12-15): GoatCounter's script,
  a pinned version (count.v5.js) checked by its integrity hash, sends each visit's page path,
  query (which holds a shared link's settings: accepted, owner, 2026-12-15), title, referrer,
  screen size and bot flag to dk-notice.goatcounter.com, which also sees the browser and the
  rough country from the request; no cookies, and nothing stored in the browser except its
  own opt-out flag (`#toggle-goatcounter`). The Mac app sends nothing.

## Fidelity

- A published expert reading (of the CT, of a fragment) outranks the project's own. Our own CT
  reading only fills a gap no source covers, and never overrides a source without the owner's OK
  (owner, 2026-12-11).
- The bar is no blatant errors: a wrong part, shape or place, a collision, something missing.
  "1 to 3 mm is fine" was a casual remark, not a set number (owner, 2026-12-12); under 1 mm
  is not worth a step.
- Our own tests and thresholds are not evidence. When a source contradicts one, say so and
  propose changing the test; never offer it as a reason the source must be wrong (recommended,
  owner OK'd, 2026-12-13: a gear-on-plate test of ours was offered against the CT's plate size).
- **The design is locked** (owner, 2026-12-12; what is locked: `docs/features/design-lock.md`): no step changes a
  part's shape, size or place, the dials' markings, or the reconstruction options. Only
  materials, lighting, views and the like change. A blatant error is fixed only by the owner's
  dated decision. `DesignLockTests` holds it: a failure there is re-approved only with the
  owner, as a reference picture is ([design-lock.md](docs/features/design-lock.md)).

## Steps in this project

- **Two tracks, the Mac app and the web version** (owner, 2026-12-10; written here at step 79):
  a step that changes what a user sees or does is done when it works in both, checked in both
  (`docs/howto.md`, "Checking it works"), unless its plan says it is for one only. Every merge
  builds and tests both: `scripts/test.sh` on the Mac, and the web's checks that the change
  touches (`docs/howto.md`, "Project additions"); the Linux CI runs the portable side again.
- Before asking "Wrap up this session?", say whether what the step found changes any later step
  (its order, size or need). If it does, propose the change to `docs/plan.md` first.
- When `/next-step` finds that the plan's next item is a light session, start `/light-step`
  directly instead of asking: its menu is where the owner chooses (recommended, owner OK'd,
  2026-12-13; asked and answered "yes" four times in one day).

## Code style for this project

- Swift: Apple's API design guidelines for naming. Gears use their 2021 labels from [F2021-SI]
  (`b1`, `e3`, `k2`); dials and cycles use the papers' names (`metonic`, `saros`, `exeligmos`,
  `callippic`), each defined in `docs/how-it-works.md` the first time it appears. The hypothetical
  Callippic output gear never takes the label "q1", which also names a real surviving gear
  ([docs/research.md](docs/research.md#pitfalls-for-the-code)).
- Every number from a source carries a comment with its tag from
  [docs/research.md](docs/research.md#sources) and the page or table: `// [F2021-SI Table S8]`.
  A number chosen rather than published says so: `// chosen: not published (step 3)`.
- A hypothetical part (one with no physical evidence: the Dragon Hand, the planet trains, the
  Callippic gearing) is marked so in code and labeled so in the app.
- US spelling in user-facing text, docs and identifiers ("color", "center", "license") (owner,
  2026-12-06). `docs/research.md` keeps the research's own spelling.

## Testing in this project

- Run `scripts/test.sh` with nothing after it (no `| tail`, `;` or `&&`): its summary is already
  short, and the guard blocks a chained run.
- CI on Linux only (owner, 2026-12-10; step 76b): every push and pull request runs the portable
  modules' tests (`swift test`, not `scripts/test.sh`, which needs the Mac), `check-docs.py`,
  `check-tests.py` and the WebAssembly core's check, and a push to `main` that
  passes publishes the web viewer to GitHub Pages ([ci-and-site.md](docs/features/ci-and-site.md)).
  The Mac side has none (owner, 2026-12-06: GitHub's Macs are slow, virtual and have no real
  GPU), so `scripts/test.sh` on the Mac before each merge stays the check.
- Tests use Swift Testing (`import Testing`), not XCTest, one test target per module
  (`Tests/<Module>Tests/`) plus `ArchitectureTests`. A suite or a single test is named for
  `scripts/test.sh` as `<Suite>` or `<Suite>/<test>`.
- The strongest tests compare the mechanism with the real sky and the eclipse record, and check
  that it is wrong in exactly the published ways: a two-sided tolerance, so a test also fails if
  the model is too accurate (a modern ephemeris slipped in). Reference data (JPL Horizons, NASA's
  eclipse canon) is fetched once by a script and committed as small files; tolerances name their
  source.
