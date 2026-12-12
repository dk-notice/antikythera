# How accurate the model is

Four scores out of 100, one for each part of "is this model right?". They are estimates, made by
reading the project's docs, tests and research notes, not measurements: each says what it rests
on. They are rescored at step 49 (the parts audit, which gives measures 2 and 3 a firmer basis)
and at every batch's end checks (`docs/howto.md`, "Project-specific checks"), with a row added
to the history at the end.

**When to stop raising a score:** when the next item would take a session and raise its measure
by less than a point, or what is left has no evidence to go on. The "Stop at" levels below are
where that is expected to happen, rough guesses to be revised as later steps give more to go
on.

## The scores

| Measure | Score | To raise it a lot | Where to stop |
|---|---|---|---|
| 1. Motion | 95 | Little left: about one session | About 97 |
| 2. Parts | 70 | Steps 47 and 49, then batch 10 (Fidelity II) | About 85–90 |
| 3. Guesses | 45 | Step 49, then batch 10 | About 70–75 |
| 4. Coverage | 50 | Steps 80 and 82, then steps 83 and 84 | About 75 |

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

**To raise it (a guess):** compare the readings with any dates whose readings the 2021 papers
show; about one session. **Stop at about 97:** past that there is nothing published to compare
against.

### 2. Parts: shape, size and place

**100 means** every drawn part has the shape, size and place its best source gives
([research.md](research.md#the-reference-set-which-source-settles-a-part)), and every place has
been checked against Fragment A's CT.

**On:** a review of every drawn part (2026-12-10, 226 parts) found every tooth count, pin
distance and surviving gear's size matching its source, and what it found wrong or open went to
steps 30 to 42; steps 28 to 46 then measured the back
axes, depths, tubes, pointers and fittings on the CT and the papers' figures (`docs/plan.md`).

**Short of 100:** places read by eye from a figure have not all been checked against the CT
(axis e stood on the wrong side from step 3a to step 30 for that reason); of the surviving fittings
Price and Wright describe, those without a size or a place are not drawn (`docs/ideas.md`); teeth are even triangles,
since nobody has published the real uneven dividing tooth by tooth.

**To raise it:** steps 47 and 49, two or three sessions, to about 80; then batch 10, Fidelity
II, reading the CT part by part, perhaps five to ten sessions more, to about 85. Step 50 and
batch 10 commit what they measure as data with tests, so it stays measured. **Stop at about 85–90:** the CT's
resolution, corrosion and the parts that don't survive set the limit.

### 3. Guesses: how few numbers are free picks

**100 means** every number on a surviving or reconstructed part comes from a source or is bounded
by one (a fit, a clearance). Numbers on hypothetical parts and the app's own (labels, speeds) don't
count against it.

**On:** a sort by reading of the code as step 46 began (one pass, not reviewed; commit `7e37bdb`)
found 305 numbers marked chosen: 117 free picks on real parts, 46 bounded by a source or a fit,
102 on hypothetical parts and 40 the app's own (`docs/ideas.md`). Step 46 replaced several picks
with CT measurements after that count.

**Short of 100:** the 117 free picks. A guess: about half of them are on parts so damaged or lost
that no source will ever give the number.

**To raise it:** `scripts/count-chosen.py`'s count of the tags is in every step's report and
merge message (since 2026-12-12), so each step's effect on them shows; step 49 sorts each against the reference set and looks for
untagged guesses; then batch 10 works the ranked list, to about 65. **Stop at about 70–75:** what is left then is
picks where no evidence exists, and "chosen" is the honest answer for those.

### 4. Coverage: the range of published research

**100 means** every serious published reconstruction can be shown: the default and each
alternative, with its source.

**On:** the default is the 2021 model; three alternatives are other authors' published
reconstructions: the 354-day calendar ring, Carman & Di Cocco's moon-phase gearing and the Moon
phase cylinder as Wright found it. Exact planet calibration, re-anchored time and the Dragon Hand
off are the app's own options, not other reconstructions, so they don't count here
([window-and-commands.md](features/window-and-commands.md#pure-2021-and-the-alternatives)).

**Short of 100:** the uneven zodiac (planned, step 82), the ZigZag eclipse times (planned, step
80), IJ2019's revised glyph scheme (`docs/ideas.md`), and the other front reconstructions:
Wright's, Freeth & Jones 2012, Voulgaris et al.'s draconic gearing
([research.md](research.md#disputes-and-alternative-reconstructions)).

**To raise it:** steps 80 and 82, two or three sessions, to about 65; then step 83 finds which
other reconstructions can be built (IJ2019's glyph scheme, Voulgaris et al.'s epoch, the
Freeth & Jones 2012 front) and step 84 builds them, one to three sessions. **Stop at about 75:** only the 2021 front has a complete open gear table; Wright's counts
are in paywalled papers, and some rival proposals are preprints not peer reviewed.

## History

| Date | After step | Motion | Parts | Guesses | Coverage | Basis |
|---|---|---|---|---|---|---|
| 2026-12-12 | 46 | 95 | 70 | 45 | 50 | First estimate, from the docs and the count of chosen numbers; no audit yet |
