# Fonts

The two fonts the app's letters come from. Neither ships with the app or the website:
`scripts/bake-fonts.sh` reads them with our own TrueType reader (`scripts/fonts/`) and writes
only the characters the app may draw into `Sources/Geometry/AegeanOutlines.swift` and
`Sources/Geometry/AntikytheraLabelsOutlines.swift`.

| File | Font | License |
|---|---|---|
| `Aegean.ttf` | Aegean 6.14 by George Douros, the engraved Greek letters | Free for any use (`ASSETS.md`) |
| `routed-gothic-narrow.ttf` | Routed Gothic Narrow 1.0 by Darren Embry, the labels; baked as "Antikythera Labels" | SIL Open Font License 1.1, `routed-gothic-LICENSE.md` |
