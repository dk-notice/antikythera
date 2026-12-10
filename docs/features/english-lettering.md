# Greek or English lettering

## What it does

A setting, Lettering, engraves the dials' words in Greek capitals as the plates have them (the
default) or in English. The English is what the edition's translation says [IAM2016 §3.4, §4.4],
cut in the same places, at the same height, in the same engraved style:

| Where | Greek | English |
|---|---|---|
| Zodiac signs | ΚΡΙΟΣ … ΧΗΛΑΙ … ΙΧΘΥΕΣ | RAM, BULL, TWINS, CRAB, LION, MAIDEN, CLAWS, SCORPION, ARCHER, GOAT-HORNED, WATER-POURER, FISHES |
| Egyptian months (calendar ring) | ΘΩΘ … ΜΕΣΟΡΗ | THOTH … MESORE, as `EgyptianCalendar.monthNames` spells them |
| Age of the Moon scale | Α … ΚΘ | 1 … 29 |
| Metonic months | ΦΟΙΝΙ / ΚΑΙΟΣ, split over a cell's lines | PHOINI / KAIOS, spelled letter by letter, split where the Greek is |
| Metonic and Games years | L with a Greek numeral (LΙΓ) | YR 13 |
| Skipped days | Greek numerals | Digits |
| Games dial | ΙΣΘΜΙΑ, ΟΛΥΜΠΙΑ, ΝΕΜΕΑ, ΝΑΑ, ΠΥΘΙΑ, ΑΛΙΕΙΑ | ISTHMIANS, OLYMPICS, NEMEANS, NAA, PYTHIANS, HALIEIA |
| Exeligmos dial | Η, ΙϚ | 8, 16 |
| Eclipse glyphs | Σ (Selene), Η (Helios), index letter | MOON, SUN, the index letter in Greek |

The Back Plate Inscription follows the setting too, in IJ2019's translation line by line
([back-plate-inscription.md](back-plate-inscription.md), step 27i); the other three long
inscriptions stay Greek until step 27j. The index letters (on the glyphs, the zodiac, the planet
rings and the inscriptions' index rows) stay Greek in both settings, as the editions' translations
print them.

## How to use it

Settings panel → Lettering → Greek or English; or View → English Lettering. The choice is kept
for the next launch. Without the window:

```
.build/release/Antikythera --render back.png --date -204-05-12 --view back --lettering english
scripts/control.sh lettering english
```

`--lettering greek|english` works with the window, `--render` and `--video`; `--readout`,
`--glyphs` and `--layout` refuse it (the layout drawings stay Greek).

## How it works

- **Mechanism holds the words.** Each function that places a dial's words
  (`FrontDialLayout.signLettering`, `monthLettering`, `AgeOfTheMoonScale.lettering`,
  `BackDialLayout.monthLettering(cell:)`, `skippedDayLettering`, `gamesLettering`,
  `exeligmosLettering`, `glyphMark`) takes a `LetteringLanguage`. It places the Greek line first,
  then swaps the words (`Lettering.saying`), so an English line stands exactly where its Greek line
  does, with its height and room. `EnglishLettering` holds the English words and their sources.
- **Month names are spelled, not looked up.** `EnglishLettering.transliterated` turns a name's
  Greek lines into Latin capitals by the usual scheme (θ th, φ ph, χ ch, ψ ps, η e, ω o, υ y but u
  after a vowel, γ n before γ κ ξ χ), reading across the lines: ΔΩΔΕ | ΚΑΤΕ | ΥΣ gives
  DODE | KATE | US. Each Greek letter knows which Latin letters it became, so a lost letter stays
  lost letter for letter (Φ̣[οινι-] gives PH read, OINI restored).
- **Words for words keep their share of what is lost.** Where a word replaces a word (CLAWS for
  ΧΗΛΑΙ) or digits replace a numeral, a line lost whole stays lost whole, a line read whole stays
  read, and a partly lost line has its letters lost as far along as the Greek's were. The evidence
  view's tint shows them as it shows the Greek.
- **An English 2 is a digit.** The Greek lettering draws the papers' "2" as a hooked alpha
  ([lettering.md](lettering.md)). Each line carries its language (`Lettering.language`), and
  `LetteringShape` uses the engraver's forms only on Greek lines, so "24" on the Age of the Moon
  scale is the font's 2 and 4.
- **Corners kept clear in the Metonic cells.** A straight line's ends reach farther out than its
  middle, toward the next turn's slot. Greek lines are short and never touch it, but wider English
  ones would. In English, `cellLettering(cornersInside:)` narrows each cell line until its top
  corners keep `engravingClearance` from the slot.
- **The scene builds both.** `FrontDial` and `MechanismScene` build every dial word's mesh in both
  languages at launch, and draw the one the setting picks, so switching is instant. Plate labels
  are fitted clear of both, so they don't move when the language changes.

## Files

- `Sources/Mechanism/LetteringLanguage.swift`: `LetteringLanguage`, `EnglishLettering`,
  `Lettering.saying`, `Lettering.written(in:)`.
- `Sources/Mechanism/FrontDialLayout.swift`, `AgeOfTheMoonScale.swift`,
  `BackDialInscriptions.swift`, `GlyphMarks.swift`: each dial's words in either language.
- `Sources/Geometry/LetteringShape.swift`: the engraver's forms on Greek lines only;
  `FrontScalesShape.swift`: the front scales in either language.
- `Sources/Mechanism/BackPlateInscription.swift`: the Back Plate Inscription's English (step 27i).
- `Sources/AntikytheraApp/`: `FrontDial.swift`, `MechanismScene.swift` (both languages' meshes),
  `Viewer.swift`, `ControlCommand.swift`, `LaunchOptions.swift`, `SavedSettings.swift`,
  `SettingsPanel.swift`, `AntikytheraApp.swift` (the View menu), `Movie.swift`.

## How it was checked

- `EnglishLetteringTests`: every Metonic month's narrow, wide and short lines spell its name as
  `MetonicCalendar` writes it; each Greek letter's Latin letters; lost letters carried into
  English in all 235 cells (cell 1: PHOINI's OINI restored); YR in each year's first month only;
  each dial's English against the edition's translation; each English line where its Greek line
  is, marked English (the index letters left Greek); the glyphs' MOON and SUN with the Greek index
  letter, even a Σ; a word for a word keeping its share of what is lost.
- Run in both languages: `BackInscriptionTests` (every month inside its cell and clear of both
  slots, the skipped days, the Games and Exeligmos dials, the small dials clear of the
  skipped-day strip), `GlyphMarkTests/everyMarkStaysInsideItsCell`,
  `RingMarkingsTests/eachAgeOfTheMoonNumberIsInItsDay`, `MarkingSplitTests` (surviving and lost
  letters make the whole line).
- `BackInscriptionTests/englishCellLinesStayReadable`: no English cell line squeezed below 70% of
  its width (the Greek's worst is 77%).
- `FrontDialWordsTests`: each sign's and month's name, either language, within its sector and
  band, measured on the letters' outlines.
- `LetteringFontTests/englishLettersComeFromTheFontAsTheyAre`: every English character is a glyph
  of the font, and an English line's 2 is the font's digit.
- `ControlChannelTests`, `LaunchOptionsTests/letteringIsGreekUnlessAskedFor`,
  `SavedSettingsTests/everySettingComesBackAtTheNextLaunch`: the command, the option and the
  saved setting.
- `ReferenceImageTests` unchanged: the Greek default draws as before.
- Rendered both faces in both languages and looked: every word in its place. This caught the
  hooked alpha drawn for English 2s, and showed "YEAR 2" squeezed to 55% in cell 14, hence "YR"
  (one-off, step 27h).
- The live window (`--control`): `lettering english`, captures of both faces, the tint showing
  THOTH and MESORE (unread) in blue and CLAWS in bronze, `lettering latin` refused (one-off,
  step 27h).
- The Back Plate Inscription's English: its own page's tests and checks
  ([back-plate-inscription.md](back-plate-inscription.md), step 27i).

## Not checked

- How the Settings panel's segmented control and the View menu item look and feel (by hand).
- Whether the English reads well at a normal viewing distance (by eye).

## Known limits

- A partly lost word's lost letters are placed by proportion, not by meaning: CLAWS has no letter
  that matches Χ.
- The Back Cover, Front Cover and Parapegma inscriptions are Greek in both settings until step 27j.
- The layout drawings (`--layout`) are Greek only.
- Both languages' meshes for the dials' words and the Back Plate Inscription are built at launch, twice what Greek alone needs
  (launch time not measured).

## Decisions

- Two choices, Greek and English; the zodiac by its Greek names' meanings, not the Latin names:
  the Claws were not yet Libra, and the Latin names belong in the readout and the guide (owner,
  2026-12-10, step 27h proposal).
- The English comes from the edition's own translation where it gives one (the festivals'
  Isthmians, Olympics…; Moon, Sun; "Year"), the months spelled from the Greek. Not a translation
  of our own (owner, 2026-12-10).
- "YR", not the edition's "Year": "YEAR 2" would be squeezed to 55% of its width at the top of a
  Metonic cell (step 27h).
- The language is passed beside the reconstruction options, not in them: it changes how the
  machine is shown, not the reconstruction, so it is not one of the alternatives that "Pure 2021"
  lists (step 27h).
- A Greek line's index letters stay Greek and marked Greek, so their Θ is still drawn dotted
  (step 27h). The index letters stay Greek in English mode everywhere, the inscriptions' index
  rows too (owner, 2026-12-10, step 27i proposal).
