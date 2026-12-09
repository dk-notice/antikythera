# Tweaks

<!-- template:start intro -->
Tiny changes noticed while using or reading the project: a default, a label, a range, a stale
comment. They are done together in a `/light-step` session. An entry says what was seen, where and when, and what to do. A finished tweak is deleted from here in the
commit that makes it. Bugs are in [bugs.md](bugs.md); bigger ideas in [ideas.md](ideas.md).
<!-- template:end intro -->

- **The Callippic pointer is pale bronze** (2026-12-08, step 21's outside review):
  `BackDialPointers.swift`, `dial.isHypothetical ? .paleBronze : .darkBronze`, where the front's
  hypothetical pointers (true Sun, Dragon Hand, lunar-day) are `.darkPaleBronze`. Readable as it
  is (rendered at 205 BC August 25, plain and evidence view). To do: `.darkPaleBronze`, and show
  the owner the changed `back-quarter-year` reference image before re-approving it.
