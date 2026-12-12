# Parked ideas

<!-- template:start intro -->
One line each, with what it relates to. Not part of the plan until promoted into `plan.md`
(`CLAUDE.md`, "How we work"). Bugs are in [bugs.md](bugs.md) and tiny changes in [tweaks.md](tweaks.md), not here.
Ideas promoted into the plan are marked **Planned: step N**; built ideas are deleted from here
(the feature page says what was built).
<!-- template:end intro -->

## The mechanism

- **The Moon phase cylinder as Carman & Di Cocco measured it** (2026-12-11, step 43, from
  reading [CDC2016 §1] online; the numbers were not checked a second time; **the parts audit,
  step 48: Claude proposed, not yet agreed**). The paper measures the piece on the CT, to a
  few tenths of a millimeter, where the model has Wright's sizes or chosen ones:
  the plate 1.4 mm thick and about 33.8 mm in radius, with a rim 7.1 mm high (built: 1.0, 30
  and 6.3); the squared hole 2.9 by 3.2 mm, turned 19.5° from the arbor's line (2.7, square
  on); the window in four parts from the center out: 1 mm for the arbor's tip, 5.7 by 11.5 mm
  for the contrate, 14.9 by 3.3 mm for the arbor, and a round one 8.1 mm across for the ball
  (built: 2.2 by 11 mm for q1, no slot for the arbor, 7.6 mm); the contrate 5.2 mm long with
  its teeth 1.7 mm high, on an arbor squared where it carries the gear, with a collar 3.7 mm
  square and a pin hole 0.8 mm across; the cheeks 10 mm long, 3.2 wide and 1.2 high, 2.1 mm
  apart, each ending in a pierced holder (built: 6, 1.5 and 2.0, 2.5 apart); a pipe that
  keeps the arbor, with wings; the ball's hollow 6 mm across; a letter Τ by the squared hole;
  and the spacer's trace 14.2 to 16.4 mm in radius about a point 4.2 mm from the center
  towards the ball, open 41.5° either side of the arbor (built: 10.5 to 12.5 mm about the
  center, open 45° either side). The paper's note 8 says all of these are
  "subject to a possible calibration error in the CT; comparisons with photographic evidence
  suggest a systematic correction of about 90%": times 0.9 the radius is 30.4 mm, the rim
  6.4 mm and the squared hole 2.6 by 2.9 mm, Wright's sizes within 0.4 mm, so the drum's width
  is likely not in dispute, and every other length here would be a tenth shorter too. To
  settle first: CDC2016 is outside the reference set. With it: Freeth's own figures of the four
  gears [F2008-SI Fig. 14; FJ2012 Fig. 6], which step 43 did not read.
- **Fittings from Price 1974 and Wright 2005** (2026-12-11, from a reading of [P1974] and
  [W2005a–c]; the quotations were not checked a second time; **Planned: steps 46 and 47**, `docs/plan.md`; the sources' rank is settled, Wright's observations
  rank 2 and Price rank 4: `docs/research.md`, "The reference set"). Parts drawn at chosen sizes that these describe:
  - **a1:** drawn a disc 1.5 mm thick on a round axle 1.5 mm in radius (chosen). Price: "a
    cylindrical block of radius 13.9 mm and thickness 7.0 mm, but the teeth project out an
    additional 2.1 mm beyond the inner face", pierced "by a rectangular hole, 5.6 mm by 7.4 mm"
    [P1974 p.27]. The same page has the axle "necessarily" more than 9.3 mm across; the one
    drawn is 3 mm across and round, so it could not be keyed in that hole (step 45's review).
  - **b1's central disk:** radius 12.0 mm (chosen, by eye on [F2021-SI Fig. S12]). Price: "The
    hub is a circular plate 18.2 mm in radius, slightly larger than the gear B2 which it
    covers", the spokes fixed under it "by one large rivet each" [P1974 p.28]. Check against
    Fig. S12 first.
  - **The square at b1's center:** Price reports "a 6.3 mm square hole" in the hub [P1974
    p.28]; Wright "a stationary boss with a squared upper end" on axis b [W2005c]; FJ2012 has
    b1 turn on "a central pipe, fixed to the Main Plate, which ends in a squared boss" [FJ2012
    §3]. So the square is the fixed tube's end, about 6.3 mm across by Price's measure, and
    the disk's hole stays round. The fixed tube has no squared end drawn (only
    `FrontGearLayout.swift` was searched).
  - **The lunar table's slot:** its outer end is drawn 11.5 mm from k2's axis (chosen; k2's
    root radius is 13.1 mm). Wright: "clean-cut, parallel sides and a square end", and it "was
    originally closed at the outer end; its present appearance is due to the loss of a small
    piece that once closed the end of the slot and included the missing tooth" [W2005b
    pp.59–60]. So it ran out to the rim.
  - **The lunar table's stud:** drawn as two arbors, k1 and k2. Wright: "the two wheels are
    mounted on a stepped stud, so that they turn about different centres" [W2005b].
  - **The lunar table's bridge:** a strip 2.4 mm wide (chosen). Wright: "kept in place by the
    guard piece that lies over them" [W2005b]; Price: "a retaining plate... preserved over the
    latter wheel as a cap of radius ca. 9 mm" [P1974 p.35].
  - **The pin:** round ("the circular trace of a pin" [W2005b]); no size published, so it
    stays chosen.
  - **The back arbors:** 1.0 mm in radius (chosen). Price: axles "of diameter 2-4 mm" [P1974
    p.24]; m1's hole "2.7 mm square", o's arbor "about 4 mm in diameter" [P1974 p.36].
  - **Not to adopt:** Price puts a1's axis "about 22 mm above the level of the front main
    plate" [P1974 p.21], where the model's works out to 18.8 mm: it could unmesh a1 from b1,
    and Price notes distortion there.
  - **Not a conflict:** Price's "about 13 mm" or "12.5 mm" between the Main Plate and the back
    plate; [F2021-SI §5.5.2]'s 8.0 mm gear stack supports the model and outranks him.

  Surviving fittings these authors describe that the model may lack (only the first two were
  checked against the code, by a quick search):
  - A spacer under the turntable e3: "partial remains of a spacer support" at its top right
    and "strips of a spacer underlying the turntable" [P1974 p.33].
  - Blocks under the f, g and h gear pairs: f "on a small circular block", g on a "rather
    thick square block", h and i on one large block "cut away and slotted to allow free passage
    of G2 and cut at the back to give room for D2" [P1974 p.35].
  - A bridge over pinion d1 "erected on a pair of rectangular supports which flank the small
    wheel", its top lost, the supports "with their wedge and slot fittings" remaining; "a width
    of 11.8 mm", "length to the outsides of the rectangular supports is 32.5 mm" [P1974 p.30].
  - Wedge-and-pin fixings through the arbors of c, d and n, and holding e's toothed ring to the
    turntable by "at least two, more probably four wedge and pin fittings evenly spaced" [P1974
    pp.30, 33, 36].
  - Bridges under the back spirals: a strip "rivetted to the center plate and the outside limb;
    it has a width of 3-4 mm and a height of 3 mm", "a series of U-shaped sections" [P1974
    p.15]; "attested by two surviving examples in the original" [W2005a].
  - Washers where arbors bear in the plate: at axis o "probably a washer similar to those found
    where other arbors take bearing in the plate" [W2005a].
  - b1's clips' shape: "shaped like an h, seem to have been cut from blocks, are slotted so
    that the drive wheel can just run freely, and have their long sides rivetted to the main
    plate" [P1974 p.28]. No sizes.
  - Wright expects the arbors behind the lower back dial "to have pivots working in holes both
    in the frame plate and in the dial plate" [W2005a]; the model holds only f by the back
    plate (owner, 2026-12-10). Noted only, not a request to reopen.
- **The crank's handle as a choice** (owner, 2026-12-12): the knob on the axle's end is
  hypothetical and its design should be looked at again, perhaps as a setting among the
  alternative reconstructions with several published designs to pick from: a knob [J2017
  p.54], a crank handle (Price took the Moon phase cylinder for a folding one [P1974 p.27],
  which Wright rejects [W2005b note 42]), and whatever else the papers draw. To do first:
  collect the designs and their sources. With it: the knob's size, 18 mm across on an axle now
  10.8 mm across (step 46). It fits no planned step; nearest are step 50's reworked views and
  the settings panel's "Alternative reconstructions".
- **A count of the free "chosen" numbers at each merge** (owner, 2026-12-11: the chosen
  numbers as few as possible): a script that reports how many numbers marked chosen are free
  picks on surviving or reconstructed parts. A sort by reading (one pass, not reviewed, on
  the code as step 46 began, commit `7e37bdb`, 2026-12-11): 305 chosen numbers, of which 117
  free picks on real parts, 46 bounded by a source or a fit, 102 on hypothetical parts and 40
  the app's own (labels, English lettering, cutaway, speeds); 114 further mentions in doc
  comments not sorted. On step 40's code it was 284 (115, 45, 88, 36). Step 46's own changes
  to chosen numbers are not in this count.
- **k1 and k2 where the CT has them** (step 34, 2026-12-11; seen, not measured): on Fragment
  A's CT a 50-tooth gear inside e4's ring stands about 24 mm from e, where k1's axle is drawn
  at a chosen 26.0 mm (owner, 2026-12-06: the only place found where k2, 1.1 mm from k1, still
  meshes e6 with the published pitch radii). A tooth fit of the two gears on the CT (as for the
  other axes, `reference/tools/teeth.swift`) would say where they stand and whether the
  published radii or the mesh allowance give; e4's inner edge, drawn 0.3 mm wide of its
  measure to clear k2, could then go back to it. Fits a research pass like the two before step
  33, or step 48's audit. With it: the rectangular block seen inside the ring
  ([research.md](research.md#dimensions-and-rendering-references), "Depths and places on the
  CT").
- **Gears lying face to face are hard to tell apart** (step 34, 2026-12-11): with every gear
  but b1 solid and the same bronze, a gear on top of a larger one shows only by its edge from
  straight behind. Possible: a darker line or soft shadow at a part's edge (contact shadows,
  ambient occlusion), which batch 10, "Real light", may bring anyway.
- **Restored index letters on the zodiac** (owner, 2026-12-10: parked, probably not wanted; from
  a review of the markings): only the 13 letters surviving on Fragment C are drawn. IAM2016 (§3,
  on the dates of the star events) says the Parapegma keeps complete degree numbers for five
  events in Aries, Taurus and Gemini (PP1 col. ii); a letter stands at its degree, so those
  could be drawn on the zodiac as restored. Not checked: whether each of those lines also keeps
  its index letter.
- **Switchable reconstructions:** shared back gearing, different front modules (Freeth & Jones
  2012, Wright, Voulgaris et al.'s draconic gearing). Blocked by data: only the 2021 front has an
  open gear table ([research.md](research.md#disputes-and-alternative-reconstructions)). Kept
  parked, in case a full table is published (owner, 2026-12-10).
- **Uneven zodiac** as a setting (**Planned: step 77**; Evans, Carman & Thorndike 2010; Carman & Evans 2019), against
  2021's even scale. ECT2010 (in hand) gives the measured zodiac marks against the calendar's
  days (its Table 1) and a fit to Hipparchus's solar theory.
- **Eclipse glyph times** (**Planned: step 75**) by the ZigZag Model [F2014; F2014-SI, in hand], tested to about
  2.5 h rms.

- **True-sky overlay** (**Planned: step 74**)**:** ghost markers on the front rings showing where the Sun, Moon and planets
  really were on the chosen date, and optionally the real eclipses beside the Saros glyphs, so the
  machine's errors are visible as it runs. Positions from `ModernSky` (step 8d), which the
  architecture test forbids Mechanism to import: its Keplerian planets plus the Sun's and Moon's
  main periodic terms, not VSOP87 or ELP (owner, 2026-12-10: the machine's errors are degrees). Before about 500 BC
  the uncertainty in Earth's rotation (ΔT) blurs the Moon by a fraction of a degree (owner's
  request, 2026-12-06).
- **Modern aids for the viewer's location** (**Planned: step 76**; owner, 2026-12-07): a city-level location, typed in
  or from macOS Location Services, never stored in the repository (it is public). It drives
  clearly labelled modern aids, not the machine: the gearing computes geocentric directions, so
  no dial or pointer changes with place. Dates and times in the local time zone (cheap); the
  glyph hours for the viewer's longitude (modest); which predicted lunar eclipses were visible
  there, the Moon above the horizon (needs more of `ModernSky`); the Parapegma's star dates for
  the viewer's latitude, from step 26a's Parapegma. Solar eclipse visibility isn't worth it
  (narrow tracks, eclipse geometry or NASA data for every date; only 210–149 BC is committed).
  Rejected: making the machine itself "work for" a place; its calendar and games are Greek
  customs, and recomputing them would make it a modern planetarium.

## Look

- **M1 and M2 Macs** (**Planned: step 52**; owner, 2026-12-10): the studio light is a 32-bit
  float image the GPU must filter, which Apple lists for M3 and later only, so
  `StudioEnvironment` stops at launch on M1 and M2; converted to 16-bit on the GPU at launch, it
  works on all of them.

- **Front and back side by side** (owner, 2026-12-10: parked; perhaps after step 50, to decide once the reworked views are in use): one
  window split in two, each half its own camera (Front left, Back right at first, each orbited
  where the pointer is), drawn as one picture with two viewports rather than two views, so
  `--render`, `--video` and the web version get it too; a `View → Front & Back` command. The real
  machine could never be seen from both sides at once.

- **See-through parts** (**Planned: step 63**; owner asked, 2026-12-08): the renderer drawing parts translucent, so
  one train ([one-train.md](features/one-train.md)) shows with the rest ghosted around it, and the
  exploded and cutaway views (steps 19a, 19b) can show context too. Estimated at about one session
  as a small renderer step: see-through materials drawn after the solid ones, mixed with what's
  behind; overlapping see-through parts need weighted blended order-independent transparency
  (McGuire & Bavoil 2013) to avoid ordering flicker, and the coverage the renderer keeps in alpha
  for smooth edges must be kept apart from the parts' own see-through amount. The ray tracer
  (not scheduled) would need its own.
- **Screen callouts** (step 20b; owner, 2026-12-10: to weigh at Explained's proposal, after guide mode): each part's name in screen-sized text beside it, joined to it by
  a leader line, as in a technical drawing: readable at any zoom, unlike the stamped gear labels
  ([labels.md](features/labels.md)), whose letters are 0.6 to 1 mm (up to 3 mm on the plates). With about 70 gears they would
  crowd the view, so best for one train, or the parts near the pointer. The renderer has no 2D
  overlay yet; text drawn over the frame as the date caption is (`DateCaption`) is one way.
- **Ray tracing** (not scheduled, Mac only: `docs/plan.md`, owner, 2026-12-10)**,** as in Lepine: bronze reflecting bronze, the stones' sparkle.
- **Fragments in place:** the real fragments' scans (A, B, C, G-1, CC BY 4.0 [NYU-FRAG])
  superimposed on the model where they belong, semi-transparent, aligned to their gears. Needs
  each scan fitted into place; only those four fragments are scanned openly (owner's idea,
  2026-12-06; **Planned: step 69**).
- **Used patina** (**Planned: step 68**, the age setting's "used")**:** slight darkening in recesses and wear on edges, as a working instrument would
  have; a material setting on the plain bronze.
- **Mercury's pin gear built like Fragment D's** (Claude's suggestion, 2026-12-11, step 36; not
  asked for): the 2021 text gives the two inferior planets "a similar design" [F2021-SI §6.2.8],
  and Venus's r1 now has Fragment D's squared arbor, cross pin and rivets, while Mercury's 20
  keeps a plain 1.2 mm arbor and an unriveted disk. Giving Mercury's the same form would be
  hypothetical throughout (drawn pale). Offered with step 38, which brought Mercury's arbors
  through the Strap, and left out: no source gives its form (recommended, owner OK'd,
  2026-12-11).
- **IJ2019's reading of the Back Plate Inscription** (owner, 2026-12-09: IAM2016's index rows and glyph scheme kept): Iversen
  & Jones's newer edition [IJ2019] adds a line (its 20, a barred Δ) and reads a barred Ω before
  the symbol in its line 31, and no Ψ in its line 38. The barred Ω is a glyph with only a lunar
  prediction in F2014's Eclipse Year Model, which the dial draws; IJ2019 revises the glyph scheme
  to match. Worth offering only with that revised scheme, as an alternative reconstruction:
  its index rows and new line with its 49-glyph scheme (cell 213 a barred Ω, 219 a hooked
  alpha, the "3" and "4" symbols gone [IJ2019 Table 5]). Its readings of the ordinary text lines
  are drawn since step 27d.
- **Reading a cover on its own** (step 25c; owner, 2026-12-10: to weigh at Explained's proposal): the Back Cover Inscription faces the back plate, so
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
- **Guide mode** (**Planned: step 61**, as a spotlight and cards; owner, 2026-12-06: would like): a help mode that tints each dial region its own
  color (front: calendar ring, zodiac, Moon, planets; back: Metonic, Games, Saros, Exeligmos) and
  shows a side panel with one explanation card per dial in the matching color, plus General help,
  the other side's description, and Close. Modeled on Skoulatos & Brandl's digital model, the help
  menus the owner liked in [BRU2020 Figs. 12–13, PDF p.10]; its sidebar "Structure of the
  Antikythera Mechanism" (PDF p.17) is a plain outline of the dials, a base for the cards' wording.
  The cards' text is data the window shows, not text in UI code ("every action runs without the
  window"). Tone model: one short plain paragraph per dial, and a history timeline that could
  become an "about" card, as in [AUTH2019]; its wording is copyrighted, a model, not a source.
- **Gear-train schematic** (**Planned: step 62**)**:** every train from b1 to each output as a flat diagram, as in Lin &
  Yan's models [BRU2020 Fig. 14]; an explanatory view beside the 3D model.
- **Build the English and cover lettering only when first shown** (an outside review, 2026-12-10):
  `MechanismScene.init` builds and uploads every inscription in both languages, about 2 s in all
  (`--render` takes ~2.4 s); building the English and the covers' letters the first time they are
  shown would make launch and `--render` faster, at the cost of a pause when first switched on.

## Video

- **A keyframed camera and date timeline** (**Planned: step 71**) for videos, like Foldscape's
  timeline (Part 1 has a fixed or orbiting camera).
- **Video export in the web version** (owner, 2026-12-10: not now): movies made in the browser,
  with its own video encoder (WebCodecs); the Film batch stays Mac-only until asked.

## Outreach and education

- Education piece: story, timeline, fun facts and images for lay readers. Sourced outline in
  docs/education/antikythera-education-outline.md (unverified; see its Status). Not scheduled;
  its outline can feed step 61's cards (owner, 2026-12-07).

## Not taken

Suggestions (from reviews, outside readers, earlier sessions) that were weighed and turned down,
each with the reason, so they aren't raised again without a new one.

- **Freeth's four-gear moon phase** as a setting: it gives exactly the two-gear output, so there
  is nothing to see (owner, 2026-12-06). Carman & Di Cocco's version of it is a setting.
- **Uneven tooth dividing:** the X-rays show it, but no paper gives it tooth by tooth, so it would
  be invented (owner, 2026-12-06).
- **One moment-rounding grid in Mechanism, used by runs, the crank and movie frames** (fresh-eyes
  review, step 14): after the arithmetic was made to divide out common factors first, a moment
  far finer than any grid the App uses works at AD 999,999
  (`FractionTests/fineMomentsAtTheEndOfTheRangeDontOverflow`), so the grids no longer guard
  against overflow and a shared one would add a rule without a need.
- **`SavedSettingsTests` comparing the whole options value after a relaunch** (fresh-eyes review,
  step 14): `SavedSettings.remember` now lists every command instead of a `default`, so the
  compiler makes a new command be sorted there; the test's hand-kept list stays.
- **Placing the lower rail, rivet, catch bearings and the moulding's bottom from the lower
  Parapegma Plate's edge, with mesh checks** (fresh-eyes review, step 24): they are the top ones
  mirrored, which is exact because the Dial Plate is defined centered on b1
  (`FrontLayout.dialPlate`, ±(dialRadius + dialMargin)) and `CaseTests` checks its edges; the
  bottom wall's fault came from the back plate, which isn't centered, and is now placed from its
  own edge and checked as drawn (`CaseShapeTests`).
- **Flicker along the case's slab seams in a cutaway** (fresh-eyes review, step 24, a 40%
  suspicion): a cut through the top wall's slots, `--cutaway half --cut-angle 0`, rendered from
  the front, shows no lines along the seams.
- **IJ2019's English in its own file, as IAM2016's is** (fresh-eyes review, step 27k): its CC BY
  4.0 license allows it inside MIT code with credit, which `BackPlateInscription.english` and
  `ASSETS.md` give (owner, 2026-12-10, step 27i); only IAM2016's CC BY-NC text needs a file apart.

## Not wanted

- **The whole reconstruction corroded "as found":** it would show something that never existed
  and read as a green mess; the evidence view and the fragments in place tell the same story
  honestly (owner, 2026-12-06; confirmed 2026-12-10, when the age setting was planned).
- **A whole-face Front Cover** (owner, 2026-12-09: not wanted, step 26b): the Front Cover over
  the whole front, the Parapegma Plates too, instead of the 2021 model's dial-only cover. The
  inscription fits the 2021 cover: 49 lines at the measured 2.6 mm take about 127 mm of its
  128.8 mm [F2021-SI §2.4.2; IAM2016 §6.2], and the surviving plate is about 115 mm wide. The
  case for it is Voulgaris et al.'s reconstruction of about 125 lines of about 83 letters
  [V2026-FCI], a preprint not peer reviewed; IAM2016 §6.1 leaves both sizes open.
