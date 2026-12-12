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
    public static let pegOnRing = PlanePoint(x: 0, y: FrontLayout.holeCircleRadius)  // chosen: IAM2016 §3 (2) says only "somewhere" on the ring's back (step 6b)

    // MARK: The ring display, pointers and spheres

    /// The display's rings and the Dial Plate's cutout are apart by this much (chosen).
    public static let displayClearance = 0.1  // chosen: not published (step 6b)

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
    /// The true Sun's pointer ("with 'ray' and 'pointer'" [F2021 p.2]; the ray is `sunRays`):
    /// through its sphere on the Sun ring and across the zodiac, its degrees and names, to the
    /// boundary, short of the calendar so it isn't taken for the Date pointer. [F2021 Fig. 7]
    /// draws its inner end about 35 mm out, at the Moon's drum, not at the sphere (step 42;
    /// until then it started under the sphere). Hypothetical.
    public static let sunPointer = Pointer(from: 35.0, to: boundary - 0.3,  // inner end chosen: as [F2021 Fig. 7] draws it (step 42)
                                           width: 1.6, thickness: 0.8)  // sizes chosen (step 6b)
    /// Budiselic et al.'s lunar-day pointer, turned by their train on b1 [BTDR2020 part 2], which
    /// isn't drawn (owner, 2026-12-07), reaching the calendar's strokes as the Date pointer does.
    /// Shown only with the 354 ring. Hypothetical. Its bar starts at its hub (`lunarDayHub`).
    public static let lunarDayPointer = Pointer(from: 0, to: boundary + strokeLength, width: 1.6, thickness: 0.8)  // sizes chosen (step 6c)
    /// The lunar-day pointer's hub, a ring round the outermost tube passing up through it, on which
    /// it rides: the nodes' on to the Dragon Hand when that is fitted, else the mean Sun's on to b0
    /// (or Carman & Di Cocco's input gear).
    /// 0.1 mm clear of the tube, its wall 1.0 mm (chosen, step 16a).
    public static func lunarDayHub(dragonHand: Bool) -> ClosedRange<Double> {
        let tube = FrontGearLayout.tubeRadius(dragonHand ? .nodes : .meanSun)
        return (tube + 0.1)...(tube + 1.1)  // chosen (step 16a)
    }
    /// The Moon pointer: "surely indicated by a pointer attached to the Moon phase cylinder,
    /// though this part of the cylinder is missing" [F2021-SI pp.8–9]; "a finger fixed rigidly to
    /// the rim of the disc, extending along the radius through the Moon globe" [W2006 p.328]. From
    /// the middle of the rim's wall (step 40; until then it ran from the center and carried the
    /// sphere) out onto the zodiac's degree strokes, `centralPointerReach` (step 42; until then
    /// across the zodiac to its boundary, chosen).
    public static let moonPointer = Pointer(from: moonCylinderRadius - moonCylinderWall / 2, to: centralPointerReach,
                                            width: 2.0, thickness: 0.8)  // width and thickness chosen (step 6b)
    /// How far the Moon pointer and both ends of the Dragon Hand reach: "68.7 mm long", the
    /// pointers of the 2012 model [FJ2012 §2.8], which ends them about 2 mm onto the zodiac's
    /// 3 mm degree strokes. [F2021 Fig. 7] draws all three tips there: 68.3 to 68.8 mm, by eye
    /// at 7.89 pixels a millimeter (the dial's 81 mm edge is 639 pixels) (step 42). That paper's
    /// width and thickness, 2.0 and 1.2 mm, are its own model's planetary pointers' and not
    /// taken: the figure draws rods about 1.5 mm across (owner, 2026-12-11).
    public static let centralPointerReach = 68.7  // [FJ2012 §2.8]

    // MARK: The Moon phase cylinder

    /// The Moon phase cylinder, which survives in Fragment C: "a circular disc about 60 mm in
    /// diameter with a squared central hole of side about 2.7 mm", with "a raised rim about 6.3 mm
    /// high around much of its edge" [W2006 p.326]. IAM2016 calls it the Moon Casing, "resembling
    /// the lid of a jar", its wall 1 mm thick [IAM2016 §3, pp.73–74]; Wright's sizes are the ones
    /// built (owner, 2026-12-10, step 30). The disc faces the front and the rim stands back
    /// towards the dial; the phase device is inside, on the disc's back [W2006 Figs. 10, 11]
    /// (with the rod on the front, step 41, only b0 is: q1 and the rod stand mostly above the
    /// disc, under the dome).
    public static let moonCylinderRadius = 30.0     // [W2006 p.326]: about 60 mm across
    public static let moonCylinderRimHeight = 6.3   // [W2006 p.326]: above the disc's inside face
    public static let moonCylinderWall = 1.0        // [IAM2016 §3, p.73]
    /// Carman & Di Cocco measured the piece on the CT [CDC2016 §1], and their note 8 says the
    /// lengths may need "a systematic correction of about 90%": their sizes times 0.9 are within
    /// 0.4 mm of Wright's for the disc's radius, the rim and the squared hole, so every one of
    /// theirs drawn here is times 0.9. Twelve sizes that were chosen are theirs since step 50
    /// (recommended, owner OK'd, 2026-12-12); where Wright gives one, his is kept.
    public static let cdcScale = 0.9  // [CDC2016 note 8]
    /// The disc's thickness, 1.4 mm on the CT (until step 50, the wall's 1.0, chosen).
    public static let moonCylinderDiscThickness = 1.4 * cdcScale  // [CDC2016 §1]
    /// The squared hole at the center, on the central arbor's squared end [W2006 pp.326, 328],
    /// its sides turned 19.5° counterclockwise from the sphere's arbor seen from inside the
    /// cylinder, so clockwise seen from the front [CDC2016 §1] (square on until step 50).
    public static let moonCylinderSquareHole = 2.7  // [W2006 p.326]
    public static let moonCylinderSquareHoleTurn = 19.5  // degrees clockwise seen from the front; [CDC2016 §1]
    /// "At the outer end ... is a circular hole about 7.6 mm in diameter, which would have touched
    /// the inner face of the rim", with a hemispherical hollow in the corrosion beneath it, where
    /// the sphere sat [W2006 p.326].
    public static let moonSphereHoleDiameter = 7.6  // [W2006 p.326]
    /// "Between the two holes lie two raised cheeks about 2.5 mm apart, with a cross-pin fitted
    /// through them. A piece of bronze lies between the cheeks and projects above them, perhaps
    /// held in place by the pin" [W2006 p.326]: they hold the sphere's arbor down in its groove.
    /// Wright's gap is kept; the rest is Carman & Di Cocco's [CDC2016 §1], times 0.9: each cheek
    /// 10 mm long, 3.2 wide and 1.2 high, from 10.0 mm out (their arbor window starts at 9.5 and
    /// leaves 0.5 free), ending in a holder 4.4 mm long and 2.9 high, 0.6 narrower on the inside;
    /// the cross-pin, 0.7 mm across, goes through the holders 1.1 mm from the disc and 2.1 from
    /// the holders' start. Until step 50 the cheeks were 1.5 wide and 2.0 high, from 11 to 17,
    /// with no holders and the pin halfway along (chosen).
    public static let moonCheekGap = 2.5            // [W2006 p.326]
    public static let moonCheekThickness = 3.2 * cdcScale, moonCheekHeight = 1.2 * cdcScale  // [CDC2016 §1]
    public static let moonCheeksAlong = (10.0 * cdcScale)...(20.0 * cdcScale)  // [CDC2016 §1]
    public static let moonHolderLength = 4.4 * cdcScale, moonHolderHeight = 2.9 * cdcScale  // [CDC2016 §1]
    public static let moonHolderNarrower = 0.6 * cdcScale  // [CDC2016 §1]: on the side towards the arbor
    /// The holders end 0.1 mm short of the sphere's hole: Wright's 7.6 mm hole begins 21.4 mm out,
    /// before their ball window, where Carman & Di Cocco's end, so they are drawn 3.3 mm long, not
    /// 3.96 (chosen, step 50).
    public static var moonHoldersAlong: ClosedRange<Double> {
        moonCheeksAlong.upperBound...min(moonCheeksAlong.upperBound + moonHolderLength, moonSphereRadiusOut - moonSphereHoleDiameter / 2 - 0.1)
    }
    public static let moonCheekPinRadius = 0.7 / 2 * cdcScale  // [CDC2016 §1]
    /// The pin's middle: along the pointer, and its depth below the disc's inside face.
    public static let moonCheekPinAlong = 20.0 * cdcScale + 2.1 * cdcScale, moonCheekPinDepth = 1.1 * cdcScale  // [CDC2016 §1]
    /// The spacer soldered to the cylinder's back, lost: "the part-circular feature around the
    /// central axis is evidence that there was a spacer attached here, which stabilized the Moon
    /// phase cap and separated it from the next output—the Dragon Hand in our model" [F2021-SI
    /// §5.5.2, Fig. S16d; W2006 p.328]. Its footprint on the CT: 14.2 to 16.4 mm in radius about
    /// a point 4.2 mm from the center towards the sphere, open 41.5° either side of the arbor
    /// [CDC2016 §1], times 0.9 (until step 50, 10.5 to 12.5 about the center and open 45° either
    /// side, by eye from Wright's model [W2006 Fig. 11]).
    public static let moonSpacerRadii = (14.2 * cdcScale)...(16.4 * cdcScale)  // [CDC2016 §1]
    public static let moonSpacerCenterOut = 4.2 * cdcScale  // [CDC2016 §1]: towards the sphere, along the pointer
    public static let moonSpacerOpening = 2 * 41.5   // degrees; [CDC2016 §1]
    /// How far it stands from the disc's back: past the rim, to a hair (0.02 mm, as between the
    /// back gears' faces) from the part below, which is a gap (0.3 mm, `FrontDial.gap`) from the
    /// rim (`FrontDialStackTests`).
    public static let moonSpacerHeight = moonCylinderRimHeight + 0.28  // chosen (step 40)

    // MARK: The phase device in the cylinder

    /// q1, the phase device's crown gear, turns in a rectangular hole in the cylinder's disc, which
    /// it "neatly filled" and "projects through" [W2006 p.326], on an arbor along the Moon pointer's
    /// radius, its teeth facing the center [W2006 p.327; F2021-SI §6.2.4], across a band
    /// `q1FaceWidth` wide; b0 on the mean Sun's tube meshes it below the arbor (step 7c).
    /// Carman & Di Cocco's contrate is 11.2 mm across outside and 7 inside [CDC2016 §1], a band
    /// 2.1 mm wide, times 0.9 (until step 50, 1.0, chosen).
    public static let q1FaceWidth = (11.2 - 7.0) / 2 * cdcScale  // [CDC2016 §1]
    /// How far q1's middle stands out from the center along the pointer: its teeth's middle on b0's
    /// pitch circle.
    public static var q1Out: Double {
        FrontGearing.gear("b0").spec.pitchRadius + FrontGearing.q1.thickness / 2 + FrontGearing.q1.module
    }
    /// The phase sphere's arbor, which q1 turns, from q1's inner face out to the sphere's center.
    /// An arbor turning the sphere passes through its center, so the sphere's center is at the
    /// arbor's height in both arrangements (`ReconstructionOptions.MoonCylinder`):
    /// - Behind the disc, "an arbor which lay in a groove cut into the disc between the two
    ///   cheeks" [W2006 p.327]: more than half sunk in the disc (no groove drawn), its middle
    ///   `phaseArborSunk` in front of the inside face, so a little more than half the sphere
    ///   shows above the disc through its hole (until step 50 its middle was on that face).
    /// - On the front, the rod the 2021 pictures draw from under the dome to the sphere
    ///   [F2021 Figs. 6f, 7], its middle `phaseRodRise` above the inside face.
    /// Carman & Di Cocco's arbor is 1.7 mm wide [CDC2016 §1], times 0.9 (until step 50, 0.6 mm,
    /// chosen). Behind the disc it lies `phaseArborSunk` into its groove, so the cross-pin over it
    /// (`moonCheekPinDepth`) clears it by 0.1 mm.
    public static let phaseAxleRadius = 1.7 / 2 * cdcScale  // [CDC2016 §1]
    public static var phaseArborSunk: Double { phaseAxleRadius - (moonCheekPinDepth - moonCheekPinRadius) + 0.1 }  // chosen (step 50)
    /// The arbor's tip beyond q1, towards the center: 0.8 mm [CDC2016 §1], times 0.9 (none until step 50).
    public static let phaseArborTip = 0.8 * cdcScale  // [CDC2016 §1]
    /// The rod on the front: about 3.7 mm across on [F2021 Fig. 7], 29 to 30 pixels where the
    /// dome's 12 mm radius is 95, by eye (step 41). [F2021 Fig. 6f] draws it thinner, about 2 mm; Fig. 7 is the figure
    /// the front's other sizes are measured on.
    public static let phaseRodRadius = 1.85  // chosen: as [F2021 Fig. 7] draws it (step 41)
    public static func phaseAxleRadius(_ cylinder: ReconstructionOptions.MoonCylinder) -> Double {
        cylinder == .rodOnFront ? phaseRodRadius : phaseAxleRadius
    }
    /// The room b0 keeps under the disc with the rod on the front: the gap the front's parts keep
    /// from each other (`FrontDial.gap`, which `FrontDialStackTests/b0ClearsTheHubsBelowIt` holds
    /// it to).
    public static let b0UnderDisc = 0.3  // chosen: the front's gap (step 41)
    /// How far the rod's middle stands above the disc's inside face: as high as b0, which q1
    /// carries up with it, can go and still turn that gap under the disc.
    /// That is 3.85 mm, 2.59 mm above the disc's face: the 6 mm sphere on the rod's end stands
    /// 0.41 mm into the face (no seat is cut; 0.15 until step 50 thickened the disc, recommended,
    /// owner OK'd, 2026-12-12), and the rod runs 0.74 mm clear of it.
    public static var phaseRodRise: Double {
        b0BelowAxle - FrontGearing.gear("b0").spec.thickness / 2 - b0UnderDisc  // chosen: the highest that fits (step 41)
    }
    public static func phaseAxleRise(_ cylinder: ReconstructionOptions.MoonCylinder) -> Double {
        cylinder == .rodOnFront ? phaseRodRise : phaseArborSunk
    }
    public static var phaseAxleSpan: ClosedRange<Double> { (q1Out - FrontGearing.q1.thickness / 2 - phaseArborTip)...moonSphereRadiusOut }
    /// How far b0's middle stands below the axle: 0.5 mm in from q1's tips, the middle of the
    /// 1.0 mm band drawn until step 50. With Carman & Di Cocco's wider band b0 meshes its outer
    /// part, so the rod on the front keeps its rise (recommended, owner OK'd, 2026-12-12).
    public static let b0InFromQ1Tips = 0.5  // chosen (step 7c; kept in step 50)
    public static var b0BelowAxle: Double { FrontGearing.q1.tipRadius - b0InFromQ1Tips }
    /// The clearance round q1 in its hole (chosen, step 16a).
    public static let phaseClearance = 0.2  // chosen (step 16a)
    /// The hole in the disc q1 turns in, across the pointer's radius (x) and along it (y): round
    /// q1's disc and teeth where they pass through the disc, a clearance all round.
    public static var q1Opening: (halfWidth: Double, along: ClosedRange<Double>) {
        let q1 = FrontGearing.q1
        return (q1.tipRadius + phaseClearance,
                (q1Out - q1.thickness / 2 - 2 * q1.module - phaseClearance)...(q1Out + q1.thickness / 2 + phaseClearance))
    }

    /// The true Sun's "little golden sphere" [F2021-SI p.5] on the middle of its ring.
    /// Its size isn't published: [F2021 Fig. 7] draws it 4.4 to 5.1 mm across (35 to 40 pixels at
    /// 7.89 a millimeter), in a collar about 6 mm across (step 42; until then 3.0). Hypothetical.
    public static let sunSphereDiameter = 5.0  // chosen: as [F2021 Fig. 7] draws it (step 42)
    public static let sunSphereRadiusOut = (FrontLayout.ring("sun").innerRadius + FrontLayout.ring("sun").outerRadius) / 2
    /// The Sun's rays: the Sun "portrayed with a 'ray', as in many mediaeval astronomical clocks"
    /// [F2021-SI p.9], named apart from its pointer ("with 'ray' and 'pointer'" [F2021 p.2]).
    /// [F2021 Fig. 7] draws a ring of short pointed rays round the sphere: about 16, from a
    /// collar about 6 mm across to tips 4.4 to 5.4 mm from the sphere's middle, by eye. Here a
    /// flat star in the pointer's layer, the sphere on its middle. Nothing engraved on the
    /// Sun's ring lies under it (`AgeOfTheMoonScaleTests`). Hypothetical.
    public static let sunRayCount = 16     // chosen: as [F2021 Fig. 7] draws them (step 42)
    public static let sunRaysRoot = 3.0    // chosen: as [F2021 Fig. 7] draws them (step 42)
    public static let sunRaysTip = 5.0     // chosen: as [F2021 Fig. 7] draws them (step 42)
    /// The star's outline round the sphere's middle, counterclockwise seen from the front: a
    /// tip, then the root halfway to the next tip; the first tip points along the pointer (+y).
    public static func sunRaysOutline() -> [PlanePoint] {
        (0..<2 * sunRayCount).map { k in
            PlanePoint.origin.moved(k.isMultiple(of: 2) ? sunRaysTip : sunRaysRoot,
                                    clockwiseFromTwelve: -Double(k) * 180 / Double(sunRayCount))
        }
    }
    /// The Moon's phase sphere, half silver and half dark, "about 6 mm" across [F2021-SI p.8], in
    /// the hole at the cylinder's edge, which touches the inner face of the rim [W2006 p.326]: its
    /// center the hole's (step 40; until then 20 mm out, chosen). With the rod on the front it
    /// stands on the face at the same place: [F2021 Fig. 7] has it 28.8 mm out (228 pixels) on a
    /// drum 68.5 mm across (271 pixels in radius), which is 25.2 mm on this one (step 41).
    public static let moonSphereDiameter = 6.0  // [F2021-SI p.8]
    public static var moonSphereRadiusOut: Double { moonCylinderRadius - moonCylinderWall - moonSphereHoleDiameter / 2 }

    // MARK: The Earth's dome

    /// "In the centre, the dome of the Earth" [F2021 Fig. 7], the Cosmos display's middle, on the
    /// Moon phase cylinder's face, over q1 where it comes through the disc. (Wright fitted a
    /// "decorative cap" there, a "conjectural restoration" that "hides and protects the contrate
    /// wheel" [W2006 p.329].) Hypothetical: F2021 draws it but says nothing of how it was made or
    /// held. Here a hollow bronze shell on a post standing on the central arbor's end, so it turns
    /// with the cylinder (round, the turning doesn't show).
    /// Its radius is measured on [F2021 Fig. 7], 95 pixels against the drum's 271 there. Its
    /// shape is [F2021 Fig. 6f]'s, seen from the side: a half sphere on a short collar (owner,
    /// 2026-12-11, step 40; from step 28 it was 7 mm high, the lowest that covered q1, to keep the
    /// Front Cover close, which the moulding at Fragment 3's height no longer needs).
    public static let earthDomeRadius = 12.0      // chosen: as [F2021 Fig. 7] draws it (step 26c)
    public static let earthDomeHeight = 12.0      // a half sphere, as [F2021 Fig. 6f] draws it (step 40)
    /// The collar under it, standing on the disc: by eye on [F2021 Fig. 6f].
    public static let earthDomeCollar = 1.0       // chosen: by eye on [F2021 Fig. 6f] (step 40)
    public static let earthDomeShell = 0.4        // chosen (step 26c)
    /// Its post's radius (chosen, step 26c).
    public static let earthDomePostRadius = 1.5   // chosen (step 26c)

    // MARK: The planets' stones, the Dragon Hand and the eclipse limits

    /// Each planet's marker: a polished stone with a smooth domed (cabochon) cut, round, on the
    /// middle of its ring [F2021-SI §2.3.2]. Its size isn't published: [F2021 Fig. 7] draws
    /// balls about 3.8 mm across (30 pixels at 7.89 a millimeter); here 3.6, which leaves a rim
    /// of 0.4 mm each side on Mercury's band of the figure, 4.4 mm wide, the narrowest (step 42;
    /// until then 3.0), and low, so the pointers pass over it. Hypothetical.
    public static let stoneDiameter = 3.6  // chosen: near [F2021 Fig. 7]'s, to fit Mercury's ring (step 42)
    public static let stoneHeight = 1.0    // chosen: not published (step 7b)
    /// On Mars's, Jupiter's and Saturn's rings, "very small stones mark oppositions to distinguish
    /// between planetary rings" [F2021-SI Fig. S24]: opposite the planet's stone, where the Sun
    /// stands when the planet is at opposition. 1.7 to 1.8 mm across on [F2021 Fig. 7] (14 pixels;
    /// step 42, until then 1.2).
    public static let oppositionStoneDiameter = 1.7  // chosen: as [F2021 Fig. 7] draws it (step 42)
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
    /// at the descending [F2021 Fig. 7]. Each end reaches onto the zodiac's degree strokes, as
    /// the Moon pointer does (`centralPointerReach`; step 42, until then the true Sun's ring,
    /// chosen), passing over the eclipse-limit triangles it is read against. Its shape isn't
    /// published: the Head ends in a broad arrowhead, the Tail in a fork. (The figure draws an
    /// arrowhead on both ends; the fork is kept so the ends can be told apart: owner, 2026-12-11.)
    /// Hypothetical.
    public static let dragonHand = Pointer(from: 0, to: centralPointerReach,
                                           width: 1.6, thickness: 0.8)  // width and thickness chosen (step 7b)
    public static let dragonHeadWidth = 4.0     // chosen (step 7b)
    public static let dragonHeadLength = 4.0    // chosen (step 7b)
    public static let dragonTailFork = 2.0      // chosen (step 7b): the notch's depth
    /// The Dragon Hand's disc, fixed on the end of the nodes' tube, as [F2021 Figs. 5b, 6f] draw
    /// it (step 42; from step 19b a hub 1.0 mm round the tube): its hole that tube's bore, which
    /// the mean Sun's tube passes up through to b0. On Fig. 6f it is about 0.61 of the drum
    /// across (280 pixels against 460, in perspective, by eye): about 36 mm on this 60 mm drum.
    /// Drawn 37.6 mm across, so it reaches 1 mm past the Moon phase cylinder's spacer, which
    /// stands on it and since step 50 reaches 17.8 mm from the axis (18.0 until then). From the
    /// front the cylinder hides it.
    public static let dragonDiscRadius = 18.8  // chosen: about as [F2021 Fig. 6f] draws it against the drum, 1 mm past the spacer (step 42; step 50)
    public static var dragonHub: ClosedRange<Double> {
        FrontGearLayout.tubeBore(.nodes)...dragonDiscRadius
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
