# Changes

What each version adds. `scripts/publish-release.sh` puts a version's section in its GitHub
release notes.

## v1.1

The web version, and the Mac's looks and words brought in line with it. New since v1.0.1:

- **The web version** at [dk-notice.github.io/antikythera](https://dk-notice.github.io/antikythera/),
  in a browser with WebGPU: the same mechanism from the same code, built to WebAssembly and lit
  as on the Mac. It opens live at today, set to today's sky, with a time bar (the date, Play,
  the crank, a speed slider), Moments (the next full and new moon, eclipse, Olympic Games and
  Mars turning back, as the mechanism predicts them), a readings card and a phone layout;
  every reconstruction setting, kept between visits and shared by link; and the views: the
  plates peeled back, the evidence looks, one train, the exploded view, the cutaway and the part
  stamps. The website counts visits with GoatCounter, with no cookies; the Mac app sends nothing.
- Bronze is the default look: the whole machine in used bronze, with the crank's wooden knob in
  cedar. Mark Hypothetical and By Evidence give every part its evidence class's colors.
- The used bronze's rubbed wear fades in on curved surfaces instead of ending in a hard edge.
- The Moon phase cylinder can be hidden (View → Plates, `cylinder` in `--plates`) to show the
  phase gearing under it.
- The View menu's and Settings panel's Colors are now Evidence, and Labels Part Stamps, as on
  the web; the commands and options keep their names.

## v1.0.1

The same mechanism, with its core made ready for a web version. New since v1.0:

- The gear and part labels are drawn in Antikythera Labels, made from Routed Gothic Narrow by
  Darren Embry (SIL Open Font License 1.1), a technical lettering in the style of a Leroy
  template; the About panel credits it.
- The Callippic dial's scale is engraved in the Bronze look, as the other markings are, instead
  of vanishing into the Back Plate; By Evidence shows it gray, as the other hypothetical
  markings.
- A movie, from the window or `--video`, draws only the parts shown when some are hidden
  (`parts hide`, `--parts`), and its record says which.
- The four Greek letters drawn rather than taken from the font (the thousand sign, the 6 and
  both thetas) are computed outlines: the small 6 no longer has a thin, slanting upright, the
  large one keeps its outer corners, and the thousand sign its nub where the strokes meet.
- Inside: the letters' outlines are built into the app instead of read from font files, and the
  mechanism's model, shapes and scene no longer depend on Apple's frameworks, so the same code
  builds to WebAssembly for the web version to come.

## v1.0

The first full release. A working 3D model of the Antikythera Mechanism as Freeth et al.
reconstructed it in 2021: pick a date, or turn the crank, and every gear, pointer and dial, front
and back, moves to where the ancient machine would put it, computed from the published tooth
counts. Hypothetical parts are labeled so, and the inscriptions are drawn with English beside
them. Runs on any Mac with Apple silicon (M1 and later) and macOS 15 or later.

New since v0.6, the last full release (the v0.7 to v0.8 pre-releases, below, in detail):

- Runs on every Mac with Apple silicon and macOS 15 or later (v0.8 was seen working on an M1
  with macOS 15).
- Materials and light: ambient occlusion, soft shadows, bronze colors drawn from the research
  with iron pins, faint marks of how each part was made, and a choice of age (View menu).
- View → Colors: Bronze, Mark Hypothetical or By Evidence; a Mechanism menu; the Settings panel
  in View and Mechanism tabs. Every setting is kept for the next launch.
- Every exported picture and movie carries a credit naming the reconstruction and the
  hypothetical parts it shows, with the full record inside the file.
- The About panel credits the inscriptions' translations and the font, with their licenses;
  Finder's Get Info shows the copyright line, and the build number counts up with each version.
- Fixes from an outside review: the control channel refuses partial or slow lines, Export
  Video's cancel really cancels, and a video path may hold spaces.

## v0.8

Materials and light, a pre-release on the way to v1.0. New since v0.7.1:

- Ambient occlusion: corners, gaps between gears and recesses darken where little light reaches
  (View → Ambient Occlusion, `--occlusion`).
- Shadows: the studio's softbox and lamps cast soft shadows (View → Shadows, `--shadows`).
- The bronze in colors drawn from the research: a lightly toned tin bronze, the pointers and
  Main Plate darker, every pin iron.
- Finishes: faint marks of how each part was made, planished and scraped plates, filed teeth,
  turned arbors, the wood's grain (View → Finishes, `--finishes`).
- Age: freshly polished, lightly toned, or used, the default, with rubbed edges and darker
  recesses (View → Age, `--age`).
- Fixes from an outside review: the control channel refuses partial or slow lines, Export Video's
  cancel really cancels, a video path may hold spaces, and the About panel credits the
  translations and the font, with their licenses.
- Each of these settings is kept for the next launch. Runs on any Mac with Apple silicon and
  macOS 15 or later; not yet tried on an M1 or on macOS 15.

## v0.7.1

A pre-release for testers on macOS 15, on the way to v1.0. New since v0.7:

- Runs on macOS 15 or later, not only macOS 27: movies are written with AVFoundation tools
  that macOS 15 has. Movies come out the same as before. Not yet tried on macOS 15.

## v0.7

A pre-release for testers with M1 and M2 Macs, on the way to v1.0. New since v0.6:

- Runs on every Mac with Apple silicon, M1 and M2 included: the studio light is loaded as half
  floats, which every Apple GPU can filter. Pictures look the same as before.
- View → Colors: Bronze, Mark Hypothetical (the default) or By Evidence (`--colors`), in place
  of View → Tint by Evidence (`--evidence`). The View menu is in groups, with a new Mechanism menu, and the
  Settings panel has View and Mechanism tabs.
- Every exported picture and movie carries a credit, "Modern reconstruction (Freeth et al.
  2021)", naming the groups of hypothetical parts it shows and any alternatives chosen, with the full
  record and settings inside the file (`--credit on|off`, and a checkbox in Export Video).

## v0.6

Fidelity: every part checked against the published evidence and redrawn where it differed, then
the design locked. New since v0.5:

- The back gearing where Fragment A's CT scan has it: arbors e, c, d and f moved to their places
  on the scan, each back gear at its own depth, every gear but b1 a solid disc as found, and the
  Main Plate and back plate at their measured depths.
- Shafts and tubes at their sizes: one central arbor from b3 to the Moon pointer, every tube
  hollow, and the gearing between b1 and the Strap where the 2021 paper puts it.
- The superior planets' gears at full size, in the 2021 model's order behind the Circular Plate.
- The front at Freeth's figure's sizes: the pointers and stones, the golden Sun in its rays, the
  Dragon Hand on its disc, the zodiac scale the right way out, open planet rings on arms.
- The Moon phase cylinder as Fragment C shows it, a 60 mm drum. By default it has the 2021
  pictures' rod to the phase sphere. Wright's arrangement is a setting under Alternative
  reconstructions (`--moon-cylinder wright`).
- Carman & Di Cocco's moon-phase gears are drawn when their gearing is chosen.
- Fittings measured on the CT or taken from Price and Wright: a1's block, b1's hub and
  brackets, the fixed tube's square, k2's slot and stud, the bridges over k2 and d1, the pillar
  pins, the spiral pointers' caps and brackets, Fragment D's arbor.
- The crank has a knob: turned and fluted, wood by default, bronze as a setting (`--knob
  wood|bronze`). No paper describes one, so it is a design of this project's own.
- The exploded view takes the case apart too: the plates slide out of the walls with the wood
  that holds them.
- Evidence classes corrected (surviving, reconstructed, hypothetical), so the evidence view
  tints a few parts differently.
- Show or hide single parts by name, a debugging aid: `parts only|hide|all` over the control
  channel, `--parts` for `--render`.
- The design is locked: `--design-manifest` writes every drawn part's place and size, and a
  test fails if any changes ([design-lock.md](docs/features/design-lock.md)).
  [accuracy.md](docs/accuracy.md) estimates how close the model is to the evidence.

## v0.5

Inscriptions: the words the machine carries, in the engraver's letters, Greek or English. New
since v0.4:

- The back dials carry their words: the Metonic cells' month names and years, the skipped days,
  the Games and the Exeligmos hours. The zodiac ring has its index letters.
- The four long inscriptions, set where the papers' figures put them: the Back Plate Inscription
  (as Iversen and Jones 2019 read it), the Back Cover Inscription, the Front Cover Inscription
  and the Parapegma. The covers are hidden by default (View → Plates).
- The rings' markings: the Age of the Moon scale on the true Sun's ring, the synodic marks on
  the five planets' rings, and the Earth's dome over the Moon pointer's hub. The dome has its own
  entry under View → Plates, so you can hide it.
- Letters in the Aegean font, with the engraver's forms: the hooked alpha, the 6, the thetas.
- The evidence view tells read letters from restored ones. With View → Tint by Evidence, letters
  the editors restore, and the part of each dial marking that is lost, show blue.
- Lettering, Greek or English (Settings panel, View → English Lettering, `--lettering`): the
  dials' words and the four inscriptions in the editions' English translations. Lines the edition
  leaves untranslated, and the index letters, stay Greek. The setting is kept between launches.
  Translations: Iversen and Jones 2019 (CC BY 4.0) and the 2016 *Almagest* inscriptions issue,
  IAM2016 (CC BY-NC 4.0, in its own file outside the MIT license); see `ASSETS.md`.

## v0.4

Frame and case: what holds the mechanism together. New since v0.3:

- The frame: the Main Plate behind the first layers of back gearing, every back arbor turning in
  a bearing in a plate, and b1 held to the Main Plate by four brackets over its rim and five
  spacers under it. View → Plates → Main Plate hides it.
- The wooden case, shown by default: four walls round the plates, the back plate in a rebate,
  the Main Plate on battens, the Parapegma Plates riveted to rails, the Dial Plate on four
  sliding catches, and the crank's axle through the right wall.
- The covers, hidden by default (View → Plates): the Back Cover held off the back dials by their
  pointers, on sliding catches into the walls, and the 2021 model's Front Cover over the dial in
  its molding. Both are blank until their inscriptions are drawn.
- Every chain of holders now ends at the case: `--connections` names what holds each plate.
- Checked: the planets' rings against where JPL puts each planet in the sky, in 205–150 BC and
  AD 1950–2004, each wrong by just what circles leave out of real orbits.

## v0.3

How it fits together: every part shown with what drives it and what holds it, one train at a
time, pulled apart or cut open, and labeled with the papers' names. New since v0.2:

- One train at a time: View → Show Train shows only what turns one pointer, ring or sphere, from
  the crank; `--train` prints it with each gear's teeth and turns, and `--layout --train` draws
  it flat.
- The exploded view (⌥⌘X) pulls the layers apart along the main axis; the cutaway (⌥⌘K) cuts a
  half or a quarter away to show the nested tubes.
- Labels (⌥⌘L): each gear's name, teeth and source stamped round its rim, and each plate's and
  bracket's name and source.
- Every part named as the papers name it; `--connections` lists what drives and holds each part.
- The Moon's phase sphere held on its axle and meshed with its drive, and the fixings on b1's
  spokes (Venus's bracket, Mercury's pipe, the central disk and its rivets) drawn.
- The defaults are exactly the 2021 model (the Dragon Hand fitted); the other choices are under
  Alternative reconstructions in the Settings panel. An Epoch button jumps to 205 BC May 12.
- Shift-drag or right-drag pans the view.
- Fixes: re-anchored, the 354-day ring names its months by the civil calendar beside it; a
  manual ring still behind no longer shows "(repeated)"; angles never read 360°; a huge movie
  length is refused instead of crashing; the control channel's socket is in your own temporary
  folder.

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
