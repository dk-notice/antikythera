/// The Dragon Hand: a double-ended pointer for the Moon's nodes, the two points where the Moon's
/// path crosses the Sun's, so an eclipse can happen only when the Sun is near one of its ends.
/// Hypothetical: no evidence of it survives; the 2021 model offers it as an option because it
/// fits the eclipse scheme on the back dials [F2021-SI §6.2.5, §6.2.7].
///
/// Its train, on b1 [F2021-SI §4.2.1, §6.2.7]: a fixed 49 at the center, 62 + 64 on an arbor in
/// Spoke B's bearing 27.0 mm out, and an output 48 on the central axis. On b1 the output turns
/// 49·64 / (62·48) = 98/93 of a turn back for each of b1's turns, so outside it turns
/// 1 − 98/93 = −5/93 turns a year: the nodes go backwards round the zodiac once in 18.6 years.
public struct DragonHand: Sendable, Equatable {
    /// Where the hand's ascending-node end points: ecliptic longitude, degrees, 0 ..< 360. The
    /// descending-node end is opposite.
    public let ascendingNode: Double

    /// Re-anchored, the hand is set on its tube to the nodes' mean motion since the epoch
    /// (`Reanchor.nodeShift`).
    public init(at moment: Moment, options: ReconstructionOptions = .standard) {
        let shifted = moment.adding(days: options.reanchor?.nodeShift ?? Fraction(0))
        let turns = Self.turnsPerYear * MainDrive.turns(at: shifted)
        ascendingNode = Moon.degrees((Self.ascendingNodeAtEpoch + turns * Fraction(360)).modulo(Fraction(360)).doubleValue)
    }

    public var descendingNode: Double { Moon.degrees(ascendingNode + 180) }

    /// The train's teeth, from the fixed gear out [F2021-SI §4.2.1].
    public static let teeth = [49, 62, 64, 48]  // [F2021-SI §4.2.1, Fig. S21]

    /// The output's turns a year: one, less the turns relative to b1, 49·64 / (62·48).
    public static let turnsPerYear: Fraction = {
        let t = teeth.map { Int128($0) }
        return Fraction(1) - Fraction(t[0] * t[2], t[1] * t[3])
    }()

    /// The ascending node at FM1, degrees, set so the hand agrees with the Saros dial's eclipse
    /// glyphs. In the Eclipse Year Model FM1 falls 17 units into the eclipse year and the Sun
    /// reaches the descending node 66 units in, 446 units making the Sun's turn from a node back
    /// to it [F2014] (`EclipseGlyphs`). So at FM1 the descending node is 49/446 of a turn ahead of
    /// the mean Sun (46.53°, `Epoch`), at 86.08°, and the ascending node opposite, at 266.08°.
    /// (Meeus's mean node, to its T² term, was at 266.73° [M1998 ch.47].) Chosen: F2021 publishes no setting
    /// (step 7a).
    public static let ascendingNodeAtEpoch: Fraction = {
        let unitsToNode = Fraction(Int128(EclipseGlyphs.descendingNode - EclipseGlyphs.fullMoonInMonth))
        let descending = Epoch.meanSunLongitude + unitsToNode * Fraction(360) / Fraction(Int128(EclipseGlyphs.unitsPerEclipseYear))
        return (descending + Fraction(180)).modulo(Fraction(360))
    }()
}
