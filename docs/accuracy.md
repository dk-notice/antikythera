# How accurate the model is

Four scores out of 100, one for each part of "is this model right?". They are estimates, made by
reading the project's docs, tests and research notes, not measurements: each says what it rests
on. They were rescored at step 49 (the parts audit) and are rescored at step 52 (measure 2)
and at every batch's end checks (`docs/howto.md`, "Project-specific checks"), with a row added
to the history at the end.

**When to stop raising a score:** when the next item would take a session and raise its measure
by less than a point, or what is left has no evidence to go on. For measure 2, the aim is no
blatant errors: 1 to 3 mm from a source is not a big deal and under 1 mm is splitting hairs
(owner, 2026-12-12); the exact tolerances are to be agreed before batch 7. The "Stop at" levels below are
where that is expected to happen, rough guesses to be revised as later steps give more to go
on.

## The scores

| Measure | Score | To raise it a lot | Where to stop |
|---|---|---|---|
| 1. Motion | 95 | Nothing published left to compare | Reached |
| 2. Parts | 76 | Batch 7 (Fidelity II) | About 85–90 |
| 3. Guesses | 41 | Batch 7 | About 70–75 |
| 4. Coverage | 50 | Steps 82 and 84, then steps 85 and 86 | About 75 |

### 1. Motion: what the dials read

**100 means** every pointer and dial, at every date, exactly where the 2021 reconstruction's
gearing puts it.

**On:** every train is an exact fraction of the published tooth counts, and every angle is
computed from the date through it, so nothing drifts ([how-it-works.md](how-it-works.md)). The
back dials are checked at the epoch against F2014, the eclipse glyphs against F2014 and NASA's
canon, the Sun, Moon and planets against JPL's sky, the last with two-sided tolerances that fail
if the model is too accurate as well as too far off ([testing.md](testing.md)).

**Short of 100:** the planets' starting phases are not published as numbers; they are set from
JPL's sky at the epoch in whole-tooth steps (`docs/features/planets.md`). The tests compare the
readings with the sky and with F2014, not with readings F2021 itself gives: that the model
follows F2021 rests on the exact fractions of its published tooth counts.

**Checked in step 49:** F2021 and its supplement give no dated readings to compare with; F2014's
six at the epoch agree, by construction ([testing.md](testing.md#the-parts-audit)). **Stopped
at 95:** there is nothing published left to compare against.

### 2. Parts: shape, size and place

**100 means** every drawn part has the shape, size and place its best source gives
([research.md](research.md#the-reference-set-which-source-settles-a-part)), and every place has
been checked against Fragment A's CT.

**On:** the parts audit (step 49, 255 parts, [testing.md](testing.md#the-parts-audit)): 181
matched their sources outright and 35 differ by a dated owner decision; of 38 findings, 16 were
tags fixed then and 3 decided, and 19 go to steps 50 and 51, none of them a tooth count, ratio or pin
distance. Steps 28 to 48 had measured the back axes, depths, tubes, pointers and fittings on
the CT and the papers' figures. Raised two points for the firmer basis: no part moved. Then
steps 50 to 52: the sizes a source gives drawn and measured on the drawn parts (step 50),
step 49's list of places and sizes read on Fragment A's CT (step 51: what agrees tested as
data), and six parts redrawn to their readings (step 52: Spokes B and D, the short pillars'
places, b1's brackets, the spacer under d2, Fragment D's arbor and rivets, the guiding pin).
Raised three points: the list of known differences is down to those a higher-ranked paper keeps,
the Main Plate's lower end, and parts no reading reaches. Then a light step drew the Main
Plate's lower end at the CT's 95 mm below b (it was 164.5, about 70 mm off): raised one point.

**Short of 100:** places read by eye from a figure have not all been checked against the CT
(axis e stood on the wrong side from step 3a to step 30 for that reason); of the surviving fittings
Price and Wright describe, those without a size or a place are not drawn (`docs/ideas.md`); teeth are even triangles,
since nobody has published the real uneven dividing tooth by tooth.

**To raise it:** batch 7, Fidelity II, reading the CT part by part, perhaps five to ten
sessions, to about 85 (steps 50 to 52 were expected to reach about 78 and reached 75: the
readings that disagreed with a paper were kept, not drawn). Step 50 and
batch 7 commit what they measure as data with tests, so it stays measured. **Stop at about 85–90:** the CT's
resolution, corrosion and the parts that don't survive set the limit.

### 3. Guesses: how few numbers are free picks

**100 means** every number on a surviving or reconstructed part comes from a source or is bounded
by one (a fit, a clearance). Numbers on hypothetical parts and the app's own (labels, speeds) don't
count against it.

**On:** step 49's sort by reading ([testing.md](testing.md#the-parts-audit)): of 302 tags, 120
free picks on real parts, 28 bounded, 117 hypothetical, 36 the app's own; and, counted for the
first time, about 54 more free numbers on real parts under doc comments ("every size here not
tagged is chosen"). Lowered five points: the free picks are about 175, not the 117 the
2026-12-11 count found without the doc comments. Steps 50 to 52 replaced picks with sources
and readings (step 52: 295 tags to 291); raised one point.

**Short of 100:** the free picks, about 175. A guess: about half of them are on parts so
damaged or lost that no source will ever give the number.

**To raise it:** `scripts/count-chosen.py`'s count of the tags is in every step's report and
merge message (since 2026-12-12), so each step's effect on them shows; step 50 replaces the
picks a source gives (the Moon cylinder's twelve among them); then batch 7 works the ranked
list, to about 65. **Stop at about 70–75:** what is left then is
picks where no evidence exists, and "chosen" is the honest answer for those.

### 4. Coverage: the range of published research

**100 means** every serious published reconstruction can be shown: the default and each
alternative, with its source.

**On:** the default is the 2021 model; three alternatives are other authors' published
reconstructions: the 354-day calendar ring, Carman & Di Cocco's moon-phase gearing and the Moon
phase cylinder as Wright found it. Exact planet calibration, re-anchored time and the Dragon Hand
off are the app's own options, not other reconstructions, so they don't count here
([window-and-commands.md](features/window-and-commands.md#pure-2021-and-the-alternatives)).

**Short of 100:** the uneven zodiac (planned, step 84), the ZigZag eclipse times (planned, step
82), IJ2019's revised glyph scheme (`docs/ideas.md`), and the other front reconstructions:
Wright's, Freeth & Jones 2012, Voulgaris et al.'s draconic gearing
([research.md](research.md#disputes-and-alternative-reconstructions)).

**To raise it:** steps 82 and 84, two or three sessions, to about 65; then step 85 finds which
other reconstructions can be built (IJ2019's glyph scheme, Voulgaris et al.'s epoch, the
Freeth & Jones 2012 front) and step 86 builds them, one to three sessions. **Stop at about 75:** only the 2021 front has a complete open gear table; Wright's counts
are in paywalled papers, and some rival proposals are preprints not peer reviewed.

## History

| Date | After step | Motion | Parts | Guesses | Coverage | Basis |
|---|---|---|---|---|---|---|
| 2026-12-12 | 46 | 95 | 70 | 45 | 50 | First estimate, from the docs and the count of chosen numbers; no audit yet |
| 2026-12-12 | 49 | 95 | 72 | 40 | 50 | The parts audit: readings compared, 255 parts read, the chosen tags and doc comments sorted |
| 2026-12-12 | 52 | 95 | 75 | 41 | 50 | Steps 50 to 52: published sizes drawn, step 49's list read on the CT, six parts redrawn to their readings |
| 2026-12-12 | 52 (light) | 95 | 76 | 41 | 50 | The Main Plate's lower end drawn at the CT's 95 mm below b, its top mirrored |
