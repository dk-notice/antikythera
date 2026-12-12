import Testing
@testable import Mechanism

/// Each output's train (step 17): worked out from `Connections`, it starts at the crank's knob,
/// lists every part after what drives it, and its turns, worked out link by link from the teeth,
/// end at the rate the model already gives that output. So a train that skipped a gear, or a
/// carrier left out of an epicyclic train, shows as a wrong rate.
@Suite struct TrainsTests {
    static let optionSets: [ReconstructionOptions] = [
        .standard,
        ReconstructionOptions(dragonHand: false),
        ReconstructionOptions(moonPhase: .carmanDiCocco(sunDistanceInMoonDistances: ReconstructionOptions.aristarchusDistanceRatio)),
    ]

    /// The rate each output should end at, in turns a year, and whether it is an average.
    static func expected(_ output: Trains.Output) -> (turns: Fraction, isMean: Bool) {
        switch output {
        case .sun: (Fraction(1), true)                     // the true Sun: the mean Sun, unevenly
        case .date: (Fraction(1), false)                   // the Date pointer: on b1
        case .moon: (Fraction(0) - BackGearing.e2.rate, true)   // the Moon pointer: e1 ~ b3 reverses e2 (`Moon`)
        case .nodes: (DragonHand.turnsPerYear, false)
        case .mercury, .venus: (Fraction(1), true)         // an inferior planet's ring keeps with the mean Sun on average
        case .mars, .jupiter, .saturn:                     // a superior planet's: the mean Sun less its synodic turns
            (Fraction(1) + Planet.Train.of(Planet.Name(rawValue: output.rawValue)!).signedSynodicTurnsPerYear, true)
        case .metonic: (BackGearing.n.rate, false)
        case .saros: (BackGearing.g.rate, false)
        case .exeligmos: (BackGearing.i.rate, false)
        case .games: (BackGearing.o.rate, false)
        case .callippic: (BackGearing.callippic.rate, false)
        }
    }

    @Test(arguments: Trains.Output.allCases)
    func endsAtTheRateTheModelGives(_ output: Trains.Output) throws {
        let chain = try #require(Trains.chain(output))
        // The Moon's ends in the phase sphere, which turns relative to the pointer: the pointer
        // is what turns at the Moon's rate.
        let checked = output == .moon ? ["Moon pointer"] : output.ends
        let ends = chain.filter { checked.contains($0.part) }
        #expect(ends.count == checked.count)
        for end in ends {
            let want = Self.expected(output)
            #expect(end.turnsPerYear == want.turns, "\(end.part): \(end.turnsPerYear.map(\.description) ?? "none"), want \(want.turns)")
            #expect(end.isMean == want.isMean, "\(end.part)")
            #expect(end.relativeTo == nil, "\(end.part)")
        }
    }

    /// Every train starts at the crank's knob, b1 among its parts, and lists each part after the
    /// part that drives it.
    @Test(arguments: Trains.Output.allCases)
    func startsAtTheCrankAndFollowsTheDrives(_ output: Trains.Output) throws {
        for options in Self.optionSets where output.isFitted(options) {
            let chain = try #require(Trains.chain(output, options: options))
            let names = chain.map(\.part)
            #expect(names.first == "crank knob")
            #expect(names.contains("b1"))
            #expect(Set(names).count == names.count, "a part listed twice")
            #expect(Set(names) == Trains.parts(output, options: options))
            for (index, link) in chain.enumerated() {
                guard let source = link.drive?.source, let at = names.firstIndex(of: source) else { continue }
                #expect(at < index, "\(output): \(link.part) before \(source), which drives it")
            }
        }
    }

    /// The epicyclic trains bring in what carries them: Mercury's 72 is carried by its arbor on b1;
    /// Mars's pin gear by the Circular Plate and its pillars; the Moon's k1 by the e3/e4 table.
    @Test func carriersAreInTheTrain() throws {
        let mercury = Trains.parts(.mercury), mars = Trains.parts(.mars), moon = Trains.parts(.moon)
        #expect(mercury.isSuperset(of: ["Mercury 72", "Mercury pipe", "Mercury arbor", "fixed gear 51"]))
        #expect(mars.isSuperset(of: ["Circular Plate", "long pillar", "fixed gear 56", "Mars stud", "Mars hub"]))
        #expect(moon.isSuperset(of: ["k1", "arbor k1", "e3", "e4", "k2 bridge", "b0", "q1", "Moon pointer"]))
    }

    /// Bearings hold without carrying: Venus's train doesn't bring in Mercury's, nor the Sun's the
    /// planets', and the Saros train, whose e3 turns on e2's shaft, doesn't bring in the Moon's
    /// input from e2. Fixed holders are left out.
    @Test func bearingsAndFixedHoldersAreLeftOut() {
        let venus = Trains.parts(.venus), sun = Trains.parts(.sun), saros = Trains.parts(.saros)
        #expect(!venus.contains("Mercury 72") && !venus.contains("Mercury output tube"))
        #expect(!sun.contains("Venus output tube") && !sun.contains("r1"))
        #expect(!saros.contains("Back Plate") && !saros.contains("fixed tube"))
        #expect(saros.isDisjoint(with: ["e2", "d1", "c1", "arbor e"]))
        #expect(Trains.parts(.moon).isSuperset(of: ["e2", "d1", "c1"]))
        #expect(!Trains.parts(.mars).contains("Dial Plate"))
    }

    /// The crank turns 223/48 of a turn a year about its own axle, and the phase sphere a turn a
    /// synodic month relative to the Moon pointer: b0, on the mean Sun's tube, against the pointer.
    @Test func crankAndPhaseSphereTurnAboutTheirOwnAxles() throws {
        let moon = try #require(Trains.chain(.moon))
        let knob = try #require(moon.first { $0.part == "crank knob" })
        #expect(knob.turnsPerYear == Fraction(223, 48) && knob.relativeTo == "its own axle")
        let sphere = try #require(moon.first { $0.part == "Moon phase sphere" })
        #expect(sphere.turnsPerYear == Fraction(1) + BackGearing.e2.rate)
        #expect(sphere.relativeTo == "the Moon pointer")
        #expect(moon.first { $0.part == "q1" }?.teeth == 20)
    }

    /// Without the Dragon Hand there is no nodes' train. Under Carman & Di Cocco's gearing the
    /// Moon's train runs through their gears to q1 (step 43; until then nothing drawn turned
    /// the sphere): the input gear with b1, the pin gear and, on average, the slot gear twice
    /// the Moon's turns less the Sun's, as a gear carried round by the Moon and rolling on the
    /// Sun's does; the sphere the same turn a synodic month as under the differential; b0 not
    /// in it; and the train hypothetical.
    @Test func dependsOnTheOptions() throws {
        #expect(Trains.chain(.nodes, options: ReconstructionOptions(dragonHand: false)) == nil)
        let carman = ReconstructionOptions(moonPhase: .carmanDiCocco(sunDistanceInMoonDistances: ReconstructionOptions.aristarchusDistanceRatio))
        let moon = try #require(Trains.chain(.moon, options: carman))
        func link(_ part: String) throws -> Trains.Link { try #require(moon.first { $0.part == part }) }
        let moonTurns = Fraction(0) - BackGearing.e2.rate
        #expect(try link(MoonPhaseAnomaly.inputGear).turnsPerYear == Fraction(1))
        #expect(try link(MoonPhaseAnomaly.pinGear).turnsPerYear == moonTurns * Fraction(2) - Fraction(1))
        let slot = try link(MoonPhaseAnomaly.slotGear)
        #expect(slot.turnsPerYear == moonTurns * Fraction(2) - Fraction(1) && slot.isMean && slot.drive == .pinAndSlot(MoonPhaseAnomaly.pin))
        #expect(try link("q1").drive == .meshesWith(MoonPhaseAnomaly.slotGear))
        let sphere = try link("Moon phase sphere"), standard = try #require(Trains.chain(.moon)?.first { $0.part == "Moon phase sphere" })
        #expect(sphere.turnsPerYear == standard.turnsPerYear && sphere.relativeTo == "the Moon pointer" && sphere.isMean)
        #expect(!moon.contains { $0.part == "b0" })
        #expect(Set(moon.map(\.part)).isSuperset(of: [MoonPhaseAnomaly.pin, MoonPhaseAnomaly.stud, "Moon phase cylinder"]))
        #expect(Trains.isHypothetical(.moon, options: carman))
        #expect(Connections.all(carman).allSatisfy { $0.gaps.allSatisfy { $0.step != 43 } })
    }

    /// The trains with a hypothetical gear are labelled so: the planets', the nodes', the true
    /// Sun's, the Callippic dial's, and the Moon's through b0 (through Carman & Di Cocco's gears:
    /// `dependsOnTheOptions`); the back dials' through the
    /// surviving or reconstructed gears are not, nor the Date pointer's, on b1.
    @Test func hypotheticalTrains() {
        let hypothetical = Set(Trains.Output.allCases.filter { Trains.isHypothetical($0) })
        #expect(hypothetical == [.sun, .moon, .nodes, .mercury, .venus, .mars, .jupiter, .saturn, .callippic])
    }
}
