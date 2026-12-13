import Testing
import Mechanism

/// What an export's credit is built from (step 56): every hypothetical part's group, and each
/// departure from the 2021 model named with its source.
@Suite struct ReconstructionCreditTests {
    /// The option sets that change which parts are listed (as `PartLabels.optionSets` in the App).
    static let optionSets: [ReconstructionOptions] = [
        .standard,
        ReconstructionOptions(calendarRing: .lunar354),
        ReconstructionOptions(moonPhase: .carmanDiCocco(sunDistanceInMoonDistances: ReconstructionOptions.aristarchusDistanceRatio),
                              moonCylinder: .arborBehind),
        ReconstructionOptions(moonCylinder: .arborBehind),
        ReconstructionOptions(dragonHand: false),
    ]

    /// Every hypothetical part has a group, and no other part has one, with every setting that
    /// draws parts of other names; so a new hypothetical part can't be missing from the credit.
    @Test func everyHypotheticalPartHasAGroupAndNoOtherDoes() {
        for options in Self.optionSets {
            for connection in Connections.all(options) {
                #expect((connection.group != nil) == (connection.evidence == .hypothetical), "\(connection.part)")
            }
        }
    }

    /// The groups land where the names say: the papers' best-known hypothetical additions each in
    /// its own group, the nodes' train with the Dragon Hand it turns.
    @Test func partsFallInTheirGroups() {
        let expected: [String: HypotheticalGroup] = [
            "Mercury 72": .planets, "Saturn output tube": .planets, "true Sun pointer": .planets, "Venus ring": .planets,
            "b0": .planets, "Dragon Hand": .dragonHand, "Nodes 62": .dragonHand, "fixed gear 49": .dragonHand,
            "Nodes arbor": .dragonHand, "Nodes output tube": .dragonHand, "Callippic Scale": .callippic,
            "Callippic pointer": .callippic, "p1": .callippic, "arbor p": .callippic, "crank knob": .crankKnob,
            "Earth's dome": .dialDetails, Connections.phaseRod: .dialDetails,
        ]
        for (part, group) in expected { #expect(Connections.group(of: part) == group, "\(part)") }
        let carman = ReconstructionOptions(moonPhase: .carmanDiCocco(sunDistanceInMoonDistances: Fraction(19)))
        let pinGear = Connections.all(carman).first { $0.part == MoonPhaseAnomaly.pinGear }
        #expect(pinGear?.group == HypotheticalGroup.phaseGears)
        #expect(Connections.group(of: "b1") == nil && Connections.group(of: "Back Plate") == nil)
    }

    /// The 2021 model departs from nothing; each alternative is named with its source, one line
    /// each, short enough that the App's 60-character line always fits one (`ExportCredit`).
    @Test func eachDepartureIsNamedWithItsSource() {
        #expect(ReconstructionCredit.departures(.standard).isEmpty)
        let cases: [(ReconstructionOptions, String)] = [
            (ReconstructionOptions(calendarRing: .lunar354), "354-day calendar ring [BTDR2020]"),
            (ReconstructionOptions(moonPhase: .carmanDiCocco(sunDistanceInMoonDistances: Fraction(19))), "Carman & Di Cocco phase [CDC2016]"),
            (ReconstructionOptions(moonPhase: .carmanDiCocco(sunDistanceInMoonDistances: Fraction(400))), "Carman & Di Cocco phase [CDC2016]"),
            (ReconstructionOptions(moonCylinder: .arborBehind), "Moon phase arbor behind disc [W2006]"),
            (ReconstructionOptions(planetCalibration: .exact), "exact planet setting (idealization)"),
            (ReconstructionOptions(dragonHand: false), "no Dragon Hand [F2021-SI §6.2.5]"),
            (ReconstructionOptions(time: .reanchored(ReanchorTests.fixedAnchor)), "re-anchored to the sky 2026-12-07"),
        ]
        for (options, line) in cases { #expect(ReconstructionCredit.departures(options) == [line]) }
        // The settings that aren't departures (window-and-commands.md says why) add nothing.
        let operating = ReconstructionOptions(pointerReset: .manual(lastReset: Epoch.moment), leapStep: .manual(lastStep: Epoch.moment),
                                              knob: .bronze)
        #expect(ReconstructionCredit.departures(operating).isEmpty)
        // All at once: each named, in the table's order, none longer than 36 characters, the
        // longest anchor date (year 999,999) included.
        let latest = Reanchor(at: CalendarDate(year: CalendarDate.latestYear, month: 12, day: 31)!.moment, sky: ReanchorTests.fixedAnchor.sky)
        let all = ReconstructionOptions(moonPhase: .carmanDiCocco(sunDistanceInMoonDistances: Fraction(19)), calendarRing: .lunar354,
                                        planetCalibration: .exact, dragonHand: false, moonCylinder: .arborBehind,
                                        time: .reanchored(latest))
        let departures = ReconstructionCredit.departures(all)
        #expect(departures.count == 6)
        #expect(departures.allSatisfy { $0.count <= 36 }, "\(departures)")
    }
}
