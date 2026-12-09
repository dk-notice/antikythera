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
- **Uneven zodiac** as a setting (**Planned: step 39**; Evans, Carman & Thorndike 2010; Carman & Evans 2019), against
  2021's even scale. ECT2010 (in hand) gives the measured zodiac marks against the calendar's
  days (its Table 1) and a fit to Hipparchus's solar theory.
- **Eclipse glyph times** (**Planned: step 37**) by the ZigZag Model [F2014; F2014-SI, in hand], tested to about
  2.5 h rms.

- **The rest of the 2021 Sun ring and center:** the Age of the Moon scale in days on the true
  Sun's ring, read by the Moon pointer (**Planned: step 26,** owner,
  2026-12-07), and the Earth's dome at the center [F2021 Fig. 7]. Left out of step 6b, which drew
  the ring, pointer and sphere only; step 7b drew the eclipse-limit triangles.
- **The zodiac's index letters** for the Parapegma [IAM2016 §3], with the Parapegma inscription
  (**Planned: step 26**).
- **The planet rings' synodic scale marks and index letters** [F2021 Fig. 7]: a mark on each
  planet's ring where the Sun pointer stands at each synodic event (greatest elongations,
  stations, conjunctions, oppositions), with an index letter beside it pointing to the event's
  line of the Front Cover Inscription. The 2021 authors call the indexing "not provable" [F2021].
  **Planned: step 26,** with the Parapegma letters, the Age of the Moon
  scale and the Front Cover Inscription they index (owner, 2026-12-07).
- **True-sky overlay** (**Planned: step 36**)**:** ghost markers on the front rings showing where the Sun, Moon and planets
  really were on the chosen date, and optionally the real eclipses beside the Saros glyphs, so the
  machine's errors are visible as it runs. Positions from published modern series (VSOP87 for the
  planets, ELP for the Moon), in `ModernSky` (step 8d), which the architecture test forbids
  Mechanism to import; it holds only mean motions and Keplerian orbits so far. Before about 500 BC
  the uncertainty in Earth's rotation (ΔT) blurs the Moon by a fraction of a degree (owner's
  request, 2026-12-06).
- **Modern aids for the viewer's location** (**Planned: step 38**; owner, 2026-12-07): a city-level location, typed in
  or from macOS Location Services, never stored in the repository (it is public). It drives
  clearly labelled modern aids, not the machine: the gearing computes geocentric directions, so
  no dial or pointer changes with place. Dates and times in the local time zone (cheap); the
  glyph hours for the viewer's longitude (modest); which predicted lunar eclipses were visible
  there, the Moon above the horizon (needs more of `ModernSky`); the Parapegma's star dates for
  the viewer's latitude, with step 26's Parapegma. Solar eclipse visibility isn't worth it
  (narrow tracks, eclipse geometry or NASA data for every date; only 210–149 BC is committed).
  Rejected: making the machine itself "work for" a place; its calendar and games are Greek
  customs, and recomputing them would make it a modern planetarium.

## Look

- **See-through parts** (owner asked, 2026-12-08): the renderer drawing parts translucent, so
  one train ([one-train.md](features/one-train.md)) shows with the rest ghosted around it, and the
  exploded and cutaway views (steps 19a, 19b) can show context too. Estimated at about one session
  as a small renderer step: see-through materials drawn after the solid ones, mixed with what's
  behind; overlapping see-through parts need weighted blended order-independent transparency
  (McGuire & Bavoil 2013) to avoid ordering flicker, and the coverage the renderer keeps in alpha
  for smooth edges must be kept apart from the parts' own see-through amount. The ray tracer
  (step 29) needs its own.
- **Screen callouts** (step 20b): each part's name in screen-sized text beside it, joined to it by
  a leader line, as in a technical drawing: readable at any zoom, unlike the stamped gear labels
  ([labels.md](features/labels.md)), whose letters are 0.6 to 1 mm (up to 3 mm on the plates). With about 70 gears they would
  crowd the view, so best for one train, or the parts near the pointer. The renderer has no 2D
  overlay yet; text drawn over the frame as the date caption is (`DateCaption`) is one way.
- **Ray tracing** (**Planned: step 29**)**,** as in Lepine: bronze reflecting bronze, the stones' sparkle.
- **The evidence view for inscriptions and markings** (**Planned: step 27**; owner, 2026-12-06:
  wanted): the parts' evidence view (step 11, [evidence-view.md](features/evidence-view.md))
  extended to the engraving, survivors in one tint, reconstructions in another, hypothetical
  marks flagged too. Data per item: which Metonic month names survive [J2020 Table 3], the
  surviving eclipse glyphs and index letters [F2014], Fragment C's zodiac and calendar marks
  [CE2019; ECT2010], about 80 of the calendar holes [V2025-ZOD].
- **Fragments in place:** the real fragments' scans (A, B, C, G-1, CC BY 4.0 [NYU-FRAG])
  superimposed on the model where they belong, semi-transparent, aligned to their gears. Needs
  each scan fitted into place; only those four fragments are scanned openly (owner's idea,
  2026-12-06; **Planned: step 31**).
- **Used patina** (**Planned: step 30**)**:** slight darkening in recesses and wear on edges, as a working instrument would
  have; a material setting on the plain bronze.
- **The Greek inscriptions:** the Parapegma and the Front Cover's text (**Planned: step 26**; the
  glyphs, months, the dials' words and the Back Plate and Back Cover Inscriptions are drawn). Modern readings of the inscriptions (mostly IAM2016) are used as facts
  with credit, like the numbers; their figures are never copied (owner, 2026-12-06).
- **IJ2019's reading of the Back Plate Inscription** (owner, 2026-12-09: IAM2016's kept): Iversen
  & Jones's newer edition [IJ2019] adds a line (its 20, a barred Δ) and reads a barred Ω before
  the symbol in its line 31, and no Ψ in its line 38. The barred Ω is a glyph with only a lunar
  prediction in F2014's Eclipse Year Model, which the dial draws; IJ2019 revises the glyph scheme
  to match. Worth offering only with that revised scheme, as an alternative reconstruction.
- **Reading a cover on its own** (step 25c): the Back Cover Inscription faces the back plate, so
  from the front the gearing hides part of it, and from the back it can't be seen
  ([back-cover-inscription.md](features/back-cover-inscription.md)). A flat drawing of a cover's
  inscribed face (`--layout --face back-cover`, as the back face's), or the cover shown on its
  own taken off and turned round, would let it be read whole.
- **A whole-face Front Cover** (owner, 2026-12-08: parked, to look at again with step 26): the
  Front Cover over the whole front, the Parapegma Plates too, as an alternative to the 2021
  model's dial-only cover (step 23b, [case.md](features/case.md)). The evidence doesn't settle
  which it was [FJ2012 §1.4.1; F2021-SI §2.4.2 cites the debate]; the 2021 authors size theirs
  from the Front Cover Inscription's 49 lines fitting a 128.8 mm plate. Worth offering only once
  the inscription is drawn and the space it needs is known.
- **Lettering: both** (**Planned: step 27**; owner, 2026-12-06): a setting switching between Greek capitals as
  inscribed and English labels and transliterations.
- **Guide mode** (**Planned: step 41**, as a spotlight and cards; owner, 2026-12-06: would like): a help mode that tints each dial region its own
  color (front: calendar ring, zodiac, Moon, planets; back: Metonic, Games, Saros, Exeligmos) and
  shows a side panel with one explanation card per dial in the matching color, plus General help,
  the other side's description, and Close. Modeled on Skoulatos & Brandl's digital model, the help
  menus the owner liked in [BRU2020 Figs. 12–13, PDF p.10]; its sidebar "Structure of the
  Antikythera Mechanism" (PDF p.17) is a plain outline of the dials, a base for the cards' wording.
  The cards' text is data the window shows, not text in UI code ("every action runs without the
  window"). Tone model: one short plain paragraph per dial, and a history timeline that could
  become an "about" card, as in [AUTH2019]; its wording is copyrighted, a model, not a source.
- **Gear-train schematic** (**Planned: step 42**)**:** every train from b1 to each output as a flat diagram, as in Lin &
  Yan's models [BRU2020 Fig. 14]; an explanatory view beside the 3D model.

## Video

- **Carman & Di Cocco's moon-phase device drawn** (**Planned: step 34**)**:** their four gears, two on eccentric axes
  linked by a pin-and-slot [CDC2016]. The setting already turns the phase sphere their way;
  step 7c draws only the 2021 pair (b0 and q1) and hides it with this setting.
- **A keyframed camera and date timeline** (**Planned: step 33**) for videos, like Foldscape's
  timeline (Part 1 has a fixed or orbiting camera).

## Outreach and education

- Education piece: story, timeline, fun facts and images for lay readers. Sourced outline in
  docs/education/antikythera-education-outline.md (unverified; see its Status). Not scheduled;
  its outline can feed step 41's cards (owner, 2026-12-07).

## Not taken

Suggestions (from reviews, outside readers, earlier sessions) that were weighed and turned down,
each with the reason, so they aren't raised again without a new one.

- **Freeth's four-gear moon phase** as a setting: it gives exactly the two-gear output, so there
  is nothing to see (owner, 2026-12-06). Carman & Di Cocco's version of it is a setting.
- **Uneven tooth dividing:** the X-rays show it, but no paper gives it tooth by tooth, so it would
  be invented (owner, 2026-12-06).
- **One moment-rounding grid in Mechanism, used by runs, the crank and movie frames** (fresh-eyes
  review, step 14): after the arithmetic was made to divide out common factors first, a moment
  far finer than any grid the App uses works at AD 999,999
  (`FractionTests/fineMomentsAtTheEndOfTheRangeDontOverflow`), so the grids no longer guard
  against overflow and a shared one would add a rule without a need.
- **`SavedSettingsTests` comparing the whole options value after a relaunch** (fresh-eyes review,
  step 14): `SavedSettings.remember` now lists every command instead of a `default`, so the
  compiler makes a new command be sorted there; the test's hand-kept list stays.
- **Placing the lower rail, rivet, catch bearings and the moulding's bottom from the lower
  Parapegma Plate's edge, with mesh checks** (fresh-eyes review, step 24): they are the top ones
  mirrored, which is exact because the Dial Plate is defined centered on b1
  (`FrontLayout.dialPlate`, ±(dialRadius + dialMargin)) and `CaseTests` checks its edges; the
  bottom wall's fault came from the back plate, which isn't centered, and is now placed from its
  own edge and checked as drawn (`CaseShapeTests`).
- **Flicker along the case's slab seams in a cutaway** (fresh-eyes review, step 24, a 40%
  suspicion): a cut through the top wall's slots, `--cutaway half --cut-angle 0`, rendered from
  the front, shows no lines along the seams.

## Not wanted

- **The whole reconstruction corroded "as found":** it would show something that never existed
  and read as a green mess; the evidence view and the fragments in place tell the same story
  honestly (owner, 2026-12-06).
