/// Where each back pointer stands on its dial at a moment, and the mean Sun's longitude: its
/// arbor's exact turns since the epoch (`BackGearing`) added to its starting reading (`Epoch`).
///
/// Readings are in the dial's own units, counted the way the dial runs: cells from the start of
/// cell 1 for the spirals, turns from the dial's start for the subsidiary dials. Which way each
/// dial's start faces on the plate is `BackDialLayout`. The back dials are read from the back, so
/// an arbor turning anticlockwise seen from the front (negative) moves its pointer clockwise there.
public struct BackDials: Sendable, Equatable {
    /// Metonic spiral: 235 month cells in 5 turns, 19 years; 0 ..< 235, or exactly 0 or 235 when
    /// the pointer is stopped at an end of its slot (`metonicStop`).
    public let metonicCell: Fraction
    /// Saros spiral: 223 month cells in 4 turns; 0 ..< 223, or exactly 0 or 223 when stopped
    /// (`sarosStop`).
    public let sarosCell: Fraction
    /// Where the Metonic pointer is stopped waiting for a reset, under the manual pointer reset;
    /// nil while it runs.
    public let metonicStop: SpiralStop?
    /// Where the Saros pointer is stopped waiting for a reset; nil while it runs.
    public let sarosStop: SpiralStop?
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

    /// An end of a spiral's slot, where a pointer waits for a reset under the manual reset.
    public enum SpiralStop: Sendable, Equatable {
        /// The last cell's end: a cycle has ended since the last reset.
        case outerEnd
        /// The first cell's start: the date is before the cycle of the last reset.
        case innerEnd
    }

    public init(at moment: Moment, options: ReconstructionOptions = .standard) {
        let one = Fraction(1)
        // Re-anchored, the calendar dials read what the faithful gearing would a little later
        // (`Reanchor.monthShift`), the mean Sun moves on by whole calendar holes, the anomaly by
        // whole teeth of k1.
        let anchor = options.reanchor
        let months = anchor?.monthShift ?? Fraction(0)
        let metonic = { (m: Moment) in Self.metonicCellsSinceStart(m.adding(days: months)) }
        let saros = { (m: Moment) in Self.sarosCellsSinceStart(m.adding(days: months)) }
        (metonicCell, metonicStop) = Self.spiralReading(metonic, cells: 235, at: moment, reset: options.pointerReset)
        (sarosCell, sarosStop) = Self.spiralReading(saros, cells: 223, at: moment, reset: options.pointerReset)
        let calendar = moment.adding(days: months)
        callippicTurns = (Epoch.callippicTurns - BackGearing.callippic.turns(at: calendar)).modulo(one)
        // The Olympiad arbor turns clockwise from the front, so anticlockwise from the back.
        olympiadTurns = (Epoch.olympiadTurns + BackGearing.o.turns(at: calendar)).modulo(one)
        exeligmosTurns = (Epoch.exeligmosTurns - BackGearing.i.turns(at: calendar)).modulo(one)
        let holes = Fraction(Int128(anchor?.dateHoles ?? 0)) * Fraction(360, 365)
        meanSunLongitude = (Epoch.meanSunLongitude + BackGearing.b.turns(at: moment) * Fraction(360) + holes)
            .modulo(Fraction(360))
        // The pin on k1 is turned by e5 (on e2) relative to the table e3 carrying it.
        let pin = moment.adding(days: anchor?.anomalyShift ?? Fraction(0))
        let anomaly = BackGearing.e3.turns(at: pin) - BackGearing.e2.turns(at: pin)
        lunarAnomalyTurns = (Epoch.lunarAnomalyTurns + anomaly).modulo(one)
    }

    /// Cells the Metonic pointer has turned through since the start of cell 1 in the cycle
    /// running at the epoch, not wrapped: 235 or more in a later cycle, negative in an earlier one.
    /// Its arbor's turns seen from the back: the sign flips.
    static func metonicCellsSinceStart(_ moment: Moment) -> Fraction {
        Epoch.metonicCell - BackGearing.n.turns(at: moment) * metonicCellsPerTurn
    }

    /// As `metonicCellsSinceStart`, for the Saros pointer.
    static func sarosCellsSinceStart(_ moment: Moment) -> Fraction {
        Epoch.sarosCell - BackGearing.g.turns(at: moment) * sarosCellsPerTurn
    }

    /// A spiral pointer's reading. Automatic reset: the cells wrapped into one cycle. Manual: the
    /// same within the cycle of the last reset (the follower ran freely through it); after that
    /// cycle the follower is stopped at the outer end, before it at the inner end. The gearing
    /// behind it runs on regardless (the real machine would have jammed, which a date can't).
    static func spiralReading(_ cellsSinceStart: (Moment) -> Fraction, cells: Int, at moment: Moment,
                              reset: ReconstructionOptions.PointerReset) -> (Fraction, SpiralStop?) {
        let count = Fraction(cells)
        let since = cellsSinceStart(moment)
        guard case .manual(let lastReset) = reset else { return (since.modulo(count), nil) }
        let cycle = (since / count).floor, resetCycle = (cellsSinceStart(lastReset) / count).floor
        if cycle > resetCycle { return (count, .outerEnd) }
        if cycle < resetCycle { return (Fraction(0), .innerEnd) }
        return (since.modulo(count), nil)
    }

    // MARK: Readings by name, as the dials' inscriptions give them

    /// The Metonic pointer's cell, numbered from 1 as on the dial.
    /// A pointer stopped at the outer end is at the end of the last cell.
    public var metonicCellNumber: Int { min(Int(metonicCell.floor) + 1, 235) }

    /// The calendar month the Metonic pointer is in: year of the cycle, month and its name.
    public var metonicMonth: MetonicCalendar.Month { MetonicCalendar.month(inCell: metonicCellNumber) }

    /// The calendar day within the Metonic pointer's month, 1 ... 30, never its skipped day
    /// (`MetonicCalendar.day(inCell:through:)`).
    public var metonicDay: Int {
        MetonicCalendar.day(inCell: metonicCellNumber, through: metonicCell - Fraction(Int128(metonicCellNumber - 1)))
    }

    /// The Saros pointer's cell, numbered from 1 as on the dial.
    public var sarosCellNumber: Int { min(Int(sarosCell.floor) + 1, 223) }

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
