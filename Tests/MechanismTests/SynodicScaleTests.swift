import Foundation
import Testing
@testable import Mechanism

/// The planet rings' synodic marks and their index letters (`SynodicScale`).
@Suite struct SynodicScaleTests {
    /// Where the mean Sun stands on a planet's ring, degrees clockwise from its stone, −180 ..< 180:
    /// what a user reads by eye, from the model's own outputs.
    static func sunOnRing(_ planet: Planet, at moment: Moment) -> Double {
        Moon.degrees(Planet.gearedMeanSun(at: moment) - planet.longitude + 180) - 180
    }

    /// Turning the model through three synodic cycles in tenths of a day, the moments where the
    /// ring stops turning (a station) and, for Mercury and Venus, where the Sun stands farthest
    /// from the stone (a greatest elongation), each found from the model's ring and the mean Sun
    /// alone, and where the Sun then stands on the ring. A second route to the marks, which come
    /// from the train's geometry in closed form: they must agree, with the default calibration, the
    /// exact one and a re-anchored one (each turns the rings differently on their tubes).
    @Test(arguments: [ReconstructionOptions.standard, ReconstructionOptions(planetCalibration: .exact),
                      ReconstructionOptions(time: .reanchored(ReanchorTests.fixedAnchor))])
    func eachStationAndElongationFallsOnItsMark(options: ReconstructionOptions) {
        for name in Planet.Name.allCases {
            let train = Planet.Train.of(name)
            let synodicDays = 1 / train.synodicTurnsPerYear.doubleValue * MainDrive.daysPerTurn.doubleValue
            let steps = Int(3 * synodicDays * 10)
            var stations: [Double] = [], elongations: [Double] = []
            var previous: (longitude: Double, sun: Double)?, previousTurn = 0.0, previousWiden = 0.0
            for step in 0...steps {
                let moment = Epoch.moment.adding(days: Fraction(Int128(step), 10))
                let planet = Planet(name, at: moment, options: options)
                let sun = Self.sunOnRing(planet, at: moment)
                if let last = previous {
                    let turn = Moon.degrees(planet.longitude - last.longitude + 180) - 180
                    if previousTurn != 0, turn * previousTurn < 0 { stations.append(sun) }
                    previousTurn = turn
                    let widen = abs(sun) - abs(last.sun)
                    if train.isInferior, previousWiden > 0, widen <= 0 { elongations.append(sun) }
                    previousWiden = widen
                }
                previous = (planet.longitude, sun)
            }
            let marks = SynodicScale.marks(on: name).filter { !SynodicScale.isAtAStone($0.event) }
            let stationMarks = marks.filter { $0.event == .eveningStation || $0.event == .morningStation }
            let elongationMarks = marks.filter { $0.event == .greatestEveningElongation || $0.event == .greatestMorningElongation }
            // Three cycles: each station and greatest elongation five or six times between them.
            #expect(stations.count >= 5, "\(name): \(stations.count) stations found")
            #expect(elongations.count >= (train.isInferior ? 5 : 0), "\(name): \(elongations.count) elongations found")
            // The Sun moves about a degree a day against the ring at a station, so a tenth of a
            // day's step finds it within about 0.15°; at a greatest elongation it stands still.
            for (found, expected) in [(stations, stationMarks), (elongations, elongationMarks)] {
                for sun in found {
                    let nearest = expected.map { abs(SynodicScale.degrees($0, options: options) - sun) }.min() ?? .infinity
                    #expect(nearest < 0.15, "\(name): the Sun at \(sun)° at an event, \(nearest)° from the nearest mark")
                }
                for mark in expected {
                    let at = SynodicScale.degrees(mark, options: options)
                    #expect(found.contains { abs($0 - at) < 0.15 }, "\(name) \(mark.event) at \(at)° never reached")
                }
            }
        }
    }

    /// The evening events' marks stand anticlockwise of the stone (the Sun behind a planet east of
    /// it), the morning events' clockwise; the conjunctions at the stone and the opposition at the
    /// opposition stone. Mercury and Venus stand at most their greatest elongation from the Sun:
    /// arcsin of their distance, 23.0° and 46.0° [F2021-SI Table S9] with the calibration's turn of
    /// the ring added; their stations nearer the stone.
    @Test func marksStandWhereTheGeometryPutsThem() {
        for mark in SynodicScale.marks {
            let at = SynodicScale.degrees(mark)
            let offset = Planet.Calibration(mark.planet, .standard).pointerOffset
            switch mark.event {
            case .superiorConjunction, .inferiorConjunction, .conjunction: #expect(at == 0)
            case .opposition: #expect(at == 180)
            case .eveningStation, .greatestEveningElongation: #expect(at + offset < 0, "\(mark.letter)")
            case .morningStation, .greatestMorningElongation: #expect(at + offset > 0, "\(mark.letter)")
            }
            if mark.event == .greatestEveningElongation || mark.event == .greatestMorningElongation {
                let greatest = asin(Planet.Train.of(mark.planet).distance) * 180 / .pi
                #expect(abs(abs(at + offset) - greatest) < 1e-9, "\(mark.letter): \(at + offset)")
            }
        }
        for planet in [Planet.Name.mercury, .venus] {
            let degrees = Dictionary(uniqueKeysWithValues: SynodicScale.marks(on: planet).map { ($0.event, abs(SynodicScale.degrees($0)
                + Planet.Calibration(planet, .standard).pointerOffset)) })
            #expect(degrees[.eveningStation]! < degrees[.greatestEveningElongation]!, "\(planet)")
            #expect(degrees[.morningStation]! < degrees[.greatestMorningElongation]!, "\(planet)")
        }
    }

    /// The Index Letter Scheme as [F2021 Fig. 8] prints it: one alphabet, Α to Ω, in order through
    /// Mercury (Α–Ζ), Venus (Η–Μ), Mars (Ν–Π), Jupiter (Ρ–Υ) and Saturn (Φ–Ω); each planet's lines in
    /// its own section of the inscription, after the line naming it (Venus, Φωσφόρος, line 4;
    /// Jupiter, Φαέθων, line 24); and the letter on every line whose surviving text names its event:
    /// a station (στηριγμός, στάσις), a conjunction (σύνοδος) or an elongation (ἀπόστημα). Six of
    /// the twenty-one lines' surviving words don't name the event Fig. 8 gives them (the lines of
    /// Mercury's inferior conjunction and morning station, Mars's and Jupiter's oppositions, and
    /// Saturn's evening station and opposition): Fig. 8 matches them by the order of the text.
    @Test func lettersFollowTheIndexLetterScheme() {
        #expect(SynodicScale.marks.map(\.letter).joined() == "ΑΒΓΔΕΖΗΘΙΚΛΜΝΞΟΠΡΣΤΥΦΧΨΩ")
        let sections: [Planet.Name: ClosedRange<Int>] = [.mercury: 1...3, .venus: 4...15, .mars: 16...23, .jupiter: 24...31,
                                                         .saturn: 32...43]  // [F2021 Fig. 8]
        let lines = FrontCoverInscription.lines.map { $0.uppercased() }
        #expect(lines[3].contains("ΦΩΣΦΟΡΟΣ") && lines[23].contains("ΦΑΕΘΩΝ"))
        let words: [SynodicScale.Event: [String]] = [
            .eveningStation: ["ΣΤΗΡΙΓΜ", "ΣΤΑΣ"], .morningStation: ["ΣΤΗΡΙΓΜ", "ΣΤΑΣ"],
            .superiorConjunction: ["ΣΥΝΟΔ"], .inferiorConjunction: ["ΣΥΝΟΔ"], .conjunction: ["ΣΥΝΟΔ"],
            .greatestEveningElongation: ["ΑΠΟΣΤΗΜ"], .greatestMorningElongation: ["ΑΠΟΣΤΗΜ"], .opposition: ["ΔΙΑΜΕΤΡ"],
        ]
        var named: [String] = []
        for mark in SynodicScale.marks {
            guard mark.line > 0 else {
                #expect(mark.planet == .mercury, "only Mercury's first lines are lost")
                continue
            }
            #expect(sections[mark.planet]!.contains(mark.line), "\(mark.letter) on line \(mark.line)")
            if words[mark.event]!.contains(where: lines[mark.line - 1].contains) { named.append(mark.letter) }
        }
        #expect(named.joined() == "ΕΗΘΙΚΛΜΝΞΟΡΣΤΧΨ", "letters whose line names their event: \(named.joined())")
        // Each planet's marks: Mercury and Venus six, the others four.
        for planet in Planet.Name.allCases {
            #expect(SynodicScale.marks(on: planet).count == (Planet.Train.of(planet).isInferior ? 6 : 4), "\(planet)")
        }
    }
}
