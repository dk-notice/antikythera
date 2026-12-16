# Features

<!-- template:start intro -->
One page per feature. Every page has the same sections (copy [_template.md](_template.md)):

- **What it does**, with a picture or an example where one helps
- **How to use it**: a short walk-through
- **How it works**: the idea, in a few paragraphs
- **Files**: where the code is, and the tests that guard it
- **Known limits**: what it doesn't do, and what isn't verified
- **Decisions**: the choices a later change could undo by mistake, each with its reason and the
  step that made it

For the terms and how the code is laid out, see [how-it-works.md](../how-it-works.md).
<!-- template:end intro -->

## The pages

| Page | Covers |
|---|---|
| [Dates and time](dates-and-time.md) | Calendar dates to and from exact Julian days; the epoch |
| [Main drive wheel (b1)](main-drive-wheel.md) | b1's angle from the date, and its shape |
| [Back gearing, the back dials and the epoch](back-gearing.md) | Every back arbor's exact turns, each back dial's reading by name and position, and the epoch check |
| [The back gearing in 3D](back-gearing-3d.md) | Every gear behind b1 drawn at its depth in Fragment A, teeth meshing at every date; the shafts; the plates shown or hidden |
| [The case and its covers](case.md) | The wooden box round the plates' face; the back plate in its rebate, the Main Plate on battens, the Parapegma Plates riveted to rails, the Dial Plate's sliding catches, the crank's hole in the right wall (`--plates … case`); the Back Cover on its catches and the 2021 Front Cover in its molding, hidden by default (`front-cover`, `back-cover`) |
| [The frame](frame.md) | The Main Plate between b1 and the back gearing, b1's brackets and spacers, d2's spacer, the arbors' bearings in the plates (`--plates … main`) |
| [The back dials in 3D](back-dials-3d.md) | The back plate with the spirals' slot, the engraved scales and small dials, the eclipse glyphs in Greek letters, the five pointers and the spiral pointers' followers; the back plate shown by default |
| [Layout of both faces](layout.md) | Back: where every arbor stands, the gears' layers, the back plate, the spirals and small dials, each pointer's direction. Front: the dial's rings, the zodiac's place, b1 and the Date pointer against it, the pillars, Strap, gearing and plates. The `--layout` drawings, and one train's drawn flat (`--layout --train`) |
| [The pointer reset and the reconstruction options](pointer-reset.md) | The spiral pointers' reset, automatic or manual (`--pointer-reset`, `reset`); the options value every reconstruction switch joins |
| [The Sun and the calendar ring](sun-and-calendar.md) | The mean and true Sun (Hipparchos' eccentre on the Circular Plate), the Egyptian date on the movable calendar ring and its leap step (`--leap-step`, `step-ring`); the Sun against JPL Horizons |
| [The 354-day lunar ring](lunar-ring.md) | Budiselic et al.'s lunar calendar ring and hypothetical lunar-day pointer, a switch beside the 2021 ring (`--calendar-ring 354`): months from mean new moons, named by the civil month, intercalation by turning the ring |
| [The Back Plate Inscription](back-plate-inscription.md) | The surviving lines of the eclipse descriptions beside the Saros dial, each letter in its place from IJ2019's reading (the index rows IAM2016's); the index rows checked against the glyphs; in English, IJ2019's translation line by line |
| [The Parapegma](parapegma.md) | The surviving lines of the star calendar on the two Parapegma Plates, each letter in its place from IAM2016's reading, and the 13 surviving index letters on the zodiac; in English, IAM2016's translation after the Greek index letter |
| [The Back Cover Inscription](back-cover-inscription.md) | The surviving lines of the description of the dials, Parts I and II, on the Back Cover's inside face, each letter in its place from IAM2016's reading, read from the front; in English, IAM2016's translation line by line |
| [The Front Cover Inscription](front-cover-inscription.md) | The surviving lines of the planets' synodic cycles on the Front Cover's outside face, each letter in its place from IAM2016's reading, each line where the plate's broken edge was measured; in English, IAM2016's translation line by line |
| [The display rings' markings](ring-markings.md) | The Age of the Moon scale on the true Sun's ring, the planet rings' synodic marks with index letters Α to Ω into the Front Cover Inscription, and the Earth's dome on the Moon phase cylinder; all hypothetical [F2021 Figs. 7, 8] |
| [Greek or English lettering](english-lettering.md) | The dials' words in Greek capitals or in English as the edition translates them (`--lettering`, `lettering`), each where its Greek stands, and the four long inscriptions in their editions' translations; the index letters and untranslated lines Greek |
| [The engraved letters](lettering.md) | Every engraved Greek letter in the Aegean font's baked outlines; the hooked alpha, the 6 and both thetas drawn in the engraver's forms [IAM2016 §2.4]; bars clear of tall letters |
| [Eclipse glyphs](eclipse-glyphs.md) | The Saros dial's glyphs from the Eclipse Year Model, their index letters and dates; `--glyphs`; NASA's eclipse canon |
| [The Moon phase cylinder](moon-cylinder.md) | Fragment C's drum on the central arbor, the Moon pointer on its rim, with the phase sphere on a rod across its front as the 2021 pictures draw it, or (a setting) in its edge hole on an arbor behind the disc as Wright found it; q1 and b0, the lost spacer, the Earth's dome on its face |
| [The front dial in 3D](front-dial.md) | The Dial Plate with the zodiac, the calendar ring in its sink with its holes and peg, the Greek names, the Date ring and pointer, the true Sun's ring, pointer and golden sphere in its rays, the Moon pointer and phase sphere; the front plate shown by default |
| [The Moon](moon.md) | The pin-and-slot's lunar anomaly, the Moon's longitude and its phase, the 2021 differential or Carman & Di Cocco's (`--moon-phase`); the Moon against JPL Horizons |
| [The gearing from b1 to the Strap](front-gearing.md) | The pillars and the Strap in 3D; the mean Sun's bar, the Dragon Hand's, Mercury's and Venus's trains with their pins and followers, b0 and q1, each gear turning from its teeth; the layers between b1 and the Strap |
| [The Circular Plate, the true Sun and the superior planets](circular-plate.md) | The Circular Plate on the long pillars (`--plates … circular`), the fixed 56 on its sub-plate and the bar riveted to the Front Plate that holds it, the true Sun's 52 and 56, pin and follower; Mars's, Jupiter's and Saturn's trains with their pins, slot gears and output gears; the nested output tubes to the rings |
| [The planets and the Dragon Hand](planets.md) | The 2021 trains for Mercury, Venus, Mars, Jupiter and Saturn, their synodic angles and ring directions, calibrated at the epoch to JPL's sky (`--planet-calibration`); the optional Dragon Hand (`--dragon-hand`); the planets against JPL Horizons |
| [The crank (a1)](crank.md) | a1 meshing with b1 at 3 o'clock, the axle and a hypothetical knob, turning with the date; the bar's crank knob and `crank <turns>`, 78.6 days a turn; the Side view |
| [Re-anchor](re-anchor.md) | Faithful or re-anchored time: the dials set up again to the sky on a chosen date, as in 205 BC (`--anchor`, `anchor`); ModernSky's ΔT, mean Sun and Moon and planets; checked two-sided against JPL in AD 1950–2004 |
| [Labels](labels.md) | Each gear's name, teeth and source stamped round its rim on both faces (b1 on its front), and the plates' and brackets' names and sources on theirs (`--labels`, View → Part Stamps, `labels`), fitted to each face, carried with its part by every view |
| [Credit on exports](export-credit.md) | Every picture written (`--render`, `--video`, `capture`, `--layout`) credits the 2021 reconstruction, names the hypothetical parts it draws and the alternatives chosen, and keeps the full record and settings in the file (`--credit on\|off`) |
| [Video](video.md) | Movies of any date range (`--video`, File → Export Video, `video`): H.264, HEVC, ProRes or PNG frames, the camera still or orbiting, the date caption |
| [The evidence view](evidence-view.md) | Every part classed as surviving, reconstructed or hypothetical, with sources; shown in bronze, marked or by class (`--colors`, `colors`) and the hypothetical parts hidden (`--hypothetical hidden`), from View, the Views drawer (both apps) or a command |
| [The connection audit](connections.md) | What drives and what holds every drawn part, and the known gaps with the step that fills each (`--connections`); the test that keeps any part from arriving floating |
| [One train at a time](one-train.md) | One output's train alone, from the crank: in the window (Views drawer, View → Show Train, `train`), for `--render` and `--video`, and as text with each part's teeth and turns (`--train`) |
| [Guide mode](guide-mode.md) | A card for each dial: its dial spotlit, the rest dimmed, the view turned to its face, a short paragraph and the live reading (the Guide drawer, View → Show Guide, `guide`, `--guide` for pictures and movies); the text in one Markdown file |
| [Single parts shown or hidden](single-parts.md) | A debugging aid: only the parts named drawn, or everything but them, by the names `--connections` prints (`parts only\|hide\|all` over the control channel, `--parts` for `--render` and `--video`) |
| [Exploded view](exploded-view.md) | The layers pulled apart along b1's axis, 0 to 1, packed gears in the 2008 diagram's rows, shafts and tubes stretching to keep joining them, the plates sliding out of the case's walls; one train on its own layers (View → Exploded View, the Views drawer, `explode`, `--explode` for pictures and movies, ramped over a movie) |
| [Cutaway view](cutaway-view.md) | A half or a quarter cut away along b1's axis, turned to any angle and eased open, the cut faces hatched in a modern red at each part's own angle; every drawn mesh closed (View → Cutaway, the Views drawer, `cutaway`, `--cutaway` for pictures and movies, opened over a movie) |
| [Materials](materials.md) | The bronze lightly toned, matched to photographs of uncirculated 95/5 bronze cents; dark bronze for the pointers and the Main Plate; iron pins |
| [Finishes](finishes.md) | Faint marks of how each part was made, drawn by the shaders: planished and scraped plates, filed edges and teeth, turned arbors and tubes, the case's grain, the stones' veins (`--finishes`, View → Finishes, `finishes`) |
| [Age](age.md) | The bronze freshly polished (the measured fresh color), lightly toned, or used, the default (toned brown, rubbed bright on its edges, darker in its recesses) (`--age`, View → Age, `age`) |
| [Lighting](lighting.md) | Ambient occlusion: the studio light darkened where nearby parts close a point in, with blocked reflections darkened too (`--occlusion`, View → Ambient Occlusion, `occlusion`); soft shadows from the studio's softbox and two lamps (`--shadows`, View → Shadows, `shadows`); stills and movie frames averaged over 8 shifted passes |
| [Window, render and commands](window-and-commands.md) | The window, `--render`, `--readout`, the control channel, the studio-lit bronze ([materials.md](materials.md)); the About panel and `--version` |
| [Releases](releases.md) | The app icon and version; a tagged version built, signed with a Developer ID, notarized, stapled and checked as a download (`scripts/make-release.sh`); a draft GitHub release (`scripts/publish-release.sh`) |
| [The design lock](design-lock.md) | Every drawn part's place, size, triangles and volume in a stored manifest (`--design-manifest`); a test fails when the drawn model differs from it |
| [The renderer in WebGPU](web-renderer.md) | The Metal renderer ported to WGSL and JavaScript: the studio light, ambient occlusion and shadows, materials, finishes and age, 4× multisampling; `check.py`, which compares its pictures with the Mac's in Chrome |
| [The web viewer](web-viewer.md) | The mechanism in a browser, full-window with floating controls: the time bar (Live, the date popover, Play, the crank, the speed slider, Moments), the readings card, Front/Back, Explode, Greek/English, drawers for Guide, Views and Settings, a phone layout; orbit, pan and zoom by mouse, trackpad or touch; the date held and moved by the core |
| [The Linux CI and the site](ci-and-site.md) | The check on GitHub's Linux machines on every push (the portable tests, the docs and test checks, the core in WebAssembly) and the web viewer published to GitHub Pages from `main` |
| [The core in WebAssembly](web-core.md) | Mechanism, Geometry and Scene in one WebAssembly file with no Foundation: WebCore's exports (readout, meshes, parts, manifest, the moment shown and its moves), `core.js` and its WASI layer, the page, the check against the Mac, the measured sizes |
