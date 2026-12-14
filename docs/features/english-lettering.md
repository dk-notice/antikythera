# Greek or English lettering

## What it does

A setting, Lettering, engraves the dials' words in Greek capitals as the plates have them (the
default) or in English. The English is what the edition's translation says [IAM2016 §3.4, §4.4],
cut in the same places, at the same height, in the same engraved style (a numeral, as the D-plate's ΜΕ, is written in digits):

| Where | Greek | English |
|---|---|---|
| Zodiac signs | ΚΡΙΟΣ … ΧΗΛΑΙ … ΙΧΘΥΕΣ | RAM, BULL, TWINS, CRAB, LION, MAIDEN, CLAWS, SCORPION, ARCHER, GOAT-HORNED, WATER-POURER, FISHES |
| Egyptian months (calendar ring) | ΘΩΘ … ΜΕΣΟΡΗ | THOTH … MESORE, as `EgyptianCalendar.monthNames` spells them |
| Age of the Moon scale | Α … ΚΘ | 1 … 29 |
| The D-plate's letters (under the Strap) | ΜΕ | 45 |
| Metonic months | ΦΟΙΝΙ / ΚΑΙΟΣ, split over a cell's lines | PHOINI / KAIOS, spelled letter by letter, split where the Greek is |
| Metonic and Games years | L with a Greek numeral (LΙΓ) | YR 13 |
| Skipped days | Greek numerals | Digits |
| Games dial | ΙΣΘΜΙΑ, ΟΛΥΜΠΙΑ, ΝΕΜΕΑ, ΝΑΑ, ΠΥΘΙΑ, ΑΛΙΕΙΑ | ISTHMIANS, OLYMPICS, NEMEANS, NAA, PYTHIANS, HALIEIA |
| Exeligmos dial | Η, ΙϚ | 8, 16 |
| Eclipse glyphs | Σ (Selene), Η (Helios), index letter (none in cells 214 and 219) | MOON, SUN, the index letter in Greek |

The four long inscriptions follow the setting too, each in its edition's translation, line by
line: the Back Plate Inscription in IJ2019's
([back-plate-inscription.md](back-plate-inscription.md), step 27i), the Back Cover, Front Cover
and Parapegma in IAM2016's ([back-cover-inscription.md](back-cover-inscription.md),
[front-cover-inscription.md](front-cover-inscription.md), [parapegma.md](parapegma.md), step 27j).
A line the edition doesn't translate (it prints only "…") keeps its Greek letters. The index
letters (on the glyphs, the zodiac, the planet rings, the Back Plate's index rows and the
Parapegma's lines) stay Greek in both settings, as the editions' translations print them.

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
  `exeligmosLettering`, `glyphMark`, and `FragmentD.letters` for the D-plate's numeral) takes a `LetteringLanguage`. It places the Greek line first,
  then swaps the words (`Lettering.saying`), so an English line stands exactly where its Greek line
  does, with its height and room. `EnglishLettering` holds the English words and their sources.
- **Month names are spelled, not looked up.** `EnglishLettering.transliterated` turns a name's
  Greek lines into Latin capitals by the usual scheme (θ th, φ ph, χ ch, ψ ps, η e, ω o, υ y but u
  after α, ε, ο or η, γ n before γ κ ξ χ), reading across the lines: ΔΩΔΕ | ΚΑΤΕ | ΥΣ gives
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
- **Each language built when first drawn.** `FrontDial` builds the front dials' words in both
  languages at launch; `MechanismScene` builds the back dials' words in a language the first time
  it is drawn, so the first switch to English pauses briefly and later ones are instant. Plate
  labels are fitted clear of both, so they don't move when the language changes (turning labels
  on builds both).

**The long inscriptions in English** (steps 27i, 27j). Each translation is typed line for line,
keyed by the code's line numbers: `BackPlateInscription.english` (IJ2019, CC BY 4.0) and
`IAM2016Translations` (CC BY-NC 4.0, in a file of its own, not under the project's MIT license:
`ASSETS.md`). `EnglishLettering.typed` reads a line: square brackets mark what the editors
restore, `·` a blank for text the edition leaves open or doesn't translate (its "…", "[…]",
"[nn]"), and the line is written in capitals. `EnglishLettering.fitted` places it:

- one line of text, not letter by letter, its ink starting where its Greek line's first read or
  restored letter stands (the Back Plate: its first letter's place less 0.45 mm; the others: half
  the letter gap inside it; the Parapegma: after the index letter and its blank);
- blanks the line starts with kept as room before the ink, half the capitals' height each
  (`blankWidth`), so a Parapegma line whose star is lost reads `Β ··· RISE IN THE EVENING. 11`
  with the gap, not `Β RISE …`;
- at the Greek's height where it fits its room (the Back Plate Inscription's: 1.6 mm on both
  blocks, where Fragment F's Greek is 2.0), squeezed along its length down to `squeezeFloor`
  (0.7, the dials' English floor) where it doesn't, smaller only past that;
- its room: the Back Plate's to the plate's edge; the covers' to the end of the Greek line's last
  place, so the English stands over the Greek it translates; the Parapegma's to its column's end.

The Front Cover's English is 1.7 mm, not the Greek's 2.0: its lines are 0.6 mm apart, and a
comma's tail (0.32 of the capitals' height below them) over a parenthesis (0.17 above) on the next
line touches at 2.0 (`FrontCoverInscription.englishLetterHeight`). Mechanism can't read fonts, so
the scene passes in `LetteringShape.inkExtent`. `MechanismScene` builds each of the four inscriptions in
a language the first time it is drawn, with its restored letters for the Bronze and By Evidence
looks: the English and the covers' are seldom shown, and building every inscription in both
languages took most of `--render`'s time (2.17 s before, 0.44 s after, the default front view,
measured 2026-12-13).

**The English is the editions'**, with only these changes, each in a comment by its table:

- Three misprints in IAM2016's English corrected to its own Greek: the Parapegma's "Hyades set in
  the evening. 24", where the Greek reads ΚΑ, 21 (IAM2016 p.86); the Front Cover's line 5 "4[6]2",
  where the Greek reads υ̅ξ̅β̅ whole, 462 read; its line 36 "as far as far as", once.
- The Parapegma's signs and stars by their names' meanings, as the zodiac's: GOAT-HORNED, BULL,
  TWINS, CLAWS, SCORPION, CRAB, LION; the stars from IAM2016's own table [IAM2016 §3.13]: LYRE,
  EAGLE (Aquila), BEAR-GUARD (Arcturus), DOG (Sirius); HYADES, PLEIAD, HYAD and ORION are the same
  in both. Its gloss "(i.e. Libra)" is left out with the Latin names.
- The edition's "]" and "[" at a broken line's ends are left out; a word restored past them is
  bracketed whole ("[greatest] elongation").
- The spelling is the edition's ("travelling"), as a quotation's is.

## Files

- `Sources/Mechanism/LetteringLanguage.swift`: `LetteringLanguage`, `EnglishLettering`,
  `Lettering.saying`, `Lettering.written(in:)`.
- `Sources/Mechanism/FrontDialLayout.swift`, `AgeOfTheMoonScale.swift`,
  `BackDialInscriptions.swift`, `GlyphMarks.swift`: each dial's words in either language.
- `Sources/Geometry/LetteringShape.swift`: the engraver's forms on Greek lines only;
  `FrontScalesShape.swift`: the front scales in either language.
- `Sources/Mechanism/BackPlateInscription.swift`: the Back Plate Inscription's English (step 27i).
- `Sources/Mechanism/IAM2016Translations.swift`: IAM2016's English for the other three (CC BY-NC
  4.0); `BackCoverInscription.swift`, `FrontCoverInscription.swift`,
  `ParapegmaInscription.swift`: each one's `englishLettering` (step 27j).
- `Sources/Mechanism/LetteringLanguage.swift`: `EnglishLettering.typed` and `fitted`, shared by
  all four.
- `Sources/Scene/`: `FrontDial.swift`, `MechanismScene.swift`, `FrontGearTrains.swift` (both languages' meshes).
- `Sources/AntikytheraApp/`: `Viewer.swift`, `ControlCommand.swift`, `LaunchOptions.swift`, `SavedSettings.swift`,
  `SettingsPanel.swift`, `AntikytheraApp.swift` (the View menu), `Movie.swift`.

- Tests: `EnglishLetteringTests` (month names spelled across their lines, lost letters carried
  letter for letter, YR, each dial against the edition's translation, each English line where its
  Greek is, the glyphs' MOON and SUN; `iam2016TranslationsAsCorrected`, `aLeadingGapIsKeptAsRoom`),
  `LongInscriptionEnglishTests` (the three IAM2016 inscriptions' English: starts, sizes, restored
  words, untranslated lines and index letters left Greek), `FrontDialWordsTests` (each sign's and
  month's name within its sector, either language), `BackInscriptionTests/englishCellLinesStayReadable`
  (no English cell line squeezed below 70%; the Greek's worst is 77%),
  `LetteringFontTests/englishLettersComeFromTheFontAsTheyAre` (an English 2 is the font's digit);
  run in both languages: `BackInscriptionTests`, `GlyphMarkTests/everyMarkStaysInsideItsCell`,
  `RingMarkingsTests/eachAgeOfTheMoonNumberIsInItsDay`, `MarkingSplitTests`,
  `BackCoverInscriptionTests`, `FrontCoverInscriptionTests`, `ParapegmaInscriptionTests`,
  `CutawayTests/everyDrawnMeshIsClosed`; the setting: `ControlChannelTests`,
  `LaunchOptionsTests/letteringIsGreekUnlessAskedFor`,
  `SavedSettingsTests/everySettingComesBackAtTheNextLaunch`; `ReferenceImageTests` (the Greek
  default unchanged). The Back Plate Inscription's English is tested on its own page
  ([back-plate-inscription.md](back-plate-inscription.md)).

## Known limits

- A partly lost word's lost letters are placed by proportion, not by meaning: CLAWS has no letter
  that matches Χ.
- The Front Cover's English is 15% smaller than its Greek, for its punctuation; its line 40, a
  short fragment, smaller still (1.59 mm).
- A leading blank's width is chosen (half the capitals' height), not measured: an English gap
  doesn't match the Greek's lost letters in length.
- Words don't stand over the Greek words they translate, only lines over lines: English word
  order and length differ.
- The layout drawings (`--layout`) are Greek only.
- The first switch to English, or the first time a cover or the labels are shown, pauses while
  that lettering is built (not measured on its own).
- Not verified by hand: how the Settings panel's segmented control and the View menu item look
  and feel, and whether the English reads well at a normal viewing distance.
- Not verified by eye: the Back Cover's Part I in English, mostly behind the gearing in renders
  (a cutaway cuts the cover too). Its lines are placed by the same code as Part II's, which reads
  well, and tested the same way.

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
- **The long inscriptions in their editions' English, line for line** (owner, 2026-12-10):
  IJ2019's for the Back Plate (step 27i), IAM2016's for the other three (step 27j), its CC BY-NC
  text in its own credited file (`IAM2016Translations.swift`), not under MIT. A line the edition
  leaves untranslated keeps its Greek letters, not a blank (owner, 2026-12-10, step 27j proposal).
- The Parapegma's signs and stars by their names' meanings, from IAM2016's own table, so Arcturus
  is BEAR-GUARD (owner, 2026-12-10). IAM2016's three misprints corrected to its own Greek, not
  copied (step 27j).
- The covers' English stands over its Greek line's span, from its first read or restored letter
  to its last place, not out to the plate's edge as the Back Plate's: the covers' lines are
  fragments broken at both ends (step 27j). The Front Cover's English at 1.7 mm
  (`englishLetterHeight`), not narrower spacing or punctuation dropped (step 27j).
