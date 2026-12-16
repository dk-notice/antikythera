# Parked ideas

<!-- template:start intro -->
One line each, with what it relates to. Not part of the plan until promoted into `plan.md`
(`CLAUDE.md`, "How we work"). Bugs are in [bugs.md](bugs.md) and tiny changes in [tweaks.md](tweaks.md), not here.
An idea promoted into the plan moves there: its details (measurements, sources, the owner's
words) go into the step's section of `plan.md`, and its line here is deleted. "Not taken" and
"Not wanted" hold one line each: what, a few words why, and the decision's tag. Longer reasoning
worth keeping goes in the feature page's "Decisions".
<!-- template:end intro -->

## The mechanism

- **A holder for the phase sphere's rod** (2026-12-15, owner, from the app with the Moon phase
  cylinder hidden): with the rod across the drum's front (the 2021 default), nothing holds the
  rod or stops it sliding out along its length; F2021's text describes no holder, and [F2021 Fig.
  6f] draws a small lug by the sphere. Wright's arrangement (a setting) has cheeks and a
  cross-pin [W2006 p.326]. A change to a part's shape: needs the owner's dated decision under
  the design lock ([moon-cylinder.md](features/moon-cylinder.md#known-limits)).
- **Surviving fittings the model lacks, from Price 1974 and Wright 2005** (2026-12-11, from a
  reading of [P1974] and [W2005a–c]; step 47 drew those with a measured size and a place, and
  left the rest, each as a known limit on its feature page, recommended, owner OK'd,
  2026-12-12). Drawn in step 47: the block beside k1 with its peg, from the CT, and the bridge over d1
  [P1974 p.30], its supports measured on the CT first. Left, for want of a size or a place, or because it would not fit: the spacer
  under e3 [P1974 p.33], the blocks under f, g and h [P1974 p.35], the wedge-and-pin fixings
  [P1974 pp.30, 33, 36], b1's h-shaped clips [P1974 p.28] (no sizes: [frame.md](features/frame.md)), the washers at the plate's bearings
  [W2005a], the bridges under the back spirals [P1974 p.15; W2005a], a1 at the CT's 12.0 mm and
  the CT's lug over k2 ([back-gearing-3d.md](features/back-gearing-3d.md),
  [back-dials-3d.md](features/back-dials-3d.md), [crank.md](features/crank.md)). Not taken
  further, the design locked (owner, 2026-12-12): the square holes in the gears (l2 4.1 by
  3.8 mm, m1 3.7 by 4.1, g1 about 4.0 on the CT), the lug over k2 and what fixed the bridge
  down, and whether the round features at c, d and e are bushes.
  - Noted only: Wright expects his conjectured arbor between n and o "to have pivots working
    in holes both in the frame plate and in the dial plate", by analogy with the train behind
    the lower back dial, though "the remains of these parts do not extend far enough to provide
    firm evidence" [W2005a]; the model holds only f by the back plate (owner, 2026-12-10). Not
    a request to reopen.
- **Restored index letters on the zodiac** (owner, 2026-12-10: parked, probably not wanted; from
  a review of the markings): only the 13 letters surviving on Fragment C are drawn. IAM2016 (§3,
  on the dates of the star events) says the Parapegma keeps complete degree numbers for five
  events in Aries, Taurus and Gemini (PP1 col. ii); a letter stands at its degree, so those
  could be drawn on the zodiac as restored. Not checked: whether each of those lines also keeps
  its index letter.

## Look

- **Front and back side by side** (owner, 2026-12-10: parked; asked at the web batches'
  re-read and kept parked, not in batches 10 or 11, owner, 2026-12-14): one
  window split in two, each half its own camera (Front left, Back right at first, each orbited
  where the pointer is), drawn as one picture with two viewports rather than two views, so
  `--render`, `--video` and the web version get it too; a `View → Front & Back` command. The real
  machine could never be seen from both sides at once.

- **Pre-baked studio light for the web** (owner, 2026-12-14: parked): the studio image's
  prefiltered levels computed once on the Mac and shipped, in place of the raw `.hdr` decoded
  and prefiltered in the browser (step 75). Taken up only if the web version's cold load feels
  slow.

- **If the site's traffic grows** (owner asked, 2026-12-15; advice, not decided): GitHub Pages
  has a soft limit of 100 GB a month, met with an email, not a cut-off. A first visit downloads
  about 8 to 10 MB (`core.wasm` 3.1 MB and the studio `.hdr` 4.4 MB gzipped, measured 2026-12-15),
  so roughly 10,000 first visits a month (an estimate). Past that: a smaller or pre-baked studio
  light (above) about halves a visit; or deploy to Cloudflare Pages (free, no bandwidth limit)
  from the same CI. Neither needed now.

- **Screen callouts** (step 20b; owner, 2026-12-10: asked at batch 12's proposal, Explained,
  after guide mode; written into the plan there, recommended, owner OK'd, 2026-12-12): each part's name in screen-sized text beside it, joined to it by
  a leader line, as in a technical drawing: readable at any zoom, unlike the stamped gear labels
  ([labels.md](features/labels.md)), whose letters are 0.6 to 1 mm (up to 3 mm on the plates). With about 70 gears they would
  crowd the view, so best for one train, or the parts near the pointer. The renderer has no 2D
  overlay yet; text drawn over the frame as the date caption is (`DateCaption`) is one way.
- **Ray tracing** (not scheduled, Mac only: `docs/plan.md`, owner, 2026-12-10)**,** as in Lepine: bronze reflecting bronze, the stones' sparkle. The only way to get it: a reflection capture from the mechanism's center was planned for step 59 and dropped (owner, 2026-12-13), since from there it sees only the inside of b1 and the plates.
- **Reading a cover on its own** (step 25c; owner, 2026-12-10: asked at batch 12's proposal,
  Explained; written into the plan there, recommended, owner OK'd, 2026-12-12): the Back Cover Inscription faces the back plate, so
  from the front the gearing hides part of it, and from the back it can't be seen
  ([back-cover-inscription.md](features/back-cover-inscription.md)). A flat drawing of a cover's
  inscribed face (`--layout --face back-cover`, as the back face's), or the cover shown on its
  own taken off and turned round, would let it be read whole.
- **More of the engraver's letter forms** (step 27c): IAM2016 §2.4 notes the Front Cover's two
  forms of Ξ (three strokes, or three crossed by a vertical, used for numerals and on the
  zodiac), sigmas with diverging or parallel strokes, small raised omicrons, imitation serifs, and
  a likely cursive omega in the Back Plate Inscription's line 4 (typed Ω by the edition). Drawing
  them would mean typing which form stands where, letter by letter, beyond the editions' text
  ([lettering.md](features/lettering.md)).

- **Reversed-Z depth, or a nearer near plane** (Gemini review, 2026-12-13): with near 1 mm and
  far 5000 mm (`OrbitCamera.swift`) one depth step is 0.05 mm, the engravings' relief, at
  916 mm, and 0.09 mm at the farthest zoom (1200 mm), where a pixel is about 0.4 mm and the
  lines are already below a pixel. No z-fighting seen. Reversed-Z works in WebGPU too; worth it
  only if something flickers far out.

## Video

- **Video export in the web version** (owner, 2026-12-10: not now): movies made in the browser,
  with its own video encoder (WebCodecs); the Film batch stays Mac-only until asked.

## Outreach and education

- Education piece: story, timeline, fun facts and images for lay readers. Sourced outline in
  docs/education/antikythera-education-outline.md (unverified; see its Status). Not scheduled;
  its outline can feed step 80's cards (owner, 2026-12-07).
- A scroll-driven story beside the web viewer, as a front door to it, and an Explore/Study
  switch between a visitor's and a student's set of controls (raised in the web interface's
  design, 2026-12-15; not taken up then).

## Look on the web

- **Adaptive quality** (step 76d, 2026-12-15): the page watches its own frame rate for the
  first seconds and steps down (shadows off, then density 1.5) if a device is slow. Not needed
  since 76f: every device measured runs at 60 fps at full quality; worth it if a
  slower phone or GPU is found.
- **Cheaper soft shadows** (Gemini's review at step 76d, 2026-12-15): about 240 shadow-map
  reads a pixel (three lights, a 16-gather blocker search and two 32-tap filters); fewer taps,
  or the specular filter skipped where the reflection misses the light, would cut it. Changes
  the look, so the Mac's shaders change with the web's; not needed since 76f.

## Tools

Debugging and picture tools parked when the design was locked (owner, 2026-12-12).

- **One list of the option sets that change what is drawn** (fresh-eyes review, step 54): six
  lists are kept by hand (`PartLabels.optionSets`, `Connections.classes`,
  `DesignManifest.settings`, and the tests' in `ConnectionAuditTests`, `ExplodedViewTests` and
  `CoverClearanceTests`), so a new setting that draws new parts can be missed in one of them.
  Since step 54 `ConnectionAuditTests/everyDrawnPartHasAClass` catches the class table's gap. To
  do: one list in Mechanism that all six read. Fits the step that next adds such a setting.
- **The design lock per piece** (fresh-eyes review, step 54): the manifest has one line per
  part name, merging its pieces into one box, triangle count and volume, so one piece moved
  inside the others' box (the Dial Plate's sink floor, the lower phase-gear stud) passes. It
  also locks Carman & Di Cocco's gears only at the 19:1 ratio, though their pin gear's axis moves
  with it. To do: a line per piece (or each piece's center), and the far end of the ratio's
  range as a setting; the manifest re-approved with the owner.

- **One-train view leaves out a part's small fixings** (tools session dropped at the design lock, owner, 2026-12-12; 2026-12-11, step 36's review): it draws a
  train's parts and what holds them (`Trains.drawn`), so nothing held by nobody else is drawn:
  the pillars' retaining pins, the cross pin of r1's arbor, the pin through Spoke D's block (step 38), the rivets joining Venus's disk to
  r1, the D-plate's letters, Spoke C's bearing ring, and, since step 16b, b1's central disk and
  spoke rivets. Their holes show empty (`train venus`: the Strap's hole with the arbor's tip and
  no pin). To do: also draw a part that is held by a drawn part and turns with it, and check
  `OneTrainTests` and the `one-train.png` picture.
  Step 40's Moon phase cylinder spacer is left out the same way (`--train moon`).
- **A capture can catch the window part-way through an easing** (tools session dropped at the design lock, owner, 2026-12-12; 2026-12-11, seen after step
  38): with the window behind other windows, `explode 1` then `capture` two seconds later gave
  a half-exploded picture; six seconds later it had settled. Until looked into, take a second
  capture and compare. To do: find out whether a hidden window eases slower than its second,
  and either make `capture` wait for the easing or say so in `docs/howto.md`, "Checking it
  works".
- **`--render` can't look closely at a part** (tools session dropped at the design lock, owner, 2026-12-12; 2026-12-11, step 38a's check): it takes `--view front|back|side` only, so a
  close-up of one small part (the D-plate's letters, 2 mm high) needs a window, `camera` and
  `capture`. To do: a `--camera <yaw> <pitch> <distance> [<x> <y> <z>]` option for `--render`,
  read as the `camera` command is.
- **One value for the look** (fresh-eyes review, step 64): occlusion, shadows, finishes and age
  are copied field by field in `Viewer`, `AntikytheraMain.frame`, `Movie.write`,
  `Viewer.startVideo`, `ExportRecord.arguments`, `LaunchOptions` and `SavedSettings`, and
  `RenderScene` defaults to `.toned` where the app defaults to `.used`; a new path that forgets one
  draws another look than its record claims. To do: one `Look` value in the Renderer, passed
  whole. Since step 64, `SavedSettingsTests/restoreDefaultsForgetsEverything` holds Restore
  Defaults to a launch's look. Fits the step that next adds a look setting (step 77a brought only Shadows and Occlusion to the web).
- **Behavior keyed on exact material values** (fresh-eyes review, step 64): `Age.aged`,
  `PartFinish.kind`, `EvidenceView.tinted` and `bronzed`, and `ScenePart.labelMaterial` compare
  materials by `==`, so a bronze with a retuned roughness would not age, take a finish or tint.
  To do: a kind field on `Material`, or a `Material.all` list each switch is tested against.
- **Lettering that fails to build is left out of exports silently** (fresh-eyes review, step
  64): `MechanismScene` logs a failed inscription once and draws on; `--render`, `capture` and
  `--video` succeed with the record claiming every setting. Never seen (the fonts are compiled
  in). To do: offscreen exports fail, or say so, when `failedLettering` isn't empty.
- **Options defaulted to `.standard` in Mechanism's public calls** (fresh-eyes review, step
  67): `BackGearAngles.angle`, `BackDials`, `FrontDials`, `Moon`, `Sun`, `Planet`, `DragonHand`,
  `CalendarRing` and `LunarRing` take `options:` with a default, and `MechanismScene` calls
  `BackGearAngles.angle(of:at:)` without one. Harmless while no fixed-axis back gear depends on
  an option; if one ever does, the drawing stays faithful while the readout is re-anchored. To
  do: no defaults, `.standard` written where it is meant.
- **The mean Sun and the Date pointer's shift by separate routes** (fresh-eyes review, step 67):
  `MainDrive`, `BackDials` and `Planet.gearedMeanSun` each compute the mean Sun, and the
  re-anchor shift `dateHoles × 360/365` is written in `FrontDials`, `BackDials` and
  `CalendarRing`. Today they agree (the sky and dial tests); a change in one place could let the
  planets or the ring drift from the Date pointer with only `FrontDialTests` comparing them.
  To do: one `meanSunLongitude(at:)` and one shift, used everywhere.
- **The web's settings turned back into commands by hand** (fresh-eyes review, step 79):
  `Web/index.html`'s `SETTING_COMMANDS` maps each setting's choice number to its command word,
  and the folded section matches the English `alternativeInUse` text ("re-anchored", "exact
  calibration"); Copy Link uses the same table. Reordering a `Setting`'s choices, adding one,
  or rewording would send the wrong command or none, with no test reading the page. To do:
  `ShownSettings.words` sends each choice's command word and stable names for the alternatives
  in use, and the table goes.
- **The board count, 4, kept in five places** (fresh-eyes review, step 79): `Finish.maxBoards`,
  `MeshShading.h`'s and `mesh.wgsl`'s arrays, `FrameRenderer`'s copy and `renderer.js`'s
  offsets. `CoreLayoutTests` and `UniformLayoutTests` hold the stride and offsets but not the
  arrays' length, so a fifth board would overrun them (the web drawing the grain wrong, the Mac
  writing past its tuple). To do: one `#define` beside `LIGHT_COUNT`, and `UniformLayoutTests`
  holding it to `Finish.maxBoards` and the WGSL array.

## Not taken

Suggestions (from reviews, outside readers, earlier sessions) that were weighed and turned down,
so they aren't raised again without a new reason.

- **Freeth's four-gear moon phase as a setting:** same output as the two-gear one (owner, 2026-12-06).
- **Uneven tooth dividing:** no paper gives it tooth by tooth (owner, 2026-12-06).
- **The web's speed stops from `core.speeds()`** (fresh-eyes review, step 79): `Web/core/check.mjs`,
  run by the CI, expects `Run.presets` exactly, so a change to them fails there before the
  page's copy can drift; the page's short names and the dropped 1-hour stop are its own.
- **One moment-rounding grid shared by runs, the crank and movie frames:** overflow no longer needs it (fresh-eyes review, step 14).
- **`SavedSettingsTests` comparing the whole options value:** the compiler already forces new commands into `remember` (fresh-eyes review, step 14).
- **The lower rail and fittings placed from the lower Parapegma Plate's edge:** mirroring is exact, `CaseTests` checks it (fresh-eyes review, step 24).
- **Flicker along the case's slab seams in a cutaway:** none seen when rendered (fresh-eyes review, step 24).
- **IJ2019's English in its own file:** CC BY 4.0 allows it inside MIT code with credit (owner, 2026-12-10, step 27i).
- **Mercury's pin gear built like Fragment D's:** no source gives its form (recommended, owner OK'd, 2026-12-11).
- **Carman & Di Cocco's pin gear turned through exact fractions:** its 1:1 with the input gear is published [CDC2016 §3], so the wrapped angle can't jump (fresh-eyes review, step 54).
- **The front's depths (`FrontDial.lifts`, `cylinderBack`) moved into Mechanism:** the design is locked and `DesignLockTests` holds every depth (fresh-eyes review, step 54).
- **From the Gemini review (2026-12-13), checked against the code and not taken** (recommended, owner OK'd, 2026-12-13):
  the movie export freezing the window (it yields every frame, so the window at most
  stutters); `--credit off` ignored by movies (by design, `export-credit.md`); option values
  starting `--`, ModernSky outside 3000 BC–AD 3000, the Sun–Moon ratio at 0 or 1, and superior
  planets' elongation angles (none reachable from any input); per-frame texture churn
  (memoryless targets, caches bounded at four sizes); the offscreen size guard (callers have
  it); `capture`'s single pass (documented); `Fraction` at `Int128.min` (unreachable); the
  depth-normal `slope()` threshold (the blur and 2% upsampling filter hide it); the turned
  and drilled parts' normals (invisible); `Movie.arguments`' `%g` (frames round the same).
- **The Moon cylinder spacer's segment count** (`MoonCylinderShape.spacer()` mixes radians and
  mm, about 15× the triangles): looks the same, and fixing it re-approves the locked manifest
  (recommended, owner OK'd, 2026-12-13).
- **Front Cover line 31's half-letter blanks and Metonic cells 41, 43 and 139's line breaks as
  the edition has them** (IAM2016's apparatus; the code follows its main text and the turn
  rule): not blatant errors, and they move locked letters (recommended, owner OK'd, 2026-12-13).

## Not wanted

- **The whole reconstruction corroded "as found":** shows what never existed (owner, 2026-12-06; confirmed 2026-12-10).
- **A whole-face Front Cover:** the inscription fits the 2021 cover ([front-cover-inscription.md](features/front-cover-inscription.md); owner, 2026-12-09).
- **The rest of Carman & Di Cocco's Moon phase cylinder sizes:** the design is locked ([moon-cylinder.md](features/moon-cylinder.md); owner, 2026-12-12).
- **Switchable reconstructions:** adds parts to the locked design; only the 2021 front has an open gear table (owner, 2026-12-12).
- **Uneven zodiac as a setting** [ECT2010; CE2019]: changes the locked markings (owner, 2026-12-12).
- **IJ2019's index rows and glyph scheme as an alternative:** the design is locked ([back-plate-inscription.md](features/back-plate-inscription.md); owner, 2026-12-09 and 2026-12-12).
