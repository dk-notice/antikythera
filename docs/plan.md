# Build plan

What gets built, in order. Each step ends with something the owner can see or try (or a measured
result), committed. How a finished feature works, which tests guard it and why it is built that way
is on its page in `docs/features/`; what a step did and how it was checked is in its merge commit
(`git log --grep "Step 7c"`). Finished steps are in the table at the end.

**Status:** v0.1 to v0.5 released. Batch 6, "Fidelity", under way: steps 28 to 52 done, the back and front halves with them (two research passes on 2026-12-11 between steps 32 and 33, whose findings the owner agreed as steps 33 and 38 and items in later steps); next are two light sessions and step 53's checks; it ends with
`v0.6`; then batch 7, Fidelity II, which ends with `v0.7`; then batch 8, "Ready for release", which ends with `v1.0`.

## How the batches work (Part 2)

Part 1 (steps 1–9) built a first working version; Part 2 improves it in batches.

- **Batches:** themed batches of 3–5 steps, chosen with the owner from their wishes and
  `docs/ideas.md` (marked "Planned: step N" there) and written here before they're built. After
  a batch, the owner uses the result for a while; then the next batch's outline is re-read with
  them and adjusted. Later batches are outlines: their step numbers may change when written out.
- **Numbering:** whole numbers, counting on from the last finished step; a finished step keeps
  its number. When a planned step splits, or one is added or moved, the plan's unbuilt steps are
  renumbered in order (with every "step N" that points at them) rather than given a letter, and
  the batches likewise (owner, 2026-12-10). Letters (`27k`) belong to steps already built.
- **Tweaks and bugs:** one that belongs to a planned step is marked "Planned: step N" in
  `docs/tweaks.md` or `docs/bugs.md` and named in the step; the rest are done in light sessions
  (`/light-step`): two are planned before v0.6's checks (step 53: code, then pictures) and one before v1.0's (step
  60); a batch's proposal can add one before its own.
- **Versions:** each batch ends with batch-end checks (`docs/howto.md`), a tag and a GitHub
  release of the signed, notarized app ([releases.md](features/releases.md)). `v1.0` is the first
  public release: the whole machine, frame, case and inscriptions included (owner, 2026-12-08).
  Part 1 was first tagged `v1.0`, then renamed `v0.1`.
- **Order** (owner, 2026-12-08, revised 2026-12-10): ship early; show how the parts work together;
  finish the machine; settle every part in a second fidelity batch; then the release, the web
  version, Explained, Real light, Film and the real sky (the fidelity batch added: recommended,
  owner OK'd, 2026-12-12; moved before the release and the web version so no part moves once
  they exist: owner, 2026-12-12). Why: the
  release pipeline was the riskiest unknown and every batch ships through it; the frame moved
  every depth on the back, so what depends on where parts sit (the scans, the lighting, the
  guide's spotlights) comes after it; guide mode describes dials the inscriptions batch draws; the
  guided tour needs the keyframed camera.

## Batch 5 (v0.5) — Inscriptions

Done: steps 25a–27k (table below), released as `v0.5`. Measured on the papers' figures and drawings only, not
NYU's PTMs, photographs or models: the editors' CT composites are better evidence, and the
readings stay theirs (owner, 2026-12-09).

## Later batches (outlines)

### Batch 6 (v0.6) — Fidelity

Every known difference between the drawn parts and the reference set
([research.md](research.md#the-reference-set-which-source-settles-a-part)), settled top to
bottom, before the release batch (owner, 2026-12-10). The order builds up, so no step undoes an
earlier one (owner, 2026-12-10, after a review of all 226 parts in seven kinds; reordered the
same day once step 30 found four back axes misplaced): the shared numbers first (step 30, done);
then the back half, where things stand before what stands there: the axes, the shafts and tubes,
the layers' depths, the gears on them, the pointers, b1's details, and the plate's markings
last; then the front half from the back forwards: the gearing between b1 and the Strap, the
planets' gears behind the Circular Plate, the Moon phase
cylinder and the cover in front of the dial, the cylinder's two arrangements, the pointers and stones, and the alternative
moon-phase gears; then the whole machine: the case's clearances after the last part has moved,
evidence tags after every part exists, and an audit to close. Before batch 8 because the credit
line on exports (step 58) reads the evidence tags. Steps 28 to 52 before its checks, far past
the 3–5 rule, kept together as one batch (owner, 2026-12-10), with a full `scripts/test.sh` run
and a look at every reference picture after step 37, when the back half is done. Renumbered in
whole numbers on 2026-12-10 (owner), and again on 2026-12-11 when the research passes added
steps 33 and 38: that day's 33 to 36 became 34 to 37, and 37 and every later step moved up two. On 2026-12-11 again, after step 40, step 41 was added (owner) and every later step moved up one. On 2026-12-11 the fittings steps 46 and 47 were added before the audit (owner), and every later step moved up two. On 2026-12-12 batch 10, Fidelity II (steps 65–67), and steps 81 and 82 were added (recommended, owner OK'd): that day's 65 to 77 became 68 to 80, 78 became 83, and batches 10 to 12 became 11 to 13. On 2026-12-12 again step 47 was split at its proposal (recommended, owner OK'd): the crank's handle became step 48, and 48 and every later step moved up one. On 2026-12-12 again step 49 was split at its proposal (recommended, owner OK'd): the audit stays step 49, the CT checks and measured data became step 50, and every later step moved up one. On 2026-12-12 again Fidelity II moved from after Explained to straight after this batch (owner): it became batch 7 (steps 52–54, v0.7), that day's batches 7 to 9 became 8 to 10, their steps 52 to 66 became 55 to 69, and the later versions moved down one (v1.4 to v1.6 became v1.3 to v1.5). On 2026-12-12 again step 50 was split at its proposal (recommended, owner OK'd): the sizes from the papers stay step 50, the CT checks became step 51, and every later step moved up one. On 2026-12-12 again step 51's redraws were split off by its proposal's rule (recommended, owner OK'd): they became step 52, and that day's 52 and every later step moved up one.

- **30 — The open numbers settled:** done (table below). What it found is in
  [research.md](research.md#dimensions-and-rendering-references) and in the steps that use it:
  31 (axes e, c, d and f), 32 (the central arbor), 39 (the layers, partly known) and 40 (the
  Moon cylinder; the moulding).

The back half:

- **31 — The back axes where Fragment A has them:** done (table below).
- **32 — Shafts and tubes at their sizes** (owner, 2026-12-10): done (table below). What it found is in step 38
  (Venus's idler stood nearer the axis than the 2021 model has it, so the inner four tubes have
  0.35 mm walls until then) and in steps 36 and 45.
- **Two research passes** (owner, 2026-12-11; no code, not numbered steps): the back half
  measured on Fragment A's CT and Mercury's and Venus's gears on the 2021 figures; then F2021
  and F2021-SI read line by line against what the app draws. What they found is in
  [research.md](research.md#dimensions-and-rendering-references) ("Depths and places on the
  CT", "Mercury's and Venus's gears in the 2021 figures", "The 2021 text read line by line
  against the model") and on the feature pages' "Known limits". The axes, the layers' order,
  the Main Plate, and every count, train and published size hold. The owner agreed what
  differs on 2026-12-11: steps 33 and 38, and items in steps 34, 36, 39, 40 and 42, each
  marked with that date. Two small records are in `docs/tweaks.md`. Not drawn (owner,
  2026-12-11): the curved plate soldered behind the Zodiac scale [F2021-SI §5.5.1], whose
  shape is shown only in a CT slice (Fig. S15).
- **33 — The back layers at the fragment's depths** (owner, 2026-12-11, from the CT pass):
  done (table below). What it found is in step 38 (a 0.02 mm hair between faces kept the
  labels and the exploded view's order test working) and step 44 (the exploded view no
  longer separated the packed back gears; done there).
- **34 — The back gears as found** (owner, 2026-12-10): done (table below). What it found: on
  the CT e4's rim is about 8 mm wide, not the 6 seen in passing, and a 50-tooth gear inside it
  stands about 24 mm from e, where k1 is drawn at a chosen 26.0; a block shows inside the ring
  ([research.md](research.md#dimensions-and-rendering-references), "Depths and places on the
  CT"). Neither is in a step.
- **35 — The spiral pointers' cap and bracket** (owner, 2026-12-10): done (table below). What
  it found: the Back Cover stands 3.7 mm further back, so the case is that much deeper, before
  step 44 checked its clearances; and the two spiral pointers can stand in the same place where
  the slots end, left as a known limit in step 44
  ([back-dials-3d.md](features/back-dials-3d.md)).
- **36 — b1 and Fragment D in finer detail** (owner, 2026-12-10): done (table below). What it
  found: r1's arbor is 5.2 mm across on [F2021-SI Fig. S14], not the 1.2 mm chosen in step 7c,
  and its end needs a hole in the Strap; both follow r1's place, for step 38. Two things parked
  (`docs/tweaks.md`): no docs picture was re-made, which step 38 takes, and one-train view
  leaves out the new pins and rivets, for the first light session before step 53.
- **37 — Back markings corrected** (owner, 2026-12-10): done (table below). What it found:
  Iversen's drawing has the Saros scale's last strip as wide as the others, and its whole dial
  about 2 mm smaller than the model's, so the strip was kept and the Back Plate Inscription's
  lines 20 and 22 stay squeezed (owner, 2026-12-11:
  [research.md](research.md#dimensions-and-rendering-references), "The Saros dial on Iversen's
  drawing"). The back half's check after it: the full `scripts/test.sh` passed and every
  reference picture was looked at.

The front half, from the back forwards:

- **38 — The gearing between b1 and the Strap as the 2021 text has it** (owner, 2026-12-11,
  from the two research passes): done (table below). What it found: with the two joins a hair
  apart (0.02 mm, as step 33's back gears) the exploded view's order test passes, so its front
  half was not reworked; step 44 settled how packed layers come apart. Mercury's idler's
  and pin gear's arbors now end 1.0 mm in front of the Strap, near Spoke B, inside the space of
  the Circular Plate's first layer, which step 39 left to the true Sun's follower
  (`CircularPlateLayoutTests/nothingCollides` has them). Other pictures that show
  this gearing were not re-made (`docs/tweaks.md`, the second light session before step 53).
  Looked at again after the merge (2026-12-11), one train at a time and exploded: the
  D-plate's round end and its narrowing were seen from behind; its lobe end, the idler's
  bearing and the letters were not, until step 38a drew the plate alone: its whole outline, both
  holes and the letters, which read "ME" from the front; both exploded-view
  bugs were seen (fixed in step 44).
- **39 — The superior planets' gears at their full size** (owner, 2026-12-10): done (table
  below). What it found: Video S1 shows the 2021 model's order (every slot gear on the Strap's
  side of its pin gear, Saturn's output nearest the plate), not the layer of each gear, and
  contradicts the layer this step was to try; in that order the gears fit at modules 0.46 to
  0.50 ([circular-plate.md](features/circular-plate.md),
  [research.md](research.md#dimensions-and-rendering-references)). The other pictures that show
  this gearing were not re-made (`docs/tweaks.md`, the second light session before step 53).
- **40 — The Moon phase cylinder as Fragment C has it** (owner, 2026-12-10): done (table
  below). What it found: the cover frame's width was no problem, since Fragment 3's section runs
  18.8 mm sideways when stood 38.3 mm high, the room there is; the frame is drawn as
  [F2021-SI Fig. S5c] has it (owner, 2026-12-11: [case.md](features/case.md)). The 2021
  pictures draw the sphere's arbor on the drum's front, where Wright found it behind the disc;
  Wright's was built ([moon-cylinder.md](features/moon-cylinder.md)). The pictures that show
  the front's middle or the Front Cover were not re-made (`docs/tweaks.md`, the second light
  session before step 53). For step 43: Carman & Di Cocco's gears go
  inside the cylinder, between its disc and its rim's edge.
- **42 — The front pointers and stones at Fig. 7's sizes** (owner, 2026-12-10): done (table
  below). What it found: on Fig. 7 the Moon pointer and both ends of the Dragon Hand end
  68.3 to 68.8 mm out, on the zodiac's degree strokes (its inner edge is 66.54 mm out), as far as
  the 68.7 mm of FJ2012 §2.8's pointers; that length was taken with the paper as its source, its
  width and thickness not (recommended, owner OK'd, 2026-12-11). The figure's sizes for the
  hypothetical parts (stones, golden sphere, rays, disc) are tagged chosen, since a render
  ranks below every written source
  ([research.md](research.md#the-reference-set-which-source-settles-a-part)). The docs
  pictures that show the front dial were not re-made (`docs/tweaks.md`, the second light
  session before step 53).
- **43 — Carman & Di Cocco's moon-phase gears drawn** (owner, 2026-12-10): done (table
  below). What it found: the paper has q1 facing the sphere, as it lies in the fragment, and
  gives no sizes for its three added gears, which are chosen ([moon.md](features/moon.md)).
  Its own CT measurements of the Moon phase cylinder give sizes the model has only chosen:
  compared in step 49 and drawn as the owner chooses in step 50 (recommended, owner OK'd,
  2026-12-12).

The whole machine:

- **44 — The case in the exploded view** (owner, 2026-12-10): done (table below). What it
  found: every turning part drawn but the crank is at least 0.3 mm from the case's wood at the
  dates and options checked, so nothing moved; the gap between layers went from 4 mm to 3,
  since with the packed gears in their own layers the whole machine ran off the side view; and
  n3 and o1, drawn at e4's and f1's depth, stand in row 6's layer, not row 7's
  ([exploded-view.md](features/exploded-view.md), "Known limits").
- **45 — Evidence tags corrected** (owner, 2026-12-10, from an outside review): done (table
  below). What it found: the r1 arbor was already raised in step 36; the fixed tube survives
  rather than being inferred (Wright observed the pipe [FJ2012 §3.5]), so b1 and b2 are no
  longer held by a hypothetical part; no source lists the back scales' surviving cells, so
  their dividers stay whole ([evidence-view.md](features/evidence-view.md)).
- **46 — Fittings redrawn from Price 1974 and Wright 2005** (owner, 2026-12-11): done (table
  below). What it found: Fragment A's CT bears Price out on a1's thickness and teeth and on the
  square at b1's center, and not on a1's hole, the hub or what lies over k2, where the CT's
  sizes were drawn (owner, 2026-12-12); the fixed tube is 8.7 mm across, wider than the model
  had it, and ends behind where the output tubes begin, so step 38's nine tubes stand
  ([research.md](research.md#dimensions-and-rendering-references), "The fittings on the CT").
  For step 47: what else the CT showed (a block inside e4's ring, square holes in the gears,
  the lug's place, a1's place). The docs pictures that show the crank, the hub or the back
  gearing were not re-made (`docs/tweaks.md`, the second light session before step 53). The
  knob's design was looked at again in step 48.
- **47 — The surviving fittings with measured sizes** (owner, 2026-12-11; split from the
  crank's handle at its proposal, recommended, owner OK'd, 2026-12-12): done (table below).
  What it found: the block inside e4's ring stands beside k1, 54° round from it at its depth,
  not under it, and its peg reaches the bridge's depth; the CT's lug over k2 stands off the
  bridge's line where no post to e3 fits; a1 lies loose and tilted, so its CT place isn't its
  working one; the washers at c and e lie inside the plate; Price's spiral bridges would cut
  into the packed back gears; the bridge over d1's supports are on the CT at Price's sizes
  ([back-gearing-3d.md](features/back-gearing-3d.md), [frame.md](features/frame.md),
  [crank.md](features/crank.md); [research.md](research.md#dimensions-and-rendering-references),
  "The bridge over d1 on the CT"). For batch 7: the lug and what fixed k2's bridge down, the
  square holes in the gears, whether the round features at c, d and e are bushes
  (`docs/ideas.md`). The docs pictures that show the back gearing or the front of the Main
  Plate were not re-made (`docs/tweaks.md`, the second light session before step 53).
- **48 — The crank's handle** (owner, 2026-12-12; split from step 47, recommended, owner OK'd,
  2026-12-12): done (table below). What it found: no paper gives the handle a shape or a size;
  most authors expect a knob, a crank is allowed but thought less likely, and Price's folding
  handle is refuted ([research.md](research.md#the-cranks-handle-in-the-papers)). So the knob is
  this project's design, decided by the owner from how the mechanism was used: fixed, a whole
  hand's grasp, turned and fluted, wood, bronze a setting; the crank handle dropped (owner, 2026-12-12:
  [crank.md](features/crank.md)).
- **49 — The parts audit** (owner, 2026-12-10; after the fittings, owner, 2026-12-11; split into
  steps 49 and 50 at its proposal, recommended, owner OK'd, 2026-12-12): done (table below). What it
  found ([testing.md](testing.md#the-parts-audit)): of 255 parts, 181 matched their sources and
  35 differ by an owner's dated decision; of 38 findings, 16 were tags fixed then, 3 were decided
  (the front rings' radii kept, the Main Plate's single sheet, the case's walls at 6.0 mm) and
  19 are the work order of steps 50 and 51; no tooth count, ratio or pin distance differed. F2021 gives no
  dated readings; F2014's agree. The free picks are about 175 once doc comments are counted,
  not 117 ([accuracy.md](accuracy.md)).
- **50 — Sizes from the papers** (split from step 49 at its proposal, recommended, owner OK'd,
  2026-12-12; split again at its own proposal, the CT checks becoming step 51, recommended,
  owner OK'd, 2026-12-12): done (table below). What it found: k2's tooth root is 1.645 mm, not
  1.65, so its slot is 1.64; Carman & Di Cocco's thicker disc and wider band of teeth on q1 left
  the rod on the front too little room, so b0 keeps its old mesh and the sphere sits 0.41 mm
  into the disc (recommended, owner OK'd, 2026-12-12: [moon-cylinder.md](features/moon-cylinder.md));
  the English of the Back Plate Inscription stays 1.6 mm on Fragment F, where 2.0 mm lines
  touched. Its work order, as agreed:
  - What it draws stays tested (recommended, owner OK'd, 2026-12-12): each size is checked by
    a test that measures the drawn part (its mesh or its placed shape, not the constant), with
    its source and a tolerance as wide as the source is uncertain.
  - The sizes: the case's walls at 6.0 mm [P1974 p.15] (owner OK'd, 2026-12-12:
    [case.md](features/case.md)); the pin-and-slot pins 1 mm in radius and the slots their
    travel plus 0.2 mm [FJ2012 §4.2.3, §4.2.4] where they fit; the Circular Plate's central hole
    40 mm across [FJ2012 §4.2.2]; b1's central disk 1.1 mm (CT); the back dials' month names at
    1.2 mm [FJ2012 §1], the glyphs' 1.4 citing it; the Back Plate Inscription's Fragment F lines
    at 2.0 mm [IAM2016 §4.4]; the Moon phase cylinder's twelve sizes
    ([moon-cylinder.md](features/moon-cylinder.md)).
  - Decided at its proposal (recommended, owner OK'd, 2026-12-12): k2's slot at the widest the
    tooth-root rule allows (`GearShape.slotMouth`), drawn 1.64 mm, near the CT's 1.8 ± 0.15;
    wood against each of the Main Plate's side edges, out to the wall, where Wright found wood
    "lying against the preserved side edge" [W2006 p.324], drawn as the battens rising beside
    the edge to the plate's front face.
- **51 — The CT checks** (split from step 50 at its proposal, recommended, owner OK'd,
  2026-12-12; its redraws split off at its own proposal's rule as step 52, recommended, owner
  OK'd, 2026-12-12): done (table below). Step 49's list read on Fragment A's CT and the
  published slices by five helpers, each reading in
  [research.md](research.md#dimensions-and-rendering-references) ("The CT checks"). What it
  found: what agrees is tested as data (`FragmentACTReadingsTests`); seven parts differ from a
  choice or a lower source, six of them redrawn in step 52 and the Main Plate's lower end drawn
  in a light step (2026-12-12); six readings differ from a higher-ranked paper, which is kept (recommended,
  owner OK'd, 2026-12-12: b1's rim, the long pillar, the short pillars' height, the block on
  Spoke D, the Main Plate's width, the Exeligmos dial; each on its feature page); the Games
  dial is not in the scan; "4.4 mm behind the plate" for arbors n and g was this project's own
  reading of [ASCE2014 Fig. 5], not the paper's words, and the 3.3 mm arbor the owner's choice
  (2026-12-11). Agreed at its proposal (recommended, owner OK'd, 2026-12-12): readings by
  helpers; the redraws split off past about four parts; where this project's CT reading clearly
  contradicts Price 1974, the owner decides each case when it is found (owner, 2026-12-12;
  none did).
- **52 — The CT redraws** (split from step 51, recommended, owner OK'd, 2026-12-12): done
  (table below). The six parts step 51 found differing from a choice or a lower-ranked source,
  each redrawn to its reading and measured on its drawn mesh (`CTRedrawsTests`) or its layout
  (`FragmentACTReadingsTests`, `GearShapeTests`). Decided at its proposal (recommended, owner
  OK'd, 2026-12-12): the Strap kept 25.3 mm wide [F2021-SI p.36], the pillars standing inside
  it; the brackets' lips not as far in as the CT reads, where the turning pillars would strike
  them; Spoke A's 25 mm reading (15.9) kept by FJ2012's 15.0, the test checking 35 and 45 mm.
  Found in building: the short pillar nearer b stands 56.0 mm out on the CT, inside FJ2012's
  rim, so it is moved out 2.2 mm onto the drawn rim (one more sign for the CT's 50.7 mm rim,
  for batch 7); the brackets' uprights drawn 1.8 mm thick so the CT's rivets clear them; Fragment
  D's square's corners now stand past its 4.6 mm round section, as on the slices.
- **Two light sessions before step 53** (recommended, owner OK'd, 2026-12-11; split in two,
  recommended, owner OK'd, 2026-12-12), `/light-step`, not numbered steps, in this order:
  - **The first, code:** what `docs/tweaks.md` marks "Planned: the first light session before
    step 53": one-train view drawing a part's pins and rivets, `capture` waiting for an easing
    to finish, and `--render --camera` for close-ups. The tools first, so the pictures after
    them get repeatable recipes.
  - **The second, pictures:** what `docs/tweaks.md` marks "Planned: the second light session
    before step 53": the docs pictures steps 28 to 47 left stale (`layout-front.svg`,
    `ring-markings.png`, the front dial's pictures, the cutaway picture, and the
    rest listed there), so v0.6 ships with current pictures.
- **53 — Batch-end checks and v0.6.**

### Batch 7 (v0.7) — Fidelity II

The guesses left after step 49, worked down by value (recommended, owner OK'd, 2026-12-12),
straight after the first fidelity batch and before the release batch and the web version, so
the parts are settled and locked before anything is built on them (owner, 2026-12-12: no hurry
for v1.0; parts not moved about once the web version exists). Before Real light too, since step
76 fits the fragments' scans to the final parts. Ends at the stopping rule in
[accuracy.md](accuracy.md): when the next item would take a session for less than a point, or
what is left has no evidence. Outlines; the batch's proposal settles the details.

- **What counts as an error** (owner, 2026-12-12): the aim is no blatant error in the design
  (a wrong part, shape or place, a collision, something missing). Differences of 1 to 3 mm
  "really aren't that big of a deal", and under 1 mm on a corroded artifact is splitting hairs.
  The "1 to 3 mm" was a casual remark, not a set number (owner, 2026-12-12); the aim is then to
  lock the design down and stop fiddling. The exact tolerances are to be agreed with the owner,
  and batch 7 re-planned to them, in a session of its own before batch 7 starts; the outline
  below is not agreed until then.
  - Proposed for that session (2026-12-12, not yet decided): blatant means off a source by more
    than 2 mm *and* more than 5% of the part's size, since the evidence itself is uncertain by
    about that much; parts with no evidence only have to fit, be held and fall within the
    surviving parts' range. Batch 7 as four checks then a lock: the known differences settled;
    places read by eye checked on the CT; an automatic test of every chosen size against the
    surviving parts' range; a side-by-side look against the published photographs; then every
    part's size and place frozen by a test, changed only for new evidence. Perhaps half the
    chosen numbers have no evidence at all and stay chosen (`docs/accuracy.md`, measure 3).
  - The 2021 renders and videos leave the Main Plate out and show a plain full-height case, so
    they are no evidence for the frame or case (checked 2026-12-12).

- **54 — The free picks ranked:** no code. Every chosen number on a surviving or reconstructed
  part that step 49's count lists, ranked by how much it shows (a part seen from the front over
  one hidden behind a plate) and by whether any evidence exists for it (the CT, a paper not yet
  read, a scaled figure); the owner picks where the list is cut.
  - Owner asked (2026-12-12), not yet agreed: the front display's rings and arms at a believable
    thickness. Drawn 0.3 mm (rings) and 0.2 mm (arms), thinner than any surviving part (the
    thinnest gears, e5 and k2, are 0.5 mm [F2021-SI Table S8]), so the seven stacked layers fit the
    Dial Plate's 2 mm. To settle: how thick, and whether the display then stands proud of the
    dial (about 3 mm at 0.8 and 0.6 mm) or the rings stop sharing one face depth.
- **55 — The top of the list measured and drawn:** each pick above the cut measured on Fragment
  A's CT or found in a source, drawn, and its measurement committed as data with a test, as
  steps 50 to 52 do. Probably several steps; split when proposed, the later steps renumbered then.
  A candidate for the list (step 52): b1's rim, whose inner edge the CT puts at 50.7 mm where
  FJ2012's 56.0 is drawn; the surviving short pillar standing 56.0 mm out needs metal inside
  56.0, so it is drawn 2.2 mm out from its place.
- **56 — Batch-end checks and v0.7.**

### Batch 8 (v1.0) — Ready for release

What's left before strangers use it (owner, 2026-12-10): clearer views, honest exports, no
half-built setting, every Apple silicon Mac, then the checks and the first public release.

- **57 — The views reworked** (owner, 2026-12-10), after 27h so it groups every view and
  setting there is:
  - **Colors: Bronze, Mark Hypothetical, By Evidence**, one choice replacing Tint by Evidence.
    Bronze is new: every part in bronze, the machine as it might have looked new, with a short
    note in the window's corner while it is on ("Hypothetical parts shown in bronze") and the
    inscriptions' restored letters drawn, as a complete machine had them (owner, 2026-12-10,
    widening that day's "restored letters with the tint only"). Mark Hypothetical, today's look,
    stays the default. By Evidence is today's three tints.
  - **Hypothetical Parts: Show or Hide**, as today; Mark Hypothetical greyed out while they are
    hidden, as it then looks the same as Bronze.
  - **The View menu in groups:** Front, Back and Side (⌘1–⌘3); Colors and Hypothetical Parts;
    Plates, One Train, Labels; Exploded View, Cutaway; the Settings panel and the control bar.
  - **A Mechanism menu** for actions on the machine, out of the View menu: Now, Epoch, a day,
    month or year back and forward, run and stop, Reset Spiral Pointers, Step Calendar Ring.
  - **The Settings panel in two tabs,** View and Mechanism (the reconstruction options, unchanged).
  - Each a command, on the command line and the control channel too; to settle in its proposal:
    the `colors` command's name and what becomes of `evidence on|off` and `--evidence`.
  - With it, two tweaks (`docs/tweaks.md`): the Callippic pointer in `.darkPaleBronze` like the
    front's hypothetical pointers, and the dome in every list of plates, built from
    `Plate.allCases`.
- **58 — Credit and disclosure on exports** (owner, 2026-12-09; before v1.0, owner, 2026-12-10,
  as step 57's Bronze look shows hypothetical parts unmarked): a credit line under the date caption on `--render` stills and `--video` frames, up to three short lines, all generated from
  data:
  - always "Modern reconstruction (Freeth et al. 2021)", from one constant in Mechanism;
  - "Hypothetical: …" naming, by short group names kept with the evidence entries (planet
    gearing, Dragon Hand, Callippic dial…), the hypothetical parts actually drawn in the export
    after plates, train and `--hypothetical hidden`, decided once per export, not per frame;
  - each option that differs from `ReconstructionOptions.standard` with its source tag ("with
    354-day calendar ring [BTDR2020]"), plus re-anchoring.

  Its own switch `--credit on|off` (on), separate from `--caption`, a checkbox in the Export
  Video sheet and an option of the `video` command. Each line about 60 characters at most, then
  "+N more". Not shown in the window (the evidence view does that). The full record in the file's
  metadata: PNG text chunks and MP4 metadata items (AVFoundation): app version, commit (written
  in by `make-app.sh`/`make-release.sh`; a plain `swift build` records "commit: unknown", owner
  agreed), every setting in its command-line form, the date or range, and the full uncut text.
  Tests: text built from evidence data and options; the hypothetical line exactly when a
  hypothetical part is drawn (default on; off with `--hypothetical hidden`; off for `--train
  metonic`; on for `--train callippic`); every non-default option named with its tag (a test over
  all options); metadata round-trips for a still and a short video.

  It covers the other picture outputs too, pictures only (owner, 2026-12-09): `--layout` SVG
  drawings (back, front, one train) get the credit as a small text line in a corner, its
  "Hypothetical" line from what the drawing shows (the Callippic dial on the back, the planet
  trains), plus the full record in an SVG `<metadata>` element; the control channel's `capture`
  gets the same line and PNG text chunks as `--render`. `--credit off` turns it off for all of
  them. The text outputs (`--readout`, `--glyphs`, `--connections`, `--train` text) stay plain,
  with no header (owner decided). Tests as for stills, plus: each picture output carries the
  credit by default and drops it with `--credit off`. With it, two tweaks (`docs/tweaks.md`): the
  About panel credits IJ2019's and IAM2016's translations and the Aegean font.
- **59 — M1 and M2 Macs** (owner, 2026-12-10, reversing that morning's "not now" once the fix
  turned out small): the studio light converted to 16-bit floats on the GPU at launch, so no
  32-bit float filtering is needed and `StudioEnvironment`'s M3-only guard goes; the same
  16-bit image step 64 plans for the web. To settle in its proposal: whether the lamps' brightness
  survives half floats (measure the image's brightest pixels; else sample it by hand from the
  32-bit copy). Checked here by forcing the 16-bit path on an M3-or-later Mac against the
  reference pictures, then on M1 and M2 Macs by testers the owner knows, with a signed build
  before v1.0. Then the README, `releases.md` and `CLAUDE.md` say Apple silicon again.
- **A light session before step 60** (owner, 2026-12-10), `/light-step`, not a numbered step:
  what's left in `docs/tweaks.md` and `docs/bugs.md` marked "Planned: the light session before
  step 60" (US spellings, small hardening, the idle window's redrawing, the two label-ordering
  bugs, lighter docs), and building the English and covers' lettering only when first shown
  (recommended, owner OK'd, 2026-12-12: `docs/ideas.md`). The GPU-error flake stays a watched bug, not
  reproduced.
- **60 — Batch-end checks and v1.0:** a full docs audit, a fresh-eyes review, and the downloaded
  app checked on a Mac that never built it; tag `v1.0`, the first public release. Two rules for
  the web version first (owner, 2026-12-10), with the architecture table's change in `CLAUDE.md`:
  - `ArchitectureTests` fails when Mechanism, ModernSky or Geometry uses an Apple-only framework
    (Foundation is fine). Today's uses are named exceptions, so the test passes: Core Text and
    Core Graphics in `LetteringShape` and `DrawnLetter`, and `simd` in seven Geometry files.
    Step 62 empties the list.
  - A `CLAUDE.md` rule for the Renderer: only Metal features WebGPU also has (no tile shaders or
    imageblocks, memoryless targets, programmable blending, mesh shaders, MetalFX or MPS).
  - Also from the outside review (2026-12-10): `ArchitectureTests` lists the frameworks Renderer
    may import (today any but AppKit, SwiftUI and AVFoundation pass), and catches `Date.init()`,
    `NSDate` and `autoupdatingCurrent` as clock reads; `CFBundleVersion` counts up per release
    instead of always 1 (`scripts/make-app.sh`).

### Batch 9 (v1.1) — The web version

Decided (owner, 2026-12-10): a web version of the same mechanism, in this repo (a `Web/` folder
and a small Swift module exposing Mechanism and Geometry to JavaScript), not a branch or a second
repo. The Mac app stays the main product and stays dependency-free, C libraries included; the web
side uses no JavaScript libraries either. Six steps before its checks, past the 3–5 rule: when
the batch is written out, it splits in two or a step moves.
The first release is a viewer; the batch ends with the web version doing everything the Mac app
does except video, before Real light starts. From then on a step is done when it works in both,
and every merge builds and tests both. A Linux-only GitHub Actions check builds the web side on
every push and publishes it to GitHub Pages on each merge to `main`; the Mac side keeps no CI.
Outlines; the batch's proposal settles the details. Its proposal also asks (recommended,
owner OK'd, 2026-12-12) whether front and back side by side is wanted, now that step 57's
views are in use (`docs/ideas.md`).

- **61 — Toolchain test:** the open-source Swift toolchain through swiftly with the Swift SDK for
  WebAssembly (with Foundation, not Embedded Swift), versions matching Xcode's Swift and pinned in
  `docs/howto.md`. Mechanism built to WebAssembly, `--readout`'s readings shown in a browser and
  compared with the Mac app's. The download's size measured. If it fails, stop and report: the
  rest of the batch depends on it.
- **62 — Portable Geometry:** our own TrueType reader in Geometry for the bundled Aegean font
  (cmap, loca/glyf with composite glyphs, hmtx, head, OS/2 cap height), replacing Core Text and
  Core Graphics; the fallback-font rescaling in `LetteringShape` removed (Aegean has every
  letter). Small helpers on the standard library's SIMD types in place of Apple's `simd`. Every
  reference picture with letters re-approved with the owner. Step 60's exception list emptied.
- **63 — The core in the browser:** an exports file (`@_expose(wasm)`) passing meshes and readings
  as plain number arrays, and our own small WASI shim in JavaScript (no JavaScriptKit).
  The front dial's depth stack and `q1Spin` (`FrontDial.swift`, `BackDialPointers.swift`, about
  100 lines of chosen depths in the App) move to Mechanism or Geometry first, so the web side
  doesn't copy them (outside review, 2026-12-10).
- **64 — The renderer in WebGPU:** our Metal renderer ported by hand to WGSL (not Three.js), so
  both look the same: checked against the Mac reference pictures within a stated tolerance, as
  two GPUs never match pixel for pixel. Our own mipmap pass, the studio image at 16-bit float,
  4× multisampling; a clear message where the browser has no WebGPU (no WebGL fallback).
  The uniform structs are written by hand in Swift and Metal (`FrameRenderer.swift`,
  `MeshShading.h`, `Shaders.metal`, `Environment.metal`) and WGSL would make a third copy: a
  test of their field offsets and sizes comes with it (outside review, 2026-12-10).
- **65 — The viewer, published:** the mechanism with the date field, the crank, Front, Back and
  Side, orbit, zoom and pan, in HTML matching the Mac app's bar. The Linux CI and GitHub Pages
  publishing set up, and `CLAUDE.md`'s "No CI" rule rewritten to match.
- **66 — Catching up:** the Settings panel, the views (plates, evidence, one train,
  exploded, cutaway, labels) and the rest of the commands, split into steps when proposed (the
  steps after it renumbered then). Video
  stays Mac-only (`docs/ideas.md`).
- **67 — Batch-end checks and v1.1:** the two tracks written into `CLAUDE.md`'s project
  sections and `docs/howto.md` (not into `/next-step`, which comes from the template).

### Batch 10 (v1.2) — Explained

Right after the web version, so the public site explains its dials from early on (owner,
2026-12-10). Its proposal also asks (recommended, owner OK'd, 2026-12-12) about two parked
ideas: screen callouts, and reading a cover on its own (`docs/ideas.md`).

- **68 — Guide mode:** a spotlight and cards (owner, 2026-12-08, replacing "each dial region
  tinted its own color"): a side panel lists one card per dial, front (calendar ring, zodiac, Sun
  and Date pointer, Moon, planets, Parapegma) and back (Metonic, Saros, Games, Callippic marked
  hypothetical, Exeligmos), plus General help. Picking a card spotlights its dial (its parts in
  their own colors, the rest dimmed), turns the view to its side, and shows a short plain
  paragraph with the dial's live reading from `--readout`. The spotlight builds on step 17's
  train selection rather than doing it again. The cards' text is data: one Markdown file the app
  loads, readable on GitHub. Commands `guide <dial>|off` (the reply gives the card) and
  `--guide <dial>` for `--render` and `--video`. Clicking a part to open a card: not wanted
  (owner, 2026-12-08). A proposal was agreed on 2026-12-08 but no code was kept; its "Is there a
  better way?" check is done. The education outline can feed the cards' wording.
  Owner asked (2026-12-10), not yet agreed: the readout following the index letters, as the
  machine was read: the Saros glyph under the pointer to its Back Plate Inscription paragraph,
  the zodiac letter by the Sun to its Parapegma line, a planet near a synodic mark to the Front
  Cover's text, live as the date moves, the lookup in Mechanism. To settle: summaries in our own
  words (the editions' translations are copyrighted), and how a mostly restored line shows
  that only some of its letters survive.
- **69 — Gear-train schematic:** every train from b1 to each output as a flat diagram, from the
  same tooth counts as the model, in a panel and as an SVG from the command line. Builds on step
  18's single-train layout and step 17's text rather than doing them again.
- **70 — See-through parts** (owner, 2026-12-10, from `docs/ideas.md`): the renderer drawing
  parts translucent, so a spotlit dial (step 68) or one train shows with the rest ghosted round
  it, and the exploded and cutaway views can keep their context. See-through materials drawn
  after the solid ones; weighted blended order-independent transparency (McGuire & Bavoil 2013)
  where they overlap; the coverage kept in alpha for smooth edges kept apart from a part's own
  see-through amount. On both versions.
- **71 — Batch-end checks and v1.2.**

### Batch 11 (v1.3) — Real light

Without ray tracing, so the Mac and web versions light the same (owner, 2026-12-10): WebGPU has
no hardware ray tracing, and Lepine's ray tracer moved to "Not scheduled" as a possible Mac-only
extra. Materials stay the renderer's color, metallic and roughness values, which both renderers
share. Each step built on both versions. Five steps before its checks (six until b1's finer details moved to batch 6, now step 36).

- **72 — Materials research:** what the parts were made of and how, added to
  `docs/research.md` with source tags: the alloy (to check: Price 1974, a simple tin bronze,
  cold-worked; Voulgaris et al. 2018, three alloys of copper, tin and lead, and which parts of
  Fragment A differ), how plates and teeth were worked, the case's wood. The papers named here
  come from a planning chat and are checked before anything relies on them.
- **73 — Lighting:** ambient occlusion with specular occlusion; a key light found from the
  studio image, with a soft shadow map (then `darkBronze`, which exists only because nothing
  casts shadows, reconsidered); a reflection capture from the mechanism's center, so bronze
  reflects bronze; many shifted frames combined for `--render` and video. Checked with it: gears
  lying face to face told apart by their edges (recommended, owner OK'd, 2026-12-12:
  `docs/ideas.md`).
- **74 — Materials:** the bronze's color from published optical constants for step 72's alloy, not
  chosen by eye; finishes drawn by the shaders from how each part was made (plates hammered then
  scraped, teeth filed, oiled wood grain, lapis's gold veins, turquoise's matrix), in coordinates
  that turn with the part; no lathe marks, as the evidence is cold-worked sheet and hand-cut
  teeth; small per-part variation seeded from the part's name, stable for tests. No image files.
- **75 — Age as a setting:** new (the default) and used: slight darkening in recesses and wear on
  edges, as a working instrument would have. Not "as found" (owner, 2026-12-06, confirmed
  2026-12-10: `docs/ideas.md`, "Not wanted").
- **76 — The fragments' scans in place,** last so they are fitted to the final model and lit as
  it is.
- **77 — Batch-end checks and v1.3.**

### Batch 12 (v1.4) — Film

Video files are Mac only: the web version gets none unless asked (owner, 2026-12-10;
`docs/ideas.md`). The timeline and the guided tour run in both versions; the tour is here, not
in Explained, as it is built on step 78 (owner, 2026-12-10).

- **78 — A keyframed camera and date timeline** for videos.
- **79 — The guided tour:** on step 78's timeline, the camera moving to each of step 68's
  spotlit dials and the date run to show it working, also written as a movie (owner,
  2026-12-08).
- **80 — Batch-end checks and v1.4.**

### Batch 13 (v1.5) — The real sky

- **81 — True-sky overlay** (owner, 2026-12-10: wanted): ghost markers for where the Sun, Moon and
  planets really were, beside the machine's pointers, labelled modern. From `ModernSky`'s formulas
  (Standish's planets, good to under 0.3° over 3000 BC to AD 3000 [S1992]) plus the Sun's and
  Moon's main periodic terms [M1998 ch.25, ch.47], not VSOP87 or ELP: the machine's errors are
  whole degrees. On both versions.
  With it, the machine's error in numbers (owner, 2026-12-10): each body's signed difference,
  machine minus sky, in degrees ("Sun +0.6°, Moon −1.9°"), labeled modern, beside the markers
  and on the command line (`--readout` with the overlay's option); none outside 3000 BC–AD 3000,
  as with Re-anchor (`Anchoring`). Tested within the error bands the sky tests already use.
- **82 — Eclipse glyph times by the ZigZag Model.**
- **83 — Modern aids for the viewer's location;** needs 81 (visibility) and 82 (glyph hours).
- **84 — The uneven zodiac as a setting.**
- **85 — Which other reconstructions can be built** (recommended, owner OK'd, 2026-12-12): no
  code. For each published reconstruction the app lacks, whether its sources give enough to
  build it: the Freeth & Jones 2012 front [FJ2012], Voulgaris et al.'s 178 BC epoch and their
  draconic gearing, IJ2019's revised glyph scheme (`docs/ideas.md`), Wright's front. The owner
  picks which are built.
- **86 — The buildable ones as alternatives:** each under "Alternative reconstructions" with its
  source, as the others are; split when proposed if more than one is picked.
- **87 — Batch-end checks and v1.5.** Six steps before its checks, past the 3–5 rule: when the
  batch is written out it splits in two.

### Not scheduled

- Ray tracing from Lepine, as a Mac-only extra (owner, 2026-12-10: moved out of Real light, since
  WebGPU has none): bronze reflecting bronze, the stones' sparkle; it would honor the cutaway
  defined in step 19b.
- The education piece: writing, not the app.
- Switchable reconstructions: blocked by data.

## Finished steps

One line each; the feature page has the detail, the merge commit the record.

| Step | What it built |
|---|---|
| 0 | The project set up from the template: architecture, test script, research brief, asset sources |
| 1 | b1 turning with the date in a window; `--render`, `--readout`, the control channel; calendar dates ([main-drive-wheel.md](features/main-drive-wheel.md), [dates-and-time.md](features/dates-and-time.md)) |
| 2a | The back trains as exact fractions and the epoch check, FM1 at 13:21 UT ([back-gearing.md](features/back-gearing.md)) |
| 2b | The Moon's pin-and-slot, longitude and phase; every back dial read by name ([moon.md](features/moon.md)) |
| 3a | The back face's layout and its `--layout` drawing ([layout.md](features/layout.md)) |
| 3b | The front face's layout: rings, zodiac, b1 against it, pillars, Strap and plates ([layout.md](features/layout.md)) |
| 4a | The fixed back gears in 3D, meshing at every date; the plates shown or hidden ([back-gearing-3d.md](features/back-gearing-3d.md)) |
| 4b | The Moon's uneven train in 3D: k1 and k2 riding on e3 ([back-gearing-3d.md](features/back-gearing-3d.md)) |
| 5a | Eclipse glyphs by the Eclipse Year Model, checked against F2014 and NASA's canon ([eclipse-glyphs.md](features/eclipse-glyphs.md)) |
| 5b | The back dials in 3D: the spirals' slot, the small dials, the five pointers ([back-dials-3d.md](features/back-dials-3d.md)) |
| 5c | The glyphs engraved in Greek letters; the spiral pointers' manual reset, the first reconstruction option ([pointer-reset.md](features/pointer-reset.md)) |
| 6a | The mean and true Sun, the calendar ring's leap step, the Moon phase setting; checked against JPL ([sun-and-calendar.md](features/sun-and-calendar.md)) |
| 6b | The front dial in 3D: zodiac, calendar ring and holes, Sun and Moon pointers, phase sphere ([front-dial.md](features/front-dial.md)) |
| 6c | Budiselic et al.'s 354-day lunar ring as a switch ([lunar-ring.md](features/lunar-ring.md)) |
| 7a | The five planets and the Dragon Hand as numbers; checked against JPL ([planets.md](features/planets.md)) |
| 7b | The planet rings, stones, Dragon Hand and eclipse-limit triangles in 3D ([planets.md](features/planets.md)) |
| 7c | The gearing from b1 to the Strap in 3D: Mercury, Venus, the Dragon Hand, b0 and q1 ([front-gearing.md](features/front-gearing.md)) |
| 7d | The Circular Plate, the true Sun's gearing and the nested output tubes ([circular-plate.md](features/circular-plate.md)) |
| 7e | Mars's, Jupiter's and Saturn's gearing in 3D ([circular-plate.md](features/circular-plate.md)) |
| 8a | The control bar: date field, stepping, Now, running at a speed ([window-and-commands.md](features/window-and-commands.md)) |
| 8b | The Settings panel with every reconstruction option ([window-and-commands.md](features/window-and-commands.md)) |
| 8c | The crank a1, its knob on the control bar, the Side view ([crank.md](features/crank.md)) |
| 8d | Re-anchor, from the new `ModernSky` module; checked against JPL for AD 1950–2004 ([re-anchor.md](features/re-anchor.md)) |
| 8e | Every part held: ring discs, posts, brackets and rivets, in the hypothetical color ([front-dial.md](features/front-dial.md)) |
| 9a | Video from the command line, File → Export Video and the `video` command ([video.md](features/video.md)) |
| 9b | Batch-end checks for Part 1; dates refused after AD 999,999; tagged `v0.1` |
| 10 | Cleanup: re-anchored glyph dates worked out in `EclipseGlyphs`; no change on screen |
| 11 | The evidence view: every part classed and tinted; hypothetical parts hidden on request ([evidence-view.md](features/evidence-view.md)) |
| 12 | Settings remembered between launches; Restore Defaults ([window-and-commands.md](features/window-and-commands.md)) |
| 13 | The release pipeline: icon, About, signing, notarizing, a draft GitHub release ([releases.md](features/releases.md)) |
| 14 | Batch-end checks; the README for strangers; `CHANGELOG.md`; `v0.2` released |
| 15 | The connection audit: what drives and holds every part, `--connections` ([connections.md](features/connections.md)) |
| 16a | The phase device held and meshed; the lunar-day pointer's hub on its tube ([front-gearing.md](features/front-gearing.md)) |
| 16b | The fixings on b1's spokes: Venus's bracket, Mercury's pipe, b1's disk and rivets ([front-gearing.md](features/front-gearing.md)) |
| 17 | One train at a time, in the window and on the command line ([one-train.md](features/one-train.md)) |
| 18 | One train drawn flat by `--layout --train` ([layout.md](features/layout.md)) |
| 19a | The exploded view ([exploded-view.md](features/exploded-view.md)) |
| 19b | The cutaway view ([cutaway-view.md](features/cutaway-view.md)) |
| 20a | The papers' names for every part ([connections.md](features/connections.md)) |
| 20b | Gear labels round each gear's rim ([labels.md](features/labels.md)) |
| 20c | Labels on plates and brackets ([labels.md](features/labels.md)) |
| Pan | Shift-drag or right-drag pans the view ([window-and-commands.md](features/window-and-commands.md)) |
| 21 | Batch-end checks; the control socket out of `/tmp`; `v0.3` released |
| 21b | The planet rings checked against JPL away from the calibration date ([planets.md](features/planets.md)) |
| 22 | The frame: the Main Plate, b1's brackets and spacers, the arbors' bearings ([frame.md](features/frame.md)) |
| Cleanup | `/simplify` over all of `Sources/`, outputs checked byte-identical |
| 23a | The wooden case holding the plates ([case.md](features/case.md)) |
| 23b | The Back Cover and the 2021 Front Cover ([case.md](features/case.md)) |
| 24 | Batch-end checks; the case's bottom fixed; `v0.4` released |
| 25a | The back dials' inscriptions: month names, years, Games, Exeligmos hours ([back-dials-3d.md](features/back-dials-3d.md)) |
| 25b | The Back Plate Inscription ([back-plate-inscription.md](features/back-plate-inscription.md)) |
| 25c | The Back Cover Inscription ([back-cover-inscription.md](features/back-cover-inscription.md)) |
| 26a | The Parapegma and the zodiac's index letters ([parapegma.md](features/parapegma.md)) |
| 26b | The Front Cover Inscription ([front-cover-inscription.md](features/front-cover-inscription.md)) |
| 26c | The display rings' markings and the Earth's dome ([ring-markings.md](features/ring-markings.md)) |
| 27a | The back inscriptions placed from the papers' figures ([back-plate-inscription.md](features/back-plate-inscription.md)) |
| 27b | The front inscriptions placed from the papers' figures ([parapegma.md](features/parapegma.md), [front-cover-inscription.md](features/front-cover-inscription.md)) |
| 27c | Every engraved letter in the Aegean font; the hooked alpha, the 6 and the thetas ([lettering.md](features/lettering.md)) |
| 27d | The Back Plate Inscription's ordinary lines as IJ2019 reads them ([back-plate-inscription.md](features/back-plate-inscription.md)) |
| 27e | The evidence view for the inscriptions: restored letters in blue ([evidence-view.md](features/evidence-view.md)) |
| 27f | The evidence view for the dials' markings: the letters, strokes and holes that survive told apart from the reconstructed rest ([evidence-view.md](features/evidence-view.md)) |
| 27g | The Back Plate Inscription re-set: each block at the line spacing of Iversen's drawing, line 0 in its room, bars just over their letters, line 29 without `·ΛΞ` ([back-plate-inscription.md](features/back-plate-inscription.md)) |
| 27h | Greek or English lettering: the dials' words in English as the edition translates them, a setting ([english-lettering.md](features/english-lettering.md)) |
| 27i | The Back Plate Inscription in English: IJ2019's translation line by line, restored letters blue with the tint, index rows Greek ([back-plate-inscription.md](features/back-plate-inscription.md)) |
| 27j | The Back Cover, Front Cover and Parapegma in English: IAM2016's translation line by line in its own CC BY-NC file, untranslated lines and index letters Greek, three misprints corrected, the Parapegma's names by meaning ([english-lettering.md](features/english-lettering.md)) |
| 27k | Batch-end checks; cell 226's month as the edition breaks it; `v0.5` released |
| 28 | q1 and b0 at q1's measured 5.3 mm; open planet rings on arms; the Moon's central disc; the dome over q1 and the Front Cover 2 mm out ([front-dial.md](features/front-dial.md)) |
| 29 | Front markings: the zodiac scale the right way out (strokes from the cutout, index letters outside them, names beyond); no editorial bars on the Front Cover; Parapegma col. ii x+8's blank ([parapegma.md](features/parapegma.md), [front-dial.md](features/front-dial.md), [front-cover-inscription.md](features/front-cover-inscription.md)) |
| 30 | The open numbers settled, no code: the central arbor 2.1 mm in radius; the Moon cylinder at Wright's 60 mm; the moulding standing 38.3 mm; the 2021 layers partly known; and, on Fragment A's CT, axes e, c, d and f found on the wrong side or off, for step 31 ([research.md](research.md#dimensions-and-rendering-references)) |
| 31 | The back axes where Fragment A's CT has them: e right of b seen from the front, c at 193°, d beyond it, f following e, each within 3 mm of its place on the CT and held there by a test; f1 at the 2006 table's 13.6 / 14.6 mm; f's bearing kept in the back plate ([layout.md](features/layout.md), [frame.md](features/frame.md)) |
| 32 | Shafts and tubes at their sizes: one central arbor 4.2 mm across from b3 to the Moon pointer, b1 and b2 turning on the fixed tube round it; every tube and Mercury's pipe hollow, the inner four with 0.35 mm walls to pass Venus's idler; holes in the gears on the central axis; Spoke B's and C's holes 6.6 and 4.3 mm across with arbors to fit ([front-gearing.md](features/front-gearing.md), [main-drive-wheel.md](features/main-drive-wheel.md), [frame.md](features/frame.md)) |
| 33 | The back layers at the fragment's depths: each back gear at its own depth from Fragment A's CT, fitted to the published thicknesses, faces 0.02 mm apart, gears that are apart in plan sharing depth; the Main Plate 5.4 mm and the back plate 16.9 mm behind b1's middle (22.95 before; 16.2 ± 0.4 on the CT), the case 6 mm shallower; e3 and e4 one piece, k2 held by a bridge on a lug on e4's rim; b1's spacers in one ring and its brackets where the CT has them ([back-gearing-3d.md](features/back-gearing-3d.md), [frame.md](features/frame.md)) |
| 34 | The back gears as found: every gear but b1 a solid disc (the four chosen spokes of step 4a gone), e3 checked whole on Fragment A's CT; e4 a ring with its inner edge from the CT, 41.4 mm from e, about 8 mm of rim; f1 at Table S8's size with its two radii swapped (tips 13.6 mm, roots 12.9, pitch 13.2), arbor f 0.9 mm nearer e ([back-gearing-3d.md](features/back-gearing-3d.md), [layout.md](features/layout.md)) |
| 35 | The spiral pointers' cap and bracket [ASCE2014 §2.1, Figs. 4–5]: each spiral pointer's shaft ends in a 3.3 mm square tip carrying a stepped head cap, its disc cut to two flats with the four cavities found on the CT; a two-sided bracket round the cap, the bar sliding through its upper holes and a 1.5 mm square pin through its lower ones and the disc; the bar's tip turned down to the plate with the arrow pin above the guiding pin. Sizes not dimensioned in the paper measured on its section drawing. The bars stand 5.6 mm behind the plate, the Back Cover 9.1 mm (5.4 before), following the brackets' tops; all three small pointers' hubs 5.4 mm across [FJ2012 §2.8] ([back-dials-3d.md](features/back-dials-3d.md), [case.md](features/case.md)) |
| 36 | b1 and Fragment D in finer detail: Spoke D's block tapered 5.5 to 5.0 mm with its 1.4 mm hole [F2021-SI Fig. S12d]; every pillar's end pierced 1 mm with its retaining pin [F2021-SI §5.2; FJ2012 §2.7]; Fragment D's arbor square in the disk and r1 and round beyond, 3.6 and 5.2 mm as measured on Fig. S14, with its cross pin and domed tip ending in a new hole in the Strap [F2021-SI §5.4, §6.2.8]; three rivets joining Venus's disk to r1 [FJ2012 §3.6.2]; "ME" on the D-plate's face against the Strap [F2021-SI §5.5.1]; Spoke C's 18.1 mm bearing ring where it stands out past the spoke [FJ2012 §2.6] ([front-gearing.md](features/front-gearing.md), [main-drive-wheel.md](features/main-drive-wheel.md)) |
| 37 | Back markings corrected: Saros cells 214 and 219 keep their Σ and Η with no index line, F2014's stand-ins "3" and "4" no longer engraved [F2014-SI p.5]; the Saros dial's four fiducial marks inside its innermost turn, the one at 3 o'clock surviving and three presumed [J2020 §2; IAM2016 pp.188–189; IJ2019 Fig. 1]; a test holding the Back Plate Inscription's clearance band to its bars as drawn. The Saros scale's last strip kept, after measuring Iversen's drawing ([back-dials-3d.md](features/back-dials-3d.md), [eclipse-glyphs.md](features/eclipse-glyphs.md), [back-plate-inscription.md](features/back-plate-inscription.md)) |
| 38 | The gearing between b1 and the Strap as the 2021 text has it: r1 over Spoke D and Mercury's 20 over Spoke B [F2021-SI Fig. S21a, Fig. S22 caption], Mercury's 89, 40 and 20 at module 0.51; the nine tubes spaced evenly to 8.8 mm with 0.5 mm walls; Venus's disk on r1 and the D-plate on the Strap, a hair apart [F2021-SI §5.4]; the D-plate round about r1 and narrowing to the idler's lobe [F2021-SI Fig. S14]; the mean Sun's bar forked astride Spoke D's block and pinned through its hole [F2021-SI §6.2.6; F2021 Fig. 5a]; Mercury's two arbors through the Strap [F2021-SI §6.2.8] ([front-gearing.md](features/front-gearing.md), [circular-plate.md](features/circular-plate.md)) |
| 38a | Show or hide single parts, a debugging aid: `parts only\|hide\|all` over the control channel and `--parts` for `--render`, by the names `Connections` gives every drawn part; not in the window's panels, not kept between launches ([single-parts.md](features/single-parts.md)). The D-plate drawn alone: its outline, both holes and its letters seen. |
| 39 | The superior planets' gears at their full size: the layers behind the Circular Plate in the 2021 model's order as Supplementary Video S1 shows it (each pin gear on a hub, nearer the plate than its slot gear; Saturn's pair turned round), Jupiter's pin gear on Spoke B, modules 0.46 to 0.50 where Mars's train had 0.38 and Jupiter's slot and output gears 0.40 ([circular-plate.md](features/circular-plate.md)) |
| 40 | The Moon phase cylinder as Fragment C has it: a drum 60 mm across with a 6.3 mm rim on the central arbor's squared end, the phase sphere in its edge hole 25.2 mm out, the Moon pointer on its rim, q1 and the sphere's arbor between two cheeks inside, the lost spacer on its back; Mercury's ring widened to meet it; the Earth's dome a half sphere on a collar; the Front Cover's moulding 38.3 mm high and moulded as [F2021-SI Fig. S5c] draws it ([moon-cylinder.md](features/moon-cylinder.md), [case.md](features/case.md)). |
| 41 | The Moon phase cylinder's two arrangements: by default the 2021 pictures' look, a rod 3.7 mm across from under the dome to the phase sphere on the drum's face, q1 and b0 3.85 mm higher to drive it; as a setting under Alternative reconstructions (`--moon-cylinder wright`), step 40's cylinder as Wright found it in Fragment C; the same 60 mm drum in both, the rod classed hypothetical ([moon-cylinder.md](features/moon-cylinder.md)) |
| 42 | The front pointers and stones at Fig. 7's sizes: the Moon pointer and the Dragon Hand 68.7 mm out, on the zodiac's degree strokes [FJ2012 §2.8]; the planets' stones 3.6 mm and the opposition stones 1.7 mm; the golden sphere 5 mm in a ring of 16 rays, a part of its own; the Sun's pointer from 35 mm; the Dragon Hand on a disc 36 mm across under the Moon phase cylinder; four arms to a ring ([front-dial.md](features/front-dial.md), [planets.md](features/planets.md)) |
| 43 | Carman & Di Cocco's moon-phase gears drawn: an input gear on the mean Sun's tube, a pin gear and a slot gear on a stepped stud in the Moon phase cylinder, q1 turned round to face the sphere, in both of the cylinder's arrangements; the Moon's train and the connections run through them ([moon.md](features/moon.md), [moon-cylinder.md](features/moon-cylinder.md)) |
| 44 | The case in the exploded view: the walls stay as a sleeve and the plates slide out with the wood that holds them (battens, ledge, rails), the Back Cover's bolts sliding back first; packed gears come apart in the 2008 diagram's rows; an arbor's free end keeps its length and Spoke D's block holds no layers together; every turning part but the crank checked against the case's wood; the two spiral pointers meeting at the slots' end left as a known limit ([exploded-view.md](features/exploded-view.md), [case.md](features/case.md)) |
| 45 | Evidence tags corrected: the crank axle reconstructed (only a1's socket is left [FJ2012 §1.4.1; P1974 p.27]); the fixed tube [FJ2012 §3.5; F2021-SI §6.2.6], the central arbor [W2006 p.328] and k1's pin [FJ2012 Fig. 9] surviving; arbor p and the Callippic dial's arbor hypothetical, and pale; the Parapegma Plates' rivets named apart, only the lower plate's surviving [IAM2016 §3.9]. In the plain look the fixed tube is bronze ([evidence-view.md](features/evidence-view.md)) |
| 46 | Fittings redrawn from Price 1974 and Wright 2005, each measured first on Fragment A's CT: a1 a block 7.0 mm thick with its toothed band 2.1 mm proud [P1974 p.27] and a rectangular socket 6.0 by 9.0 mm (CT), the crank axle 10.8 mm across with its end in the socket; b1's hub 15.5 mm in radius with one large rivet a spoke (CT); the fixed tube 8.7 mm across, squared to 6.0 mm from just behind b1's middle [W2005c p.2; FJ2012 §3; CT], the fixed 51 and 49 on square holes; k2's slot open through its rim, the lost closing piece with its tooth a part of its own, and k1 and k2 on one stepped stud [W2005b p.61] 5.4 and 2.6 mm across (CT); k2's bridge 7 mm wide and 1.0 mm thick (CT); the back arbors e, f, l and m as the CT has them, o at 4 mm [P1974 p.36], the rest 3.3 mm but the two hypothetical ones, still 2.0; the superior planets' studs ending in a pin across [F2021 Fig. 6b] |
| 47 | The surviving fittings with measured sizes: the pillar pins at FJ2012's 1.0 mm, resting on their plates [FJ2012 §4.2]; the small back pointers' 1.0 mm tagged [FJ2012 §2.8]; the block beside k1 on e3's back with its peg, and e4's inner edge at the CT's 40.65 mm, k2 a hair behind it (CT); the bridge over d1, its supports where the CT has them at Price's 11.8 by 32.5 mm [P1974 p.30], its lost top reconstructed. Not drawn, each a known limit: a1 at the CT's 12.0 mm (a loose, tilted part), the CT's lug over k2, the washers, the bridges under the back spirals, the spacer under e3, the blocks under f, g and h, the wedges, b1's h-clips and the square holes (recommended, owner OK'd, 2026-12-12) |
| 48 | The crank's knob: a turned, fluted knob 40 mm across on a neck, pinned to the axle, in a pale wood by default and bronze as a setting (`knob wood|bronze`), designed by the owner as no paper describes one; the published designs and the notes on friction and lubrication collected in research.md (owner, 2026-12-12) |
| 49 | The parts audit: 255 parts read against the reference set, kind by kind ([testing.md](testing.md#the-parts-audit)); sources found for numbers tagged by a render (the zodiac's zero [IAM2016 §3.2, §3.9], the front module [F2021-SI p.37], the plates' 2.0 mm [P1974 p.20]); sizes following a render tagged chosen; the Moon phase cylinder compared with Carman & Di Cocco's CT sizes, twelve chosen for step 50; the case's walls at Price's 6.0 mm and the Main Plate's single CT sheet decided; the chosen numbers sorted; accuracy rescored (recommended, owner OK'd, 2026-12-12) |
| 50 | Sizes from the papers: the front pins 1 mm and the slots their minimum length plus 0.2 mm, the Circular Plate's hole 40 mm [FJ2012 §4.2]; b1's disk 1.1 mm (CT); the walls 6.0 mm [P1974 p.15] and the battens against the Main Plate's edges [W2006 p.324]; the Metonic months 1.2 mm [FJ2012 §1] and Fragment F's lines 2.0 mm [IAM2016 §4.4]; twelve of the Moon phase cylinder's sizes from Carman & Di Cocco's CT times 0.9 [CDC2016 §1]; k2's slot 1.64 mm; the sizes measured on the drawn parts (`PublishedSizesTests`) |
| 51 | The CT checks, no part moved: step 49's list read on Fragment A's CT and published slices ("The CT checks" in research.md); what agrees tested as data (`FragmentACTReadingsTests`); six redraws split off as step 52, the Main Plate's lower end to batch 7 (drawn in a light step, 2026-12-12), six readings that differ from a higher-ranked paper kept by the ranking; the Games dial not in the scan |
| 52 | The CT redraws: Spokes B and D at Price's 17.3 mm; the short pillars at their places on Fragment A's CT, the Strap kept 25.3 mm; b1's brackets with their feet, rivets, uprights and 1.4 mm lips; the spacer under d2 round its own center, open 141°; Fragment D's arbor 4.6 mm round and rivets 11.9 mm out; the spiral pointers' guiding pin 0.75 × 2.2 mm (`CTRedrawsTests`; [frame.md](features/frame.md), [front-gearing.md](features/front-gearing.md), [main-drive-wheel.md](features/main-drive-wheel.md), [back-dials-3d.md](features/back-dials-3d.md)) |

## Batch-end checks

One line per batch: what came back and where it went. The detail is in each batch-end merge.

- **Batch 5 (step 27k, 2026-12-10):** code review of the code since v0.4, 7 points: 5 fixed (the
  month in Metonic cell 226 now has the edition's line breaks, with a test; one engraving width;
  no ligatures; two stale comments), 1 parked (the bar's proportions, `docs/ideas.md`), 1 half
  taken (licence notes on two tests; IJ2019's text stays in place, "Not taken"). Docs read: an
  outside review's 12 points applied, then 4 readers' 19 points: 17 corrected, 1 the shared
  template's wording (under "Workflow changes to upstream" in `state.md`), 1 not taken
  (`connections.md`'s sample without its two header lines); session history removed from 20 pages.
  The check of the corrections found 7 more: 4 fixed, 1 already right, 2 not changed (a prompt in
  `releases.md` not checked against Apple's tool; the v0.5 file name, right since the release). A
  last check of the lead's own later edits found 8: 7 fixed (four lines on the dome, whose height
  and clearance were the 354 ring's, now measured for both; a changelog "Fixes" line for things
  never shipped; a stale tweak; this line), 1 not wrong (`state.md` was 252 lines before the trim). `state.md` 252 → 205 lines: the
  finished batch's steps, already on their feature pages and in the table, cut.
- **Batch 4 (step 24, 2026-12-9):** code review 6 points and one suspicion: 2 fixed, 3 to
  `docs/bugs.md` (now step 44), 2 not taken. Docs read: 48 points, 45 corrected, then 13 more
  from the check of the corrections. Before the checks, the owner found the case 14.5 mm too high
  at the bottom (fixed, `CaseShapeTests`).
- **Batch 3 (step 21, 2026-12-8):** outside review by another AI model, 11 points: 6 fixed with
  tests, 3 decided by the owner (the lunar ring named by the civil calendar; the eccentre stays on
  b1; the planets' sky test became step 21b), 2 parked. Docs read: 30 points, 29 corrected, then 4
  more.
- **Batch 2 (step 14, 2026-12-8):** code review 7 points: 5 fixed with tests, 1 half fixed, 1 to
  `docs/bugs.md` (fixed in step 21). Docs read: 28 points, 26 corrected, then 5 more.
- **Part 1 (step 9b, 2026-12-7):** code review 6 points: 4 fixed with tests, 2 built in step 10.
  Docs read: 24 points, 20 corrected. Part 1's "done when" list audited, every condition held by a
  test or a run.
