# Antikythera Mechanism: project research brief

Compiled 2026-12-06.

Everything gathered before step 0 for building a real-time, date-driven Metal model of the Antikythera Mechanism the way [Lepine](https://github.com/dk-notice/lepine) models a watch movement. All gear counts for the recommended reconstruction are sourced and their ratios verified; the gaps left are drawing details and owner decisions. Sources are cited by short tags like \[F2021-SI\]; the full list with links and licences is in [Sources](#sources) at the end.

## At a glance

Build the Freeth et al. 2021 reconstruction \[F2021, F2021-SI\]: the only one whose every gear train is openly published. It has 69 gears: 30 survive, 5 more are reconstructed behind the main wheel, 34 in front of it.

| Item | Value |
| --- | --- |
| Goal | Real-time Metal rendering of the whole mechanism, every part positioned from the input date through real gear ratios |
| Reconstruction | Freeth et al. 2021 (front Cosmos) + Freeth et al. 2006/2008 back gearing, as the 2021 paper adopts |
| Input | A date. Main drive wheel b1 = 1 turn per (mean) year; year = 365¼ days via the leap-day scheme \[F2021-SI p.53\] |
| Outputs, front | Zodiac, Egyptian calendar, mean and true Sun, Moon position and phase, Mercury, Venus, Mars, Jupiter, Saturn rings, Dragon Hand (nodes), Date pointer |
| Outputs, back | Metonic spiral (5 turns), Callippic, Olympiad, Saros spiral (4 turns), Exeligmos |
| Platform | Mac (M4 Max); reuses Lepine's gear engine and Metal ray tracer. Linux/4090 not needed |
| Licence of data | 2021 paper and SI: CC BY 4.0. Numbers are facts; don't copy figures or the CC BY-NC videos into the app |

**Principles carried over from Lepine**

- Every angle is a pure function of the date; nothing accumulates frame to frame.
- Gear ratios as exact fractions. Several wheels turn a non-integer number of times per year, so angles need rational arithmetic, not floats stepped in time.
- Tests check against published facts and the real sky, not the code's own constants.
- Every number in code cites its source tag from this document.

**A key difference from Lepine:** a watch is right by design; this machine was wrong in specific, published ways. The strongest tests prove the app is wrong in exactly those ways and no others (see Testing).

## Owner decisions

These are the owner's to make; none is settled by the evidence. Recommendations are marked, not presumed.

| Decision | Options | Trade-off | Suggested |
| --- | --- | --- | --- |
| Time behaviour | Faithful (gears run continuously from the epoch) / Re-anchored to a chosen date / Both, switchable | Faithful shows the real machine's drift: by today about 7 days on the Metonic dial (7.2 days by AD 2026, step 8d), and 2–19° of mean-motion drift on the planets (from the Tables S5–S6 rates over \~2,230 years), on top of their epicyclic errors. Re-anchored looks right for tonight's sky but hides the drift | Both, with faithful as the reference the tests use (built in step 8d: re-anchoring repeats the 205 BC setup on the chosen date, owner, 2026-12-07) |
| Calendar ring | 365 holes (as the 2021 model: movable Egyptian calendar, stepped back a day each leap year) / 354 (lunar calendar, later studies) / Switch | 365 is the model as published; 354 is better supported by hole counts since 2020 \[BTDR2020, WB2024\] but changes what the ring means | Switch, default 365 (owner, 2026-12-06); 354 labelled a correction to the 2021 model |
| Epoch | 205 BC / 178 BC | 205 BC is the majority view, reached independently twice \[F2014, CE2014, J2020\]; 178 BC is a minority preprint \[VVL2022\] | 205 BC |
| Dragon Hand (nodes) | Include / Omit / Optional | No physical evidence; the authors call it an option \[F2021-SI §6.2.5\] | Optional, on by default as in the 2021 model, labelled hypothetical (owner, 2026-12-08) |
| Planets | 2021 rings / hide / alternatives later | All five front trains are reconstructions; Venus best supported (Fragment D) | 2021 rings, labelled hypothetical |
| Planet calibration date | Any date | The original was calibrated to the sky on a chosen date, in whole-tooth steps \[FJ2012 §3.9\] | 205 BC epoch, so all outputs share one start |
| Tooth quantization of calibration | Exact / Whole-tooth steps (one tooth of the pin gear: 5.1° to 18° on the 2021 trains, step 7a) | Whole-tooth is how the original could be set; exact is cleaner | Whole-tooth by default; exact as an alternative, an idealization (owner, 2026-12-08) |
| Test strictness | Two-sided (fail if too accurate too) / One-sided | Two-sided catches a hidden modern ephemeris; needs error bands, partly unsourced | Two-sided where bands are sourced |
| Case size | 315 × 190 × 100 mm \[F2006\] / about 330 × 180, more than 80 deep \[IAM2016 §1.1\] / 34 × 18 × 9 cm (Wikipedia) | All estimates; the plates' size is measured \[IAM2016 §1.5 (9)\] | The plates' face plus 6.0 mm walls \[P1974 p.15\], 183 × 326.5 mm (step 50; 4 mm \[J2017\] from step 23a) |

## The mechanism

A hand-cranked bronze box: a contrate input gear a1 turns the main drive wheel b1 once per year. Gearing behind b1 drives the back dials and the Moon; epicyclic gearing in front of b1 drives the Sun, planets and nodes. Only about a third survives, in 82 fragments; 27 of the 30 surviving gears are in Fragment A \[F2021-SI p.1–2\].

**Front face (Cosmos display)** \[F2021-SI pp.5–10, 52–53\]

- Outer rings: a zodiac scale (360°) and a movable Egyptian calendar scale (365 days in the 2021 model), with a Parapegma (star calendar) inscribed above and below.
- Concentric output rings, inside out, in the "customary cosmological order": Moon, Mercury, Venus, Sun, Mars, Jupiter, Saturn. Planets are "little spheres" on rings; the Sun a golden sphere with a ray pointer; the Moon a \~6 mm half-black, half-silver phase sphere on a pointer \[BCI lines 15–25, via F2021-SI\].
- Dragon Hand (hypothetical, double-ended) for the lunar nodes; Date pointer on an outermost date ring.
- Nine nested coaxial output tubes on the central axis.
- Structure in front of b1: four short pillars carry the Strap (gearing for mean Sun, nodes, Mercury, Venus between b1 and Strap, nine layers in 15.0 mm); four long pillars carry the Circular Plate (true Sun, Mars, Jupiter, Saturn, five layers in 9.7 mm).

**Back face** \[F2006, F2008-SI\]

- Upper: Metonic spiral, 5 turns, 235 month cells (19 years), with a Callippic subsidiary dial (76 years, hypothetical, no physical evidence) and an Olympiad dial (4 years, anticlockwise, sectors tilted \~8°).
- Lower: Saros spiral, 4 turns, 223 month cells with eclipse glyphs (type, time, index letter), and an Exeligmos subsidiary dial (adds 8 h per Saros).
- Each quarter-turn of the Saros pointer is one Full Moon Cycle, so its angle within a turn shows the Moon's apparent size at an eclipse \[F2008-SI §4.7\].

**Evidence grades, in the authors' own words:** Metonic, Saros and lunar-anomaly gearing are "forced by the data"; the Callippic dial a strong conjecture with no physical evidence \[F2021-SI p.2\]; the Venus and Mercury trains "strongly indicated" by Fragment D \[F2021 p.10; F2021-SI p.49\], Mercury's assessed as "very good" \[F2021-SI p.49\]; the Dragon Hand a hypothetical addition with no direct physical evidence \[F2021 p.6\].

## Surviving gears

All 30 surviving gears, measured on the 2005 X-ray CT. Teeth, pitch radius, thickness and module are the final 2021 values \[F2021-SI Table S8, p.23\]; the last two columns are the 2006 CT best fit and limits, i.e. how sure the count is \[F2006-SN Notes 3, p.14\]. Mean module 0.495; teeth are roughly triangular. Use each gear's own module: b1's is 0.578, not 0.5.

| Gear | Teeth | Pitch r (mm) | Thick (mm) | Module | Meshes with | 2006 best fit | 2006 limits |
| --- | --- | --- | --- | --- | --- | --- | --- |
| a1 | 48 (contrate) | – | – | – | b1 | 48 | definite |
| b1 | 223 | 64.4 | 2.7 | 0.578 | a1 | 223 | 223/224 |
| b2 | 64 | 15.3 | 2.3 | 0.479 | c1, l1 | 64 | 64–66 |
| b3 | 32 | 8.7 | 1.3 | 0.546 | e1 | 32 | definite |
| c1 | 38 | 9.8 | 1.5 | 0.517 | b2 | 38 | 38/39 |
| c2 | 48 | 10.7 | 1.3 | 0.447 | d1 | 47/48 | 47–49 |
| d1 | 24 | 5.4 | 2.4 | 0.452 | c2 | 24 | definite |
| d2 | 127 | 31.2 | 1.3 | 0.491 | e2 | 127 | definite |
| e1 | 32 | 9.2 | 1.3 | 0.572 | b3 | 32 | definite |
| e2 | 32 | 7.4 | 1.0 | 0.465 | d2 | 32 | definite |
| e3 | 223 | 51.9 | 1.4 | 0.466 | (m3) | 220–225 | 217–235 |
| e4 | 188 | 49.5 | 1.5 | 0.526 | f1 | 187–191 | 180–192 |
| e5 | 50 | 12.6 | 0.5 | 0.505 | k1 | 52 | 50–52 |
| e6 | 50 | 13.4 | 0.6 | 0.536 | k2 | 50 | 49/50 |
| f1 | 53 | 13.2 | 1.3 | 0.499 | e4 | 53 | 53/54 |
| f2 | 30 | 7.8 | 1.2 | 0.522 | g1 | 30 | definite |
| g1 | 54 | 13.9 | 1.5 | 0.513 | f2 | 54 | 54–56 |
| g2 | 20 | 4.5 | 1.6 | 0.451 | h1 | 20 | definite |
| h1 | 60 | 13.4 | 1.0 | 0.445 | g2 | 60–64 | 60–64 |
| h2 | 15 | 3.4 | 1.4 | 0.454 | i1 | 15 | definite |
| i1 | 60 | 12.9 | 1.2 | 0.429 | h2 | 60 | 59–62 |
| k1 | 50 | 13.0 | 0.6 | 0.519 | e5 | 49/50 | 48–51 |
| k2 | 50 | 13.5 | 0.5 | 0.541 | e6 | 50 | 48–52 |
| l1 | 38 | 8.6 | 1.5 | 0.455 | b2 | 38 | definite |
| l2 | 53 | 12.9 | 1.5 | 0.487 | m1 | 53 | definite |
| m1 | 96 | 24.1 | 2.0 | 0.503 | l2 | 96/97 | 96–99 |
| m2 | 15 | 3.9 | 1.8 | 0.514 | (n1) | 15 | definite |
| o1 | 60 | 12.5 | 1.1 | 0.417 | (n3) | 60 | 57–61 |
| q1 | 20 (contrate) | 5.3 ± 0.2 (outer) \[F2006-SN Notes 3, p.14\] | – | – | – | 20 | definite |
| r1 | 63 | 16.4 | 1.6 | 0.521 | (Venus idler 26) | 63 | definite |

Meshing partners in brackets are hypothetical gears. Tip and root radii are also in Table S8 (e.g. b1 65.0 / 63.8 mm). r1 is the Fragment D gear; 61 of its teeth survive, which fixes 63 \[FJ2012 p.\~38; F2021-SI p.35\]. Where 2006 and 2021 differ (e5: best fit 52 in 2006, 50 in 2021), the 2021 count is the one the model uses. One size is read against the table's print: Table S8 gives f1's outer radius as 12.9 mm and its inner as 13.6, the outer the smaller, with pitch 13.2 and module 0.499. The app draws the two swapped, tips 13.6 and roots 12.9, which the table's own pitch and module fit, and which Fragment A's CT bears out (2026-12-11, "Depths and places on the CT" below): f1's tips are 13.5 to 13.8 mm out and e and f 62.3 mm apart. The 2006 table has inner 13.6, outer 14.6 and tips at 14.0 ± 0.2 on average \[F2006-SN Notes 3, p.14\]; step 31 drew that size, taking 12.9 for a misprint, before the CT was read for it (owner, 2026-12-11; step 34).

## Gear trains

Notation \[F2021-SI §4.1\]: fixed gear first; "\~" meshes; "+" same arbor; "⊕" pin-and-slot or pin-and-follower. Convention: rotation clockwise as seen from the front is positive. Laws used throughout: meshing gears g1, g2 satisfy g1·ω(g1) + g2·ω(g2) = 0; on an epicyclic table S, ω(g) = ω(g|S) + ω(S). Every ratio below was recomputed exactly with fractions in this research.

### Back trains and the Moon (rates in turns per year, b1 = 1)

| Output | Train | Rate | What it means |
| --- | --- | --- | --- |
| Moon, sidereal | b2 64 \~ c1 38; c2 48 \~ d1 24; d2 127 \~ e2 32 | 254/19 | 254 sidereal months in 19 years |
| Lunar anomaly | on e3/e4 table: e5 50 \~ k1 50 ⊕ k2 50 \~ e6 50; then e1 32 \~ b3 32 to the front | variable | Pin-and-slot on axes about 1.1 mm apart \[F2006\]; models the Moon's varying speed |
| Metonic (axis n) | b2 64 \~ l1 38; l2 53 \~ m1 96; m2 15 \~ n1 53\* | 5/19 | 5 spiral turns per 19 years |
| Olympiad | Metonic, then n3 57\* \~ o1 60 | 1/4 | 4-year dial, anticlockwise \[F2008-SI §3.6\] |
| Callippic | Metonic, then n2 15\* \~ p1 60\* + p2 12\* \~ 60\* | 1/76 | 76-year dial (hypothetical) |
| Saros (axis g) | … m1 arbor m3 27\* \~ e3 223; e4 188 \~ f1 53; f2 30 \~ g1 54 | 940/4237 | 4 turns per 223 synodic months, exactly |
| Exeligmos (axis i) | Saros, then g2 20 \~ h1 60; h2 15 \~ i1 60 | 235/12711 | Exactly 1/12 of the Saros rate |

\* hypothetical gears, from the 2008 revised gearing diagram \[F2008-SI Fig.14, p.22\]; n1/n2/p1/p2 were Wright's proposals \[F2006-SN Notes 3\]. Moon phase: a two-gear differential subtracting the Sun from the Moon, with input b0 20\* from the mean Sun \[F2021-SI §6.2.4; disputed, see Disputes\].

### Front trains (2021 Cosmos) \[F2021-SI Figs. S21, S23, pp.48, 51\]

| Output | Train | Mult. | Period relation (synodic cycles, years) | Mounted |
| --- | --- | --- | --- | --- |
| Mean Sun | bar and tube on Spoke D block | – | 1 | b1 |
| Nodes (Dragon Hand) | 49 \~ 62 + 64 \~ 48 | ×32 | output −5/93 turns/yr (18.6 yr) | b1, Spoke B bearing at 27.0 mm |
| Mercury | 51 \~ 72 + 89 \~ 40 \~ 20 ⊕ follower | ×3 | (1513, 480) | b1, Spoke A flat at 31.6 mm |
| Venus | 51 \~ 44 + 34 \~ 26 \~ 63 ⊕ follower | ×6 | (289, 462), read on the Front Cover Inscription | b1, Spoke C; 63 = Fragment D gear r1 |
| True Sun | 56 \~ 52 \~ 56 ⊕ follower | ×56 | (1, 1) | Circular Plate |
| Mars | 56 \~ 64 + 38 \~ 40 \~ 71 ⊕ 80 \~ 80 | ×16 | (133, 284), Babylonian ACT 500 | Circular Plate |
| Jupiter | 56 \~ 64 + 45 \~ 40 \~ 43 ⊕ 65 \~ 65 | ×8 | (315, 344) | Circular Plate |
| Saturn | 56 \~ 52 + 61 \~ 40 \~ 68 ⊕ 86 \~ 86 | ×8 | (427, 442), read on the Front Cover Inscription | Circular Plate |

Checks: 51·89/(72·20) = 1513/480; 51·34/(44·63) = 289/462; 1 − 49·64/(62·48) = −5/93; 56·38/(64·71) = 133/284; 56·45/(64·43) = 315/344; 56·61/(52·68) = 427/442. Shared gears: 51 (Mercury, Venus), 52 (true Sun, Saturn), 64 (Mars, Jupiter); one fixed 56 drives all Circular Plate trains. The 40s and the 26 are idlers sized for geometry. Inferior planets use direct mechanisms with a pin and slotted follower; superior planets use indirect 7-gear mechanisms (pin-and-slot between eccentric gears, then an equal output gear) \[F2021-SI §4.2–4.3\]. For Jupiter, (315, 344) is the authors' choice among three candidates with a factor 7 \[F2021-SI p.22\].

### Pin geometry of the planet mechanisms \[F2021-SI Table S9, p.29\]

| Planet | Distance from Sun (AU) | i (centre to epicycle) or o (pin-to-slot offset), mm | Pin distance d, mm |
| --- | --- | --- | --- |
| Mercury | 0.39 | i = 36.0 | 14.04 |
| Venus | 0.72 | i = 27.8 | 20.01 |
| Mars | 1.52 | o = 6.58 | 10.00 |
| Jupiter | 5.20 | o = 1.58 | 8.22 |
| Saturn | 9.58 | o = 1.50 | 14.37 |

Rule: inferior d = p × i; superior d = p × o. Computed from modern distances; could equally come from ancient epicycle sizes.

## Epoch and calibration

Gear ratios fix rates; these fix starting angles. Back dials and the Moon have published starting points; the planets have a published calibration procedure rather than numbers.

| Output | Starting condition | Source |
| --- | --- | --- |
| Saros dial | Month 1 starts at first crescent; first full moon FM1 = −204 May 12 (205 BC), 13:21 UT \[F2014-SI Table S6\]. Descending node point at 66 eclipse-year units after dial start | \[F2014\] |
| Lunar anomaly | Lunar apogee at FM1 | \[F2014\] |
| Sun (for eclipse times) | Mean Sun at FM1 = 46.53° in the model (46.75° by ephemeris); solar anomaly parameter 346 days before FM1 | \[F2014\] |
| Synchronizing eclipses | Total lunar −207 Feb 16 19:14 UT; partial solar −206 Jul 17 15:50 UT; location Epirus, UT+1.3 h. Model errors −16 min and +5 min | \[F2014\] |
| Metonic / Olympiad | Both pointers straight down at the start of Metonic year 1 (hypothesis) | \[F2008-SI p.21\] |
| Calendar epoch | Conjunction of 23 Aug 205 BC starts Corinthian year 205/204, which is year 1 on the Games dial (204/203 is year 1 of the 144th Olympiad; its games fell at the end of 205/204) | \[I2017, J2020\] via research notes |
| Metonic months | Phoinikaios, Kraneios, Lanotropios, Machaneus, Dodekateus, Eukleios, Artemisios, Psydreus, Gameilios, Agrianios, Panamos, Apellaios; month IV repeated in years 1, 3, 6, 9, 11, 14, 17 (235 months). Months start at first crescent | \[F2008-SI; J2017\] |
| Callippic | 27,759 days = 4 × 6,940 − 1; lost day handled by the leap-day scheme | \[F2021-SI p.53; F2008-SI\] |
| Planets | Procedure: set each pin gear to the planet's phase on a calibration date, then the pointer to its observed longitude. Settable only in whole-tooth steps, where the pin gear meshes | \[FJ2012 §3.9\] |

For the app: take the planets' longitudes on the chosen calibration date from JPL Horizons (DE441) and solve each mechanism's pin phase; optionally round to whole teeth. Done in step 7a: the pin gear rounded to one of its own teeth (chosen): FJ2012 §3.9 steps by the fixed gear's teeth because its pin gears mesh the fixed gear, while the 2021 pin gears mesh an idler ([planets](features/planets.md)). Mechanisms were designed with outputs aligned to b1's four spokes to make calibration easier \[F2021-SI §6.2.5\].

## Eclipse prediction

The Saros dial's glyphs can be generated by a published integer rule (the Eclipse Year Model, EYM) rather than copied from a table \[F2014\]. It reproduces all surviving glyphs and index letters: 51 glyphs carrying 38 lunar and 28 solar predictions, in the Babylonian 8-7-8-7-8 pattern.

1. Divide each lunar month into 38 eclipse-year units (EYu, about 0.78 days); one eclipse year = 446 EYu; node points are 223 EYu apart.
2. Position of the nth full moon: 38(n−1) + 17 (mod 446); nth new moon: 38(n−1) + 36 (mod 446), in EYu from the eclipse-year start. Months start at first crescent, 2 EYu after new moon.
3. Node points at 66 EYu (descending) and 66 + 223 = 289 EYu after the dial start.
4. Lunar glyph if a full moon is within 20 EYu of a node point. Solar glyph if a new moon is within 20 EYu of a node point when north of the node, or within 7 EYu when south.
5. Consecutive-month rule: no second lunar prediction in the month after one.

Glyph contents: S (Moon) or H (Sun), the hour (from sunrise or sunset), H\\M = "of the day" for a lunar eclipse in daytime, N\\Y = "of the night" for a solar eclipse at night, and an index letter pointing to inscriptions describing colour, magnitude and direction. Predictions are eclipse possibilities, not observable eclipses.

**Glyph times** are a separate, second model (the ZigZag Model) that matches inscribed times to 1.7 h rms (lunar 1.4 h, solar 1.9 h) \[F2014\]. The readable times in \[F2008-SI Figs. 21–22\] (12 lunar, 10 solar) are provisional: \[F2014\] revised several readings in its supporting information (Note S4, Table S3), which is in hand (Table S3 is on PDF p.48 of `F2014-SI.pdf`). The Exeligmos dial adds 8 hours per Saros cycle, because a Saros is about 6585⅓ days.

## Testing

Four layers, from cheapest to strongest. Tolerances come from the mechanism's known errors, because the reference data is far more accurate than the machine.

1. **Ratio facts.** Each train's exact fraction equals its published period relation (tables in Gear trains). No floating point.
2. **Cycle closure.** Saros pointer returns after 223 months; Exeligmos advances a third per Saros; Metonic months run in order with month IV repeated in years 1, 3, 6, 9, 11, 14, 17; Callippic period 27,759 days.
3. **Known errors against the sky.** Compare day by day with JPL Horizons (DE441) over 205–150 BC. Assert the residuals have the expected signature and fail if the model is too accurate as well as too inaccurate, which catches a modern ephemeris slipped in by mistake.
4. **Eclipses.** Every generated glyph of the first Saros cycle matches a NASA catalog eclipse within ±1 day, except the lunar glyph in month 125, which had no eclipse \[F2014-SI Note S5\] (built in step 5a: [eclipse glyphs](features/eclipse-glyphs.md)); the two synchronizing eclipses as regression cases; glyph times within about 2.5 h rms once the 2014 readings are in hand.

**Reference data** \[JPL; NASA-EC; ESP\]

| Source | Use | Notes |
| --- | --- | --- |
| JPL Horizons, DE441 | Sun, Moon, planet positions for any date | Covers −13,200 to +17,191; use barycenters for planets. Dates before 1582 are Julian; 205 BC = astronomical year −204 |
| NASA Five Millennium Canon (Espenak & Meeus) | Eclipse dates, times, types | One HTML table per century; built on VSOP87/ELP-2000/82 |
| ΔT (TT − UT) | Converting to local clock times | About 3.55 h at 200 BC, uncertainty about 5 min (computed from NASA's polynomial) |

**The mechanism's built-in errors** (computed against modern mean values in this research; treat as expected signatures, verify before hard-coding)

| Cycle | Error |
| --- | --- |
| Metonic (235 months vs 19 years) | 2.08 h per cycle |
| Saros remainder | 7.7 h, hence the Exeligmos's 8 h shift |
| Saros vs 242 draconic months | 0.87 h (about 0.48° node slip per Saros) |
| Saros vs 239 anomalistic months | 5.2 h (about 2.8° per Saros) |
| Callippic (27,759 days) | +5.9 h vs 940 months; +14.3 h vs 76 years |
| Eclipse times | rms 1.7 h vs modern \[F2014\]; Jones gives σ = 1.85 h; the mean error grows +0.24, +0.49, +0.73 h over the next three Saros, its spread 0.67, 1.35, 2.02 h \[J2020, PDF p.20\] |
| Planets, from period relations | Drift per year \[F2021-SI Tables S5–S6\]: Mercury −0.0050°, Venus +0.0086°, Mars −0.0044°, Jupiter +0.0008°, Saturn +0.0042° (0.1–0.9° per century). These replace an earlier unsourced estimate of 0.5–1.6° |
| Planets, from epicyclic theory itself | Large: Mars can be wrong by up to 38° within two years \[F2021-SI p.12, citing Freeth 2002\] |
| Moon | Pin-and-slot omits evection (\~1.3°) and variation (\~0.7°); expect a 2–3° residual with a \~31.8-day pattern |

The period-relation errors per synodic cycle and per year are tabulated for every candidate relation in \[F2021-SI Tables S5–S6\], which are the sourced values to use for the planet drift tests.

## Dimensions and rendering references

**Measured and modelled dimensions**

| Item | Value | Source |
| --- | --- | --- |
| Case | 315 × 190 × 100 mm (uncertain); about 330 tall × 180 wide × more than 80 mm deep; width estimated 184 mm from inscriptions; front and back plates 313–316 × 171 mm (±3); the back plate in a wooden frame about 4 mm thick | \[F2006\]; \[IAM2016 §1.1, §1.5 (9)\]; \[FJ2012 §2.3.1\]; \[J2017 ch.3\] |
| b1 | tip radius 65.0 mm, pitch radius 64.4 mm, 223 teeth, 2.7 mm thick, four dovetailed spokes | \[F2021-SI S8\] |
| Gear thickness | 1.0–2.7 mm, average 1.3–1.4 mm; gears packed face to face (five layers in \~8 mm in Fragment A) | \[F2021-SI §5.5.2; FJ2012\] |
| Tooth form | Roughly equilateral triangles, pitch \~1.6 mm (module \~0.5); dividing visibly uneven on some gears | \[F2006; FJ2012\] |
| Pillars on b1 | Long 32.0 mm (27.5 to shoulder), four, at 90° on the rim; short 20.4 mm (16.2 to shoulder), four, near Spokes B and D | \[F2021-SI §6.2.2\] |
| Plates | Strap \~1.6 mm, inclined 11° to the spokes; Circular Plate \~2.0 mm; b1 central disk 1.2 mm | \[F2021-SI pp.37, 46\] |
| Layer spaces | b1 to Strap 15.0 mm (nine layers); Strap to Circular Plate 9.7 mm (five layers) | \[F2021-SI p.46\] |
| Spoke features | A: flat 10.5 × 10.3 mm at 31.6 mm, countersink at 41.4 mm; B: hole at 27.0 mm; C: hole at 25.6 mm, raised flat at 46.2 mm; D: pierced block at 31.8 mm | \[F2021-SI Fig. S12\] |
| Fragment D | Gear r1 radii 15.9/16.9 mm, 1.5 mm; riveted disk radius 21.5 mm, 1.0 mm; D-plate 25.3 mm wide, 1.0 mm | \[F2021-SI p.36\] |
| Moon phase sphere | About 6 mm diameter | \[F2021-SI p.8\] |
| Moon phase cylinder | Survives in Fragment C: a disc about 60 mm across with a raised rim about 6.3 mm high; a squared central hole about 2.7 mm a side; a round hole about 7.6 mm across at the outer edge, touching the rim, with a hemispherical hollow beneath it (where the sphere sat). The Moon pointer was "surely" attached to this cylinder. IAM2016 describes the same piece as the Moon Casing: 65 mm across, its wall 1 mm thick and standing 7 mm from the disc. Wright's 60 mm and 6.3 mm are the ones built (owner, 2026-12-10, step 30; built in step 40, with the two cheeks 2.5 mm apart and their cross-pin [W2006 p.326]): W2006 is the paper F2021 cites for the device, and IAM2016, "not concerned with the Moon Casing", says "for details see Wright 2006" (its note 6) The 2021 pictures draw it otherwise: on \[F2021 Fig. 7\] (7.9 pixels a millimeter, from the dome's 12 mm radius) the drum is 68.5 mm across, with a rod about 3.7 mm across from under the dome to a 5.9 mm sphere on the drum's face, 28.8 mm out; \[F2021 Fig. 6f\] shows the rod thinner, about 2 mm, lifted off the face. The text describes neither. Built as the default since step 41, on the 60 mm drum, with Wright's arrangement a setting (owner, 2026-12-11) | \[W2006 p.326\]; \[F2021-SI pp.8–9\]; \[IAM2016 §3, pp.73–74\] |
| Central arbor (the Moon's, on axis b) | About 4.0 mm across in Fragment A \[W2006 p.328\], matching the Moon cylinder's 2.7 mm square hole (3.8 mm corner to corner); FJ2012's model gives the lunar output shaft a radius of 2.1 mm. The two agree to 0.1 mm: 2.1 mm radius is the one to build (step 30), FJ2012 being the reference set's paper for sizes. Not measurable more closely on the CT slices in hand (between 2.7 and 3.8 mm across, by eye). Built since step 32: one solid shaft, 2.1 mm in radius, from b3's middle forward through the Main Plate, the fixed tube and every output tube to the Moon pointer. | \[W2006 p.328\]; \[FJ2012 §3.8\] |
| Output tube system | "The output tube system in the centre (radius 8.8 mm)": the 2021 authors' own figure for the nested tubes round the central arbor. Built since step 32 as the whole system's outside radius, the Date tube's; the tubes inside are hollow, all nine spaced evenly from the central arbor to 8.8 mm, 0.744 mm apart, with 0.5 mm walls (step 38; from step 32 the inner four had 0.35 mm walls, to pass Venus's idler 26 where it then stood) | \[F2021-SI §3.4\] |
| Front Cover plate | 128.8 mm square (proposed), framed by a moulding like Fragment 3's, "38.3 mm high". Read as how far the frame stands out from the Dial Plate (owner, 2026-12-10, step 30). The piece itself is about 53 mm long and 34 mm across, on the millimeter paper under it in NYU's PTM 20 (by eye, ±1 mm), so 38.3 mm is neither of its outline's sizes but a measure of its profile, the S-shaped section in Fig. S5b, which the reconstruction in Fig. S5c stands front to back. As printed, the section is 1.36 times as tall as it spreads (470 : 345 pixels at 200 dpi), so a frame standing 38.3 mm spreads about 28 mm over the picture's whole width. That width includes the section's flared foot: measured again in step 40 on the same picture (393 × 527 pixels at 200 dpi), the section's middle line runs 230 pixels sideways over its 469 of height, 18.8 mm from foot to tip. The model has 18.1 mm between the 128.8 mm plate's edge and the Dial Plate's, so the frame fits on the Dial Plate. A guess, not in the paper: 128.8 + 38.3 = 167.1 mm, and Wright gives the dial plate as about 167 mm square [W2006 p.324], which may be where 128.8 comes from. Drawn since step 40 as Fig. S5c has it | \[F2021-SI p.12, Fig. S5\]; \[NYU-PTM 20\] |
| Back Cover plate | About 2 mm thick, about the faces' width, inscribed on its inside; held off the back plate by the back dials' pointers; no hinges found; a sliding catch in its bottom right corner (Fragment F), though that piece may be from another plate | \[IAM2016 §5.1, §5.2\]; \[FJ2012 §1.4.1\] |
| Pointers (2012 model) | 68.7 × 2.0 × 1.2 mm; surviving Metonic pointer fragment 55.0 × 4.2 × 2.2 mm (ASCE2014 §2.1 measures it "approximately 52 × 4.3 × 2.3 mm or slightly larger", the size the code uses), and the broken-off Exeligmos pointer's hub, 5.4 mm across, about 1.0 mm thick; no other pointer survives | \[FJ2012 §2.8\] |
| Spiral pointers' fixing (the Metonic's, in Fragment B) | The shaft "trimmed to a square-shaped end", 3.3 mm a side; on it a head cap of "three cylindrical segments: a narrow end, a wider middle segment, and an even wider disc", the disc cut to two flats and bearing four unexplained "quadrant cavities"; a bracket, "a rectangular base with two orthogonal sides", each side with a larger upper hole the pointer slides through and a lower one for a square pin, 1.5 mm, "today lost", that passes through the disc; at the tip "a small vertical rectangular guiding pin" and above it "a horizontal arrow-shaped cylindrical pin". Only 3.3, 1.5 and the pointer's 2.3 mm are dimensioned. Measured on the section drawing by its 2.3 mm pointer (step 35): narrow end 6.2 mm across and 1.3 long, middle segment 7.7 across and 1.05 long, disc 2.8 thick and 10.8 between its flats, base 1.27 thick, sides 2.05 thick and standing 0.94 past the pointer, pin 16.8 long, round shaft 4.4 across, the pointer 0.11 clear of the disc, the tip 2.4 long, the arrow pin 0.9 across and reaching 1.75 past the tip. The Saros pointer's: "a similar construction is thought to have existed" | \[ASCE2014 §2.1, Figs. 4–5\] |
| Olympiad gearing | o1 pitch radius 12.5 mm; axes n to o 24.4 mm apart | \[F2008-SI §3.6\] |
| Inscriptions | Letters 1.2–2.7 mm high | \[FJ2012\] |

**Look and materials**

- Bronze throughout, gears and plates; pinned and riveted, with solder for some plates and spacers \[F2021-SI §5.5\].
- Planet markers in the 2021 model are polished cabochon stones, following an ancient astrologer's board: Sun gold, Moon silver, Saturn obsidian, Mars reddish onyx, Venus lapis lazuli veined with gold, Mercury turquoise, Jupiter a whitish crystal-like stone \[F2021-SI §2.3.2\]. Small stones mark oppositions on the superior planet rings.
- What the bronze, solder, pins and wood were and how they were worked: [Materials and workmanship](#materials-and-workmanship).

**3D scans and models**

| Item | Licence | Use |
| --- | --- | --- |
| Fragments A, B, C, G-1, photogrammetry OBJ (A. Jones, NYU Faculty Digital Archive) | CC BY 4.0 | Visual and scale reference for the fragments (the "as found" look is not wanted: `docs/ideas.md`) |
| Fragment A surface model from CT (A. Pakzad, Sketchfab) | CC BY 4.0 | Same |
| Fragment A CT, scan A6 (Harvard Dataverse doi:10.7910/DVN/UCXZWU): 39 GB of zipped files; its JPEG slice stack (544 slices 100 µm apart, 674 MB) is in hand | CC0 1.0 on the dataset's page; its own read-me asks for CC BY and the credit "X-ray Data courtesy X-Tek Systems (now owned by Nikon Metrology), 2005" | Measuring arbor positions on the back (below, "The back axes on the CT") |
| 2005 PTM surface images, 82 fragments (NYU) | No item licence shown | Reading the back dials' spiral geometry |
| Shambaugh SolidWorks CAD (2014) | CC BY-NC-SA 4.0 | Cross-check only: follows 2006/2012 not 2021, has errors (k2 drawn 52), involute teeth |
| Spinellis emulator (Squeak EToys) | MIT | Cross-check of the 2006/2008 back gearing |

No openly licensed model of the 2021 reconstruction exists, so the app should generate its own geometry from the numbers here.

**The back axes on the CT** (step 30, 2026-12-10)

Where each back axis stands in Fragment A, read off the CT slices \[PAK2018\]: each gear's center
found by eye on a slice through it, in millimeters from b, seen from the front (+x right, +y up),
the frame the [layout](features/layout.md) uses. The slices lie nearly parallel to the plates and
show the fragment as from the front (the back plate's corner is at the top left, as in
\[FJ2012 Fig. 1\]'s A-1). The scale, 0.101 mm a pixel, is set by b–g = 79.5 mm
\[IAM2016 §1.5\]; other checks put it between 0.100 and 0.107. Good to about 2 mm: enough to
say which side an axis is on, not to place it. b to m is straight up the image to within 1°.

| Axis | On the CT (x, y) | Drawn until step 31 | Drawn since | |
|---|---|---|---|---|
| m | −0.2, 46.0 | 0, 47 (measured) | the same | agrees |
| g | −0.8, −79.5 | 0, −79.5 (measured) | the same | sets the scale |
| i | −23.6, −73.2 | −25.3, −71.9 (measured) | the same | agrees |
| l | 18.4, 14.5 | 18.97, 14.94 | the same | agrees |
| h | −15.9, −85.9 | −16.89, −86.15 | the same | agrees |
| e | 14.9, −10.9 | −15.57, −9.33 | 15.57, −9.33 | was **on the other side of b** |
| c | −5.8, −24.6 | 12.67, −21.95 | −5.70, −24.70 | was **on the other side**: about 193° clockwise from 12 o'clock seen from the front, not 150° |
| d | −9.4, −42.5 | 10.48, −38.16 | −6.93, −41.00 | was **on the other side** |
| f | 19.5, −73.6 | 15.58, −64.03 | 20.95, −72.95 (20.66, −72.07 since step 34) | was about 10 mm too high: it follows e |

That e is on l's side of the line b–m and on the far side from i holds whichever way round the
scan is viewed. The gears' center distances on the CT match their pitch radii \[F2021-SI Table
S8\] to within about 1.5 mm, c–d apart (2.2 mm) (b–e 18.5 against 17.9, e–d 39.9 against 38.6, e–f 62.9 against 62.7,
f–g 21.1 against 21.7, b–c 25.3 against 25.1, l–m 36.6 against 37.0; c–d 18.3 against 16.1), and e3's toothed rim, 52 mm out, is centered on the CT's e, not on the one drawn until step 31. Step 31
moved e, c, d and f, placing them from the gears' sizes as before, on the sides and in the
directions found here: each now stands within 3 mm of its place on the CT (d 2.9 mm, e 1.7, f 1.6,
c 0.1), which a test holds ([layout](features/layout.md)). The e–f distances above are for f1 as
Table S8 has it; step 31 drew the 2006 table's larger f1 ("Surviving gears", above), with e and f
63.85 mm apart; since step 34, with Table S8's f1, they stand 62.95 mm apart.

**Depths and places on the CT** (research session, 2026-12-11; no code changed)

The same slices, read with tools that fit instead of judging by eye: a gear is found by its
tooth count (along a circle through the teeth, brightness repeats once per tooth, so that one
frequency is strong only at this gear's center, radius and depth), and depths are read in a
frame leveled to the gear train.

- **Scale:** 0.1011 mm a pixel again, from a second length: b1's 223 tooth tips fit a circle
  643 px in radius, 65.0 mm \[F2021-SI Table S8\]. Step 30's "b1's rim 123 mm across" was a
  misreading: no single slice shows the whole rim (next item).
- **Tilt:** the slices are not parallel to the plates. The gears behind b1 lie in a plane about
  2.8° from the slices (0.020 slices a pixel across the image, 0.045 down it, each ±0.01), and
  b1 itself lies about 2° out of that plane: in the fragment b1 is no longer parallel to the
  Main Plate. Depths below are measured from b1's middle plane at axis b, along the gear
  train's own normal; they are good to about 0.3 mm near b and 0.6 mm at the bottom of the
  fragment.
- **The axes again, as a control:** centers from the tooth fits, in millimeters from b as in the
  table above: m 0.2, 45.7; l 19.3, 15.0; e 15.0, −10.8; c −5.4, −24.9; d −9.5, −40.0;
  f 20.3, −72.9; g 0.0, −80.2; h −15.8, −86.2; i −23.9, −72.9. All but d are within about 1 mm of
  step 30's by-eye places; d is 2.5 mm higher, which puts c and d 15.6 mm apart, as c2's and
  d1's pitch radii give (16.1): step 30's 18.3 was its by-eye d. Each is still within 3 mm of
  where it is drawn.

Depths, in millimeters behind b1's middle plane (front face to back face of the teeth, then the
middle), against the middle of the layer each gear was drawn in when measured (until step 33):

| Part | On the CT | Drawn until step 33 | Then drawn deeper by |
|---|---|---|---|
| b1 | −1.2 to 1.2 (2.5 thick; 2.7 published) | 0 | |
| l1, c1, b2 | 1.8–3.1, 2.1–3.3, 2.6–3.9 (middles 2.4, 2.6, 3.1) | 2.9 | −0.2 to 0.5 |
| c2, m1, l2 | 2.6–3.9, 2.9–4.0, 3.7–4.8 (3.2, 3.4, 4.1) | 5.65 | 1.6 to 2.5 |
| Main Plate | faces at about 5.4 and 7.5: 2.0 to 2.1 thick | 7.25 and 9.25 (2.0 thick) | about 1.8 |
| m2, e1, b3 | 7.0–8.1, 7.6–8.4, 7.6–8.9 (7.5, 8.0, 8.1) | 10.55 | 2.5 to 3.1 |
| d2, e2 | 8.6–10.4, 8.9–10.2 (9.3, 9.5) | 12.5 | 3.0 to 3.2 |
| e3 | 10.5–11.9 (11.0) | 14.25 | 3.3 |
| f1, e4 | 11.4–12.4, 12.2–13.7 (11.9, 12.8) | 16.1 | 3.3 to 4.2 |
| e5 and e6 | 13.2–14.2, one 50-tooth signal | 16.1 and 18.0 | |
| g1, f2 | 13.0–14.1, 13.2–14.1 (13.5, 13.6) | 18.0 | 4.4 to 4.5 |
| h1, g2 | about 14.1 and 14.5 | 19.95 | 5.5 to 5.9 |
| i1, h2 | 14.6–15.8 (15.2), about 15.0 | 21.85 | 6.7 to 6.9 |
| back plate, front face | about 16.2 (±0.4) | 22.95 | about 6.7 |

d1, g2 and h2 are too small for the tooth fit; g2, h1 and h2 were placed on leveled slabs
0.8 mm apart, where each shows with its teeth, in mesh with its partner.

- **The order is the 2008 diagram's** \[F2008-SI Fig. 14\] wherever it can be told, and the
  Main Plate stands where it is drawn, between m1 and m2, about 2.0 mm thick, the thickness
  chosen for it.
- **The back half was drawn 6.7 mm too deep:** 16.2 mm from b1's middle to the back plate on
  the CT, 22.95 as drawn then. The fragment is not squashed: on axis e the stack from e1's front to
  e6's back measures 6.6 mm, and its six gears' published thicknesses add up to 6.3
  \[F2021-SI Table S8\], so they lie face to face. The 2021 text says so in words and in a number: "the gears and
  spacers throughout the Mechanism had their faces in contact with each other", not
  "separated by air spaces", and "there are five layers of gears below the Main Plate, which
  are packed into a depth of about 8.0 mm" \[F2021-SI §5.5.2\]. On the CT the five layers
  from e1 to g1 and f2 take about 7 mm; as drawn then, layers 3 to 7 took 9.1 mm. That
  depth had two sources: a 0.4 mm gap between layers (chosen, step 4a), 4.4 mm over eleven
  gaps; and every layer made as thick as its thickest gear, where the real gears share depth
  with any gear they don't overlap in plan (m1 turns beside b2, d1 beside c1). Tried and undone: with the gap at
  0.1 mm the back plate comes 3.3 mm forward and two tests fail, the lunar table's bracket
  against layer 8 (`BackGearMeshTests/tableGearsHitNothing`) and the back reference picture.
- **As drawn since step 33** (owner, 2026-12-11): each gear at its depth above, moved as little
  as lets it keep its published thickness \[F2021-SI Table S8\] without cutting into a gear it
  overlaps in plan, faces 0.02 mm apart. The published thicknesses don't fit in the CT's
  depth: behind the Main Plate the chain e1, d2, e3, f1, g1, h1, h2, each overlapping the
  one before in plan, adds up to 9.2 mm, so the back plate stands 16.9 mm
  behind b1's middle, 0.7 mm more than the CT's 16.2 (± 0.4). The owner chose the published
  thicknesses over thinning gears to reach 16.2. Six gears stand 0.65 to 1.3 mm deeper than
  their readings: g2, h1, h2 and i1 for that reason, m2 because it starts at the Main
  Plate's back face and is 1.8 mm thick, and c2 because the CT reads it at
  b2's depth, where the two would cut into each other (tips 11.0 and 15.7 mm, axes 25.35 mm
  apart). The five layers from e1 to g1 and f2 take 6.9 mm, within the 2021 text's "about
  8.0". Each depth: `BackLayout.frontFaceDepths`; the test:
  `BackLayoutTests/gearsStandAtTheirDepthsOnTheCT`.
- **The 2021 animation is not packed like the fragment.** One frame of Supplementary Video
  S2 shows the gearing edge on (0:36; a perspective view, scaled by b1's and e3's thickness,
  good to perhaps 15%): e3's front face stands about 14.5 mm behind b1's back face there,
  12.2 mm as drawn until step 33, 8.8 mm since, and 9.2 mm on the CT. So the model follows
  the fragment and the text here, not the 2021 animation.
- **b1 to the Main Plate:** about 4.0 mm from b1's back face (b1 taken at its published
  2.7 mm) to the plate at axis b, and 3.6 at 300°; drawn 5.9 until step 33, 4.05 since.
- **The five spacers** form one ring, end to end, 51 to 58 mm from b: under the inner half of
  b1's rim and reaching inside it, not two rings under the rim's middle (drawn until step 33 at 56.5–60.0 and
  61.0–63.0 mm). The wide ones are 4 to 5 mm across, the thin ones 2 to 3, and they stand 2.8 to
  4 mm tall (drawn 5.9 until step 33), the thin ones on a bright base that looks like solder. Seen from the
  front, clockwise from 12: upper right 50°–82° (a rivet at 70°), right 77°–135°, lower
  136°–235° (a rivet hole at 142°), left about 255°–310°, upper left 280°–332°; drawn until step 33 at
  45–80, 34–132, 135–232, 232–313 and 286–330. The lower one's ends are the least sure: b1's own rim
  dips into that slab there.
- **The four brackets** stand at 66.5°, 116°, 234° and 303.5° (±1.5°), 65 to 70 mm from b;
  drawn until step 33 at 66°, 115°, 238° and 308°. The lower left one shows its foot, about 12 × 6 mm, with
  two rivets.
- **As drawn since step 33:** the brackets at those four directions; the spacers in one ring,
  the wide ones 52.5 to 57.0 mm from b and the thin ones 54.0 to 56.5, 4.05 mm tall. Where
  two readings overlap (left and upper left, right and upper right) the strips meet at the
  middle of the overlap, and the upper left one stops at 329°, 0.3 mm or more clear of m1's
  teeth (`Frame`; `FrameTests/spacersFormOneRingUnderB1sInnerRim`,
  `spacersAndBracketsClearTheGearsInFrontOfThePlate`).
- **b1's spokes** stand at about 37°, 127°, 216° and 306° in the fragment (±2°), at right
  angles to each other: 6° to 7° clockwise of 1, 4, 7 and 10 o'clock. It changes nothing drawn:
  b1 turns, and its angle is counted from the spokes. Spoke B's hole is 27.1 mm out and Spoke
  C's 26.3 (27.0 and 25.6 published); the rim's inner edge is 55 to 56 mm out (56.0); b1's
  center, from its teeth, is 0.7 mm from arbor b's.
- **f1 is the smaller gear:** its surviving teeth (about 100° of them) have tips 13.5 to
  13.8 mm out and roots about 12.7 (±0.4, the center being fitted from a short arc), and e and
  f stand 62.3 mm apart. That fits Table S8's f1 with its two radii read the other way round
  (outer 13.6, inner 12.9, pitch 13.2: 49.5 + 13.2 = 62.7), and not the 2006 table's size the
  model used from step 31 to step 34 (tips 14.6; e to f 63.85). See "Surviving gears". Drawn
  so since step 34.
- **Seen in passing** (not measured): d2, m1, b2 and the l gears look solid.
- **e3 is a whole disc and e4 a ring** (step 34, slabs leveled to each gear's own depth): at
  e3's depth the metal runs unbroken from the teeth to the hub over all that survives, with no
  opening where a spoked wheel would have one. At e4's depth there is a toothed ring and,
  inside it, empty of e4's metal, the 50-tooth gears. The ring's inner edge is a circle round
  e over 115° of it: 396 to 399 pixels out (40.0 to 40.3 mm) at the ring's middle depth and
  in front of it, a few pixels less near its back face, where its
  teeth's half-height is 480 pixels out (48.5 mm; pitch radius 49.5 published, so the scan
  reads e4 about 2% small). Counted in from the published roots the rim is 8.0 mm wide and its
  inner edge 41.1 mm from e. Drawn at 41.4 mm from step 34, 0.3 mm outside that, to clear k2,
  and at 40.65 since step 47, with k2 a hair behind the ring. Also at e4's depth, inside the
  ring: a 50-tooth gear about 24 mm from e, and a rectangular block. Both were measured later:
  k1 25.9 mm from e by a tooth fit, and the block 13.0 by 9.4 mm, drawn in step 47 ("The
  fittings on the CT").

The slice pixels, the tools and the marked pictures are beside the scan, outside git
(`reference/PAK2018-CT/places-check/`; step 34's three in `step34/`).

**The fittings on the CT** (step 46, 2026-12-12)

Eight fittings that Price 1974 and Wright 2005 describe, measured on the same slices before
they were drawn (`ASSETS.md`; the readings and marked pictures are in
`reference/PAK2018-CT/step46/`, outside git). Scale, tilt and frame as in "Depths and places on
the CT". Every quotation of Price and Wright in `docs/ideas.md`, "Surviving fittings the model lacks, from Price 1974 and Wright 2005", was first checked word for word against the papers: all stand, with two page
numbers corrected.

| Fitting | Published | On the CT | Drawn |
|---|---|---|---|
| a1's body | "a cylindrical block of radius 13.9 mm and thickness 7.0 mm" \[P1974 p.27\] | 7.3 ± 0.3 mm thick; 13.0 ± 0.3 in radius as solid metal, 13.6 with its crust | 7.0 thick \[P1974\]; 13.8 to the tips, as before \[F2006-SN\] |
| a1's teeth | "project out an additional 2.1 mm beyond the inner face" \[P1974 p.27\] | 1.85 ± 0.25 | 2.1 \[P1974\] |
| a1's hole | "a rectangular hole, 5.6 mm by 7.4 mm" \[P1974 p.27\] | rectangular, 6.0 ± 0.15 by 9.0 ± 0.3 | 6.0 by 9.0 (CT) |
| b1's hub | "a circular plate 18.2 mm in radius" \[P1974 p.28\] | 15.5 ± 1.0 in radius, 1.1 ± 0.3 thick | 15.5 (CT) |
| The spokes' rivets | "one large rivet each" \[P1974 p.28\] | one hole in each spoke, 4.6 to 5.2 across, 10.1 to 11.7 from b; no heads left | 4.8 across, 10.9 out (CT) |
| The square at b1's center | "a 6.3 mm square hole", "its diagonals aligned in the spoke directions" \[P1974 p.28\]; "a stationary boss with a squared upper end" \[W2005c p.2\] | 6.0 ± 0.3 a side, its sides square to the plate, corners 8° ± 3° off the spokes as b1 now lies; square from 0.5 mm behind b1's middle forwards to 0.8 mm in front of the hub | 6.0 (CT), from 0.5 mm behind b1's middle on to the fixed 49 |
| The fixed tube | "a central pipe, fixed to the Main Plate, which ends in a squared boss" \[FJ2012 §3\]; no size | round, 8.7 ± 0.3 across; b1's hole round it 9.3; the arbor inside 4.2 ± 0.2 | 8.7, b1's hole 9.3 (CT) |
| k1 and k2 | axes 1.1 mm apart \[F2006 Fig. 6\] | 25.9 and 27.0 ± 0.25 from e, 1.10 ± 0.10 apart | 26.0 and 27.1, as before |
| Their stud | "a stepped stud, so that they turn about different centres" \[W2005b p.61\]; no size | 5.4 ± 0.2 across in k1, 2.6 ± 0.3 in k2 | 5.4 and 2.6 (CT) |
| k2's slot | "originally closed at the outer end" by "a small piece that ... included the missing tooth" \[W2005b p.61\] | runs out through the rim, one tooth missing, 1.8 ± 0.15 wide | open through the rim, 1.64 wide since step 50 (a tooth's root is 1.645), the lost piece a part of its own |
| What lies over k2 | "a cap of radius ca. 9 mm" \[P1974 p.35\]; a bridge, part surviving "with a pierced lug and pin" \[FJ2012 §2.4.3\] | a plate 1.0 ± 0.2 thick, at least 24 long and up to 7 wide at the break, a thicker lump at its end towards e; corroded, its outline unsure | a strip 7 wide and 1.0 thick to a lug on e4's rim (lug chosen) |
| The back arbors | "in most cases" 2–4 mm \[P1974 p.24\]; o "about 4 mm" \[P1974 p.36\] | e's core 2.9 ± 0.3, f's 3.7 ± 0.2, the holes for l's and m's 3.5 and 3.2 ± 0.2; c, d, g, h, i not seen | e, f, l, m as measured; o 4.0 \[P1974\]; the rest 3.3, their mean (chosen), but p's and the Callippic dial's, hypothetical, still 2.0 |

- **Where the CT and Price differ, the CT is drawn** (owner, 2026-12-12): a1's hole, the hub
  and what lies over k2. Price measured over corrosion and from outside; the hole shows whole
  on a section across a1's axis, and \[F2021-SI Fig. S12b–c\], scaled by Spoke B's hole 27.0 mm
  from the axis, has the hub about 16 mm in radius with the same large rivet holes and square.
  Where the CT bears Price out within its error (a1's thickness and its teeth), Price's number
  is kept.
- **The fixed tube is wider than the innermost output tube**, which the model had made it:
  8.7 mm against 5.7. It ends behind where the output tubes begin, so the nine tubes of step
  38 are as they were. Its square, 6.0 mm a side, is 8.5 mm corner to corner: filed from the
  round. The crank axle's lost round part is drawn the same way, as wide as its rectangular
  end's diagonal, 10.8 mm (recommended, owner OK'd, 2026-12-12); Price reasoned so from his
  smaller hole: "such an axle would necessarily have a diameter greater than 9.3 mm" \[P1974
  p.27\].
- **Not settled by the CT:** the pin on k1 (no edge resolved; at most 1.8 mm across) and where
  the slot's inner end is, so the published pin distance and offset stand; the rivets' heads;
  the arbors of c, d, g, h and i; anything on n, o, p and q, which Fragment A lacks.
- **Seen, and settled in step 47:** a block 13.0 by 9.4 mm, about 1.2 thick, lies on e3's back
  inside e4's ring, at k1's depth, 25.4 mm from e at 225° clockwise from 12 seen from the front
  (k1 at 171°), its long side about 10° clockwise of the image's vertical, with a rectangular peg
  3.9 by 2.8 mm through it from inside e3 to depth 15.0, between two slits: drawn
  ([back-gearing-3d.md](features/back-gearing-3d.md)). Not drawn, each with its reason on its
  feature page (recommended, owner OK'd, 2026-12-12): a1's axis 12.0 ± 0.5 mm in front of b1's
  middle plane and its inner face 62.9 ± 0.4 mm from b, where the model has 13.4 and 66.1 (a1 is
  tilted 8° out of square in the fragment: [crank.md](features/crank.md)); the gears' holes,
  square where they show (l2's 4.1 by 3.8, m1's 3.7 by 4.1, g1's about 4.0), larger than Price's
  "2.7 mm square" for m1 \[P1974 p.36\]; round features 6.2 to 6.8 mm across at c, d and e in
  the Main Plate; c's arbor's slit and d's slot through a squared block, where Price has
  wedge-and-pin fixings \[P1974 p.30\]; and the lug over k2, 6 by 8 mm, 15.0 mm from e at 197°.
- **One correction to an earlier note:** Price does not note distortion at a1. His "about 22
  mm above the level of the front main plate" for a1's axis \[P1974 p.21\] is not adopted
  because a1 must mesh b1, not for that reason.

**The bridge over d1 on the CT** (step 47, 2026-12-12)

The supports Price describes beside d1 \[P1974 p.30\], measured on the same slices in a frame
along the bridge before it was drawn (the readings' marked pictures are in
`reference/PAK2018-CT/step47/`, outside git; scale, tilt and depth as in "Depths and places on
the CT"). Here the CT reads d1 at depth 2.4 to 5.0 and the Main Plate's front face at 4.9 ± 0.2,
about 0.5 mm shallower than the model; d1's ring stands at (−9.5, −40.2) mm from b.

| | Price | On the CT | Drawn |
|---|---|---|---|
| Outer faces apart | 32.5 mm | 32.7 ± 0.4 | 32.5 \[P1974\] |
| Width | 11.8 mm | 12.5 ± 0.4 (left), 11.4 ± 0.4 (right) | 11.8 \[P1974\] |
| Direction | — | sides at 94.9° ± 2° clockwise from 12 seen from the front; the line through the supports' middles at 97.8° | 94.9° |
| Supports' lengths along it | — | left 7.6 ± 0.4, right 9.2 ± 0.4 | the same |
| Height off the plate | — | left 2.1 to 2.2 (front 0.3 mm below d1's); right 1.7, its front corroded | 2.2 both |
| Fittings | "wedge and slot fittings" | in each support a square insert 4.3 by 4.4 mm (left), 4.2 by 4.4 (right), with a slot through it across the bridge, 0.9 to 1.2 mm along it and 1.0 to 1.1 deep, centered about 1 mm behind the left support's front; grey matter in the left slot, perhaps a wedge (not resolved) | the inserts as the top's feet; slots not drawn |
| The top | "now lacking" | no trace; air over the right support and d1 | reconstructed, 1.0 mm thick, 0.2 mm in front of d1 (chosen) |

Under each insert the plate shows a denser patch (left) or a ring 3.8 mm across (right), and a
small lump lies behind the plate under the left one: perhaps tenons through the plate, not
resolved. c1's tip circle misses both supports, by about 1.4 mm at the right one's corner. The
CT's supports are offset sideways from each other by about 1.2 mm; drawn in line.

**The CT checks** (step 51, 2026-12-12)

Step 49's list of places and sizes read by eye, checked on the same slices with the tools above
(threshold half way between metal and gap, profiles averaged over a millimeter or so, sections
leveled to b1's own plane or the gear train's) and on published slices scaled by a published
size. Millimeters from b seen from the front; "unturned" is b1 turned back by the fragment's
6.5° (its spokes at 37°, 127°, 216° and 306°). Each reading's pixels, scripts and marked
pictures are in `reference/PAK2018-CT/step51/` (outside git, `ASSETS.md`).

| Part | Reading | Drawn when read | Outcome |
|---|---|---|---|
| Spoke A's width | 15.9, 15.2, 14.6 (± 0.4) at 25, 35, 45 mm out | 15.0 [FJ2012 §2.6] | 35 and 45 mm agree, tested; 25 mm wider, FJ2012 kept |
| Spoke B's width | unreadable: corrosion swells both edges, a void at 25–30 mm | 15.0 | 17.3 [P1974 p.28], drawn in step 52 |
| Spoke C's width | 14.7 ± 0.6 at 22–26 and 36–38 mm; elsewhere corroded | 15.0 [FJ2012 §2.6] | agrees, tested |
| Spoke D's width | 15.8, 16.5 (± 0.4), 16.8 (± 0.5) at 30, 35, 45 mm | 15.0 | 17.3 [P1974 p.28], drawn in step 52 |
| b1's rim, inner edge | 50.7 ± 0.5, wherever it is clean, in front of b1's middle as behind it, at least 15° from any spoke | 56.0, a 7.8 mm rim [FJ2012 §2.6] | FJ2012 kept |
| Block on Spoke D | long side along the spoke, hole across it; 30.8 ± 0.2 out; 7.2 ± 0.3 long, no taper; 3.3 ± 0.3 across; 5.0 ± 0.3 high; hole 1.0 ± 0.3, 1.45 above the spoke's face | 31.8 out, 5.5 tapering to 5.0, 3.4, 5.0, hole 1.4 [F2021-SI Fig. S12d] | direction, height and depth agree, tested; length, place and hole kept at F2021-SI's (FJ2012's 7.3 matches the CT's length) |
| Pillars standing | three, all at Spoke B: one long, two short; a long one's remnant, 4.1 mm high, between B and C (likely [F2021-SI Fig. S11g]'s) | four survive [F2021-SI p.31] | |
| Long pillar | unturned 59.8 out at 70.9°; 7.2 ± 0.4 × 5.2 ± 0.5; 27.2 tall, broken | 60.3 at 75.0° (45° from the spokes [FJ2012 §2.7.2]); 9.1 × 7.0 [F2021-SI §6.2.2] | kept |
| Short pillars at Spoke B | feet unturned at 56.0, 104.6° and 59.5, 116.6°; 12.6 ± 0.4 apart; sections 4.8 × 4.0 (± 0.4) and 6.0 × 4.8 (crusted); 21.9 ± 1.0 tall, narrowing at 16.8 | 60.2 at 99.3° and 118.7°, 20.3 apart (chosen); 5.0 × 4.4; 20.4 tall [F2021-SI §6.2.2], shoulder 16.2 | places drawn in step 52 (the nearer to b moved out 2.2 mm onto the drawn rim); section tested; height kept (FJ2012 also has 21.9) |
| The Strap's angle | the short pair's middle 9.7° ± 2° anticlockwise of Spoke B | 11° [F2021-SI p.37] | agrees, tested |
| Main Plate's side edge | the left one, x −76.6 ± 0.8 from the b–g line, y +48 to −92, 1° off parallel; the corroded surface | x −79 (158 wide [W2006 p.325]) | Wright kept |
| Main Plate's lower end | y −95.0 ± 1.0, an original rounded edge for 8 mm by the corner; elsewhere broken 1 to 8 mm higher | −164.5 (chosen) | −95.0, drawn (light step, 2026-12-12) |
| b1's brackets | core 6.2, 6.8, 6.2, 6.0 wide; foot 8.5 to 15.6 long from 63.6–65.4 out (the shortest at 66.5°); upright at its inner end; lip in to 59.8 to 62.6, 1.2 to 1.7 thick; two rivets each, 1.8–3.0 across (one in the first) | 6.0 wide, foot 6, lip to 64.2, 1.0 thick, no rivets (chosen) | width agrees, tested; foot, rivets and lip thickness drawn in step 52; lip's reach not (pillars pass under it) |
| Spacer under d2 | 16.5 to 24.9 from a center 2.9 mm from d (towards 240°); open 141° ± 3° centered on 44° (e at 41°); 1.7 ± 0.3 thick | 24.6 to 27.6 from d, open 100° towards e, 1.42 thick (chosen) | thickness agrees, tested; the rest drawn in step 52 |
| Exeligmos dial | a circular step in brightness inside the plate's back face, 12.2 ± 0.4 over half the dial, centered on i's hole within 1 mm; may be a corrosion edge | 12.9 [F2008 Fig. 2] | F2008 kept |
| Games dial | not in the scan: the back plate survives only round g, i and h | 12.1 [F2008 Fig. 2] | unchecked |
| Fragment D's arbor | round 4.6 ± 0.3, square end 3.5 ± 0.2 on [F2021-SI Fig. S13c–e], scaled by gear 63's 16.9 mm tips [F2021-SI p.36] | 5.2 and 3.6 [F2021-SI Fig. S14] | square agrees, tested; round drawn in step 52 |
| Fragment D's rivets | three, 120° apart, 11.9 out (11.3–12.2), 1.8 to 2.2 across | 11.0 out, 1.1 across [F2021-SI Fig. S14] | drawn in step 52 |
| Fragment D's pin | no scaled view of it | 0.8 by 7.4 (chosen) | unchecked |
| Spiral pointers' guiding pin | on [ASCE2014 Fig. 5], scaled by its own 2.300, 3.300 and 1.500: a stem 0.75 ± 0.1 wide and 2.2 ± 0.15 long, centered under the tip; Fig. 3 and [FJ2012 Fig. 24] don't show it | 1.0 square, 1.3 long (chosen) | drawn in step 52 |
| Arbors n and g behind the back plate | ASCE2014 gives no "4.4 mm": that was this project's reading of Fig. 5's shaft, which measures 4.6 to 4.8 | 3.3 through the plate (owner, 2026-12-11) | unchanged |

Kept means a higher-ranked source gives the drawn number and the ranking keeps it
(recommended, owner OK'd, 2026-12-12). What step 52 drew is measured on the drawn parts by
`CTRedrawsTests`. Spoke A's 15.9 at 25 mm is wider than FJ2012's 15.0, which is kept; the
brackets' lips reach in over b1's rim on the CT, where the pillars standing on b1 would strike
them as it turns, so the lips stop outside the pillars (recommended, owner OK'd, 2026-12-12). The rim's 50.7 contradicts both FJ2012's 7.8 mm rim and
the research session's reading of 55 to 56 above, which may have been the spacers' edge or a
thicker part behind b1 (not checked). The Main Plate's lower end is drawn at the CT's −95.0;
the case's wood Wright found against it [W2006 pp.324–325], which would cross the Saros dial,
is not drawn (owner, 2026-12-12).

**Mercury's and Venus's gears in the 2021 figures** (research session, 2026-12-11)

Where the 2021 model stands the gears between b1 and the Strap, from the text and from
\[F2021-SI Fig. S21a\], a plan seen from the front, scaled by b1's 65.0 mm.

- **Both pin gears stand over their spokes,** not on the Strap's center line: r1 over Spoke D
  and Mercury's 20 over Spoke B, each within 0.1° on the plan, and 11.5° clockwise of the
  Strap's line (5 to 7 mm off it, inside the Strap's 25.3 mm). The text agrees: Mercury's disk
  is "above Spoke B", Venus's "above Spoke D" \[F2021-SI Fig. S22 caption\], Mercury's arbors
  and pins need no recess "because there is no mechanism directly in front of the Strap on the
  line of Spoke B" \[F2021-SI §6.2.8\], and the outputs are "aligned with the cardinal
  directions, defined by the spokes on b1" \[F2021-SI §6.2.5\]. The model drew
  both on the Strap's line from step 7c until step 38 moved them.
- **The Strap** is 11.5° anticlockwise of the spokes on the plan (11° in the text, and as
  drawn), its B end towards Spoke A, the way it is drawn. Neither paper gives the direction in
  words.
- **Venus's idler 26** is 13.6 mm from the axis on the plan (drawn 11.25 until step 38). With r1 over
  Spoke D the model's own sizes put it 13.75 mm out, its tips 6.5 mm from the axis.
- **Mercury's idler 40** is 22.8 mm out on the plan, 8° anticlockwise of Spoke B. With the 20
  over Spoke B, 36.0 mm out, Mercury's 89, 40 and 20 at the module chosen for them in step 7c, 0.5, are
  0.15 mm short of reaching (47.75 mm of gears for 47.9); at 0.51 they reach, the idler
  23.1 mm out. The plan itself is not to scale here (its 20 is 38.3 mm out).
- **Tried and undone:** both pin gears over their spokes, Mercury's three gears at module
  0.51, and the nine tubes spaced evenly from the arbor to 8.8 mm with 0.5 mm walls. Of the
  full test run only the two lines that hold the pin gears to the Strap's line failed
  (`FrontGearLayoutTests/gearsStandOnTheirBearings`): nothing collided and every mesh held.
  Step 38 built all three.
- The paper's Supplementary Videos, in hand since this session as screen recordings (owner,
  2026-12-11; `ASSETS.md`), show these gears only in perspective: they agree by eye and can't
  be measured. Video S1 shows the order the parts go on.

**The 2021 text read line by line against the model** (research session, 2026-12-11; no code changed)

F2021 and F2021-SI were read sentence by sentence, with their figures and Tables S8 and S9,
against what the app draws; each difference was then checked on the paper's page and in the
code. Every tooth count, period relation and train, Table S8's sizes (f1's two radii swapped, above), Table
S9's pin geometry, the spokes' jobs, the Strap's 11°, the 15.0 mm and 9.7 mm spaces, the
order of the tubes and of the rings, and the gear counts (34 in front of b1, 35 behind, 30
surviving) agree. What differs or is open:

*The text says one thing and the app draws another*

- **The front gears are packed closer in the paper.** "We will follow a similar close-packed
  design when we reconstruct the Cosmos gearing" [F2021-SI §5.5.2]; "nine layers" between b1
  and the Strap, "some of the nine layers ... thinner than others —1.0 mm for the planetary
  disks and the D-plate" [F2021-SI §6.2.2]; "nine closely-packed layers" [F2021 p.7]. The app
  has eleven layers there, with 0.175 mm between each when this was read (`FrontGearLayout.Layer`, `layerGap`,
  step 7c; 0.206 mm since step 38, and 0.02 mm at the two joins below). Its five gear layers, the bar, the two disks and the D-plate make the paper's
  nine; the two more are the followers, each in a layer of its own. How the 2021 model fits
  the followers isn't said: only that each lies behind its disk [F2021 Fig. 5c, d]. Between
  the Strap and the Circular Plate the app has the paper's five layers, 0.53 mm apart
  (`CircularPlateLayout.layerGap`).
- **Venus's disk and r1 are one piece.** "The disk and gear are riveted together" and peened
  onto their arbor [F2021-SI §5.4]; drawn as two layers 0.175 mm apart until step 38.
- **The D-plate is soldered to the Strap** [F2021-SI §5.4, §5.5.1]; drawn 0.175 mm short of
  it until step 38. It is reconstructed "as asymmetrical", its straight edge reaching "about 3 mm further
  to the left than to the right" of the arbor, so the missing part can carry the idler 26
  [F2021-SI §5.4]; drawn until step 38 as a rectangle the Strap's width with r1 on its middle line, from 4 mm beyond r1 in
  to the Strap's central hole.
  The two joins (the disk on r1, the D-plate on the Strap, the other gaps sharing what is
  left) were tried and undone: nothing collided; the tests that hold a gap under the Strap
  failed as meant (`FrontGearLayoutTests/layersFitBetweenB1AndTheStrap`,
  `venusBracketStandsOnSpokeCsFlatAndHoldsItsArbor`), the D-plate's front lost its label
  (`PartLabelTests/everyListedFaceIsLabeled`), and the exploded view's order test failed
  throughout (`ExplodedViewTests/fullyApartEveryLayerIsClearAndEveryShaftStillReaches`).
  Step 38 built the two joins a hair apart, 0.02 mm, which the exploded view's test accepts,
  and gave the D-plate the outline [F2021-SI Fig. S14] and [F2021 Fig. 5c] draw: round about
  r1's arbor, its sides straight in to a lobe for the idler's bearing.
- **Jupiter's pin gear stood off its spoke.** "The eccentric pin-and-slot gears are arranged
  with their outputs aligned on the spokes of b1 to aid calibration" [F2021-SI Fig. S23,
  caption], and Fig. S23a draws the 43's axis on Spoke B's line, just outside the 65's, as it
  does Mars's and Saturn's. From step 7e the app turned Jupiter's 1.58 mm offset 235° round, so
  its idler cleared Mars's 64 and 38; tried on the spoke in those layers, Jupiter's 45 and 43
  overlapped by 0.21 mm. Step 39's layers put it on the spoke.
- **The mean Sun's bar misses the block's hole.** The block on Spoke D is 5.0 mm high with
  its hole "centred 2.3 mm from bottom" [F2021-SI Fig. S12d], "pierced to accommodate a fixing
  pin", and the bar "bridges the fixed gears" [F2021-SI §6.2.6], whose tops are at least
  3.8 mm above the spoke (the 1.2 mm central disk and two gears). Drawn until step 38, the bar was flat, from 4.3 to 5.8 mm above b1's face: it crossed the
  block's top and no pin joined them. How the 2021 bar gets from the hole's height up over
  the gears isn't said; [F2021 Fig. 5a] and [F2021-SI Fig. S22c] draw its end coming down at
  the block with a pin across it. Step 38 forked the bar's end astride the block and pinned it
  through the hole (sizes chosen).
- **Mercury's arbors may come through the Strap.** Its epicyclic gears' arbors and pins "do
  not need to be recessed below the level of the Strap because there is no mechanism directly
  in front of the Strap on the line of Spoke B" [F2021-SI §6.2.8], and Fig. S22h shows ends
  on the Strap's front; drawn ending at the Strap's back face (`FrontGearLayout.arbors`) until
  step 38 brought them through, 1.0 mm proud (chosen). The same sentence means Venus's are
  recessed, as drawn.
- **The Sun's "ray" may be a sunburst.** The supplement reads the Back Cover Inscription's
  line 22 as "a sunray of some sort or it may refer to a pointer" [F2021-SI p.5] and takes the
  Sun as "portrayed with a 'ray', as in many mediaeval astronomical clocks (Supplementary
  Fig. S2d-f)" [F2021-SI p.9], with the pointer named apart ("with 'ray' and 'pointer'"
  [F2021 p.2]); Fig. 7 draws a golden sphere in a ring of rays, with a pointer. Until step 42 the
  app drew the sphere and pointer only (the plan's earlier reason, "the text's 'ray' is the pointer", read
  more into the text than it says); since then a ring of 16 rays round the sphere (owner, 2026-12-11).
- **One letter in the Back Cover Inscription.** In line 26 the 2021 authors revise an
  uncertain ε to an uncertain α, "to match the word Παρά" [F2021-SI p.6]; the app engraves
  that α (`BackCoverInscription`; recommended, owner OK'd, 2026-12-11).

*In the text and not drawn*

- A spacer on the back of the Moon phase cap, between it and the Dragon Hand, soldered on:
  its trace survives in Fragment C [F2021-SI §5.5.2, Fig. S16d].
- The "curved and profiled plate that supports the Zodiac scale", soldered to its back
  [F2021-SI §5.5.1, Fig. S15].

*In the text, and drawn since step 36*

- r1's arbor, squared in the disk and the gear and round beyond, its cross hole and pin past
  the D-plate and its tip "finished in a shallow dome" [F2021-SI §5.4]. The text gives no
  sizes. Measured roughly on [F2021-SI Fig. S14], scaled by the disk's 43.0 mm: the round end
  5.0 to 5.6 mm across (drawn 5.2), the square hole in the disk about 3.9 mm a side (drawn
  3.6, so the square lies inside the round section), the pin about 0.7 mm across and 7.5 mm
  long (drawn 0.8 and 7.4).
- The rivets joining Venus's disk to r1 [F2021-SI §5.4]: "three rivets", which "pass through
  both disk and gear" [FJ2012 §3.6.2]; on Fig. S14 they stand 10.5 to 11.8 mm from the axis
  (drawn 11.0) and are about 1.1 mm across.
- The letters "ME" on the D-plate's soldered side [F2021-SI §5.5.1]. FJ2012 §3.6.2 reads them
  "on both the surface of the gear and of the disk" and takes them as 45, perhaps a gear
  number; the app follows the 2021 text. Neither gives their size or place.
- The pillars' "pierced ends for retaining pins" [F2021-SI §5.2]: the 2012 model has "a pierced
  end with a 1 mm diameter hole" [FJ2012 §2.7].
- Spoke D's block lies with its length along the spoke in [F2021-SI Fig. S12d]'s photograph
  (read off the picture), so its hole runs across the spoke. FJ2012 §2.6 measures the lug's
  core 5.6 mm tapering to 5.1, 1.5 wide and 4.9 high, where the 2021 figure gives 5.5 to 5.0,
  3.4 deep and 5.0 high; the 2021 numbers are drawn.

*In the figures only*

- **Four arms to a ring.** [F2021 Fig. 5c, d] and [F2021-SI Fig. S22i] draw Venus's and
  Mercury's rings each on four straight arms; the app drew three (chosen, step 28) and draws
  four since step 42.
- **The Dragon Hand on a disc.** [F2021 Fig. 5b, 6f] draw the nodes' tube ending in a disc
  that carries the hand, b0 coming through its middle; drawn since step 42, 36 mm across
  (`FrontDialLayout.dragonDiscRadius`; a narrow hub until then). From the front the Moon's disc hides it.
- **The planets' markers.** Fig. 7 draws balls ("little sphere" markers); the supplement
  describes stones with "a smooth polished cabochon cut" [F2021-SI §2.3.2]; the app draws
  low domes. Left: the text supports it.
- **The front pointers and stones on Fig. 7** (step 42; 1299 pixels square in the paper's PDF,
  the dial's 81 mm edge 639 pixels from the center, 7.89 pixels a millimeter; by eye, to about
  0.5 mm). The Dragon Hand's two tips 68.7 and 68.3 mm out and the Moon pointer's 68.8, about
  2 mm onto the zodiac's degree strokes, where FJ2012 §2.8's 68.7 mm pointers end: drawn at
  68.7. The Sun's pointer from 35.3 mm, at the drum's edge, to 75.6 (drawn from 35.0 to the
  zodiac's boundary, 73.35, kept). The golden sphere 4.4 to 5.1 mm across in a collar about
  6.0, with about 16 rays to 4.4 to 5.4 mm from its middle (drawn 5.0, 6.0, 16 and 5.0). The
  planets' markers about 3.8 mm across (drawn 3.6, to fit Mercury's ring) and the opposition
  markers 1.7 to 1.8 (drawn 1.7). Both ends of the Dragon Hand are arrowheads about 4.8 mm
  wide; the Tail is drawn forked, to tell it from the Head. The pointers are round rods 1.3 to
  1.7 mm across, the Moon's a flat silver blade (drawn flat bars, sizes kept). On Fig. 6f the
  Dragon Hand's disc is about 0.61 of the Moon's drum across (drawn 36 mm on the 60 mm drum).

*The paper's own slips, where the app is right:* Table S8's f1 row (above), and Fig. S22e's
caption, "40 ~ 24" for Mercury's 40 ~ 20.

**The Saros dial on Iversen's drawing** (step 37, 2026-12-11)

Measured on \[IJ2019 Fig. 1\], the page rendered at 400 dpi and its blue lines traced along rays from g every 0.1°; scale from the drawing's own turns, 8.2 mm apart \[IAM2016 §1.5\], 11.16 pixels a millimeter.

| What | On the drawing | In the model |
| --- | --- | --- |
| The lines round the last turn (46 traced) | 6.7 mm long (median; 6.4 to 7.1 but five cut short by letters or the junction), the same as the strips between turns. No line closes them on the outside | The last strip as wide as the others, 6.7 mm, with an outer edge line (step 5b) |
| The outermost turn's slot, center line | 70.2 to 70.7 mm from g at 6 and 9 o'clock (about 70.4), 66.4 at 3 o'clock | 72.25 mm (chosen within IAM2016's 73 ± 2 so the two spirals' ends meet), 68.0 at 3 o'clock |
| Fiducial marks inside the innermost turn | Four, at 12, 3, 6 and 9 o'clock, 6.3, 6.6, 6.8 and 6.3 mm long, each ending at the slot's inner edge | Four, 6.5 mm; the one at 3 o'clock 6.2 mm, short of the Exeligmos dial |

So the drawing's dial is about 2 mm smaller in radius than the model's and than IAM2016's measured range; its last strip is not narrower. Step 37 had planned to narrow the strip from this drawing and kept it instead (owner, 2026-12-11). Only the mark at 3 o'clock is seen on the fragments \[J2020 §2; IAM2016 pp.188–189, citing F2008-SI pp.39–40\]; Iversen draws all four without telling them apart.

**The 2021 model's layers for the superior planets** (step 30; Video S1 read in step 39)

The text gives the outputs' order from the Strap to the Circular Plate: true Sun, Mars, Jupiter,
Saturn \[F2021-SI §6.2.3\]. \[F2021 Fig. 6b\], seen from the Strap's side, adds three things, read
from a render at the paper's resolution:

- Each planet's slot gear is on the Strap's side of its pin gear: all three slots show, each with
  its pin coming through.
- Gears of different planets overlap in plan, so they turn in different layers; which layers,
  the render doesn't show.
- Each stud ends in a round boss with a pin through it across the stud, and the idlers turn on
  square-ended studs.

Supplementary Video S1 ("how this 3D system is constructed"; a screen recording, `ASSETS.md`)
adds the plate's gears part by part from 0:42 to 1:40. Read from frames one second apart
(step 39, by eye; the view is in perspective and the plate turns as the parts go on):

- 0:42 to 1:02: the gears on the arbors through the plate and the idlers go on at the plate,
  then the true Sun's crank and a wide round boss for each pin gear.
- 1:04 to 1:09: a pin gear goes on a boss as a ring round it, then its slot gear on top, with
  the long pin through the slot. 1:11 to 1:13: an output gear goes on at the center, meshing it.
- 1:15 to 1:24: the second planet the same way, its output gear arriving on its tube and
  stacking on the first, smaller than it.
- 1:25 to 1:32: the third: a ring with a hole much wider than the others' (Mars's 71 on its
  7.58 mm hub, as the app has had it since step 7e), then a slot gear with a long slot (Mars's
  80: its pin runs from 3.4 to 16.6 mm out).
- 1:33 to 1:40: the true Sun's follower, last, over everything.
- One square arbor carries gears of two trains (the 64's, with Mars's 38 and Jupiter's 45).
- The captions over the first two are "Jupiter", then "Saturn". Going by size, the first train
  is Saturn's (a large third gear, a small idler, a large pin gear under the largest slot gear:
  61, 40, 68, 86) and the second Jupiter's (three small gears alike: 45, 40, 43), which also
  agrees with the text's order and with the output gears' sizes, the larger nearer the plate.
  So the captions are taken to be swapped, or to lead the parts they name.

What it settles: every pin gear is between its slot gear and the plate, on a hub; the output
gears stack from the plate as Saturn, Jupiter, Mars. What it doesn't: which of the five layers
each pin gear stands in, and any size. Step 39 searched the four ways those rules leave and
found one that fits, at modules 0.46 to 0.50 ([circular-plate.md](features/circular-plate.md)).
Video S2's edge-on views (0:10, 0:37) were looked at and are too crowded to read layers from.

## The crank's handle in the papers

Only the keyway survives: "some sort of handle or crank, though only the keyway for the input
remains" \[FJ2012 §1.4.1\]. No paper gives what was on the axle a shape or a size, and the 2021
papers don't mention it. Collected for step 48:

| Design | Who | Standing |
|---|---|---|
| A knob | "Probably … a simple hand-driven knob or possibly a crank, though cranks are not known to have been in use in ancient Greco-Roman machines" \[J2017 p.54\]; Wright's "hand knob" and "driving knob" \[W2005c; W2005a\]; "input knob" \[J2020\]; "a lateral knob or a crank" \[BRU2020\] | What most authors assume; never drawn or sized |
| A crank: an arm with a handle | "Handle or crank" \[FJ2012 §1.4.1\]; "a knob or crank" \[IAM2016 §1.1\] | Allowed, thought less likely; not drawn |
| A turned wooden ball on a collar, nearly as wide as the box is deep | Wright's model, pictured \[W2006 Fig. 3, p.321\]; an earlier model of his with a round head on a neck \[W2005a Fig. 6\] | The only knob a paper pictures; a model, not evidence |
| A wide shallow bronze hand-wheel with a finger peg near its rim | The 2021 team's video of their model (UCL, video 03, about 0:29–0:33); not in the F2021 text or supplement | A render: ranks only for a hypothetical part's layout ([the reference set](#the-reference-set-which-source-settles-a-part)) |
| Price's folding crank handle | The drum on Fragment C, with a "folding handle" on its squared hole, fitted over the axle \[P1974 pp.20, 27\]; his museum model had it \[J2017\] | Refuted: the drum is the Moon phase cylinder, "palpably wrong" \[W2006 p.321; W2005b note 42\] |

How it was used bears on the grip. A turn is 78.6 days, so a year is about 4.6 turns and a day
4.6° of the knob. The gearing "would also have almost certainly resulted in intermittent jamming;
a human operator would feel this and immediately stop turning", and forcing a spiral pointer past
its slot's end could bend or break parts \[J2017 p.56\]. The dials show the mechanism stood only
about 11½ years past its epoch when it sank: little used, or wound back towards the epoch after
use \[C2017 pp.320–321\]. Other drawings and replicas (not sources): a plain drum
\[J2017 Fig. 3.9\]; Freeth's earlier digital model and three replicas with brass knobs, one
knurled on a neck \[BRU2020 Figs. 6–11\]; Price's own replica (Smithsonian NMAH 1979.3085.01)
with a flat knurled knob; recent replicas with a large hand-wheel and rim peg, as in the 2021
video. Published and replica knobs run about 3 to 10 cm across, by eye. The knob drawn since step 48 is this project's design from that
([crank.md](features/crank.md)).

## Materials and workmanship

What the parts were made of and how they were worked, for the materials and finishes of
batch 8. Every finding here comes from corroded fragments: Caley's sample held "no free metal", and
Smith's two 1 mm bits only a partly metallic core 0.33–0.42 mm thick \[P1974 App. I, pp.63, 66\].

**The bronze of the gears and plates**

| Finding | Source |
| --- | --- |
| A simple tin bronze: copper with tin, "no other metals being present as more than the expected impurities"; no zinc, so not brass; no large amount of lead, unlike later Greek bronzes; not gilded | \[P1974 App. I, pp.63–66\] |
| About 4.1 % tin, from Dambergis's analysis cited by Rediadis in 1910, though IAM2016 notes it was made on other finds from the wreck, not the mechanism | \[P1974 p.11, p.63\]; \[IAM2016 §2.3, p.59 and note 82\] |
| Spectrograph (C. S. Smith, 1959, two debris samples): tin 1–10 %, "reasonable to suppose" about 5 %, agreeing with the microstructure; lead 0.3–0.6 %, arsenic 0.1, nickel 0.06–0.1, gold 0.04–0.06, iron 0.05; each figure good only to "±50 per cent" | \[P1974 Table 5, p.64\] |
| Chemical test (E. R. Caley): copper the main metal, tin much less, iron less still; lead looked for and not found, by several tests | \[P1974 App. I, p.63\] |
| Hardness 38–62 HV in the uncorroded core, which "suggest an annealed bronze containing less than 5 per cent tin"; a single alpha phase, no second phase (which appears above about 14 % tin in equilibrium) | \[P1974 App. I, p.66\] |
| Voulgaris et al. restate Price's result as "Cu 95% and Sn 5% ± 50%" and work with 95/5 bronze, density 8.8 g/cm³ | \[V2018-DS Introduction, Table 1\] |
| A newer surface analysis of small inscription fragments (P. Mitropoulos, University of Athens) found 85 % copper and 15 % tin, and also two "pewter-like" alloys mostly of tin, with less copper and lead: very soft, suited to engraving, not to parts that must be rigid. It is reported only through Zafeiropoulou 2012, an exhibition catalog | \[IAM2016 §2.3, p.59 and notes 84–85\] |

Reading it: the gears and plates were a low-tin bronze, near 5 % tin, with almost no lead.
Unleaded bronze suits sheet worked cold, which is why later, leaded Hellenistic bronze was not
used \[IAM2016 note 83\]; \[V2018-DS\]. Whether some inscribed plates (the covers, the
Back Plate) were a different, tin-rich alloy is open: Price's samples were "likely ... chiefly bits
broken off the inscribed plates and the accretion layers", yet showed a low-tin bronze \[IAM2016 §2.3, p.59\], and the
tin-rich finds are surface analyses of a few fragments, not published in full. At 15 % tin a
bronze is paler and more golden than at 5 %; a tin-rich pewter-like plate would be gray.
The app draws every plate and cover the same alloy (owner, 2026-12-13); the Main Plate and the
pointers are drawn a darker bronze.

**How the sheet and gears were worked**

- Almost every part was cut from bronze sheet 2.0 to 2.3 mm thick; the Main Plate is two such
  sheets laid together \[P1974 p.20\]. The sheet had been "worked fairly extensively, probably
  by cold hammering with intermediate anneals and then finally annealed at about 500–600
  Centigrade (a dull red heat)"; the grains are even, so not hot-hammered; a little cold work
  after the anneal, "for example, in a final planishing operation or by the tracing tool used to
  apply the inscriptions" \[P1974 App. I, p.66\]. (Planishing: smoothing a sheet with light,
  overlapping hammer blows.)
- The parts were then shaped "by sawing and filing and drilling" \[P1974 p.63\]. The teeth are
  triangular, cut by hand ([Disputes](#disputes-and-alternative-reconstructions), "Mechanical
  reliability").
- **The arbors were turned.** Voulgaris et al. find conical center holes, of about 25°, at the
  ends of many arbors (a, b inner, c, e inner, f, g, h, m, n, and z in Fragment C): the marks
  of a bar held between two centers and turned while filed, probably driven by foot. Most
  arbors, they measure, are about 5 mm across and 40 mm long (Price gives "in most cases 2–4
  mm", above); e's output shaft is square, round and pentagonal along its length, all on one
  center \[V2019-MT §3.1\]. Their lathe is modeled on the vertical one in the Petosiris tomb
  painting, about 300 BC \[V2019-MT §2.3\]. They go further: from the round shapes of "gears
  and the Lunar Disk" they conclude "many of the mechanical components" were shaped by
  rotation on a lathe \[V2019-MT §3.1\]. The center holes are evidence for the arbors only;
  for the gears and plates, Price's metallography says hammered sheet, sawn, filed and drilled.
  So the app's choice (step 62) is narrower than the source: faint turning rings on round arbors
  and hubs, none on gears and plates. All of this is the authors' reading of the CT and
  photographs, not a measurement of tool marks.
- The rings' divisions were started from a faint scribed circle, drawn with a compass, on the
  Zodiac and Egyptian calendar rings \[V2019-MT §3.1\].
- The lettering was engraved with a burin, a tool that removes metal: the CT shows no raised
  ridges beside the grooves, as a hammered tracer would leave \[IAM2016 §2.3, p.59\].
- Joints are pins, rivets, nails and sliding catches, "no screws or nuts and bolts" \[FJ2012
  §2.4.1\], and solder \[P1974 p.28\]; \[V2018-DS\]. b1's four spokes are
  mortised into the rim, soldered and riveted, and one broken spoke joint was repaired with a
  riveted T-shaped plate \[P1974 p.28\]. (Price's other repair, a soldered tooth on k2
  \[P1974 p.35\], is now read as k2's slot for the pin-and-slot \[W2005b p.61\].)

**The other metals: solder and iron**

From how strongly each part absorbs X-rays in the CT, Voulgaris et al. find two materials
besides the corroded bronze \[V2018-DS\]:

- **A lead-tin alloy**, darker in the CT than bronze. The spacers between gears on one axis
  (k1 and k2, e5 and e6, c1 and c2) are made of it; and it is the solder that holds the
  C-shaped spacer under d2, two of the five spacers under b1, a1's base and the spacer shared by
  h1 and i1 to the Main Plate. They read it as soft-solder like Pliny's *tertiarium*, two parts
  lead to one of tin. F2021-SI likewise names solder for two of b1's spacers and the
  horseshoe-shaped spacer on d \[F2021-SI §5.5.2\]; it finds solder beads of very high X-ray
  density, "suggesting lead content", on the curved plate behind the Zodiac scale in Fragment C,
  and from them proposes that the D-plate, which shows no rivets or lugs, was soldered to the
  Strap \[F2021-SI §5.5.1, Fig. S15\]. Price's 0.3–0.6 % lead may come from such joints
  \[P1974 p.63\].
- **Iron pins**: most pins look brighter than the gears in the CT, which fits rust, not bronze;
  Price's trace of iron in one sample "may be due to the presence of a small pin of that
  metal" \[P1974 p.63\]; \[V2018-DS\]. Only an inference from X-ray absorption.

**Finish and lubrication**

"In order to overcome friction, it is likely that the surfaces of the gears were highly
polished and well lubricated", as the gears lie face to face \[FJ2012 §2.4.1\]; a 1.1 mm
hole drilled outwards from a bearing ring set in one of b1's spokes is "possibly part of a
lubrication system, though we advance this idea with some diffidence" \[FJ2012 §2.6\]. The
2021 team lists friction and lubrication as future research \[F2021-SI §5.5.3\]; ASCE2014
suggests grease in the cavities in a spiral pointer's cap, among other readings \[ASCE2014
note 12\]. No residue is reported. Nothing of this is drawn.

**Stones and precious metals**

The 2021 model's planet markers: Sun gold, Moon silver, and polished cabochon stones for the
rest (above, "Look and materials") \[F2021-SI §2.3.2\]. These follow Hellenistic jewelry and
an astrologer's board; no marker survives.

**The case's wood**

A small part of the box and of a wooden sub-frame survive in Fragments A, F and 14 \[FJ2012
§1.4.1\]; one piece of the wood, now largely gone, is seen in an early photograph \[W2006
note 9\]. No paper names its
species. (Price's "elm wood" is from the ship, in his account of the wreck's dating
\[P1974 p.8\].) Any species drawn is chosen.

**Bronze's color, measured**

Step 61 started from these measurements. The usable numbers are
Mödlinger et al.'s: copper-tin alloys made from pure metals, chill-cast, cold-rolled, polished
to 1 µm diamond, and measured at once with a Minolta CM-2600D spectrophotometer (integrating
sphere, d:8 geometry, specular included, "SCI"), each value the mean of 7 to 10 readings; the
illuminant and observer are not stated \[MKBB2017 §2, Table 1\]. CIELAB values (L* lightness,
a* red, b* yellow):

| Alloy (wt % tin) | L* | a* | b* | Relevance |
| --- | --- | --- | --- | --- |
| Copper | 87.9 | 14.3 | 15.6 | |
| CuSn4 | 87.4 | 11.8 | 19.0 | brackets the gears' bronze, about 5 % |
| CuSn6 | 89.0 | 9.4 | 18.6 | brackets the gears' bronze, about 5 % |
| CuSn12.7 | 84.9 | 5.5 | 19.7 | brackets the 15 % plate fragments |
| CuSn16.3 | 86.7 | 5.2 | 16.9 | brackets the 15 % plate fragments |
| Tin | 92.0 | 0.4 | 3.3 | the tin-rich alloys' main metal |

From 4 % tin up, the alloy turns less red and a little more yellow; up to about 16 % it is still
seen as yellow, and past that it grays \[MKBB2017 §3.4\]. Their reflectance spectra (380–740 nm)
are shown only as normalized plots. Other measurements found:

- Callet & Zymla's complex refractive indices (n, k) for copper, tin and 10, 20 and 30 % tin
  bronzes, by ellipsometry at 1 nm steps, are printed only as plots of the visible range, with
  no 5 % alloy \[CZ2004 Fig. 1\]. They give the usual names: 0–5 % tin red, 5–15 % gold, above
  15 % light gold, 30 % gray with a pink shade, above 32 % gray, tin white-silvery \[CZ2004 Table 2\]; and
  roughness lightens and desaturates a metal's color \[CZ2004 §4.2\].
- Pure copper's n and k are freely tabulated (Johnson & Christy 1972, on refractiveindex.info).

Drawn as a metal's reflectance, the measured 4–6 % color is a pale salmon, like a copper cent
days from the mint: a freshly polished surface, which real bronze keeps only for days or weeks
before the first toning. The app's Lightly Toned bronze is matched to photographs of
uncirculated 95/5 bronze US cents (owner, 2026-12-13); the default age, Used, is browner, and the
measured color is kept for Freshly Polished (step 63): [materials.md](features/materials.md).

## Disputes and alternative reconstructions

Broadly agreed: the back gearing (Metonic, Saros and their subsidiaries), the Sun–Moon gearing with the lunar pin-and-slot, a 205 BC epoch, and that the planets were shown somehow. Everything else below is open.

| Topic | Positions | Status |
| --- | --- | --- |
| Planet display | None (Price 1974; Voulgaris et al. 2026); coaxial pointers on epicyclic trains (Wright 2002); pin-and-slot units on b1 (Carman, Evans & Thorndike 2012; Freeth & Jones 2012); rings with compound trains (Freeth et al. 2021) | Open. 2021 is the only full gear table; Wright's per-planet counts are paywalled |
| Calendar ring | 365 (2021 model, movable for leap years); 354 lunar (Budiselic et al. 2020, 347–367 range); 355.24 or 354.08 holes, 360 strongly disfavoured, 365 not plausible (Woan & Bayley 2024) | Shifted to 354 since 2020 |
| Zodiac scale | Deliberately non-uniform to show solar anomaly (Evans, Carman & Thorndike 2010; Carman & Evans 2019) vs accidental unevenness (Freeth 2021) | Open; 2021 rejects non-uniform |
| Moon phase | Two-gear differential, crown gear reversed (Wright 2006; Freeth 2021) vs four-gear with tiny pin-and-slot (Carman & Di Cocco 2016) | Open; effect barely visible |
| Nodes | Dragon Hand on −5/93 train (Freeth 2021, no evidence) vs Draconic gearing on Fragment D / r1 (Voulgaris et al.) | Open |
| Epoch | 205 BC (Freeth 2014; Carman & Evans 2014; Jones 2020) vs 22/23 Dec 178 BC (Voulgaris et al. preprint 2022) | 205 BC majority |
| Saros gear | 222 (Price/Karakalos) vs 223 (Wright, then all later work) | 223 settled |
| Mechanical reliability | Triangular teeth alone cause negligible error, but with Edmunds' error estimates jamming becomes likely (Szigety & Arenas 2025 preprint, called speculative) | Interesting, not needed |

If the app ever offers switchable reconstructions, the calibre design can hold them: shared back gearing, different front modules. The blocker is data, not code: only the 2021 front has a complete open gear table.

## Pitfalls for the code

- **"q1" means two different gears.** In \[F2006-SN\] and \[F2021-SI Table S8\], q1 is a real, surviving 20-tooth contrate gear. The 2008 gearing diagram \[F2008-SI Fig.14\] labels the hypothetical 60-tooth Callippic output gear "q1" too. Give the Callippic gear its own name.
- **Mercury's last gear is 20, not 24.** The caption of \[F2021-SI Fig. S22(e)\] says "40 \~ 24 for Mercury"; Fig. S21, the main text and the arithmetic require 20 (with 24 the ratio would be 1513/576).
- **Gear names changed over time.** Price, Wright and Freeth labels differ; the table in \[F2006-SN Notes 3\] maps them side by side. 2008 relabelled the "Callippic" dial as the Olympiad dial and placed a new Callippic dial beside it. Use the 2021 labels and keep a mapping table.
- **Non-integer turns.** Several outputs turn a fractional number of times per year (Saros 940/4237, Exeligmos 235/12711, Mercury's 1513/480 relation). Lepine's whole-beats-per-turn precondition will not hold; use exact fractions with a common time unit (days, with the 365¼-day year).
- **Sign conventions.** Clockwise seen from the front is positive \[F2021-SI §4.1.2\]. Back dials are seen from the back, so the Metonic pointer's −5/19 is clockwise on the back \[F2008-SI p.22\]; the Olympiad dial turns anticlockwise on purpose.
- **Uniform module is wrong.** Assuming module 0.5 makes b1 too small (111.5 mm vs \~129 mm). Use the per-gear modules in Table S8; for hypothetical gears, the authors pick modules to make axes coincide (e.g. nodes train 0.482/0.478, Venus 0.53/0.54) \[F2021-SI pp.25, 36\].
- **Loose meshing.** Triangular teeth need extra centre distance beyond (z1·m1 + z2·m2)/2 or the gears bind \[F2021-SI §4.1.1\]. Matters for geometry, not kinematics.
- **Dates.** Before 1582, Horizons and NASA eclipse tables use the Julian calendar; 205 BC is astronomical year −204. Ancient months start at first crescent, not conjunction.
- **Two calendars on one machine.** The Egyptian calendar ring (365 days, movable) and the Metonic lunisolar calendar (235 months) are separate systems; don't derive one from the other.
- **Wikipedia disagrees with the papers** in places (e.g. labelling Fragment D's gear, the Olympiad pointer direction, case size). Prefer the primary sources tagged here.

## What is still missing

Nothing below blocks the core: the gear engine, ratios, calibration and astronomy tests can be built from what is here. The gaps affect drawing fidelity and one set of test values.

| Gap | Affects | Where it could come from |
| --- | --- | --- |
| Back-plate arbor positions (x, y) | Drawing the back gearing; not the kinematics | Meshing pairs fix centre distances (sums of pitch radii); angles must be measured from \[F2006\] gearing figures, the CT volume (Harvard Dataverse) or the fragment scans, or chosen and documented. One published distance: axes n–o 24.4 mm. Done in step 3a from IAM2016 §1.5's axis distances: [layout](features/layout.md). Checked on the CT in step 30, which found e, c, d and f on the wrong side or off; moved in step 31 (above, "The back axes on the CT") |
| Dial dimensions: zodiac, calendar and planet ring radii; spiral pitch and cell spacing of the Metonic and Saros dials; subsidiary dial sizes and positions | Drawing the dials | Back done in step 3a, front in step 3b: zodiac and calendar from \[CE2019\] scaled by \[IAM2016 §1.5 (7)\], planet rings measured on \[F2021 Fig. 7\]: [layout](features/layout.md) |
| Freeth 2014 supporting information (Tables S1–S6, Note S4) | Index-letter tables and revised glyph-time readings for the eclipse tests | Now in hand \[F2014-SI\] |
| Planet calibration values | Starting phases of the five planets | Not published as numbers. Done in step 7a from JPL's sky at the epoch: [planets](features/planets.md) |
| Other reconstructions' tooth counts (Wright; Freeth & Jones 2012 front; Voulgaris Draconic gearing) | Only if alternatives are wanted | Wright's papers (paywalled: Antiquarian Horology 2003–07, Almagest 2013); \[FJ2012\] (have) for the 2012 front |
| The 2021 model's layer order for the superior planets | Step 39's layers | Partly known: Supplementary Video S1 of F2021 (CC BY-NC; a screen recording, `ASSETS.md`) shows the order the parts go on, read in step 39 (above); which layer each pin gear stands in is not published |
| Hypothetical back gears' modules | Exact drawing of n1–n3, p1–p2, m3, the Callippic gear | Choose modules that close each centre distance, as the 2021 authors do for theirs. Chosen in step 3a: [layout](features/layout.md) |

## Sources

### The reference set: which source settles a part

Decided by the owner, 2026-12-10; Wright's 2005 papers and Price 1974 placed, and ranks 3, 5
and 6 set apart, on 2026-12-11 (recommended, owner OK'd). For any part's shape, size or place,
take the first of these that says something, and cite it:

1. **F2021 and F2021-SI, in words and numbers.**
2. **The modern papers F2021 relies on for that part**, where F2021 is silent: W2006 for the
   Moon phase cylinder (Fragment C), IAM2016 and IJ2019 for the dials and inscriptions,
   ASCE2014 for the back spiral pointers (at one remove: F2021 cites IAM2016 for the back
   dials, which cites ASCE2014 for the pointer), FJ2012 for sizes, F2006/F2006-SN and
   F2008/F2008-SI for the back gearing 2021 adopts, F2014 for the epoch and eclipses, and
   Wright's 2005 papers (W2005a, W2005b, W2005c). Of Wright, only what he observed on the
   fragments counts; photographs of his own model and his ideas of what the dials showed do
   not. He is here because W2006, the same author and examination, already is; Wright and
   Bromley had their own X-ray tomography; and FJ2012 credits him for the pin-and-slot's
   bridge (its notes 54, 56) and the fixed pipe's squared boss (note 74).
3. **A size scaled from a published CT slice or photograph**, marked "measured on" (as
   Fragment A's back axes on the published CT slices are).
4. **Price 1974** (P1974), tagged pre-CT: which fittings exist and their shapes; sizes only as
   a rough guide; never his interpretations (he took the fixed pipe's squared boss for a hole
   in b1's hub, and the Moon cylinder for a crank handle). Where his measurements can be
   checked they are usually within 0.5 mm but sometimes 1 to 2 mm large (b1's radius 63.0
   against 65.0; a spoke's lug 8.3 × 3.9 × 6.3 against FJ2012's 7.3 × 2.2 × 5.7), as measuring
   over corrosion would give.
5. **A measurement on a 2021 render** (F2021 Figs. 6–7, F2021-SI Figs. S24–S25): the layout of
   hypothetical parts only, not sizes, and a shape seen only in a render (the stepped ring
   heights in Fig. S24, say) is not copied. A size that follows a render is "chosen", and says
   which figure (step 42's stones and golden sphere). The shapes copied from a render, each
   by the owner's decision of 2026-12-11: the Moon phase cylinder's rod (step 41), and the
   Sun's ring of rays, the Dragon Hand's disc and four arms to a ring (step 42).
6. **This project's own reading of the raw CT data** ("Depths and places on the CT"), marked
   as ours: a published expert reading of the CT outranks it (owner, 2026-12-11). One
   exception, part by part: where it clearly contradicts Price 1974, the CT's size is drawn
   for a1's socket, b1's hub and the bridge over k2 (owner, 2026-12-12; "The fittings on the
   CT"), for the Main Plate's 2.0 mm, a single sheet, not Price's double plate (owner,
   2026-12-12, step 49), and for the Main Plate's lower end, 95.0 mm on the CT over Price's
   about 104 [P1974 p.20] (owner, 2026-12-12). Carman & Di Cocco's CT measurements of the Moon phase cylinder
   [CDC2016 §1], scaled by the 0.9 of their note 8, rank here too, for that piece's chosen
   sizes only (recommended, owner OK'd, 2026-12-12); elsewhere CDC2016 is background.
7. **Chosen**, marked `// chosen`.

Where two sources of one rank disagree, the later one is taken and the other noted.

What Price and Wright say that the model doesn't draw: `docs/ideas.md`, "Surviving fittings
the model lacks, from Price 1974 and Wright 2005". What they describe that step 46 drew,
with each size's source: "The fittings on the CT". Of Wright's findings the lunar table's
slot and stepped stud are rank 2 [W2005b p.61]; his sentence on a guard piece over the two
wheels describes his own model, so it is not one.

One number of F2021's is set aside as a misprint, so rule 2's paper is used in its place: f1's
radii in Table S8 ("Surviving gears", above; owner, 2026-12-10, step 31).

Every other source on this page is background: it serves only the alternatives in the Settings
panel (BTDR2020 and WB2024's calendar ring, CDC2016's moon phase but for the cylinder's
sizes in rank 6, ECT2010 and CE2019's uneven zodiac) and the tests (JPL, NASA-EC, J2020), never a new shape or place.

Tags used in the brief. "Have" = a copy of the PDF is kept with the project's reference material (not in git). Licences as stated by the publisher; numbers (tooth counts, ratios, dates) are facts and can be used freely with credit, figures and videos cannot be copied without checking. Page numbers cited here are the printed ones, except where marked "PDF p." (J2020 and F2014-SI print none).

### Primary: the recommended reconstruction

| Tag | Source | Licence | Have | Used for |
| --- | --- | --- | --- | --- |
| F2021 | Freeth, Higgon, Dacanalis, MacDonald, Georgakopoulou & Wojcik, "A Model of the Cosmos in the ancient Greek Antikythera Mechanism", *Scientific Reports* 11:5821 (2021). [Article](https://www.nature.com/articles/s41598-021-84310-w) | CC BY 4.0 | Yes | The 2021 model, 69 gears, front Cosmos |
| F2021-SI | Supplementary Information 4 to F2021 (59 pp., corrected Aug 2021). [PDF](https://static-content.springer.com/esm/art%3A10.1038%2Fs41598-021-84310-w/MediaObjects/41598_2021_84310_MOESM4_ESM.pdf) | CC BY 4.0 (videos CC BY-NC) | Yes | Table S8 surviving gears; Figs. S21, S23 front trains; Table S9 pin geometry; Tables S5–S6 period-relation errors; dimensions; calendar and leap-day scheme |
| F2021-C | Author Correction to F2021, *Scientific Reports* 11:17361 (2021). [doi:10.1038/s41598-021-96382-9](https://doi.org/10.1038/s41598-021-96382-9) | CC BY 4.0 | – | Confirms changes are typographical only (ϒ vs Ψ; fractions −12/223, −5/93) |
| F2006 | Freeth et al., "Decoding the ancient Greek astronomical calculator known as the Antikythera Mechanism", *Nature* 444:587–591 (2006). doi:10.1038/nature05357 | Publisher terms | Yes | Back gearing, lunar anomaly pin-and-slot, case size |
| F2006-SN | Supplementary Notes to F2006 (24 pp.) | Publisher terms | Yes | CT tooth-count table with ranges and the Price/Karakalos/Wright mapping (Notes 3, p.13); tooth-counting method |
| F2008 | Freeth, Jones, Steele & Bitsakis, "Calendars with Olympiad display and eclipse prediction on the Antikythera Mechanism", *Nature* 454:614–617 (2008). doi:10.1038/nature07130 | Publisher terms | Yes | Metonic calendar, Olympiad dial |
| F2008-SI | Supplementary Information to F2008 (45 pp.) | Publisher terms | Yes | Revised gearing diagram with hypothetical back gears (Fig. 14, p.22); Metonic months and excluded days; Olympiad setup; provisional glyph times (Figs. 21–22); four-turn Saros rationale |
| F2014 | Freeth, "Eclipse Prediction on the Ancient Greek Astronomical Calculating Machine Known as the Antikythera Mechanism", *PLOS ONE* 9(7):e103275 (2014). [doi:10.1371/journal.pone.0103275](https://doi.org/10.1371/journal.pone.0103275) | CC BY | Yes | Eclipse Year Model; 205 BC epoch; FM1 −204 May 12; synchronizing eclipses; glyph-time errors |
| F2014-SI | Supporting information to F2014: Figures S1–S21, Tables S1–S6, Notes S1–S5 (32 files, kept joined as one 59-page PDF) | CC BY | Yes | Index-letter tables, revised glyph times (Note S4, Table S3) |
| FJ2012 | Freeth & Jones, "The Cosmos in the Antikythera Mechanism", *ISAW Papers* 4 (2012). [Online](http://dlib.nyu.edu/awdl/isaw/isaw-papers/4/) | Open (NYU ISAW) | Yes | Calibration procedure (§3.9); spoke and pillar measurements; pointer and inscription sizes; 2012 front model for comparison |

### Epoch, calendar and other reconstructions

| Tag | Source | Have | Used for |
| --- | --- | --- | --- |
| CE2014 | Carman & Evans, "On the epoch of the Antikythera mechanism and its eclipse predictor", *Archive for History of Exact Sciences* 68(6):693–774 (2014). doi:10.1007/s00407-014-0145-5 | Yes | Independent 205 BC epoch |
| J2020 | Jones, "The Epoch Dates of the Antikythera Mechanism (With an Appendix on its Authenticity)", [*ISAW Papers* 17](https://dlib.nyu.edu/awdl/isaw/isaw-papers/17) (2020) | Yes | Confirms 205 BC; time error σ 1.85 h (PDF p.18); mean error +0.24 h per Saros, spread 0.67, 1.35, 2.02 h (PDF p.20) |
| J2017 | Jones, *A Portable Cosmos: Revealing the Antikythera Mechanism, Scientific Wonder of the Ancient World*, Oxford University Press (2017) | Yes | General reference; Metonic calendar |
| I2017 | Iversen, "The Calendar on the Antikythera Mechanism and the Corinthian Family of Calendars", *Hesperia* 86(1):129–203 (2017) | Yes | Calendar epoch 23 Aug 205 BC |
| BTDR2020 | Budiselic, Thoeni, Dubno & Ramsey, "The Antikythera Mechanism – Evidence of a Lunar Calendar", parts 1 and 2, *Horological Journal* (digital December 2020, print March 2021) | Yes | Calendar ring \~354 holes (347–367) |
| G2024 | Gautschy, "Lunar Calendar (Time Measurement)", *UCLA Encyclopedia of Egyptology* (2024). [eScholarship](https://escholarship.org/uc/item/4zq1z7q1) | Yes | Egyptian lunar month began at the Moon's morning invisibility, LD 1 on the new-moon day about 70% of the time; Papyrus Carlsberg 9's civil-based scheme, 309 lunar months in 25 civil years, 9 of them with 13 months: step 6c |
| WB2024 | Woan & Bayley, "An improved calendar ring hole-count for the Antikythera mechanism", *Horological Journal* (27 June 2024); [arXiv:2403.00040](https://arxiv.org/abs/2403.00040) | Yes | 355.24 or 354.08 holes; 365 not plausible |
| VVL2022 | Voulgaris, Mouratidis & Vossinakis, "The Initial Calibration Date of the Antikythera Mechanism after the Saros spiral mechanical Apokatastasis", [arXiv:2203.15045](https://arxiv.org/abs/2203.15045) (later published in *Almagest*) | Yes | Alternative 178 BC start |
| V2018-DS | Voulgaris, Mouratidis & Vossinakis, "The dark shades of the Antikythera Mechanism", *Journal of Radioanalytical and Nuclear Chemistry* (2018), doi:10.1007/s10967-018-6255-9 | Yes | The metals: bronze, lead-tin solder, iron pins, read from X-ray absorption in the CT (materials) |
| V2019-MT | Voulgaris, Mouratidis & Vossinakis, "Ancient machine tools for the construction of the Antikythera Mechanism parts", *Digital Applications in Archaeology and Cultural Heritage* 13:e00092 (2019), doi:10.1016/j.daach.2019.e00092 (accepted manuscript) | Yes | Turned arbors, conical center holes, the compass circle on the rings (workmanship) |
| MKBB2017 | Mödlinger, Kuijpers, Braekmans & Berger, "Quantitative comparisons of the color of CuAs, CuSn, CuNi, and CuSb alloys", *Journal of Archaeological Science* 88:14–23 (2017), doi:10.1016/j.jas.2017.09.001 | Yes | Measured CIELAB color of copper-tin alloys by tin content (step 61) |
| CZ2004 | Callet & Zymla, "Rendering of binary alloys: example and validation with bronze", in *Computer Vision and Graphics* (ICCVG 2004), *Computational Imaging and Vision* 32:469–476, Springer (2006), doi:10.1007/1-4020-4179-9_67 | Yes | Plotted n and k of copper, tin and three bronzes; color names by tin content (step 61) |
| V2026 | Voulgaris et al., *Heritage* (28 Feb 2026) | – | No-planets reconstruction; critique of the Dragon Hand |
| V2026-FCI / V2026-FCI-SM | Voulgaris, Papathanassiou, Mouratidis & Vossinakis, "Reconstructing the Antikythera Mechanism's Front Cover Plate Text and Predicting Planetary Positions and Phases", Research Square preprint (July 2026), doi:10.21203/rs.3.rs-10333250/v1, with supplementary material; not peer reviewed | Yes | Front Cover text: period relations Venus 289 in 462 years, Jupiter 315 in 344, Saturn 427 in 442 (as the 2021 trains), but Mercury 145 in 46 (2021: 1513 in 480): check in step 7. Planet phase tables (S7–S11), possible step-7 test data. Zodiac signs run clockwise (S6.2). Argues the planets were read from the text, not geared |
| VAL2025 | Valamontes, "Reconstruction Model for the Antikythera Mechanism", v1.6.2 (Dec 2025), Kapodistrian Academy of Science; no sign of peer review | Yes | Optimization model predicting missing eclipse glyphs and index symbols. Step 5 at most, and only where a peer-reviewed source agrees |
| BRU2020 | Bruderer, "The Antikythera Mechanism", *Communications of the ACM* 63(4) (2020), review article | Yes | Overview; Skoulatos & Brandl's help menus (Figs. 12–13) and Lin & Yan's train diagram (Fig. 14), models for the guide mode and a schematic view (docs/plan.md, steps 80 and 81) |
| AUTH2019 | ASME Historic Mechanical Engineering Landmark brochure by the Thessaloniki research team (AUTH/UOM), National Archaeological Museum (2019); popular overview, not a primary source | Yes | No new numbers. Ideas only: an evidence-only preset, the guide cards' tone (docs/plan.md, step 80). Its Games dial omits Halieia, an older reading than the code's |
| W2006 | Wright, "The Antikythera Mechanism and the early history of the Moon-phase display", *Antiquarian Horology* 29(3):319–329 (2006) | Yes | The two-gear moon phase as first proposed: step 6 |
| W2002 | Wright, "A Planetarium Display for the Antikythera Mechanism", *Horological Journal* 144(5):169–173 (2002), and later papers to 2013 | – | Epicyclic pointer reconstruction (counts paywalled) |
| CET2012 | Carman, Thorndike & Evans, "On the pin-and-slot device of the Antikythera Mechanism, with a new application to the superior planets", *JHA* 43(1):93–116 (2012) | Yes | Indirect superior-planet mechanisms |
| ASCE2014 | Anastasiou, Seiradakis, Carman & Efstathiou, "The Antikythera Mechanism: the construction of the Metonic pointer and the back plate spirals", *JHA* 45(4) (2014) | Yes | The back spirals' geometry and the Metonic pointer's follower: step 3 (layout) and step 5 |
| C2017 | Carman, "The Final Date of the Antikythera Mechanism", *JHA* 48(3):312–323 (2017) | Yes | Dating argument; background |
| ECT2010 / CE2019 | Evans, Carman & Thorndike, "Solar anomaly and planetary displays in the Antikythera Mechanism", *JHA* 41(1):1–39 (2010); Carman & Evans, "Babylonian solar theory on the Antikythera mechanism", *AHES* 73:619–659 (2019) | Yes | Non-uniform zodiac argument |
| IAM2016 | Special issue "The Inscriptions of the Antikythera Mechanism", *Almagest* 7(1) (2016), 311 pp.: the front cover, front dial and parapegma, back dial and back plate, and back cover inscriptions, with dial descriptions ([NYU archive](https://archive.nyu.edu/handle/2451/71597)) | Yes | Dial layouts and inscriptions: step 3 (layout) and the Part 2 inscriptions |
| IJ2019 | Iversen & Jones, "The Back Plate Inscription and eclipse scheme of the Antikythera Mechanism revisited", *AHES* 73:469–511 (2019) ([NYU archive](https://archive.nyu.edu/bitstream/2451/48012/2/Iversen%20and%20Jones%202019%20BPI%20AHES.pdf)) | Yes | Revised eclipse-scheme readings, for the eclipse tests; the Back Plate Inscription's text lines (step 27d) |
| V2025-ZOD | Voulgaris, "Reconstructing the Antikythera Mechanism's central front dial parts – division and placement of the zodiac dial ring", *Journal of Astronomical History and Heritage* 28(1):257–279 (2025); [arXiv:2505.08484](https://arxiv.org/abs/2505.08484) | Yes | Zodiac ring division and placement: step 3 (layout) |
| CDC2016 | Carman & Di Cocco, "The Moon Phase Anomaly in the Antikythera Mechanism", [*ISAW Papers* 11](http://dlib.nyu.edu/awdl/isaw/isaw-papers/11/) (2016); open access, read online | – | Alternative moon-phase gearing: §3, a pin-and-slot whose pin distance and axis offset stand for the Earth–Sun and Earth–Moon distances, showing the half moon 3° from quadrature as Aristarchus held (step 6a); §2, the contrate's teeth face the ball by design; Fig. 31, the four gears u, x, y and z, drawn in step 43 with chosen sizes, the paper giving none; §1, CT measurements of the Moon phase cylinder, twelve of them drawn times the 0.9 of its note 8 (step 50); its note 8 says they may need "a systematic correction of about 90%" ([ideas.md](ideas.md)) |
| Almagest | Ptolemy, *Almagest*, tr. G. J. Toomer, *Ptolemy's Almagest* (Duckworth, 1984; Princeton, 1998). Cited by book and chapter; not in `reference/` | – (the parameters are facts) | III.4: Hipparchos' solar theory, eccentricity 2½ parts in 60 (1/24), apogee at Gemini 5½° (65.5°), for the true Sun; III.7: the era of Nabonassar, Thoth 1 = 26 February 747 BC, and of Philip, 424 Egyptian years later, for the Egyptian calendar (step 6a) |
| P1974 | Price, "Gears from the Greeks", *Transactions of the American Philosophical Society* 64(7):1–70 (1974) | Yes | Historical baseline; the fittings pre-CT (rank 4: "The reference set") |
| W2005a | Wright, "Counting Months and Years: The Upper Back Dial of the Antikythera Mechanism", *Bulletin of the Scientific Instrument Society* 87:8–13 (2005) | Yes | The back dial's bridges and bearings (rank 2, what he observed) |
| W2005b | Wright, "Epicyclic Gearing and the Antikythera Mechanism, Part II", *Antiquarian Horology* 29:51–63 (2005) | Yes | The lunar table's pin-and-slot, stud and guard piece (rank 2, what he observed) |
| W2005c | Wright, "The Antikythera Mechanism: a New Gearing Scheme", *Bulletin of the Scientific Instrument Society* 85:2–7 (2005) | Yes | The fixed boss on axis b (rank 2, what he observed) |
| SA2025 | Szigety & Arenas, "The Impact of Triangular-Toothed Gears on the Functionality of the Antikythera Mechanism", [arXiv:2504.00327](https://arxiv.org/abs/2504.00327) (preprint) | Yes | Triangular-teeth error and jamming |

### Reference data, scans and models

| Tag | Source | Licence | Used for |
| --- | --- | --- | --- |
| JPL | [JPL Horizons](https://ssd.jpl.nasa.gov/horizons/), DE441 ephemeris | Public | Sun, Moon, planets for test dates |
| NASA-EC | [NASA Eclipse website](https://eclipse.gsfc.nasa.gov/), Five Millennium Canon (Espenak & Meeus) | Public | Eclipse dates and types |
| EM2006 | Espenak & Meeus, "Polynomial Expressions for Delta T", from the *Five Millennium Canon of Solar Eclipses* (NASA, 2006), [NASA](https://eclipse.gsfc.nasa.gov/SEhelp/deltatpoly2004.html), with its tables of historical and observed ΔT, [NASA](https://eclipse.gsfc.nasa.gov/SEhelp/deltat2004.html) | Public | ΔT for Re-anchor (`ModernSky`, step 8d) |
| S1992 | Standish, "Keplerian Elements for Approximate Positions of the Major Planets" (JPL), Tables 2a and 2b for 3000 BC to AD 3000, [JPL](https://ssd.jpl.nasa.gov/planets/approx_pos.html) | Public | The planets' and the Earth's places for Re-anchor (`ModernSky`, step 8d) |
| PAK2018 | Pakzad et al., improved CT of Fragment A, *PLOS ONE* (2018), [doi:10.1371/journal.pone.0207430](https://doi.org/10.1371/journal.pone.0207430); data [doi:10.7910/DVN/UCXZWU](https://doi.org/10.7910/DVN/UCXZWU) | Paper CC BY 4.0; dataset CC0 1.0 on its page, CC BY with a credit line in its read-me | Measuring back arbor positions (step 30) |
| NYU-FRAG | A. Jones, photogrammetry models of Fragments A, B, C, G-1, [NYU Faculty Digital Archive](https://archive.nyu.edu/handle/2451/60402) | CC BY 4.0 | The fragments' shapes and scale |
| NYU-PTM | 2005 HP PTM surface images, 82 fragments, [NYU](https://archive.nyu.edu/handle/2451/44191) | Not shown | Reading dial geometry |
| SKF-A | Pakzad, Fragment A CT surface model, [Sketchfab](https://sketchfab.com/models/d7f48c8999c5406db1a9edba8a350a47) | CC BY 4.0 | Visual reference |
| SHAM | Shambaugh, [SolidWorks CAD](https://theshamblog.com/cad-files-for-the-antikythera-mechanism/) (2014) | CC BY-NC-SA 4.0 | Cross-check only (2006/2012 model, known errors) |
| SPIN | Spinellis, [Antikythera emulator](https://www.spinellis.gr/sw/ameso/index.en.html) | MIT | Cross-check of back gearing |
| M1998 | Meeus, *Astronomical Algorithms*, 2nd ed. (Willmann-Bell, 1998): ch. 7 "Julian Day", ch. 21 "Precession", ch. 22 "Nutation" (its worked example 22.a tests the Moon's node), ch. 25 "Solar Coordinates", ch. 31 "Elements of the Planetary Orbits", ch. 47 "Position of the Moon" | Book (algorithm and worked examples are facts) | Ch. 7: calendar dates to and from Julian days, Julian calendar before 15 Oct 1582; the examples in its Table 7.a test the conversion. Ch. 25: the Sun's mean motion and equation of center; ch. 47: the Moon's mean motion and its largest periodic terms (evection, variation, annual equation), the sizes the sky tests expect (step 6a); also the Moon's mean node (step 7a). Ch. 21: the general precession in longitude; ch. 25 and 47's mean Sun, Moon, anomaly and node for Re-anchor (`ModernSky`, step 8d). Ch. 31, Table 31.A: the planets' and the Earth's mean longitudes, perihelia and eccentricities, for the planets' expected drift and equations of center (step 7a) |

### Papers still wanted

None: every source in this list that the plan uses is in hand.

### Research notes behind this brief

- **The papers in hand searched for unused measurements** (2026-12-11): every "mm" value in the
  text of FJ2012, F2021-SI, IAM2016, W2006, ASCE2014 and J2017, about 500, checked against the
  code and docs. Text only, not figures or image tables; F2008-SI, F2014, IJ2019 and CET2012
  were not searched. Nothing unused but three small matches from FJ2012 (`docs/tweaks.md`:
  the pillar pins' thickness and height, the small back pointers' tag). Not read in the new
  sources: Price's chapters on the wreck, the zodiac scale's accuracy, the gear trains, the
  inscriptions and the appendices; W2005a and W2005c were searched by keyword, not read through.

- "Antikythera reconstructions compared" (report, with two addenda): comparison of reconstructions, test-data research, and the extractions from F2021-SI and the four later papers. All ratios in the brief were recomputed exactly with fractions during that research.
- Values marked "computed" in the brief (cycle errors, ΔT) were calculated in that research from NASA formulas and modern mean periods; verify before hard-coding.
