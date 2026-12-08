# Parked ideas

<!-- template:start intro -->
One line each, with what it relates to. Not part of the plan until promoted into `plan.md`
(`CLAUDE.md`, "How we work"). Bugs are in [bugs.md](bugs.md) and tiny changes in [tweaks.md](tweaks.md), not here.
Ideas promoted into the plan are marked **Planned: step N**; built ideas are deleted from here
(the feature page says what was built).
<!-- template:end intro -->

## The mechanism

- **Switchable reconstructions:** shared back gearing, different front modules (Freeth & Jones
  2012, Wright, Voulgaris et al.'s draconic gearing). Blocked by data: only the 2021 front has an
  open gear table ([research.md](research.md#disputes-and-alternative-reconstructions)).
- **Uneven zodiac** as a setting (Evans, Carman & Thorndike 2010; Carman & Evans 2019), against
  2021's even scale. ECT2010 (in hand) gives the measured zodiac marks against the calendar's
  days (its Table 1) and a fit to Hipparchus's solar theory.
- **Skipped days on the Metonic dial:** each 29-day month's cell names the day left out, at
  intervals of 64 or 65 days [F2008]; a reading of the day within the month, and the numbers on
  the cells (step 5 or later).
- **Eclipse glyph times** by the ZigZag Model [F2014; F2014-SI, in hand], tested to about
  2.5 h rms.

- **The rest of the 2021 Sun ring and center:** the Age of the Moon scale in days on the true
  Sun's ring, read by the Moon pointer (**Planned: Part 2, the inscriptions batch,** owner,
  2026-12-07), and the Earth's dome at the center [F2021 Fig. 7]. Left out of step 6b, which drew
  the ring, pointer and sphere only; step 7b drew the eclipse-limit triangles.
- **The zodiac's index letters** for the Parapegma [IAM2016 §3], with the Parapegma inscription
  (Part 2).
- **The planet rings' synodic scale marks and index letters** [F2021 Fig. 7]: a mark on each
  planet's ring where the Sun pointer stands at each synodic event (greatest elongations,
  stations, conjunctions, oppositions), with an index letter beside it pointing to the event's
  line of the Front Cover Inscription. The 2021 authors call the indexing "not provable" [F2021].
  **Planned: Part 2, the inscriptions batch,** with the Parapegma letters, the Age of the Moon
  scale and the Front Cover Inscription they index (owner, 2026-12-07).
- **True-sky overlay:** ghost markers on the front rings showing where the Sun, Moon and planets
  really were on the chosen date, and optionally the real eclipses beside the Saros glyphs, so the
  machine's errors are visible as it runs. Positions from published modern series (VSOP87 for the
  planets, ELP for the Moon), in `ModernSky` (step 8d), which the architecture test forbids
  Mechanism to import; it holds only mean motions and Keplerian orbits so far. Before about 500 BC
  the uncertainty in Earth's rotation (ΔT) blurs the Moon by a fraction of a degree (owner's
  request, 2026-12-06; Part 2).
- **Modern aids for the viewer's location** (owner, 2026-12-07): a city-level location, typed in
  or from macOS Location Services, never stored in the repository (it is public). It drives
  clearly labelled modern aids, not the machine: the gearing computes geocentric directions, so
  no dial or pointer changes with place. Dates and times in the local time zone (cheap); the
  glyph hours for the viewer's longitude (modest); which predicted lunar eclipses were visible
  there, the Moon above the horizon (needs more of `ModernSky`); the Parapegma's star dates for
  the viewer's latitude, with Part 2's inscriptions. Solar eclipse visibility isn't worth it
  (narrow tracks, eclipse geometry or NASA data for every date; only 210–149 BC is committed).
  Rejected: making the machine itself "work for" a place; its calendar and games are Greek
  customs, and recomputing them would make it a modern planetarium.

## Look

- **Ray tracing,** as in Lepine: bronze reflecting bronze, the stones' sparkle (Part 2).
- **Evidence view** (**Planned: step 11,** markings in batch 3)**:** a switch that colors every part by how well it is attested: survives (the
  30 gears of [F2021-SI Table S8]), forced by the evidence (the authors' "forced by the data":
  Metonic, Saros and lunar-anomaly gearing), or hypothetical (planet trains, Dragon Hand,
  Callippic gearing) [F2021-SI p.2]. Shows at a glance how much of the machine is reconstruction
  (owner's idea, 2026-12-06; Part 2). Extended to inscriptions and markings (owner, 2026-12-06:
  wanted): survivors in one tint, reconstructions in another, hypothetical parts flagged too.
  Data per item: which Metonic month names survive [J2020 Table 3], the 51 surviving eclipse
  glyphs and index letters [F2014], Fragment C's zodiac and calendar marks [CE2019; ECT2010],
  about 80 of the calendar holes [V2025-ZOD], 27 of the 30 surviving gears in Fragment A
  [F2021-SI p.1–2]. A field of the options value, so the command line and control channel have it.
- **Evidence-only preset** (**Planned: step 11**)**:** one click hides every hypothetical part (planets, Dragon Hand,
  Callippic gearing), leaving the front with the Sun and Moon only, as the Thessaloniki team's
  models include only what is proven [AUTH2019]. A companion to the evidence view.
- **Fragments in place:** the real fragments' scans (A, B, C, G-1, CC BY 4.0 [NYU-FRAG])
  superimposed on the model where they belong, semi-transparent, aligned to their gears. Needs
  each scan fitted into place; only those four fragments are scanned openly (owner's idea,
  2026-12-06; Part 2, after the evidence view).
- **Used patina:** slight darkening in recesses and wear on edges, as a working instrument would
  have; a material setting on the plain bronze.
- **The case and the Greek inscriptions:** front and back covers, month names, glyph letters,
  the Parapegma (Part 2). Modern readings of the inscriptions (mostly IAM2016) are used as facts
  with credit, like the numbers; their figures are never copied (owner, 2026-12-06).
- **The frame: the Main Plate and what holds the plates** (owner, 2026-12-07: Part 2, with the
  case). Nothing drawn holds b1, the back arbors or the front and back plates: there is no Main
  Plate, though F2021-SI describes it, with brackets on it holding down b1's rim and spacers
  riveted or soldered to it (F2021-SI Fig. S16). Adding it moves every depth on the back
  (`BackLayout.layerMiddles`), so it waits for the case.
- **Lettering: both** (owner, 2026-12-06): a setting switching between Greek capitals as
  inscribed and English labels and transliterations.
- **Guide mode** (**Planned: step 12**; owner, 2026-12-06: would like): a help mode that tints each dial region its own
  color (front: calendar ring, zodiac, Moon, planets; back: Metonic, Games, Saros, Exeligmos) and
  shows a side panel with one explanation card per dial in the matching color, plus General help,
  the other side's description, and Close. Modeled on Skoulatos & Brandl's digital model, the help
  menus the owner liked in [BRU2020 Figs. 12–13, PDF p.10]; its sidebar "Structure of the
  Antikythera Mechanism" (PDF p.17) is a plain outline of the dials, a base for the cards' wording.
  The cards' text is data the window shows, not text in UI code ("every action runs without the
  window"). Tone model: one short plain paragraph per dial, and a history timeline that could
  become an "about" card, as in [AUTH2019]; its wording is copyrighted, a model, not a source.
- **Remember settings between launches:** the Settings panel's choices kept for the next launch,
  the command line overriding them. Left out of step 8b so the command line and the window can't
  disagree about where a setting came from (owner, 2026-12-07).
- **Gear-train schematic** (**Planned: step 13**)**:** every train from b1 to each output as a flat diagram, as in Lin &
  Yan's models [BRU2020 Fig. 14]; an explanatory view beside the 3D model.

## Video

- **Carman & Di Cocco's moon-phase device drawn:** their four gears, two on eccentric axes
  linked by a pin-and-slot [CDC2016]. The setting already turns the phase sphere their way;
  step 7c draws only the 2021 pair (b0 and q1) and hides it with this setting.
- **A keyframed camera and date timeline** for videos, like Foldscape's timeline (Part 2; Part 1
  has a fixed or orbiting camera).

## Outreach and education

- Education piece: story, timeline, fun facts and images for lay readers. Sourced outline in
  docs/education/antikythera-education-outline.md (unverified; see its Status). Part 2 or later
  (owner, 2026-12-07).

## Working on the project

- **Re-anchored glyph dates in Mechanism, not the App** (**Planned: step 10**; batch-end review, step 9b): `Readout`'s
  `currentGlyph`, `nextGlyph` and `glyphLine` shift the Saros cycle and each eclipse date by the
  re-anchor's month shift themselves, a rule about what the dial reads. If `BackDials` ever
  re-anchors differently, the readout goes wrong with no Mechanism test noticing. Fix: give
  `EclipseGlyphs.cycle`, `fullMoon` and `newMoon` an `options:` and test them re-anchored against
  `BackDials`, as `EclipseGlyphsTests` does faithfully. A cleanup step.
- **Drawn gearing checked against the dials when re-anchored** (**Planned: step 10**; batch-end review, step 9b):
  `FrontGearingTests`' `followerPointsWhereTheRingDoes`, `trueSunFollowerPointsWhereThePointerDoes`
  and `superiorOutputPointsWhereTheRingDoes` run only faithful; `Reanchor` promises each ring
  stays a fixed angle off its follower when re-anchored; `ReanchorTests` checks this for the
  true Sun only, not the planets' followers and output gears (`FrontGearAngles`' starting angles
  come from `.standard`). Fix: add a re-anchored case built from fixed numbers. Adding it may show a fault: a step of its own.

## Not taken

Suggestions (from reviews, outside readers, earlier sessions) that were weighed and turned down,
each with the reason, so they aren't raised again without a new one.

- **Freeth's four-gear moon phase** as a setting: it gives exactly the two-gear output, so there
  is nothing to see (owner, 2026-12-06). Carman & Di Cocco's version of it is a setting.
- **Uneven tooth dividing:** the X-rays show it, but no paper gives it tooth by tooth, so it would
  be invented (owner, 2026-12-06).

## Not wanted

- **The whole reconstruction corroded "as found":** it would show something that never existed
  and read as a green mess; the evidence view and the fragments in place tell the same story
  honestly (owner, 2026-12-06).
