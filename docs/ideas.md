# Parked ideas

<!-- template:start intro -->
One line each, with what it relates to. Not part of the plan until promoted into `plan.md`
(`CLAUDE.md`, "How we work"). Bugs are in [bugs.md](bugs.md) and tiny changes in [tweaks.md](tweaks.md), not here.
Ideas promoted into the plan are marked **Planned: step N**; built ideas are deleted from here
(the feature page says what was built).
<!-- template:end intro -->

## The mechanism

- **k1 and k2 where the CT has them** (step 34, 2026-12-11; seen, not measured): on Fragment
  A's CT a 50-tooth gear inside e4's ring stands about 24 mm from e, where k1's axle is drawn
  at a chosen 26.0 mm (owner, 2026-12-06: the only place found where k2, 1.1 mm from k1, still
  meshes e6 with the published pitch radii). A tooth fit of the two gears on the CT (as for the
  other axes, `reference/tools/teeth.swift`) would say where they stand and whether the
  published radii or the mesh allowance give; e4's inner edge, drawn 0.3 mm wide of its
  measure to clear k2, could then go back to it. Fits a research pass like the two before step
  33, or step 45's audit. With it: the rectangular block seen inside the ring
  ([research.md](research.md#dimensions-and-rendering-references), "Depths and places on the
  CT").
- **Gears lying face to face are hard to tell apart** (step 34, 2026-12-11): with every gear
  but b1 solid and the same bronze, a gear on top of a larger one shows only by its edge from
  straight behind. Possible: a darker line or soft shadow at a part's edge (contact shadows,
  ambient occlusion), which batch 10, "Real light", may bring anyway.
- **The inscription bar's proportions in one place** (**Planned: step 37**, as a test; fresh-eyes review, step 27k): the bar over
  an index letter is drawn by `LetteringShape.bar(over:)` (Geometry: `barWidth`, `barClearance`,
  raised over letters taller than the capitals), while `BackPlateInscription.barTop` (Mechanism)
  repeats it as `barHeight + 0.06` to keep barred rows off the dials (the Front Cover's own 0.585
  went with its bars in step 29). A change to the bar in Geometry would leave
  the dials' clearance band short with nothing failing. The proportions could move to Mechanism
  for Geometry to read; the raise needs the font's measurements, which only Geometry has, so a
  test comparing the drawn bar's top with `barTop` is the likelier fix. None seen wrong today.
- **The Saros scale's last strip narrower** (**Planned: step 37**; step 27g, 2026-12-10): the scale's strip outside the
  spiral's last turn is taken as wide as the others (`BackDialLayout`), which holds Back Plate
  Inscription lines off the dial and squeezes lines 20 and 22 to 76–77%, past the measured ±15%;
  Iversen's drawing [IJ2019 Fig. 1] shows the dial a little smaller. A measured width would let
  them breathe ([back-plate-inscription.md](features/back-plate-inscription.md)).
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
- **Uneven zodiac** as a setting (**Planned: step 74**; Evans, Carman & Thorndike 2010; Carman & Evans 2019), against
  2021's even scale. ECT2010 (in hand) gives the measured zodiac marks against the calendar's
  days (its Table 1) and a fit to Hipparchus's solar theory.
- **Eclipse glyph times** (**Planned: step 72**) by the ZigZag Model [F2014; F2014-SI, in hand], tested to about
  2.5 h rms.

- **True-sky overlay** (**Planned: step 71**)**:** ghost markers on the front rings showing where the Sun, Moon and planets
  really were on the chosen date, and optionally the real eclipses beside the Saros glyphs, so the
  machine's errors are visible as it runs. Positions from `ModernSky` (step 8d), which the
  architecture test forbids Mechanism to import: its Keplerian planets plus the Sun's and Moon's
  main periodic terms, not VSOP87 or ELP (owner, 2026-12-10: the machine's errors are degrees). Before about 500 BC
  the uncertainty in Earth's rotation (ΔT) blurs the Moon by a fraction of a degree (owner's
  request, 2026-12-06).
- **Modern aids for the viewer's location** (**Planned: step 73**; owner, 2026-12-07): a city-level location, typed in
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

- **M1 and M2 Macs** (**Planned: step 49**; owner, 2026-12-10): the studio light is a 32-bit
  float image the GPU must filter, which Apple lists for M3 and later only, so
  `StudioEnvironment` stops at launch on M1 and M2; converted to 16-bit on the GPU at launch, it
  works on all of them.

- **Front and back side by side** (owner, 2026-12-10: parked; perhaps after step 47, to decide once the reworked views are in use): one
  window split in two, each half its own camera (Front left, Back right at first, each orbited
  where the pointer is), drawn as one picture with two viewports rather than two views, so
  `--render`, `--video` and the web version get it too; a `View → Front & Back` command. The real
  machine could never be seen from both sides at once.

- **See-through parts** (**Planned: step 60**; owner asked, 2026-12-08): the renderer drawing parts translucent, so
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
  2026-12-06; **Planned: step 66**).
- **Used patina** (**Planned: step 65**, the age setting's "used")**:** slight darkening in recesses and wear on edges, as a working instrument would
  have; a material setting on the plain bronze.
- **b1 and Fragment D in finer detail** (**Planned: step 36**; owner, 2026-12-10: moved up from
  after v1.0; from an outside review): Spoke D's block tapered 5.5 → 5.0 mm with its 1.4 mm hole
  [F2021-SI Fig. S12d; FJ2012 gives 5.6 → 5.1]; the pillars' retaining-pin holes [F2021-SI §5.2];
  r1's stepped square-to-round arbor [F2021-SI §5.3, Fig. S13]. Already built in step 32: the
  bearings and their arbors at the measured 6.6 and 4.3 mm. The two rings round the holes
  (Spoke B's bearing 9.7 mm outside, Spoke C's 18.1 mm ring [FJ2012 §2.6]) and Spoke C's 1.1 mm
  drilled hole are not drawn. Not wanted from the same list: Spoke A's countersink (owner,
  2026-12-08); the rivets and Fragment 3's moulding profile stay known limits (`frame.md`,
  `case.md`), the profile being unpublished.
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
- **Guide mode** (**Planned: step 58**, as a spotlight and cards; owner, 2026-12-06: would like): a help mode that tints each dial region its own
  color (front: calendar ring, zodiac, Moon, planets; back: Metonic, Games, Saros, Exeligmos) and
  shows a side panel with one explanation card per dial in the matching color, plus General help,
  the other side's description, and Close. Modeled on Skoulatos & Brandl's digital model, the help
  menus the owner liked in [BRU2020 Figs. 12–13, PDF p.10]; its sidebar "Structure of the
  Antikythera Mechanism" (PDF p.17) is a plain outline of the dials, a base for the cards' wording.
  The cards' text is data the window shows, not text in UI code ("every action runs without the
  window"). Tone model: one short plain paragraph per dial, and a history timeline that could
  become an "about" card, as in [AUTH2019]; its wording is copyrighted, a model, not a source.
- **Gear-train schematic** (**Planned: step 59**)**:** every train from b1 to each output as a flat diagram, as in Lin &
  Yan's models [BRU2020 Fig. 14]; an explanatory view beside the 3D model.
- **Build the English and cover lettering only when first shown** (an outside review, 2026-12-10):
  `MechanismScene.init` builds and uploads every inscription in both languages, about 2 s in all
  (`--render` takes ~2.4 s); building the English and the covers' letters the first time they are
  shown would make launch and `--render` faster, at the cost of a pause when first switched on.

## Video

- **Carman & Di Cocco's moon-phase device drawn** (**Planned: step 42**)**:** their four gears, two on eccentric axes
  linked by a pin-and-slot [CDC2016]. The setting already turns the phase sphere their way;
  step 7c draws only the 2021 pair (b0 and q1) and hides it with this setting.
- **A keyframed camera and date timeline** (**Planned: step 68**) for videos, like Foldscape's
  timeline (Part 1 has a fixed or orbiting camera).
- **Video export in the web version** (owner, 2026-12-10: not now): movies made in the browser,
  with its own video encoder (WebCodecs); the Film batch stays Mac-only until asked.

## Outreach and education

- Education piece: story, timeline, fun facts and images for lay readers. Sourced outline in
  docs/education/antikythera-education-outline.md (unverified; see its Status). Not scheduled;
  its outline can feed step 58's cards (owner, 2026-12-07).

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
