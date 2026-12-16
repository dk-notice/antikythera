# Tweaks

<!-- template:start intro -->
Tiny changes noticed while using or reading the project: a default, a label, a range, a stale
comment. They are done together in a `/light-step` session. An entry says what was seen, where and when, and what to do. A finished tweak is deleted from here in the
commit that makes it. Bugs are in [bugs.md](bugs.md); bigger ideas in [ideas.md](ideas.md).
<!-- template:end intro -->

- **Reading a cover on its own** (step 25c; for a light session, recommended, owner OK'd,
  2026-12-15, at step 79b): the Back Cover Inscription faces the back plate, so from the front
  the gearing hides part of it, and from the back it can't be seen
  ([back-cover-inscription.md](features/back-cover-inscription.md)). A flat drawing of a cover's
  inscribed face (`--layout --face back-cover`, as the back face's) would let it be read whole;
  the cover shown on its own, taken off and turned round, is the other way.
- **By Evidence's blue too loud** (owner, 2026-12-15): the reconstructed parts' blue steel
  (`Material.blueSteel`, `darkBlueSteel`) is loud and fights the planets' blue stones. Try a
  muted gunmetal slate, shown to the owner as two or three renders side by side, kept clearly
  apart from the iron pins and the dark engraving; then the legend's "Blue" and the evidence
  view's page and reference pictures follow, in both apps. A look change, which the design
  lock allows.
- **`ControlChannelTests`' fixed 200 ms sleep** (2026-12-10, outside review; left in the light
  session of 2026-12-13): it waits for the reply to a client that hung up to be written, so a
  SIGPIPE would fail the test. Nothing signals that write, so replacing the sleep needs a hook
  in `ControlChannel` (a count of replies written) only for the test: worth it only if the test
  turns flaky.
- **Shared howto text to fix in the template** (2026-12-14, step 67's docs audit): the guard's
  table in "Guards" leaves out that `scripts/land.py` followed by `|`, `&&`, `;` or a new line is
  blocked too (guard.py's header says so); "Docs for a step" and "Helpers" each keep a sentence
  of history ("in the project this workflow came from…", "cost 57% less…"). The block is
  shared, so `scripts/check-docs.py` refuses an edit here: the fix goes to the template, with
  the owner's OK, and comes back with `/update-from-template`.
- **`Setting.alternativesNote` no longer shown** (step 79d review, 2026-12-15): since the Mac's
  Settings drawer took the web's order, neither app shows the line once under "Alternative
  reconstructions"; WebCore's `ShownSettings` still hands it out. Remove both (and run
  `Web/core/check.sh`).
- **The Moon card doesn't name the Dragon Hand it lights** (2026-12-15, review of step 80a): the
  card lights the nodes' train and the eclipse limits, but its paragraph in `guide.md` never
  mentions them or says they are hypothetical, as `CLAUDE.md` asks of every hypothetical part.
  Add a sentence, or leave the nodes' train out of the card.
- **"Clicking a part to open a card: not wanted" (owner, 2026-12-08) is written nowhere** since
  step 80a rewrote the plan's step 80: add it to the Decisions on
  [guide-mode.md](features/guide-mode.md) before step 80b builds the web's guide.
- **"misspelt" for "misspelled"** (2026-12-15, review of step 80a; US spelling, owner,
  2026-12-06): [guide-mode.md](features/guide-mode.md), `GuideText`'s comment, and
  `GuideCardTests`' comment.
- **Fragment D's letters fade on the Planets card** (2026-12-15, the guide spotlight fix): the
  card lights the D-plate, so its letters fade into it by the rule for markings; the owner hasn't
  said whether they should stay lit instead (one line in `GuideCard.lit`).
