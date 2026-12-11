import Foundation

/// The front dial's scales as engraved, and the sizes of what turns over them: the zodiac's
/// degree marks and sign names on the Dial Plate, the calendar ring's day marks and month names,
/// the holes under the ring and its peg, and the 2021 ring display's Date ring, true Sun ring,
/// pointers and spheres. Where each pointer stands at a moment is `FrontDials`.
///
/// The Dial Plate has a round cutout about 132 mm across, which the 2021 model fills with its
/// ring display, and around the zodiac a sink about half the plate deep, 146 to 162 mm across,
/// in which the calendar ring lies flush with the plate [IAM2016 §3 (2)]. Radii are
/// `FrontLayout`'s, directions degrees clockwise from 12 seen from the front.
public enum FrontDialLayout {
    // MARK: The scales

    /// The short graduation strokes: "about 3 mm" long [IAM2016 §3 (2)].
    public static let strokeLength = 3.0  // [IAM2016 §3 (2)]
    /// The sign and month names' letters: 1.8 mm high on average [IAM2016 §3 (2)].
    public static let letterHeight = 1.8  // [IAM2016 §3 (2)]

    /// The boundary between the zodiac on the plate and the calendar ring in its sink.
    static let boundary = FrontLayout.calendarInner

    /// Both scales' short strokes start from the scale's inner edge, with a shallow groove along
    /// their "exterior ends" [IAM2016 §3 n.7]: the zodiac's from the cutout, the calendar's from
    /// the boundary. The zodiac's index letters stand "outside" their strokes [IAM2016 §3.1], and
    /// the names lie outside those, as on Fragment C. Here the zodiac's strokes end, 69.54 mm.
    static let zodiacStrokeEnd = FrontLayout.zodiacInner + strokeLength

    /// The band the sign names fill: from the index letters' outer edge to the boundary, so a name
    /// and a letter in the same degree (Libra's Β, Γ, Δ, mid-sign) never meet.
    public static let signBand = ParapegmaInscription.indexLetterRadius + ParapegmaInscription.indexLetterHeight / 2 ... boundary

    /// The zodiac's lines on the plate: a divider across the scale at the start of each sign, a
    /// stroke at every degree from the scale's inner edge, and the groove along the strokes'
    /// outer ends. Each line is a run of points, inner end first. `surviving` picks the lines on
    /// Fragment C (`MarkingEvidence.zodiacDegrees`, the groove along them) or the rest; nil, all
    /// of them (step 27f).
    public static func zodiacLines(surviving: Bool? = nil) -> [[PlanePoint]] {
        let zodiac = FrontLayout.ring("zodiac")
        let center = PlanePoint.origin
        let kept = MarkingEvidence.zodiacDegrees
        var lines = (0..<360).filter { surviving == nil || kept.contains($0) == surviving }.map { degree -> [PlanePoint] in
            let direction = FrontLayout.direction(ofLongitude: Fraction(degree)).doubleValue
            let outer = degree.isMultiple(of: 30) ? zodiac.outerRadius : zodiacStrokeEnd
            return [center.moved(zodiac.innerRadius, clockwiseFromTwelve: direction), center.moved(outer, clockwiseFromTwelve: direction)]
        }
        let from = FrontLayout.direction(ofLongitude: Fraction(kept.lowerBound)).doubleValue
        let to = FrontLayout.direction(ofLongitude: Fraction(kept.upperBound)).doubleValue
        lines.append(groove(radius: zodiacStrokeEnd, surviving: surviving, from: from, to: to))
        return lines
    }

    /// The calendar ring's lines in the ring's own frame, Thoth beginning straight up: a divider
    /// across the scale at the start of each month (and of the five added days on the 365 ring), a
    /// stroke at every other day, 365 [IAM2016 §3 (2)] or 354 [BTDR2020] to the turn, and the
    /// groove. The scene turns them with the ring (`FrontDials.calendarRing`).
    /// `surviving` picks the lines on Fragment C (`survivingDayMarks`, the groove along them) or the
    /// rest; nil, all of them (step 27f).
    public static func calendarLines(_ kind: ReconstructionOptions.CalendarRingKind = .egyptian365,
                                     surviving: Bool? = nil) -> [[PlanePoint]] {
        let center = PlanePoint.origin
        let outer = FrontLayout.dialRadius - ringClearance
        let starts = Set(monthStarts(kind))
        let kept = survivingDayMarks(kind)
        var lines = (0..<dayCount(kind)).filter { surviving == nil || kept.contains($0) == surviving }.map { day -> [PlanePoint] in
            let direction = dayMarkDegrees(Double(day), kind)
            let reach = starts.contains(day) ? outer : boundary + strokeLength
            return [center.moved(boundary + ringClearance, clockwiseFromTwelve: direction), center.moved(reach, clockwiseFromTwelve: direction)]
        }
        lines.append(groove(radius: boundary + strokeLength, surviving: surviving,
                            from: dayMarkDegrees(Double(kept.lowerBound), kind), to: dayMarkDegrees(Double(kept.upperBound), kind)))
        return lines
    }

    /// The ring's day marks on Fragment C, from Thoth's start: `MarkingEvidence.calendarMarks`
    /// counted from Pachon's first mark. On the 354 ring, whose months aren't all 30 days, the same
    /// run of 79 marks from Pachon's start (chosen: no source maps the fragment onto that ring, step 27f).
    public static func survivingDayMarks(_ kind: ReconstructionOptions.CalendarRingKind = .egyptian365) -> ClosedRange<Int> {
        let pachon = monthStarts(kind)[8]
        return (pachon + MarkingEvidence.calendarMarks.lowerBound)...(pachon + MarkingEvidence.calendarMarks.upperBound)
    }

    /// Day marks on the ring, and holes under it: 365 [IAM2016 §3 (2)] or 354 [BTDR2020].
    public static func dayCount(_ kind: ReconstructionOptions.CalendarRingKind) -> Int {
        switch kind {
        case .egyptian365: 365  // [IAM2016 §3 (2)]
        case .lunar354: LunarRing.holeCount
        }
    }

    /// Day marks from Thoth's start at which a month (or the added days) begins: 0, 30, … 360 on
    /// the 365 ring; 0, 30, 59, … 325 on the 354 ring.
    static func monthStarts(_ kind: ReconstructionOptions.CalendarRingKind) -> [Int] {
        switch kind {
        case .egyptian365: (0...12).map { $0 * 30 }
        case .lunar354: Array(LunarRing.monthStarts.dropLast())
        }
    }

    /// The direction on the ring, unturned, of `days` day marks from Thoth's start.
    public static func dayMarkDegrees(_ days: Double, _ kind: ReconstructionOptions.CalendarRingKind = .egyptian365) -> Double {
        days * 360 / Double(dayCount(kind))
    }

    /// The zodiac's signs from 0°, as the Mechanism names them: Parthenos, Chelai (the Claws, not
    /// Zygos), Skorpios and Toxotes survive on Fragment C [IAM2016 §3]; the others are the usual
    /// Greek names of the same signs.
    public static let signNames = ["ΚΡΙΟΣ", "ΤΑΥΡΟΣ", "ΔΙΔΥΜΟΙ", "ΚΑΡΚΙΝΟΣ", "ΛΕΩΝ", "ΠΑΡΘΕΝΟΣ",
                                   "ΧΗΛΑΙ", "ΣΚΟΡΠΙΟΣ", "ΤΟΞΟΤΗΣ", "ΑΙΓΟΚΕΡΩΣ", "ΥΔΡΟΧΟΟΣ", "ΙΧΘΥΕΣ"]  // four: [IAM2016 §3]

    /// The Egyptian months in Greek capitals, in the order of `EgyptianCalendar.monthNames`.
    /// Pachon, Payni and Epeiph survive [IAM2016 §3]; the others are their usual Greek forms. The
    /// five added days' sector has no name: none survives, and at 1.8 mm "epagomenai" wouldn't
    /// fit its 7 mm.
    public static let monthNames = ["ΘΩΘ", "ΦΑΩΦΙ", "ΑΘΥΡ", "ΧΟΙΑΚ", "ΤΥΒΙ", "ΜΕΧΕΙΡ",
                                    "ΦΑΜΕΝΩΘ", "ΦΑΡΜΟΥΘΙ", "ΠΑΧΩΝ", "ΠΑΥΝΙ", "ΕΠΕΙΦ", "ΜΕΣΟΡΗ"]  // three: [IAM2016 §3]

    /// The signs' names on the plate, each in the middle of its sign, halfway across the band
    /// outside the index letters (`signBand`). They read forward in time, clockwise with their
    /// tops facing out, as the back dials' inscriptions do [IAM2016 p.174] (chosen for the front:
    /// the surviving names are too few to show it), so those on the lower half are upside down to
    /// a reader standing below. In English, by their meanings (`EnglishLettering.signNames`).
    public static func signLettering(_ language: LetteringLanguage = .greek) -> [Lettering] {
        let radius = (signBand.lowerBound + signBand.upperBound) / 2
        return signNames.enumerated().map { k, name in
            let line = Lettering(text: name, around: PlanePoint.origin, radius: radius,
                                 clockwiseFromTwelve: FrontLayout.direction(ofLongitude: Fraction(30 * k + 15)).doubleValue,
                                 height: letterHeight)
                .losing(MarkingEvidence.lostPlaces(in: [name], reading: MarkingEvidence.signReadings[k])[0])  // step 27f
            return language == .greek ? line : line.saying(EnglishLettering.signNames[k])
        }
    }

    /// The months' names on the ring, unturned, each in the middle of its month, halfway across
    /// the part of the scale outside the strokes. In English, as `EgyptianCalendar.monthNames`
    /// spells them.
    public static func monthLettering(_ kind: ReconstructionOptions.CalendarRingKind = .egyptian365,
                                      _ language: LetteringLanguage = .greek) -> [Lettering] {
        let radius = (boundary + strokeLength + FrontLayout.dialRadius - ringClearance) / 2
        let starts = monthStarts(kind) + [dayCount(kind)]
        return monthNames.enumerated().map { k, name in
            let line = Lettering(text: name, around: PlanePoint.origin, radius: radius,
                                 clockwiseFromTwelve: dayMarkDegrees(Double(starts[k] + starts[k + 1]) / 2, kind), height: letterHeight)
                .losingAll(!MarkingEvidence.monthsRead.contains(k))  // step 27f
            return language == .greek ? line : line.saying(EgyptianCalendar.monthNames[k].uppercased())
        }
    }

    static func circle(radius: Double) -> [PlanePoint] {
        let steps = 360
        return (0...steps).map { PlanePoint.origin.moved(radius, clockwiseFromTwelve: Double($0) * 360 / Double(steps)) }
    }

    /// The groove's circle (`circle`), whole (`surviving` nil) or the part of it on the fragment,
    /// clockwise from `from` to `to` degrees, or the rest. Each part runs between the circle's
    /// whole-degree points nearest its ends, so the two parts together are the whole circle.
    static func groove(radius: Double, surviving: Bool?, from: Double, to: Double) -> [PlanePoint] {
        guard let surviving else { return circle(radius: radius) }
        let start = Int(from.rounded()), end = Int(to.rounded())
        let span = ((surviving ? end - start : start - end) % 360 + 360) % 360
        let first = surviving ? start : end
        return (0...span).map { PlanePoint.origin.moved(radius, clockwiseFromTwelve: Double(first + $0)) }
    }

    // MARK: The calendar ring in its sink, the holes and the peg

    /// The ring's play in its sink, at each edge (chosen: not published).
    public static let ringClearance = 0.1  // chosen: not published (step 6b)
    /// The ring is as thick as the sink is deep: half the plate [IAM2016 §3 (2)].
    public static let ringThickness = FrontLayout.plateThickness / 2  // [IAM2016 §3 (2)]
    /// "about 0.7–0.8 mm" across [IAM2016 §3 (2)].
    public static let holeDiameter = 0.75  // [IAM2016 §3 (2)]
    /// The peg under the ring, at Thoth 1's start, sitting in one hole: as thick as a hole allows.
    public static let pegDiameter = 0.6  // chosen: not published (step 6b)

    /// The holes drilled through the sink's floor, one per day mark (`dayCount`), the first nearest
    /// straight up. The ring steps a whole hole at a time, so they lie where its peg can stand: on
    /// the 365 ring, at its setting before any step plus whole day marks
    /// (`CalendarRing.startBeforeSteps`); on the 354 ring, at whole marks from 12 (`LunarRing.start`).
    public static func holeDegrees(_ kind: ReconstructionOptions.CalendarRingKind = .egyptian365) -> [Double] {
        let offset = switch kind {
        case .egyptian365: CalendarRing.startBeforeSteps.doubleValue.truncatingRemainder(dividingBy: 1)
        case .lunar354: 0.0
        }
        return (0..<dayCount(kind)).map { dayMarkDegrees(Double($0) + offset, kind) }
    }

    /// The holes' centers on the plate.
    public static func holeCenters(_ kind: ReconstructionOptions.CalendarRingKind = .egyptian365) -> [PlanePoint] {
        holeDegrees(kind).map { PlanePoint.origin.moved(FrontLayout.holeCircleRadius, clockwiseFromTwelve: $0) }
    }

    /// The peg's center on the ring, unturned: under Thoth's start, on the circle of holes.
    public static let pegOnRing = PlanePoint(x: 0, y: FrontLayout.holeCircleRadius)

    // MARK: The ring display, pointers and spheres

    /// The display's rings and the Dial Plate's cutout are apart by this much (chosen).
    public static let displayClearance = 0.1  // chosen: not published (step 6b)
    /// The rings of the display are this thick, their faces flush with the Dial Plate's.
    public static let displayRingThickness = 1.0  // chosen: not published (step 6b)

    /// A pointer: from `from` to `to` millimeters out from the center, `width` wide, `thickness`
    /// thick.
    public struct Pointer: Sendable, Equatable {
        public let from: Double
        public let to: Double
        public let width: Double
        public let thickness: Double
    }

    /// The Date pointer: short and detachable, fixed to the narrow Date ring and reaching over the
    /// zodiac to the calendar scale [F2021-SI §6.4.2], to the end of the calendar's strokes.
    public static let datePointer = Pointer(from: FrontLayout.ring("date").innerRadius + 0.5, to: boundary + strokeLength,
                                            width: 2.0, thickness: 0.8)  // sizes chosen (step 6b)
    /// The true Sun's pointer (the "ray" of the Back Cover Inscription [F2021]): from under its
    /// sphere on the Sun ring across the zodiac, its degrees and names, to the boundary, short of the
    /// calendar so it isn't taken for the Date pointer. Hypothetical.
    public static let sunPointer = Pointer(from: sunSphereRadiusOut, to: boundary - 0.3,
                                           width: 1.6, thickness: 0.8)  // sizes chosen (step 6b)
    /// Budiselic et al.'s lunar-day pointer, turned by their train on b1 [BTDR2020 part 2], which
    /// isn't drawn (owner, 2026-12-07), reaching the calendar's strokes as the Date pointer does.
    /// Shown only with the 354 ring. Hypothetical. Its bar starts at its hub (`lunarDayHub`).
    public static let lunarDayPointer = Pointer(from: 0, to: boundary + strokeLength, width: 1.6, thickness: 0.8)  // sizes chosen (step 6c)
    /// The lunar-day pointer's hub, a ring round the outermost tube passing up through it, on which
    /// it rides: the nodes' on to the Dragon Hand when that is fitted, else the mean Sun's on to b0.
    /// 0.1 mm clear of the tube, its wall 1.0 mm (chosen, step 16a).
    public static func lunarDayHub(dragonHand: Bool) -> ClosedRange<Double> {
        let tube = FrontGearLayout.tubeRadius(dragonHand ? .nodes : .meanSun)
        return (tube + 0.1)...(tube + 1.1)  // chosen (step 16a)
    }
    /// The Moon pointer, on the central arbor, from the center to the zodiac's boundary.
    public static let moonPointer = Pointer(from: 0, to: boundary - 0.3, width: 2.0, thickness: 0.8)  // sizes chosen (step 6b)

    // MARK: The phase device in the Moon pointer

    /// q1, the phase device's crown gear, turns in an opening in the Moon pointer's hub on an axle
    /// along the pointer, its teeth facing the center [W2006; F2021-SI §6.2.4], across a band
    /// `q1FaceWidth` wide; b0 on the mean Sun's tube meshes it below the axle (step 7c).
    public static let q1FaceWidth = 1.0  // chosen: not published (step 7c)
    /// How far q1's middle stands out from the center along the pointer: its teeth's middle on b0's
    /// pitch circle.
    public static var q1Out: Double {
        FrontGearing.gear("b0").spec.pitchRadius + FrontGearing.q1.thickness / 2 + FrontGearing.q1.module
    }
    /// The phase sphere's axle, which q1 turns: along the Moon pointer from q1's inner face out to
    /// the sphere's center, half sunk in the pointer's front face (no groove drawn), so its middle is on
    /// that face (chosen, step 16a). An axle turning the sphere passes through its center, so the
    /// sphere's center is on it, and the pointer has a ring round the sphere's middle.
    public static let phaseAxleRadius = 0.3  // chosen: not published (step 16a)
    public static var phaseAxleSpan: ClosedRange<Double> { (q1Out - FrontGearing.q1.thickness / 2)...moonSphereRadiusOut }
    /// How far b0's middle stands below the axle: at the middle of q1's band of teeth.
    public static var b0BelowAxle: Double { FrontGearing.q1.tipRadius - q1FaceWidth / 2 }
    /// The clearance round q1 in its opening and round the sphere in its ring (chosen, step 16a).
    public static let phaseClearance = 0.2  // chosen (step 16a)
    /// The opening in the Moon pointer's hub q1 turns in, across the pointer (x) and along it (y):
    /// round q1's disc and teeth where they pass through the pointer, a clearance all round.
    public static var q1Opening: (halfWidth: Double, along: ClosedRange<Double>) {
        let q1 = FrontGearing.q1
        return (q1.tipRadius + phaseClearance,
                (q1Out - q1.thickness / 2 - 2 * q1.module - phaseClearance)...(q1Out + q1.thickness / 2 + phaseClearance))
    }
    /// The Moon pointer's hub: a plate round the center and q1's opening, 0.8 mm beyond it on every
    /// side, as far behind the center as in front of it (chosen, step 16a).
    public static var moonHub: (halfWidth: Double, along: ClosedRange<Double>) {
        let opening = q1Opening, rim = 0.8  // chosen (step 16a)
        return (opening.halfWidth + rim, -(opening.halfWidth + rim)...(opening.along.upperBound + rim))
    }
    /// The ring in the Moon pointer round the phase sphere's middle: the pointer's slab lies just
    /// behind the sphere's center, so the sphere's widest circle and a clearance, then a 0.8 mm wall
    /// (chosen, step 16a).
    public static var moonSphereRing: ClosedRange<Double> {
        let inner = moonSphereDiameter / 2 + phaseClearance
        return inner...(inner + 0.8)  // chosen (step 16a)
    }

    /// The true Sun's "little golden sphere" [F2021-SI p.5] on the middle of its ring.
    /// Its size isn't published. Hypothetical.
    public static let sunSphereDiameter = 3.0  // chosen: not published (step 6b)
    public static let sunSphereRadiusOut = (FrontLayout.ring("sun").innerRadius + FrontLayout.ring("sun").outerRadius) / 2
    /// The Moon's phase sphere, half silver and half dark, "about 6 mm" across [F2021-SI p.8], on
    /// its axle along the Moon pointer, inside the Moon's central disc.
    public static let moonSphereDiameter = 6.0  // [F2021-SI p.8]
    public static let moonSphereRadiusOut = 20.0  // chosen: not published (step 6b)

    // MARK: The Earth's dome and the Moon's disc

    /// The Moon's central disc: in [F2021 Fig. 7] a solid disc fills the display's middle inside
    /// Mercury's ring, the dome on it and the Moon pointer coming off it, and in Fig. 6f the "Moon
    /// position and phase mechanism" is that disc with the dome (step 28; until then Mercury's
    /// whole disc filled the middle). Drawn as a flat disc turning with the Moon pointer, at its
    /// depth, out to the central ring's edge less the display's clearance, with openings round q1
    /// and the phase sphere. Hypothetical, as the dome: F2021 draws it but says nothing of it.
    public static var moonDiscRadius: Double { FrontLayout.ring("moon").outerRadius - displayClearance }  // [F2021 Fig. 7] (step 3b's measure)
    /// A hair thinner than the pointer, so the pointer's faces, over it, don't flicker with its.
    public static var moonDiscThickness: Double { moonPointer.thickness - 0.02 }  // chosen (step 28)


    /// "In the centre, the dome of the Earth" [F2021 Fig. 7], the Cosmos display's middle, over
    /// the Moon pointer's hub, with the pointer and its phase sphere coming out from under it.
    /// Hypothetical: F2021 draws it but says nothing of how it was made or held. Here a hollow
    /// bronze shell on a post standing on the Moon pointer's hub, so it turns with the pointer
    /// (round, the turning doesn't show) and covers the phase gearing in the hub (b0, q1).
    /// Its radius is measured on [F2021 Fig. 7], 95 pixels against the central disc's 271 (34.5 mm,
    /// `FrontLayout.planetRingEdges`). Fig. 7 draws it nearly a half sphere; here it is lower, just
    /// high enough to cover q1 at its measured size (`FrontDialStackTests`: 6.9 mm is the lowest
    /// that clears it by a gap), so the Front Cover moves out no further than it must (owner,
    /// 2026-12-10, step 28).
    public static let earthDomeRadius = 12.0      // measured on [F2021 Fig. 7] (step 26c)
    public static let earthDomeHeight = 7.0       // chosen: the lowest that covers q1, rounded up (step 28)
    public static let earthDomeShell = 0.4        // chosen (step 26c)
    /// How far its rim stands above the Moon pointer's front face: clear of the phase sphere's axle,
    /// which lies half sunk in that face and passes under the rim.
    public static let earthDomeRimLift = 0.6      // chosen (step 26c)
    /// Its post's radius, the central arbor's (chosen, step 26c).
    public static let earthDomePostRadius = 1.5   // chosen (step 26c)

    // MARK: The planets' stones, the Dragon Hand and the eclipse limits

    /// Each planet's marker: a polished stone with a smooth domed (cabochon) cut, round, on the
    /// middle of its ring [F2021-SI §2.3.2]. Its size isn't published: as wide as the golden
    /// sphere, and low, so the pointers pass over it. Hypothetical.
    public static let stoneDiameter = 3.0  // chosen: not published (step 7b)
    public static let stoneHeight = 1.0    // chosen: not published (step 7b)
    /// On Mars's, Jupiter's and Saturn's rings, "very small stones mark oppositions to distinguish
    /// between planetary rings" [F2021-SI Fig. S24]: opposite the planet's stone, where the Sun
    /// stands when the planet is at opposition.
    public static let oppositionStoneDiameter = 1.2  // chosen: not published (step 7b)
    public static let oppositionStoneHeight = 0.5    // chosen: not published (step 7b)
    /// How far out a planet's stones sit: the middle of its ring.
    public static func stoneRadiusOut(_ planet: Planet.Name) -> Double {
        let ring = FrontLayout.ring(planet.rawValue)
        return (ring.innerRadius + ring.outerRadius) / 2
    }
    /// The planets with an opposition stone: those that come to opposition.
    public static func hasOppositionStone(_ planet: Planet.Name) -> Bool {
        [.mars, .jupiter, .saturn].contains(planet)
    }

    /// The Dragon Hand, double-ended through the center: the Head at the ascending node, the Tail
    /// at the descending [F2021 Fig. 7]. Each end reaches the true Sun's ring, where the
    /// eclipse-limit triangles are, so the hand is read against them. Its shape isn't published:
    /// the Head ends in a broad arrowhead, the Tail in a fork. Hypothetical.
    public static let dragonHand = Pointer(from: 0, to: FrontLayout.ring("sun").outerRadius - 0.5,
                                           width: 1.6, thickness: 0.8)  // sizes chosen (step 7b)
    public static let dragonHeadWidth = 4.0     // chosen (step 7b)
    public static let dragonHeadLength = 4.0    // chosen (step 7b)
    public static let dragonTailFork = 2.0      // chosen (step 7b): the notch's depth
    /// The Dragon Hand's hub, a ring fixed on the end of the nodes' tube: its hole that tube's
    /// bore, which the mean Sun's tube passes up through to b0; its wall 1.0 mm round the tube, as
    /// the lunar-day pointer's (step 19b).
    public static var dragonHub: ClosedRange<Double> {
        let tube = FrontGearLayout.tubeRadius(.nodes)
        return (tube - 0.5)...(tube + 1.0)  // chosen (step 19b): the tubes' 0.5 mm wall (`FrontGearLayout.Tube`)
    }

    /// The eclipse-limit triangles on the true Sun's ring, either side of its pointer [F2021
    /// Fig. 7]: degrees from the pointer, plus clockwise. The limits are the glyphs' own
    /// (`EclipseGlyphs`): the wider, 20 units of the Eclipse Year Model's 446 to the eclipse year,
    /// for lunar eclipses and for solar ones with the Moon north of the node; the narrower, 7, for
    /// solar ones with the Moon south of it [F2014]. Both on each side, since which side a solar
    /// eclipse's narrower limit falls on depends on the node and the Moon's side of it.
    public static let eclipseLimits: [(degrees: Double, isWider: Bool)] = {
        let unit = 360 / Double(EclipseGlyphs.unitsPerEclipseYear)
        let wider = Double(EclipseGlyphs.lunarLimit) * unit, narrower = Double(EclipseGlyphs.solarLimitSouth) * unit
        return [(-wider, true), (-narrower, false), (narrower, false), (wider, true)]
    }()
    /// The triangles' sizes (chosen): each with its base on the ring's outer edge and its tip
    /// pointing in, at its limit, narrower than tall so it plainly points; the wider limits'
    /// triangles larger.
    public static let widerLimitTriangle = (base: 1.4, height: 2.2)     // chosen (step 7b)
    public static let narrowerLimitTriangle = (base: 1.0, height: 1.6)  // chosen (step 7b)

    /// The triangles in the true Sun pointer's frame (the pointer straight up), each a closed
    /// run of three points counterclockwise: base corners on the ring's outer edge, tip inward.
    public static func eclipseLimitTriangles() -> [[PlanePoint]] {
        let center = PlanePoint.origin
        let outer = FrontLayout.ring("sun").outerRadius - 0.2  // chosen: a little in from the edge
        return eclipseLimits.map { limit in
            let size = limit.isWider ? widerLimitTriangle : narrowerLimitTriangle
            let halfAngle = size.base / 2 / outer * 180 / .pi
            let tip = center.moved(outer - size.height, clockwiseFromTwelve: limit.degrees)
            let a = center.moved(outer, clockwiseFromTwelve: limit.degrees - halfAngle)
            let b = center.moved(outer, clockwiseFromTwelve: limit.degrees + halfAngle)
            // Seen from the front: a (anticlockwise of the limit), the tip, b (clockwise of it)
            // runs counterclockwise round the triangle.
            return [a, tip, b]
        }
    }
}
