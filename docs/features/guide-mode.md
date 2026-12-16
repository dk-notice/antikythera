# Guide mode

## What it does

A card for each dial, front and back, plus General help. Picking a card:

- **spotlights its dial:** its scale and markings, the train that turns its pointer (from the
  crank), and the plate it is engraved on keep their colors; another dial's engraving on that
  plate, or on a lit ring, fades into it; everything else is drawn dark;
- **turns the view** to the dial's face, front or back (at Explode's angle while the parts are
  apart or cut, so the layers still read);
- **shows a short paragraph** on what the dial is and how it was read, then the dial's live
  reading, which follows the date as it moves. With the 354-day ring switched on
  ([lunar-ring.md](lunar-ring.md)), the Calendar card adds a short note on that ring under its
  paragraph, which describes the 365-day one; with the Dragon Hand switched off, the Moon card
  says so under its paragraph, which describes the hand.

The cards: Calendar ring, Zodiac, Sun and Date pointer, Moon, Planets (hypothetical) and
Parapegma on the front; Metonic, Saros, Games, Callippic (hypothetical) and Exeligmos dials on
the back; General help, which spotlights nothing.

The Mac app has it from step 80a, the web viewer from 80b, with the same cards and spotlight.

## How to use it

- **In the window:** Guide at the top right (or View → Show Guide, ⌃⌘G) opens the Guide drawer.
  Pick a card; pick it again to turn the guide off, as does closing the drawer or opening
  another. Not kept between launches.
- **On the web:** Guide at the top right, or in the dock on a phone, opens the same drawer, and
  works as on the Mac ([web-viewer.md](web-viewer.md)). On a phone, where the drawer is a sheet
  over the lower half, a card fits its face into the part above it, so the Saros dial isn't
  hidden. A link can open a card: `?guide=saros`; Copy Link adds the card shown.
- **Over the control channel:** `scripts/control.sh guide saros` replies with the card and its
  reading, and opens the drawer with it; `guide off` turns the spotlight off (`--guide off` likewise for pictures).
- **Pictures and movies:** `--render out.png --guide saros`, `--video … --guide moon`. The
  picture turns to the card's face unless `--view` is given, at Explode's angle while the parts
  are apart or cut, as in the window, and its record keeps `--guide`. A movie apart or cut at any
  frame is seen at that angle throughout, where the window eases round only once they part.

```
$ scripts/control.sh guide saros
Saros dial

The big spiral at the bottom of the back: 223 months, about 18 years, after which eclipses repeat. …

Cell 160 of 223
Next eclipse: Lunar, AD 2026 Dec 31
```

The card names: `help`, `calendar`, `zodiac`, `sun`, `moon`, `planets`, `parapegma`, `metonic`,
`saros`, `games`, `callippic`, `exeligmos`.

## How it works

- **The text is data:** `Sources/AntikytheraApp/Resources/guide.md`, one `## ` heading per card
  with its title exactly as the app gives it, read at launch from the app's bundle by our own
  small reader (`GuideText`, in Mechanism: paragraphs only). The website publishes the same file
  (`Web/guide.md` is a link to it); the page fetches it and hands it to the core, which reads it
  with the same reader (`ShownGuide`, in WebCore), so both apps show one text. Edit the file to change a card;
  a misspelled heading fails `GuideCardTests`.
- **What a card lights** is Mechanism's (`GuideCard.spotlit`), by `Connections` names, so the web
  can share it: the dial's scale, markings and inscriptions, the trains of the pointers that
  read it (`Trains.drawn`, as One train draws them), and the plate it is engraved on (the Dial
  Plate or the Back Plate). The Sun, Moon, Planets and Parapegma cards light the zodiac too, as
  their pointers (and the Parapegma's index letters) are read against it. The Moon card lights
  the true Sun's ring, which its Age of the Moon scale and the eclipse limits are engraved on.
- **What a card fades** is there too (`GuideCard.Spotlit.faded`): every engraved marking that is
  not the card's but whose holder in `Connections` is lit, with that holder. Which parts are
  markings is an explicit list, `Connections.markings` (scales, glyphs, inscriptions, the
  letters on Fragment D's plate), held by `SpotlightTests` to what the scene draws as engraving.
  So a back card fades the other dials' scales into the Back Plate, the Calendar card fades the
  zodiac into the Dial Plate, and the Sun and Parapegma cards, which light the true Sun's ring
  with the Sun's train, fade the Moon's scale and the eclipse limits into the ring. The
  reconstructed half of the Dial Plate's sink floor is the plate itself, named apart for the
  evidence view, and keeps the plate's color. A solid part fixed to a lit plate (the Front
  Cover's molding, the Sub-Plate's bar) is not a marking, and is dimmed.
- **How it is drawn** is Scene's (`Spotlight`), after the look (`EvidenceView`) has colored each
  part: lit parts as they are; a faded marking takes the color of the part it is engraved on, so
  it fades into it; every other part keeps a twentieth of its color and turns rougher. A dial is
  dark lines on a plate, so darkening the plate would hide the card's own scale, and darkening
  the other scales' lines would make them stand out more, not less. Dimmed parts are solid: they
  still cover what is behind them. Which parts a card lights is worked out once per card and
  options (`MechanismScene.spotlit`), not every frame. The web's core applies it to the parts it
  hands the page, after the look, as the Mac's frame does.
- **The readings** use the readings card's words (`Readings`); what only a card shows (the
  calendar's day, the Moon's and each planet's sign, the Callippic period, the Exeligmos sector)
  is worked out by `GuideCard.reading` for the card picked, so the readings card, built every
  frame, doesn't pay for it.

![The Saros card from the back: the Saros dial lit, the Metonic spiral's lines faded into the
Back Plate, the Metonic pointer and the case dark](guide-mode.png)

(`--render guide-mode.png --date 2026-12-15 --guide saros --size 900x600 --credit off`.)

## Files

The cards, what each lights and reads, `GuideCard`, and the file's reader, `GuideText`, in
Mechanism; the dimming, `Spotlight`, and its cache, `MechanismScene.spotlit`, in Scene; in the
App, the cards file, `GuideFile` (reading it from the bundle), the drawer, `GuideDrawer`, and the
`guide` command and `--guide` option through `ControlCommand`, `Viewer` and `LaunchOptions`.
`scripts/make-app.sh` copies the bundle that holds the cards file into the app. On the web, the
cards and a card's lines, `ShownGuide`, and the spotlight's code with the parts (`ShownView`), in
WebCore; the drawer, `buildGuide` and `showGuide` in `Web/index.html`; `Web/assemble-site.sh`
publishes the cards file.

Tests: `GuideCardTests` (the cards file, the reader, each card lighting its own dial),
`SpotlightTests` (lit, faded and dimmed parts, nothing moved, only engraving faded),
`GuideCommandTests` (the command,
the drawer turning it off, `--guide`, the bundled file), `ShownGuideTests` (the web's lines read
as the Mac's reply, the cards' list, codes refused). The core check (`Web/core/check.sh`) reads
the cards file in WebAssembly and checks the Saros card and its spotlight; the web renderer's check
draws the Saros card against the Mac's `--render --guide saros`.

## Known limits

- The back dials' inscriptions are one part, so the Metonic, Games and Exeligmos cards light all
  of them: the Games card shows the Metonic months' names lit too.
- A marking whose holder is dimmed is dimmed with it, dark on dark: the Parapegma's lines with
  every card but its own, the planets' synodic scales with every card but Planets, the calendar
  scale with every card but Calendar, the Age of the Moon scale and eclipse limits with every card but
  Moon, Sun and Parapegma, and the covers' inscriptions with every card.
- The Planets card lights Fragment D's plate in Venus's train and fades the letters on it, as
  any marking that isn't the card's.
- A card lights its pointer's whole train from the crank, so the crank's knob and b1 are lit with
  every card but Zodiac and General help.
- Dimmed parts aren't see-through: from the front, the Dial Plate and the rings cover the gears
  a card lights. See-through parts were dropped from the plan (owner, 2026-12-16).
- The Parapegma card reads the Sun's sign and degree, not which index letter it is at: that
  lookup is step 80c.
- The drawers themselves are checked by hand (computer use on the Mac's window, the built-in
  browser on the web), not by a test: the tests drive the commands they send.
- On a phone the face is fitted at the Mac's framing above the sheet, so a dial at the face's
  edge can still be partly cut off; drag to see the rest.
- The cards' wording is this project's own, checked against `docs/research.md`, the feature
  pages and `docs/history.md`, not reviewed by a specialist.

## Decisions

- **A card per dial, its text in one Markdown file the app loads** (owner, 2026-12-08, the plan's
  step 80), in our own words: Bruno et al.'s help menus [BRU2020] and [AUTH2019] are models for
  tone, not sources to copy.
- **A card is picked from the list, not by clicking a part** (owner, 2026-12-08): clicking a
  part to open its card is not wanted.
- **On a phone, a card fits its face above the sheet** (step 80b): centered on the whole
  screen, the Saros card lit a dial under the half-height sheet and showed the dimmed Metonic.
- **A link can open a card** (recommended, owner OK'd, 2026-12-16, step 80b): `guide=<card>`, as
  the Mac's `--guide`; never kept for the next visit, as the Mac doesn't keep it.
- **Dimmed, not hidden, and not see-through** (recommended, owner OK'd, 2026-12-15, step 80a):
  hiding the rest is One train's job; see-through parts were dropped (owner, 2026-12-16).
- **The back dial scales split by dial** (owner, 2026-12-15, step 80a), so a back card lights its
  own scale alone ([design-lock.md](design-lock.md#decisions)).
- **The dial's plate stays lit and its other engraving fades into it** (step 80a): with the plate
  dimmed, the card's own scale vanished into it; with the other scales dimmed, their lines stood
  out darker than the card's. Seen in renders of the Saros and Moon cards.
- **A twentieth of a dimmed part's color** (step 80a): a fifth left the Back Plate only a little
  darker than lit, by eye.
- **Closing the drawer turns the guide off** (step 80a): a spotlight with no card on screen would
  leave the machine dimmed for no reason the window shows. The guide isn't kept between launches,
  as One train isn't.
- **One cards file for both apps** (step 80b): the site publishes the Mac's `guide.md` through
  its link, `Web/guide.md`, never a copy. A new card also goes in `core.js`'s `GUIDE_CARDS`,
  or `CoreLayoutTests` fails.
- **Cards light parts by name** (step 80a): a part renamed in `Connections` drops out of the
  card that names it, unseen. A new card or title changes `GuideCard` and `guide.md` together
  (`GuideCardTests`).
- **Only engraved markings fade; solid parts fixed to a plate are dimmed** (recommended, owner OK'd, 2026-12-15).
  Step 80a faded every fixed part of the card's plate, on the claim that only engraving is
  fixed there. It isn't: the Front Cover's molding and the Sub-Plate's bar are fixed to the Dial
  Plate, and were drawn bright with every front card (the molding when the Front Cover is shown). The markings are now named
  (`Connections.markings`); a new engraved part is added there, or `SpotlightTests` fails. The
  sink floor's reconstructed half stays the plate's color.
- **The Moon card lights the true Sun's ring** (recommended, owner OK'd, 2026-12-15): its Age of the Moon scale is
  engraved on that ring, and on the dimmed ring it could not be read.
- **A marking that isn't the card's fades into whatever lit part holds it, a ring as a plate**
  (recommended, owner OK'd, 2026-12-15): with the Sun and Parapegma cards the Moon's scale and
  the eclipse limits take the true Sun ring's color, instead of standing out dark on it.
- **The rising of Sirius isn't a Moment** (recommended, owner OK'd, 2026-12-15): its index letter
  Ξ doesn't survive on the zodiac ([ideas.md](../ideas.md)).
