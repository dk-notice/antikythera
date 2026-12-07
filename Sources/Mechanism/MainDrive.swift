/// The main drive wheel b1's motion: one turn per 365¼ days [F2021-SI p.53], clockwise seen from
/// the front (the positive direction [F2021-SI §4.1.2]). Every other arbor will be driven from
/// it through exact ratios (`BackGearing`).
public enum MainDrive {
    /// Days for one turn of b1: the mean year of the mechanism's leap-day scheme.
    public static let daysPerTurn = Fraction(1461, 4)  // 365¼ days [F2021-SI p.53]

    /// Turns of b1 since the epoch, exactly; negative before it.
    public static func turns(at moment: Moment) -> Fraction {
        (moment.julianDay - Epoch.moment.julianDay) / daysPerTurn
    }

    /// b1's turn at the epoch from where Fragment A shows it (spokes at 1, 4, 7 and 10 o'clock):
    /// the Date pointer, fixed on b1 along Spoke A, points at the mean Sun on the zodiac, 46.53°
    /// at the epoch [F2014-SI Table S5]. So the turn is the mean Sun's direction on the plate
    /// less the pointer's on b1, 16.53° (`FrontLayout`, step 3b).
    public static let turnsAtEpoch =
        (FrontLayout.direction(ofLongitude: Epoch.meanSunLongitude) - FrontLayout.datePointerOnB1) / Fraction(360)

    /// b1's angle at `moment`, in radians clockwise seen from the front, in 0 ..< 2π, from the
    /// spokes' place in Fragment A (`GearSpec.b1`). The whole turns are taken off exactly first,
    /// so the angle is as precise in 500 BC as at the epoch.
    public static func angle(at moment: Moment) -> Double {
        let angle = (turnsAtEpoch + turns(at: moment)).fractionalPart.doubleValue * 2 * .pi
        // A part of a turn within about 1e-16 of a whole one rounds up to it as a double.
        return angle < 2 * .pi ? angle : 0
    }

    /// Where the Date pointer points at `moment`, run faithfully: degrees clockwise from 12 seen
    /// from the front, 0 ..< 360, exactly. It turns with b1, so this is b1's angle plus the
    /// pointer's place on it, and it reads the mean Sun on the zodiac. Re-anchored, the pointer is
    /// set on its tube whole calendar holes on from this (`Reanchor.dateHoles`, `FrontDials`).
    public static func datePointerDirection(at moment: Moment) -> Fraction {
        ((turnsAtEpoch + turns(at: moment)) * Fraction(360) + FrontLayout.datePointerOnB1).modulo(Fraction(360))
    }
}
