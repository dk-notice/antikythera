# The connection audit

## What it does

Lists every part the scene draws with what drives it and what holds it, so nothing in the model
floats or turns by itself. `--connections` prints it:

```
Part                                    Class                 Driven by                           Held by
b1                                      survives, Fragment A  meshes with a1                      fixed tube, held only by a hypothetical part
b2                                      survives, Fragment A  turns with b1                       fixed tube, held only by a hypothetical part
o1                                      survives, Fragment B  meshes with n3                      arbor o
e4                                      survives, Fragment A  turns with e3                       e3
k2                                      survives, Fragment A  pin and slot: k1 pin                arbor k2
b3                                      survives, Fragment A  meshes with e1                      central arbor
k2 bridge                               survives              turns with k2 bridge lug            k2 bridge lug
central arbor                           reconstructed         turns with b3                       fixed tube, held only by a hypothetical part
Main Plate                              survives              fixed                               Main Plate batten
case                                    survives              fixed                               itself
Mercury follower                        hypothetical          pin and slot: Mercury pin           Mercury output tube
q1                                      survives, Fragment C  meshes with b0                      Moon phase sphere rod, held only by a hypothetical part
…

Known gaps: none
```

With `--calendar-ring 354`, "Known gaps: none" becomes a list with one line, a gap the owner
decided to leave:

```
  not planned: its train from b1 [BTDR2020 part 2] (left undrawn, owner, 2026-12-07): lunar-day pointer
```

Each part either has a driver and a holder that are drawn beside it, or it lists a gap naming the
step planned to add what's missing, or, "not planned", the owner's dated decision to leave it
undrawn. A test holds this, so a new part can't arrive floating and the list of gaps can only
shrink.

## How to use it

```
.build/release/Antikythera --connections
.build/release/Antikythera --connections --dragon-hand off --calendar-ring 354 --moon-phase carman-di-cocco
```

It takes only the options that change what is drawn or how it is joined: `--moon-phase` (with
`--sun-distance`), `--calendar-ring`, `--dragon-hand` and `--moon-cylinder`. Any other option is refused. Every plate
is counted as shown. The last line lists the parts the model has but doesn't draw with those
options (the lunar-day pointer by default).

## How it works

- **Every drawn part has a name, the papers' own where they give one** (step 20a), so an expert
  can tell which piece is which:
  - Gears behind b1 by their 2021 labels [F2021-SI Table S8] (`b1`, `e3`), the lost ones by their
    2006 and 2008 labels [F2006; F2008-SI] (`m3`, `n1`). The Callippic gear is `Callippic 60`:
    F2008-SI calls it "q1", which is also a real gear ([research.md](../research.md#pitfalls-for-the-code)).
  - Gears in front of b1 by system and teeth, as F2021-SI writes "72 for Mercury" (`Mercury 72`,
    `Nodes 62`, `true Sun 56`); the fixed ones `fixed gear 51`, `fixed gear 49`, `fixed gear 56`;
    the shared ones `gear 52` and `gear 64`; the output gears `Nodes output gear 48`,
    `Mars output gear 80` [F2021-SI pp.49–51]. Only r1, q1 and b0 have letter labels.
  - The spindles behind b1 are `arbor e`, 2021's word for the part [F2021]; the papers write
    "axis e" for its place and F2006 "shaft e".
  - The rest by the papers' names: `Strap`, `Circular Plate`, `Sub-Plate`, `D-plate`, `pierced
    block`, `raised flat area`, `central arbor`, `Mercury output tube`, `true Sun ring`, `little
    golden sphere`, `Sun's rays` (the "ray" of [F2021 p.2]), `Date ring`, `Egyptian calendar ring`, `Moon phase sphere`, `Metonic pointer
    head cap`, `Metonic pointer bracket` [F2021; F2021-SI; ASCE2014; IAM2016]. Step 36's small parts are named for what they hold: `long pillar pin`, `short pillar pin`, `r1 arbor pin`, `Venus disk rivet`, `D-plate letters`, `Spoke C bearing ring`; step 38's `mean Sun bar pin` likewise. Two pieces are named apart only so the exploded view can move them with what they belong to (step 44): `mean Sun bar fork`, the bar's end astride Spoke D's block, and `Back Plate ledge`, the strip of the case the back plate sits against. Parts this project added, which no paper names,
    have plain names: `Sub-Plate bar`, `true Sun pin arm`. `k2 bridge` and `k2 bridge lug` follow
    FJ2012's words for them [FJ2012 §2.4.3].
  - Capitals as most of the papers write them: the machine's named plates and scales are proper
    names (`Back Plate`, `Dial Plate`, `Parapegma Plate`, `Zodiac Scale`, `Egyptian Calendar
    Scale`, `Callippic Scale`), and so are the systems (`Mercury`, `Nodes`, `true Sun`); generic
    parts stay lowercase (`arbor e`, `Mercury output tube`, `back dial scales`). The papers
    aren't fully consistent: IAM2016 writes "Back Plate" 178 times and "back plate" 9.
  Identical parts in one role share a name: the four long pillars are all `long pillar`. The App tags each
  `ScenePart` with its name; the part's evidence class comes from the same entry, so the App
  decides no class of its own.
- **A surviving gear's fragment** comes from `Evidence.fragment(ofGear:)`: 27 in Fragment A, o1
  in B, q1 in C, r1 in D [F2021 p.1; F2008-SI Fig. 13; F2006-SN Notes 3; F2021-SI Fig. S13].
- **Mechanism's `Connections` holds the table.** One entry per name: its class, its drive and its
  holder. A drive is one of: fixed; by hand (the crank knob, the Egyptian calendar ring); meshes with a
  gear; turns with a part it is fixed to; or a pin in its slot (k2, the followers, the superior
  planets' slot gears). As far as the data allows, the table is worked out, not typed in. Back
  gears come from `BackGearing`'s arbors and `BackLayout.meshes`. Front gears come from
  `FrontGearing.meshes`, `FrontGearLayout.arbor(of:)` and each superior planet's train. Arbors,
  shafts and tubes come from their layouts.
- **Some entries depend on the options.** With the Dragon Hand fitted, Mercury's tube and the
  lunar-day pointer's hub turn on the nodes' tube; without it, on the mean Sun's. Under
  Carman & Di Cocco's phase gearing q1 meshes with their slot gear, not b0, and their three
  gears, pin and stud are listed, with the bridge under `--moon-cylinder wright`. The rod
  itself is "Moon phase sphere rod" by default and "Moon phase sphere arbor", of another class,
  with `--moon-cylinder wright`.
- **The chains.** Follow the drives from a back pointer and you reach the crank knob: the
  Saros pointer turns with its bracket, the bracket's pin, the head cap, its arbor, arbor g, g1, which meshes with f2 … b2, which turns
  with b1, which meshes with a1, which turns with the axle, which turns with the knob, turned
  by hand. The front trains are epicyclic: b1 carries each gear round the fixed gear it meshes with,
  so a gear's motion comes from two places, its drive (the Mercury ring's chain ends at fixed gear
  51) and what carries it, which is its holders (Mercury 72 is held by Mercury's pipe, on Mercury's
  arbor, held by b1).
  One train at a time follows both ([one-train.md](one-train.md)).
- **Held only by a hypothetical part.** A part that survives or is reconstructed, held by a
  hypothetical one, is marked so. Hiding the hypothetical parts (`--hypothetical hidden`) leaves it
  held by nothing drawn, which is allowed: b1, b2 and the central arbor (the fixed tube), and
  q1 and the Moon phase sphere (the rod across the Moon phase cylinder's front).
- **b1 and b2 turn on the fixed tube** [F2021-SI §6.2.6]; b3 is held by the central arbor, which
  turns with b3 and is held by the fixed tube.
- `--connections` builds the scene at the epoch with every plate shown to learn which parts are
  drawn. Which parts are drawn doesn't change with the date.

## Files

- `Sources/Mechanism/Connections.swift`: the table, the gaps, the names shared with the App.
- `Sources/AntikytheraApp/ScenePart.swift`: a draw item with its name and class.
- `Sources/AntikytheraApp/ConnectionAudit.swift`: the `--connections` text.
- `Tests/AppTests/ConnectionAuditTests.swift`.

## How it was checked

`ConnectionAuditTests`, with every set of options that changes what is drawn
(`ConnectionAuditTests.optionSets`): the defaults, the cylinder's arbor behind the disc, without
the Dragon Hand, with the 354 ring, and with Carman & Di Cocco's phase gearing in both of the
cylinder's arrangements. The scene tests draw each at the epoch and
at 101 BC March 1; the chain tests read only the table; the hiding test draws the epoch; the
printout test runs `--dragon-hand off`, and `--calendar-ring 354` for the unplanned gap:

- `everyDrawnPartHasAnEntry` and `everyEntryIsDrawnWithSomeOptions`: the table and the scene agree
  both ways, and no name is listed twice.
- `everyDrawnPartIsDrivenAndHeldOrAKnownGap`: each driver and holder is drawn in the same scene,
  and a missing one has a gap naming a later step or the owner's dated decision; only the case
  has no holder and no gap.
- `everyChainOfDrivesEndsAtTheCrankOrSomethingFixed`: drives never loop; a chain ends at something
  fixed, at the crank's knob or the calendar ring (by hand), or at a known gap; b1's chain ends at
  the knob.
- `everyChainOfHoldersEndsAtTheCase`: holders never loop and end at the wooden case
  ([case.md](case.md)), the one part that holds itself (step 23a).
- `hidingHypotheticalPartsLeavesOnlyMarkedPartsUnheld`: with the hypothetical parts hidden, every
  part that loses its holder is one the printout marks.
- `spokeFixingsHoldWhatThe2021ModelSays`: Venus's arbor held by its bracket, on Spoke C's flat, on
  b1; Mercury's arbor turning with b1, 72 and 89 on the pipe, 89 turning with it; the spoke rivets
  on the central disk; no gap left for step 16. Mercury's arbor made to turn with its 72 failed it
  (one-off, step 16b).
- `EvidenceTests/eachSurvivingGearIsInItsFragment`: 27 surviving gears in Fragment A, o1, q1
  and r1 in B, C and D, a lost gear in none.
- `printsEveryDrawnPartAndItsGaps`: a row for each drawn part, the parts not drawn listed, the
  marks and gaps printed, the unplanned gap last; other options refused.

The tests were shown to catch three planted faults: a part drawn under a name the table lacks,
the Dragon Hand's holder removed with no gap, and the mean Sun's bar made to turn with its own
tube (a loop) (one-off, step 15). After step 32, `--connections` was read: b1 and b2 on the fixed
tube, b3 on the central arbor, no "arbor b" (one-off, step 32). `--connections` was run with the defaults and with every
alternative, and its gaps read against the plan's list for step 16 (one-off, step 15). Every
reference image stayed the same, and so did every evidence class (`EvidenceViewTests`).

## Not checked

- Whether a part actually touches what holds it. The audit checks names, not places: "held by
  arbor e" says nothing about where arbor e is. Places are the layout tests' business
  (`BackLayoutTests`, `FrontGearLayoutTests`, `CircularPlateLayoutTests`, `FrontDialStackTests`).
- Whether two gears said to mesh actually mesh. Meshing is `BackGearMeshTests`',
  `FrontGearMeshTests`', `CrankMeshTests`' and `PhaseDeviceTests`' business.

## Known limits

- Holes are not part of the audit. The Main Plate and the back plate have holes for the arbors
  ([frame.md](frame.md)), and the case has the crank's hole in its right wall and the slots for the
  Back Cover's bolts ([case.md](case.md)); the Strap and the D-plate have holes for r1's arbor, the Strap for Mercury's two arbors and the D-plate for the idler 26's, and the pillars' ends and Spoke D's block are pierced ([front-gearing.md](front-gearing.md)); none are drawn for studs, tenons, rivets or the catches' thumb buttons.
- A part drawn under a name missing from the table shows as hypothetical (pale in the evidence
  tint, hidden by `--hypothetical hidden`) until it is added; `ConnectionAuditTests` fails
  meanwhile.
- A gap can note a fixing that is incomplete though its holder is drawn; none does since step 16b,
  which drew Venus's bracket and Mercury's fixed arbor.

## Decisions

- The papers' names (owner, 2026-12-08, step 20a), so an expert recognizes each piece: the
  spindles behind b1 are arbors ("arbor e", 2021's word for the part), front gears go by system
  and teeth, and where sources disagree 2021's name is used, since the model is 2021's (FJ2012's
  "Date Plate" is the Strap, "Superior Planet Plate" the Circular Plate). Parts this project
  added keep plain descriptive names. Capitals follow the papers' majority: named plates and scales
  and the systems capitalized, generic parts lowercase (owner, 2026-12-08).
- One driver per part. An epicyclic gear's carrier is found through its holders rather than as
  a second driver, so the table stays one link per part (step 15).
- The driver links are the chains one train at a time follows ([one-train.md](one-train.md)), so the chains are never typed in a second
  time and can't disagree with the audit (owner, 2026-12-08, with the step 15 proposal).
- The test runs both ways: a part drawn with no entry fails, and so does an entry never drawn.
  So the table can't go stale (step 15).
- The table lives in Mechanism, with each part's evidence class, and the App only tags parts with
  names: Mechanism is the source of truth for what turns and how (step 15).
- A gap may be "not planned" instead of naming a step, but only by an owner's decision written in
  the gap with its date: the lunar-day pointer's train (owner, 2026-12-08, keeping the decision of
  2026-12-07 not to draw it).
- Hiding the hypothetical parts may leave a part unheld; the printout marks it, and the test
  checks that every such part is marked (step 15, from the plan).
