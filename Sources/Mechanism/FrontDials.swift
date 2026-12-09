/// Where each front pointer stands at a moment, and how far the calendar ring and the Moon's
/// phase sphere have turned: directions in degrees clockwise from 12 seen from the front, 0 ..< 360.
/// Each comes from the part of Mechanism that computes it (`MainDrive`, `Sun`, `Moon`,
/// `CalendarRing`, `LunarRing`, `Planet`, `DragonHand`), placed on the dial by the zodiac's place (`FrontLayout.direction(ofLongitude:)`);
/// none has a rate of its own.
public struct FrontDials: Sendable, Equatable {
    /// The Date pointer, on the Date ring, which turns with b1: the mean Sun.
    public let datePointer: Double
    /// The true Sun's pointer and ring (hypothetical).
    public let sunPointer: Double
    /// The Moon pointer.
    public let moonPointer: Double
    /// How far the phase sphere has turned about the Moon pointer from showing its dark half to
    /// the front: the phase (`Moon.phase`): 0 new, 180 full.
    public let moonPhase: Double
    /// How far the calendar ring is turned from Thoth's start standing straight up.
    public let calendarRing: Double
    /// Budiselic et al.'s lunar-day pointer, with the 354 ring only (`LunarRing`); hypothetical.
    public let lunarDayPointer: Double?
    /// Each planet's ring marker, inside out: Mercury, Venus, Mars, Jupiter, Saturn
    /// (`Planet.Name.allCases`); hypothetical.
    public let planets: [Planet.Name: Double]
    /// The Dragon Hand's ascending-node end, when it is fitted (`DragonHand`); hypothetical.
    public let dragonHand: Double?

    public init(at moment: Moment, options: ReconstructionOptions = .standard) {
        let moon = Moon(at: moment, options: options)
        let holes = Fraction(Int128(options.reanchor?.dateHoles ?? 0)) * Fraction(360, 365)
        datePointer = Self.degrees((MainDrive.datePointerDirection(at: moment) + holes).modulo(Fraction(360)).doubleValue)
        sunPointer = Self.degrees(FrontLayout.direction(ofLongitude: Fraction(0)).doubleValue + Sun(at: moment, options: options).longitude)
        moonPointer = Self.degrees(FrontLayout.direction(ofLongitude: Fraction(0)).doubleValue + moon.longitude)
        moonPhase = moon.phase
        planets = Dictionary(uniqueKeysWithValues: Planet.Name.allCases.map {
            ($0, Self.degrees(FrontLayout.direction(ofLongitude: Fraction(0)).doubleValue + Planet($0, at: moment, options: options).longitude))
        })
        dragonHand = options.dragonHand
            ? Self.degrees(FrontLayout.direction(ofLongitude: Fraction(0)).doubleValue + DragonHand(at: moment, options: options).ascendingNode) : nil
        switch options.calendarRing {
        case .egyptian365:
            calendarRing = FrontDialLayout.dayMarkDegrees(CalendarRing(at: moment, options: options).start.doubleValue)
            lunarDayPointer = nil
        case .lunar354:
            let ring = LunarRing(at: moment, options: options)
            calendarRing = FrontDialLayout.dayMarkDegrees(Double(ring.start), .lunar354)
            lunarDayPointer = FrontDialLayout.dayMarkDegrees(ring.pointer.doubleValue, .lunar354)
        }
    }

    static func degrees(_ value: Double) -> Double {
        let d = value.truncatingRemainder(dividingBy: 360)
        let positive = d < 0 ? d + 360 : d
        // A hair below 0 can round up to 360 as a double.
        return positive < 360 ? positive : 0
    }
}
