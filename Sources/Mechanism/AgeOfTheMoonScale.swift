/// The Age of the Moon scale on the true Sun's ring, read by the Moon pointer [F2021 p.10, Fig. 7]:
/// days since new moon, "echoing Cicero's description of the Archimedes device, '…the moon was
/// always as many revolutions behind the sun on the bronze contrivance as would agree with the
/// number of days it was behind it in the sky…'" [F2021 p.10]. Hypothetical, as the ring.
///
/// The ring turns with the true Sun pointer, so the Moon pointer stands on day 0 at new moon,
/// when the two pointers meet, and goes round the ring once in a synodic month. A day is the
/// mechanism's own month's share of the turn: 19 years of 365¼ days over 235 months
/// (`LunarRing.monthDays`, 29.5309 days), 12.19°. The days run clockwise from the pointer, as the
/// Moon moves on the dial; their numbers 1 to 29 stand between the strokes, as on [F2021 Fig. 7],
/// so the Moon pointer in the cell numbered n is on the nth day of the month. The last cell, after
/// day 29's stroke, is half a day wide and has no number. All in the Sun pointer's frame (the
/// pointer straight up); the scene turns it with the ring.
public enum AgeOfTheMoonScale {
    /// One day's turn of the ring, degrees.
    public static let dayDegrees = 360 / LunarRing.monthDays.doubleValue
    /// The days numbered: 1 to 29.
    public static let numberedDays = 29

    /// The strokes, at the inner edge of the ring, the triangles of the eclipse limits being at its
    /// outer edge: from `inset` in from the edge, 1.8 mm long (chosen, step 26c), so they stop
    /// short of the golden sphere's post.
    public static let inset = 0.3  // chosen (step 26c)
    public static let strokeLength = 1.8  // chosen (step 26c)
    /// The numerals' height: as the planet rings' index letters (`SynodicScale.letterHeight`).
    public static let letterHeight = SynodicScale.letterHeight

    static var strokeSpan: ClosedRange<Double> {
        let inner = FrontLayout.ring("sun").innerRadius + inset
        return inner...(inner + strokeLength)
    }

    /// A stroke at the start of each day, 0 (under the Sun pointer) to 29.
    public static func lines() -> [[PlanePoint]] {
        (0...numberedDays).map { day in
            let direction = Double(day) * dayDegrees
            return [PlanePoint.origin.moved(strokeSpan.lowerBound, clockwiseFromTwelve: direction),
                    PlanePoint.origin.moved(strokeSpan.upperBound, clockwiseFromTwelve: direction)]
        }
    }

    /// The days' numbers in Greek numerals (`BackDialLayout.greekNumeral`), each in the
    /// middle of its day, halfway along the strokes, tops facing out; in English, in digits.
    public static func lettering(_ language: LetteringLanguage = .greek) -> [Lettering] {
        let radius = (strokeSpan.lowerBound + strokeSpan.upperBound) / 2
        return (1...numberedDays).map { day in
            Lettering(text: BackDialLayout.numeral(day, language), around: PlanePoint.origin, radius: radius,
                      clockwiseFromTwelve: (Double(day) - 0.5) * dayDegrees, height: letterHeight)
                .written(in: language)
        }
    }

    /// What the Moon pointer reads on the scale: the days since new moon, from the two pointers'
    /// directions on the dial (`FrontDials`), 0 ..< 29.53.
    public static func reading(_ dials: FrontDials) -> Double {
        Moon.degrees(dials.moonPointer - dials.sunPointer) / dayDegrees
    }
}
