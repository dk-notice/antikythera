import Testing
@testable import Mechanism

/// Each part's class (`Evidence`) agrees with the gear tables: the 30 surviving gears are exactly
/// the measured ones [F2021-SI Table S8], only the gears the surviving trains need are
/// reconstructed, and every other lost gear is hypothetical.
@Suite struct EvidenceTests {
    /// Every gear the model has: behind b1, in front of it, the crank's a1 and the phase device's q1.
    static let allGears: [GearSpec] = GearSpec.back + FrontGearing.gears.map(\.spec) + [Crank.a1, FrontGearing.q1]

    @Test func thirtyGearsSurviveAndEachIsAGearOfTheModel() {
        #expect(Evidence.survivingGears.count == 30)  // [F2021-SI Table S8]
        let labels = Set(Self.allGears.map(\.label))
        #expect(Evidence.survivingGears.isSubset(of: labels))
    }

    /// A measured gear survives; a gear the model sizes itself (`GearSpec.hypothetical`, `isLost`) doesn't.
    @Test func aGearSurvivesExactlyWhenItIsMeasured() {
        for gear in Self.allGears {
            #expect((Evidence.gear(gear.label) == .survives) == !gear.isLost, "\(gear.label)")
        }
    }

    /// 27 surviving gears in Fragment A and one each in B, C and D [F2021 p.1]; a lost gear in none.
    @Test func eachSurvivingGearIsInItsFragment() {
        let fragments = Evidence.survivingGears.map { Evidence.fragment(ofGear: $0) }
        #expect(fragments.filter { $0 == "A" }.count == 27)
        #expect(["o1", "q1", "r1"].map { Evidence.fragment(ofGear: $0) } == ["B", "C", "D"])
        #expect(Evidence.fragment(ofGear: "m3") == nil && Evidence.fragment(ofGear: "Mercury 72") == nil)
    }

    /// m3, n1 and n3 are lost but needed by the Saros, Metonic and Games trains; the Callippic train
    /// and every lost front gear are hypothetical.
    @Test func onlyTheGearsTheSurvivingTrainsNeedAreReconstructed() {
        let reconstructed = Self.allGears.map(\.label).filter { Evidence.gear($0) == .reconstructed }
        #expect(Set(reconstructed) == ["m3", "n1", "n3"])
        for label in ["n2", "p1", "p2", "Callippic 60"] {
            #expect(Evidence.gear(label) == .hypothetical, "\(label)")
        }
        for gear in FrontGearing.gears where gear.spec.label != "r1" {
            #expect(Evidence.gear(gear.spec.label) == .hypothetical, "\(gear.spec.label)")
        }
    }

    /// The hypothetical parts CLAUDE.md names stay hypothetical, and what the fragments hold survives.
    @Test func partsAreClassedAsTheirSourcesSay() {
        for part in [Evidence.Part.dragonHand, .planetRing, .trueSun, .callippicPointer, .callippicScale,
                     .lunarDayPointer, .frontGearing, .crankKnob] {
            #expect(Evidence.part(part) == .hypothetical, "\(part)")
        }
        for part in [Evidence.Part.backPlate, .dialPlate, .calendarRing, .metonicPointer, .metonicPointerFixing, .exeligmosPointer, .pillar,
                     .fragmentD, .spokeDBlock, .lunarTableFixing] {
            #expect(Evidence.part(part) == .survives, "\(part)")
        }
        for part in [Evidence.Part.sarosPointer, .lostPointerFixing, .smallPointer, .pillarPin, .fragmentDPin, .blockPin, .strap, .circularPlate, .dateTube,
                     .datePointer] {
            #expect(Evidence.part(part) == .reconstructed, "\(part)")
        }
    }

    /// The parts step 45 retagged, by name: only a1's socket is left of the crank's axle; the
    /// fixed tube, the central arbor's back end and k1's pin are in Fragment A; of the Parapegma
    /// Plates' rivets only the lower plate's survives; and an arbor is hypothetical exactly
    /// when every gear on it is (p's and the Callippic dial's).
    @Test func retaggedPartsHaveTheirSourcesClasses() {
        let expected: [(String, Evidence)] = [
            ("crank axle", .reconstructed), ("fixed tube", .survives), ("central arbor", .survives), ("k1 pin", .survives),
            ("Parapegma rivet, lower plate", .survives), ("Parapegma rivet", .reconstructed),
            ("arbor p", .hypothetical), ("arbor callippic", .hypothetical), ("arbor e", .reconstructed),
            // Step 46: the stud Wright saw by radiography, and the piece lost from k2's slot [W2005b p.61].
            ("lunar table stud", .survives), ("k2 slot closing piece", .reconstructed),
        ]
        for (name, evidence) in expected { #expect(Connections.evidence(of: name) == evidence, "\(name)") }
        let hypotheticalArbors = BackLayout.backShaftAxes.map { Connections.shaft($0.name) }
            .filter { Connections.evidence(of: $0) == .hypothetical }
        #expect(Set(hypotheticalArbors) == ["arbor p", "arbor callippic"])
    }

    /// Nothing that survives hangs on a hypothetical part, so hiding the hypothetical parts
    /// leaves no surviving part held by nothing drawn. (Until step 45 b1 and b2 did, on the
    /// fixed tube.) But q1 on the 2021 pictures' rod, which the fragment doesn't have: the
    /// default since step 41 (owner, 2026-12-11).
    @Test func noSurvivingPartIsHeldOnlyByAHypotheticalOne() {
        let carmanDiCocco = ReconstructionOptions.MoonPhase.carmanDiCocco(sunDistanceInMoonDistances: ReconstructionOptions.aristarchusDistanceRatio)
        for options in [ReconstructionOptions.standard, ReconstructionOptions(calendarRing: .lunar354, dragonHand: true),
                        ReconstructionOptions(moonCylinder: .arborBehind), ReconstructionOptions(moonPhase: carmanDiCocco),
                        ReconstructionOptions(moonPhase: carmanDiCocco, moonCylinder: .arborBehind)] {
            for entry in Connections.all(options) where entry.evidence == .survives {
                guard let holder = entry.heldBy, !(entry.part == "q1" && holder == Connections.phaseRod) else { continue }
                #expect(Connections.evidence(of: holder) != .hypothetical, "\(entry.part) on \(holder)")
            }
        }
    }
}
