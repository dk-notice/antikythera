# Changes

What each version adds. `scripts/publish-release.sh` puts a version's section in its GitHub
release notes.

## v0.2

The first download: an early preview. The whole mechanism, front and back, driven by the date,
in a plain look; the frame, the case and most of the inscriptions come in later versions. New since v0.1:

- Signed and notarized by Apple, with its own icon and an About window.
- The evidence view: every part tinted by whether it survives, is reconstructed from the
  evidence, or is hypothetical, and the hypothetical parts hidden on request.
- The window keeps its settings between launches; Restore Defaults puts them back.
- View → Hide Control Bar (⌥⌘B, or `--no-bar` at launch) clears the view; Show Settings is now
  ⌃⌘I.
- Re-anchoring takes dates from 3000 BC to AD 3000 only, where the modern sky's formulas hold.
- The date field refuses a BC or AD that isn't next to the year (`5 May 12 BC`) instead of
  misreading it.

## v0.1

Tagged only, not released as a download. Every gear, pointer and dial of Freeth et al.'s 2021
reconstruction, computed from the date through exact gear ratios and drawn in 3D; the date
picked, stepped, run or cranked; the reconstruction's options as settings; still pictures,
readouts and movies from the command line or the window; the Sun, Moon, planets and eclipse
glyphs tested against NASA JPL's ephemeris and NASA's eclipse canon.
