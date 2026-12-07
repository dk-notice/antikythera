# Tweaks

<!-- template:start intro -->
Tiny changes noticed while using or reading the project: a default, a label, a range, a stale
comment. They are done together in a `/light-step` session. An entry says what was seen, where and when, and what to do. A finished tweak is deleted from here in the
commit that makes it. Bugs are in [bugs.md](bugs.md); bigger ideas in [ideas.md](ideas.md).
<!-- template:end intro -->

- **Sky tests: three soft spots** (read in `Tests/MechanismTests/SkyTests.swift`, 2026-12-06, by
  a light session's audit; none is a failing test). The tolerance widths are chosen, said once
  in the suite's header, and only the expected values carry a source. The upper bound in
  `moonIsWrongOnlyInThoseWays` is built from the fit's own drift, anomaly and leftover, so it
  can't fail by itself (the other tests hold those). The Sun fit's apogee direction (its cosine
  term) is fitted but not compared with anything. To do: say on each tolerance why it has its
  width, and add a check of the Sun's apogee direction against 65.5°.
