/// Where each back pointer stands on its dial at a moment, and the mean Sun's longitude: its
/// arbor's exact turns since the epoch (`BackGearing`) added to its starting reading (`Epoch`).
///
/// Readings are in the dial's own units, counted the way the dial runs: cells from the start of
/// cell 1 for the spirals, turns from the dial's start for the subsidiary dials. Which way each
/// dial's start faces on the plate is `BackDialLayout`. The back dials are read from the back, so
/// an arbor turning anticlockwise seen from the front (negative) moves its pointer clockwise there.
public struct BackDials: Sendable, Equatable {
    /// Metonic spiral: 235 month cells in 5 turns, 19 years; 0 ..< 235.
    public let metonicCell: Fraction
    /// Saros spiral: 223 month cells in 4 turns; 0 ..< 223.
    public let sarosCell: Fraction
    /// Callippic dial: one turn in 76 years, from straight down; 0 ..< 1. Hypothetical.
    public let callippicTurns: Fraction
    /// Olympiad (Games) dial: one turn in 4 years, from straight down, running anticlockwise
    /// seen from the back as its years do [F2008-SI p.22]; 0 ..< 1.
    public let olympiadTurns: Fraction
    /// Exeligmos dial: one turn in 3 Saros cycles, from its zero; 0 ..< 1.
    public let exeligmosTurns: Fraction
    /// The mean Sun's ecliptic longitude, degrees, as b1 carries it; 0 ..< 360.
    public let meanSunLongitude: Fraction
    /// Turns of the lunar anomaly since apogee: the pin-and-slot's phase, at its mean rate (the
    /// k arbors on the e3/e4 table turn with e2 relative to the table); 0 ..< 1.
    public let lunarAnomalyTurns: Fraction

    public init(at moment: Moment) {
        let one = Fraction(1)
        // Turns of each pointer's arbor seen from the back: the sign flips.
        metonicCell = (Epoch.metonicCell - BackGearing.n.turns(at: moment) * Self.metonicCellsPerTurn)
            .modulo(Fraction(235))
        sarosCell = (Epoch.sarosCell - BackGearing.g.turns(at: moment) * Self.sarosCellsPerTurn)
            .modulo(Fraction(223))
        callippicTurns = (Epoch.callippicTurns - BackGearing.callippic.turns(at: moment)).modulo(one)
        // The Olympiad arbor turns clockwise from the front, so anticlockwise from the back.
        olympiadTurns = (Epoch.olympiadTurns + BackGearing.o.turns(at: moment)).modulo(one)
        exeligmosTurns = (Epoch.exeligmosTurns - BackGearing.i.turns(at: moment)).modulo(one)
        meanSunLongitude = (Epoch.meanSunLongitude + BackGearing.b.turns(at: moment) * Fraction(360))
            .modulo(Fraction(360))
        // The pin on k1 is turned by e5 (on e2) relative to the table e3 carrying it.
        let anomaly = BackGearing.e3.turns(at: moment) - BackGearing.e2.turns(at: moment)
        lunarAnomalyTurns = (Epoch.lunarAnomalyTurns + anomaly).modulo(one)
    }

    // MARK: Readings by name, as the dials' inscriptions give them

    /// The Metonic pointer's cell, numbered from 1 as on the dial.
    public var metonicCellNumber: Int { Int(metonicCell.floor) + 1 }

    /// The calendar month the Metonic pointer is in: year of the cycle, month and its name.
    public var metonicMonth: MetonicCalendar.Month { MetonicCalendar.month(inCell: metonicCellNumber) }

    /// The Saros pointer's cell, numbered from 1 as on the dial.
    public var sarosCellNumber: Int { Int(sarosCell.floor) + 1 }

    /// The Games dial's year, 1 ... 4: the quadrant the pointer is in. The dividers are tilted
    /// 7.5° past straight down and each quarter turn after it (`gamesDividerTilt`), so a year
    /// begins about a month after the pointer passes the quarter: for that first month after
    /// Metonic year 1 begins, the dial still shows year 4 [J2020 §5].
    public var gamesYear: Int {
        Int(((olympiadTurns - Self.gamesDividerTilt).modulo(Fraction(1)) * Fraction(4)).floor) + 1
    }

    /// The two festivals inscribed beside the Games dial's current year.
    public var gamesFestivals: [String] { Self.festivalsByGamesYear[gamesYear - 1] }

    /// The festivals inscribed beside each year of the Games dial [F2008; J2020 §5, Table 4].
    /// Halieia (Rhodes) was the one undeciphered in 2008.
    public static let festivalsByGamesYear = [
        ["Isthmia", "Olympia"], ["Nemea", "Naa"], ["Isthmia", "Pythia"], ["Nemea", "Halieia"],
    ]  // [J2020 Table 4]

    /// Which 19-year period of the 76-year Callippic cycle is running, 1 ... 4: the dial's quarters
    /// counted 19-year periods [J2020 §2, reading the back cover inscription]. Hypothetical: no
    /// trace of the dial survives.
    public var callippicPeriod: Int { Int((callippicTurns * Fraction(4)).floor) + 1 }

    /// The Exeligmos sector, 1 ... 3, in the order the pointer reaches them.
    public var exeligmosSector: Int { Int((exeligmosTurns * Fraction(3)).floor) + 1 }

    /// Hours to add to the Saros dial's glyph times: the first sector is blank (0), the others
    /// read 8 and 16 [F2008].
    public var exeligmosHours: Int { (exeligmosSector - 1) * 8 }  // [F2008]

    /// 235 cells in 5 turns [F2008].
    public static let metonicCellsPerTurn = Fraction(235, 5)
    /// 223 cells in 4 turns [F2006].
    public static let sarosCellsPerTurn = Fraction(223, 4)
}
