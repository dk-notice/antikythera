# Build plan

What gets built, in order. Each step ends with something the owner can see or try (or a measured
result), committed. How a finished feature works, which tests guard it and why it is built that way
is on its page in `docs/features/`; what a step did and how it was checked is in its merge commit
(`git log --grep "Step 7c"`).

**Status:** batches 1 to 11 done, `v1.1` released: the Mac app and the web version. Batch 12
(Explained) under way: 80a and 80b done; next, 80c (the readout following the index letters). The
design is locked from step 53 on (owner, 2026-12-12): no later step changes a part's shape,
size or place ([design-lock.md](features/design-lock.md)).

Contents: how the batches work; later batches; not scheduled. Finished batches, finished steps
and batch-end checks are in [finished.md](finished.md).

## How the batches work (Part 2)

Part 1 (steps 0–9b) built a first working version; Part 2 improves it in batches.

- **Batches:** themed batches of 3–5 steps, chosen with the owner from their wishes and
  `docs/ideas.md` (a chosen idea moves here with its details, and leaves that file) and written
  here before they're built. After a batch, the owner uses the result for a while; then the next
  batch's outline is re-read with them and adjusted. Later batches are outlines: their step
  numbers may change when written out.
- **Numbering:** whole numbers, counting on from the last finished step; a step keeps its
  number once given. When a planned step splits, the new part takes a letter (`71b`); a step
  added between two others takes a letter too; later steps and batches are never renumbered, so
  no "step N" in the docs or code goes stale (recommended, owner OK'd, 2026-12-14).
- **Open questions:** what a step's proposal must settle is listed under the step as "To
  settle", including any "Owner asked (date), not yet agreed" line (`CLAUDE.md`, "Nothing
  outside the step gets built").
- **Tweaks and bugs:** one that belongs to a planned step is marked "Planned: step N" in
  `docs/tweaks.md` or `docs/bugs.md` and named in the step; the rest are done in light sessions
  (`/light-step`); a batch's proposal can add one before its own.
- **Versions:** each batch ends with batch-end checks (`docs/howto.md`), a tag and a GitHub
  release of the signed, notarized app ([releases.md](features/releases.md)). `v1.0` is the first
  public release: the whole machine, frame, case and inscriptions included (owner, 2026-12-08).
- **Order** (owner, 2026-12-08, last revised 2026-12-16): Explained, the fragments' scans, the
  guided tour, the eclipse times. The scans come after the lighting and the frame, so they are
  fitted to where the parts finally sit; the tour plays guide mode's cards, so it comes after
  them.

## Later batches

### Batch 12 (v1.2) — Explained

Right after the web version, so the public site explains its dials from early on (owner,
2026-12-10).

- **80c — The readout following the index letters** (owner asked 2026-12-10; its own step after
  80b, owner, 2026-12-15): as the machine was read, the Saros glyph under the pointer to its Back
  Plate Inscription paragraph, the zodiac letter by the Sun to its Parapegma line, a planet near a
  synodic mark to the Front Cover's text, live as the date moves, the lookup in Mechanism.

  To settle: summaries in our own words (the editions' translations are copyrighted), and how a
  mostly restored line shows that only some of its letters survive.
- **81 — Gear-train schematic:** every train from b1 to each output as a flat diagram, as in Lin
  & Yan's models [BRU2020 Fig. 14], from the same tooth counts as the model, in a panel and as an
  SVG from the command line. Builds on step 18's single-train layout and step 17's text rather
  than doing them again.
- **83 — Batch-end checks and v1.2.**

### Batch 13 (v1.3) — The fragments' scans

One step before its checks, under the 3–5 rule: when written out it grows or joins a neighbor.
Reading scans other people made is new exposure, the owner's call at its
proposal (`CLAUDE.md`, "Exposure").

- **84 — The fragments' scans in place** (owner's idea, 2026-12-06), after the lighting so they
  are fitted to the final model and lit as it is: the real fragments' scans (A, B, C, G-1, CC BY
  4.0 [NYU-FRAG], the only four scanned openly) superimposed where they belong, semi-transparent,
  each fitted to its gears. The scans are fitted to the locked model, never the model to the
  scans: where a scan disagrees with a drawn part, the difference is recorded as a known limit
  on the part's feature page, unless the owner dates it a blatant error (step 53).
- **85 — Batch-end checks and v1.3.**

### Batch 14 (v1.4) — The guided tour

One step before its checks, as batch 13. The keyframed camera and date timeline it was to be
built on (step 86) were dropped (owner, 2026-12-16), so the tour plays guide mode instead and
writes no movie.

- **87 — The guided tour:** guide mode playing itself: the camera easing to each of step 80's
  spotlit dials in turn and the date run to show it working, in both versions; no movie file
  (owner, 2026-12-16, when step 86 was dropped).
- **88 — Batch-end checks and v1.4.**

### Batch 15 (v1.5) — Eclipse times

- **90 — Eclipse glyph times by the ZigZag Model** [F2014; F2014-SI, in hand], tested to about
  2.5 h rms. Under the design lock the hours go in the readout and labels.
  To settle: drawing them on the glyphs changes locked markings, so it needs the owner's OK at
  this step's proposal.
- **92 — Batch-end checks and v1.5.**

## Not scheduled

- The education piece: writing, not the app.

Dropped at the plan review (owner, 2026-12-16), not to be planned again without a new reason:
see-through parts (step 82), the keyframed camera and date timeline (86), the true-sky overlay
(89), modern aids for the viewer's location (91) and ray tracing; and the parked ideas of
restored index letters on the zodiac, more of the engraver's letter forms, reversed-Z depth and
video export on the web.
