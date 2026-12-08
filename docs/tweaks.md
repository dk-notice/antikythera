# Tweaks

<!-- template:start intro -->
Tiny changes noticed while using or reading the project: a default, a label, a range, a stale
comment. They are done together in a `/light-step` session. An entry says what was seen, where and when, and what to do. A finished tweak is deleted from here in the
commit that makes it. Bugs are in [bugs.md](bugs.md); bigger ideas in [ideas.md](ideas.md).
<!-- template:end intro -->

- **`docs/research.md`, "Evidence grades"** cites [F2021-SI p.3] (seen 2026-12-06). "Forced by
  the data" and the Callippic dial's lack of evidence are on p.2; the grades for Venus, Mercury
  and the Dragon Hand are on neither page. To do: find where the paper gives each and cite it.
- **Hide the control bar** (owner asked, 2026-12-07; for later). As Foldscape hides its mixer:
  View → Hide/Show Control Bar with a shortcut (⌥⌘B proposed), not remembered between launches,
  maybe `--no-bar` at launch; the date label stays at the bottom left. Also change the Settings
  panel's shortcut from ⌥⌘I to ⌃⌘I, the standard one Foldscape uses (`AntikytheraApp.swift`,
  `ControlBar.swift`'s help text, the docs). To settle with the owner first: keep the Settings
  button on the bar (recommended; the panel stays reachable by menu and shortcut) or move it
  to a window toolbar, as Foldscape does, so it stays visible with the bar hidden.
