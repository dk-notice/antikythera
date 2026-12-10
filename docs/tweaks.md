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
- **The cutaway picture is from before the case** (2026-12-09, step 24's docs check):
  `docs/features/cutaway-view.png` was made in step 19b, and its recipe (`train all`, `cutaway
  half 90`, `camera 70 15 110 0 0 15`, `capture`) no longer gives that view: the window's size
  and the camera's pan have changed since. To do: find a recipe that frames the center tubes
  again, with the case shown, re-capture, and write the recipe under the picture.
- **The usage text and the Settings table leave out the dome** (2026-12-10, docs tidy):
  `LaunchOptions.usage` lists `--plates front,back,circular,display,main,case,front-cover,back-cover|none`
  without `dome`, and `docs/features/window-and-commands.md`'s Settings panel table ("Show" row)
  doesn't name the Earth's dome either. To do: add `dome` to both, after checking the panel
  itself shows it.
