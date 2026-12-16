# The core in WebAssembly

## What it does

Mechanism, Geometry and Scene, the modules that compute every reading and build and place every
part, run in a browser as one WebAssembly file, `core.wasm`. JavaScript calls it for:

- the readout for a date and options, the same text the Mac app's `--readout --date` prints;
- every mesh, as arrays of points, normals and triangles;
- every part drawn at a date, with its mesh, place, material (aged), finish, wear and evidence
  class, and its name;
- the design manifest, as `--design-manifest` prints it;
- the moment the web viewer shows, held as an exact fraction, and the moves that change it: a
  typed date, a step, the crank, the epoch, now and a run, each as the Mac's command of that
  name moves it ([web-viewer.md](web-viewer.md)); the parts there, pulled apart by any amount of
  the exploded view, in any of the Views drawer's looks, one train alone or with the part stamps;
  what the dials read there in a visitor's words, for the readings card (`Readings`); guide
  mode's cards, read from the cards file the page fetches, a card's words and live reading, and
  its spotlight on the parts (`ShownGuide`, step 80b); and the next full moon, eclipse and the other Moments after it, found by the mechanism
  (`NotableMoment`, `wc_moment` and `wc_moments`).

A check compares all of it with the Mac app. A small page shows the readout and the scene's size
for a typed date. The WebGPU renderer draws what it gives ([web-renderer.md](web-renderer.md)).

## How to use it

Install the toolchain once ([howto.md](../howto.md#webassembly-toolchain)), then from the
repository root:

```
Web/core/check.sh                              # builds core.wasm, then compares it with the Mac's results
python3 -m http.server 8765 --bind 127.0.0.1 --directory Web/core
```

`check.sh` runs `Web/core/build.sh` (which writes `Web/core/core.wasm`, ignored by git), then
`node Web/core/check.mjs`, which needs no Mac app: the Mac's side is stored in the repository, so
the Linux CI runs the same check ([ci-and-site.md](ci-and-site.md)). Node has to be installed, but
no npm packages are used. It prints `same` or `DIFFERS` for each comparison and exits 1 if any differs:

```
readouts stored: 11 cases                                same
readout -204-05-12                                       same
readout -204-05-12, by settings                          same
...
design manifest, written in WebAssembly                  same  to the character
lettering: nothing left off                              same
arrays: 336 parts, 315 meshes, against the manifest      same  255 names
refusals: 9 bad inputs                                   same
the moment shown: typed, cranked, stepped, run, refused, exploded, read, settings same
views: one train, stamps, looks, hidden, cut, refused    same
guide: cards file, a card, its spotlight, refused        same
core.wasm: 12.1 MB, 3.33 MB gzipped, limit 10 MB         same
```

- **Readout:** six dates with the default options (the epoch, an eclipse in the Saros dial's
  first cycle, J2000, a recent date, both ends of the date range), then three dates with every
  readout option changed from its default, then two re-anchored dates, each against the Mac's `--readout` with the matching
  flags, stored in `Web/core/readouts.txt`, character for character. Each is compared twice: by
  its option codes, and through the settings (its flags sent as setting commands, `…, by
  settings`); the re-anchored ones, which no code expresses (`-`), only through the settings. `StoredReadoutTests` keeps
  that file true; when it fails, it writes the fresh file to `build/readouts.txt`, to look at and
  copy over.
- **Design manifest:** the text the core writes, against
  `Tests/SceneTests/References/design-manifest.txt`, each setting's table filled in from the
  first as `DesignManifest` reads it, part by part within the manifest's own slack. It says
  `to the character` when the texts are equal, `within the slack` when only rounding differs.
- **Arrays:** what a renderer will read. Every part's piece count, box, triangle count and volume
  are worked out in JavaScript from the exported parts and meshes. They must match the stored
  manifest's first section within the manifest's own slack (0.011 mm, and a millionth of a large
  volume).
- **Refusals:** nine bad inputs must each be refused as a `CoreError`, not run and not a
  trap: numbers JavaScript would wrap into valid ones (2^32 + 365 arrives as 365, NaN as 0), the
  wrong number of options, an age past the last, and lengths that would read past the memory
  (a date's and a setting's).
- **The moment shown:** a typed date, a crank turn, a year's step, the epoch and a run land
  where the Mac's commands do (`crank 1` at the epoch: -0204-07-30 04:12:07), a refused crank
  leaves the date, the speeds are `Run.presets`, and the parts there are those `parts` gives for the
  same date, and come apart when exploded. The next lunar eclipse from 2026 Dec 15 is the
  readings card's Dec 31, and an unknown moment is refused, leaving the date. Re-anchored there, the readings say so; a refused
  setting leaves the anchor; every setting has its words and choices, and the credits carry the
  CC BY-NC 4.0 line.
- **Views:** one train draws fewer parts, all among the whole machine's, the Saros pointer in
  the Saros train; each stamp follows its part as `<part> stamp`; By Evidence recolors; hidden,
  no hypothetical part is left; the drawer's words name every plate, look and train; without the
  Dragon Hand the nodes' train is neither offered nor drawn; a quarter cut facing 45° has the
  planes it should, a closed one cuts nothing, a cut out of range is refused, and each part's
  cut fill alternates.
- **Guide:** the cards file lists every card and no unknown heading; the Saros card at 2026 Dec 15
  reads "Cell 160 of 223" and the next eclipse on Dec 31; the Calendar card has its note only with
  the 354-day ring; the Saros spotlight keeps every part, the Saros pointer as it was and the
  Metonic pointer dimmed; General help changes nothing; an unknown card is refused.
- **Lettering:** none left off (below).
- **Size:** fails above 10 MB gzipped.

Run it before merging any change to Mechanism, ModernSky, Geometry, Scene or WebCore
([howto.md](../howto.md#checking-the-portable-core)). The page, at `http://127.0.0.1:8765/` while
the server runs, takes a date in the app's form (`-204-05-12`, `2000-01-01T12:00`). It shows the
readout, the number of parts and meshes, and how long the scene took to build.

## How it works

- **WebCore** (`Sources/WebCore/`), a module of the main package, holds the functions JavaScript
  calls. Each is marked `@_expose(wasm)` and `@_cdecl`, which name it in the WebAssembly file's
  exports. On the Mac those marks do nothing, so the module builds there with the rest and
  `WebCoreTests` run in `scripts/test.sh`. It imports Mechanism, Geometry and Scene, and no
  Foundation, and ModernSky for Re-anchor (step 77a).
- **The wrapper package** (`Web/core/Package.swift`) links WebCore into `core.wasm` as a
  "reactor": a library JavaScript calls into, rather than a program that runs and exits. It is a
  package of its own, so the Mac app's package gains no WebAssembly-only linker flags.
- **Only numbers and text cross** (`Handoff`). JavaScript writes an input (a date's text, the
  options' numbers) into a block it asked for with `wc_alloc`. It calls an export, then reads the
  answer from `wc_answer`, `wc_answer_length` bytes long. Each export returns 0 when it answered,
  and 1 when it refused, the answer then being the reason as text.
- **The layouts:**
  - A mesh (`MeshWords`) is its vertex and index counts, then its points, normals and indices,
    ready for GPU buffers.
  - A part (`PartWords`) is a fixed run of 70 words: mesh, its stamp's mesh, evidence class,
    sixteen-number transform, material as aged, finish, whether it shows wear and the rubbed
    metal's color, its cut face's hatching angle and fill (`Cut.pattern(ofItem:)`, by its place
    in the list drawn, as the Mac's renderer numbers its items; step 78c), and up to four wood
    boards with their grain. The parts' names follow the words
    in the same answer, one a line, so they can't belong to another call's parts. A part's stamp
    (the Mac's label) follows it as a part of its own, "<part> stamp", in the order the Mac's
    window draws them (`EvidenceView.items`), so the renderer draws a stamp like any part
    (step 78).
  - The cutaway (`CutWords`, `wc_cut`, step 78c): a kind (0 half, 1 quarter), the wedge's
    middle in degrees and how open, range-checked as the Mac's `cutaway` command checks them,
    answered with Scene's `Cutaway.cut` (a flag, the planes' point, axis and two normals) and
    `Cut`'s colors and hatch spacing, so the web copies none of them. Like the views, it moves
    nothing, so the core keeps nothing for it.
  - The age (`OptionCodes.age`) is one more number beside the options: a look, not a
    reconstruction choice, so the Mac's renderer and the core apply `Age.aged` alike. The
    parts come recolored in the core as the Mac's window recolors them: `parts` in the window's
    default look (`EvidenceView.standard`: all bronze, the restored letters drawn), `shownParts`
    in the look the page asks for.
  - The options (`OptionCodes`) are eight whole numbers in a fixed order, each range-checked, so
    a value out of range is refused rather than read as the nearest setting. Only the exports
    given a date take them (`wc_readout`, `wc_parts`); the moment shown is drawn with the
    settings the core holds (below). `core.js` first
    refuses anything but a whole 32-bit number, since WebAssembly would wrap it into one, and
    WebCore refuses a wrong count of options, or a date or a moment's name over 64 bytes, before reading them; `wc_moments` answers a line for each of the Moments list's lines (`MomentLine`): its name, title, day (or why there is none), 1 if it can be gone to, and its commands with `|` between them, tab-separated; the Views drawer's words also carry the plates' order and the Layers presets. The plates shown are
    one bit each.
- **The Views drawer's choices are the page's** (`ShownView`, step 78): the look, hidden
  hypotheticals, one train (by its place in `Trains.Output.allCases`, or -1) and the stamps cross
  as whole numbers with each `wc_shown_parts`, range-checked, as the plates and the lettering do;
  they move nothing, so the core keeps nothing for them. A train the settings don't fit (the
  nodes' without the Dragon Hand) is refused, as the Mac's `train` command refuses it.
  `wc_view_words` gives the drawer's words, shared with the Mac: each plate's name
  (`Plate.label`), each look's and its key (`EvidenceView.legend`), and the trains the settings
  fit (`Trains.Output.label`).
- **The settings are held by the core** (`ShownSettings`, step 77a), as the Mac's `Viewer`
  holds its options, beside the moment shown: a by-hand pointer reset or leap step keeps the
  moment it was made, and a re-anchoring its anchor, while the date moves on. Codes couldn't:
  they counted a by-hand reset as made at whatever date was drawn. They change only by the
  Mac's own command words (`wc_setting`: `dragon-hand off`, `moon-phase carman-di-cocco 40`,
  `anchor 2026-12-07T12:00`, `reset`, `step-ring`, `defaults`), checked and refused with the
  Mac's wording; each answers with the settings as `name<tab>value` lines. `wc_setting_words`
  gives the drawer's words (Mechanism's `Setting`: each setting's title, choices, action and
  plain line) and `wc_credits` the credits (`Credits`), both shared with the Mac's Settings
  panel and About panel.
- **Re-anchor** needs ModernSky's sky turned into Mechanism's options, which the App's
  `Anchoring` does. The architecture allows no shared copy (Mechanism never imports ModernSky,
  ModernSky imports no module, the App can't import WebCore), so WebCore has its own copy of
  those few lines; `readouts.txt`'s re-anchored cases, written by the App, hold the two equal.
- **`core.js`** is the only JavaScript that knows those layouts. The page, `check.mjs` and the
  renderer read plain objects from it (`readout`, `buildScene`, `mesh`, `parts`,
  `designManifest`, the moment's moves (`moment` and `moments` among them), `shownParts`, `shownReadings` and `shownReadout`, the
  settings, `setting`, `settings`, `settingWords` and `credits`, `viewWords` and `cut`). It checks each answer's length against what it decodes, so a layout that
  drifted from Swift's is refused rather than read. Its constants (the plates' order, the
  default plates, the evidence classes, the ages, the looks, the trains, the cut's kinds, the standard options, the part stride and the cut's word count) are
  copied from Swift by hand, and `CoreLayoutTests` reads `core.js` as text to hold them to it. `parts` also returns the scene's mesh count
  after drawing (lettering is built the first time it is drawn) and every piece of lettering the
  scene couldn't build. The scene says that once, on standard error; `core.js` keeps it, so every
  later answer says it too.
- **`wasi.js`** is our own small WASI layer (WASI is the system interface Swift's WebAssembly
  programs call). It collects what the core prints and gives the clock and random bytes. Every
  file or directory call is refused, so the core can read nothing from the machine.
- **The scene is main-actor code**, as the Mac's window calls it. A page has one thread and every
  call arrives on it, so the exports enter it with `MainActor.assumeIsolated`.
- **Measured** (Swift 6.4.2, `-c release`, debug info stripped by `build.sh`, on this Mac):

  | Build | Raw | gzip -9 |
  |---|---|---|
  | `core.wasm`: Mechanism, ModernSky, Geometry, Scene, WebCore (step 77a) | 12.0 MB | 3.30 MB |
  | Step 68's probe, Mechanism and ModernSky only | 10.2 MB | 2.75 MB |
  | Step 68's probe with full Foundation | 61.1 MB | 20.3 MB |
  | An empty Swift program, for scale | 7.2 MB | 1.9 MB |

  The 18 MB Foundation cost is its international-text data, pulled in by `String(format:)` alone.
  In Node, building the scene takes about 0.16 s and writing the manifest about 1.5 s. In the
  in-app browser, fetching and compiling the file from this Mac took 0.03 s and building the scene
  0.17 s. 3.30 MB is about 1 s to download at 25 Mbit/s. The studio light
  (`studio_small_09_2k.hdr`, 4.6 MB gzipped) adds about 1.5 s at that speed when the renderer's page loads it ([web-renderer.md](web-renderer.md)).

## Files

- In WebCore: the exported functions (`Exports.swift`), `Handoff` (how answers cross),
  `MeshWords` and `PartWords` (the layouts), `OptionCodes` (the options' numbers), `ShownMoment`
  (the moment shown and its moves), `ShownSettings` (the settings held), `ShownView` (the Views
  drawer's choices) and `Anchoring` (the
  App's, copied); the target and
  library product in the root `Package.swift`.
- In `Web/core/`: the wrapper package (`Package.swift` and its `main.swift`); `build.sh` (the
  pinned toolchain, debug info stripped); `check.sh`, which builds the core and runs
  `check.mjs`, the comparison, with `readouts.txt`, the Mac's stored readouts, each compared
  twice: by its option codes where it has them, and through the settings, its flags sent as
  setting commands; `core.js` (the exports as JavaScript functions), `wasi.js` (the
  WASI layer) and `index.html` (the page).
- The readout's text and its decimal writing, `Readout`, in Mechanism; the system clock's date
  as a moment (`Moment(Date)`), in App, the one App-only part of the readout.
- Tests: `OptionCodesTests` (the option codes and their refusals), `CoreLayoutTests` (what
  `core.js` copies, and the words read back), `ArchitectureTests` (no
  Foundation in the portable modules or WebCore), `ShownMomentTests`, `ShownSettingsTests`, `ShownViewTests`, `CutWordsTests`, `ReadoutDecimalsTests`,
  `ReadoutTests`, `StoredReadoutTests`.

## Known limits

- `scripts/test.sh` doesn't run `check.sh`, as it needs the WebAssembly toolchain: it is run by
  hand before merging a change to the portable modules, and by the Linux CI on every push.
- The core is checked in Node. A browser runs it in the renderer's check
  ([web-renderer.md](web-renderer.md)), which compares pictures, not the readout.
- `Anchoring` is in two copies, the App's and WebCore's: a change to one that skips the other
  shows only in `check.sh`, which `scripts/test.sh` doesn't run.
- No parts filter (`PartFilter`, the Mac's debugging aid).
- A trap, Swift stopping on a broken precondition, ends the core: JavaScript gets WebAssembly's
  `RuntimeError` and must load the file again.
- Load times are from this Mac, not a measurement over a real network.

## Decisions

- **Standard Swift, not Embedded Swift** (owner, 2026-12-14): the whole language and the
  standard library, so the portable modules build unchanged for the Mac and the web; the size
  was won by leaving Foundation out instead (below).
- **No Foundation, only the C library's math, in every portable module** (owner, 2026-12-14,
  step 68): full Foundation made the file 20.3 MB gzipped, over the 10 MB limit.
  `FoundationEssentials` was rejected: it is no smaller, and it doesn't exist on the Mac, so a
  Foundation-only call would pass the Mac build unseen.
- **Exact decimals, not `printf`** (step 68): the Julian day and turns since the epoch are rounded
  from their exact fractions, a half rounding up. On 2 of 300 sampled dates (a Julian day exactly
  halfway at the fifth decimal) this prints one digit higher than `printf` did. The dials'
  readings are cut, as before, and unchanged.
- **WebCore, a seventh module** (step 73, in the plan the owner approved, 2026-12-14): the
  exports live in the main package, so `ArchitectureTests` holds their imports and a Mac test
  covers their input checks. Only the reactor's link flags live in the wrapper package.
- **Our own exports and WASI layer, not JavaScriptKit** (step 73, as planned): plain numbers
  and text through memory, so `core.js` is the one place that knows the layout and nothing outside
  the repository is loaded.
- **The check runs in Node, not headless Chrome** (recommended, owner OK'd, 2026-12-14): already
  installed, no npm packages, the same JavaScript engine, and the Linux CI can run it as it is.
  Chrome matters once something is drawn: the renderer's `check.py` drives it ([web-renderer.md](web-renderer.md)).
- **The check outside `scripts/test.sh`** (recommended, owner OK'd, 2026-12-14): it needs the
  separate toolchain and a slow release build. It is run before merging a change to the portable
  modules, and by the Linux CI on every push (step 76b).
- **The readout probe folded into the core** (recommended, owner OK'd, 2026-12-14): step 68's
  probe folder was deleted; one WebAssembly file, so two builds of the same modules can't
  drift apart.
- **Arrays checked from JavaScript as well as the manifest** (step 73): the manifest written in
  WebAssembly proves the Swift runs the same; the boxes and volumes recomputed from the exported
  arrays prove what a renderer will read is right. A box moved by 0.02 mm in the stored manifest
  failed both.
- **Scene, a sixth module** (step 71; split in two, recommended, owner OK'd, 2026-12-14): what
  is drawn, between Geometry and the Renderer. Its own `Transform` stores the sixteen Floats of
  a part's place and is copied to and from Apple's `simd_float4x4` exactly. The camera's
  matrices stay in the Renderer, as their depth range is Metal's.
- **The cut's normals through Geometry's `normalize`** (step 71), not Apple's: in a quarter
  cutaway seen from the side, 313 of 480,000 pixels along edges lying on the cut plane changed,
  by up to 34 of 255, and no test's tolerance noticed. Matching Apple's last bit would mean
  copying its chip's square-root estimate.
- **The parts placed in Scene** (step 72): every part's place for a moment, the exploded view,
  the labels and the design manifest moved from the App, so the web version places the same
  parts with the same code. Scene builds every mesh into a numbered list (`MeshList`); the Mac's
  renderer copies what was added since its last frame to the GPU, so a handle names the same
  mesh on both sides, and anything that measures meshes (the manifest, the exploded view, the
  labels) needs no GPU. `--design-manifest` builds no renderer at all.
- **Apple's turns to the last bit** (step 72): `Transform`'s turns and products copy `simd`'s
  header formulas with the multiply-adds Apple's compiler fuses, found once by comparing 20,000
  random quaternions entry by entry; plain Swift arithmetic differed in about 40% of turns.
  `TransformTests` holds it on the Mac: 1,457 angles about each axis, their products and a point
  carried, bit for bit. With them, ten `--render` pictures and the design manifest came out byte
  for byte as before the move. The inverse (`PartLabels` only) is our own.
- **Toolchain:** the open-source Swift 6.4.2 through swiftly, the version Xcode 27.2 ships,
  with swift.org's WebAssembly SDK for the same version (step 68). Xcode's `swift` stays the
  default, so `scripts/test.sh` is unaffected.
- **The manifest within the slack, not character for character** (step 76c, in the plan the
  owner approved, 2026-12-14): WASI's `sin` and `cos` may round the last bit differently from
  Darwin's, which could tip a printed second decimal with nothing moved. `check.mjs` reads both
  manifests as `DesignManifest.tables(from:)` does and compares each part as
  `DesignManifest.Entry.matches` does.
- **`core.js`'s constants checked from Swift** (step 76c, from step 74's fresh-eyes review): a
  WebCoreTests test reads the file as text, so the Linux CI runs it too and no export was added
  for it. The part stride is written in `core.js` as a plain number for that reason.
- **The settings held in the core, set by the Mac's words** (step 77a): the page sends
  `dragon-hand off` as a typed command would, never codes for the moment shown, so a by-hand
  reset and an anchor keep the moment they were made. The parsing is WebCore's own few lines
  (the App's `LaunchOptions` can't be imported); the readouts check sends every stored case's
  flags through it, so a word read wrongly shows there.
- **`Anchoring` copied, not shared** (step 77a, as the plan allowed): a shared copy would need an
  eighth module or a change to the fixed architecture for about twenty lines.
