import Testing
@testable import AntikytheraApp
import Mechanism
import Scene
import Renderer

/// The connection audit's printout (`--connections`, step 15) and what hiding the hypothetical
/// parts leaves unheld, which the App's `ConnectionAudit` marks. The audit of the drawn scene
/// itself reads only the scene: SceneTests' `ConnectionAuditTests`.
@MainActor @Suite struct ConnectionAuditTests {
    /// Every set of options that changes what is drawn: the defaults (the Dragon Hand fitted),
    /// without the Dragon Hand, the 354 ring with its lunar-day pointer, Carman & Di Cocco's phase
    /// gearing (their three gears for b0) in both arrangements, the Moon phase cylinder with its
    /// arbor behind the disc.
    static let optionSets: [ReconstructionOptions] = [
        .standard,
        ReconstructionOptions(moonCylinder: .arborBehind),
        ReconstructionOptions(dragonHand: false),
        ReconstructionOptions(calendarRing: .lunar354),
        ReconstructionOptions(moonPhase: .carmanDiCocco(sunDistanceInMoonDistances: ReconstructionOptions.aristarchusDistanceRatio)),
        ReconstructionOptions(moonPhase: .carmanDiCocco(sunDistanceInMoonDistances: ReconstructionOptions.aristarchusDistanceRatio),
                              moonCylinder: .arborBehind),  // with the bridge on the cheeks (step 43)
    ]

    /// The names drawn with every plate shown, for each set of options, at the epoch and at a later
    /// date: one scene each, so a part and its holder must be drawn at the same moment. With the
    /// inscriptions' restored letters, which the evidence view's tint adds (step 27e).
    static func drawn() throws -> [(options: ReconstructionOptions, names: Set<String>)] {
        let scene = try SharedScene.get().scene
        let later = CalendarDate(year: -100, month: 3, day: 1)!.moment
        return optionSets.flatMap { options in
            [Epoch.moment, later].map { (options, Set(scene.parts(at: $0, plates: Set(Plate.allCases), options: options, restored: true).map(\.name))) }
        }
    }

    /// Hiding the hypothetical parts takes away some holders (the 2021 rod q1 turns on): every part
    /// left whose holder is gone is one the audit marks as held by a hypothetical part.
    @Test func hidingHypotheticalPartsLeavesOnlyMarkedPartsUnheld() throws {
        let scene = try SharedScene.get().scene
        let shown = EvidenceView(hidesHypothetical: true)
        var unheld: Set<String> = []
        for options in Self.optionSets {
            let parts = scene.parts(at: Epoch.moment, plates: Set(Plate.allCases), options: options)
            let names = Set(parts.filter { shown.shows($0) }.map(\.name))
            for entry in Connections.all(options) where names.contains(entry.part) {
                guard let holder = entry.heldBy, !names.contains(holder) else { continue }
                #expect(ConnectionAudit.isHeldOnlyByHypothetical(entry), "\(entry.part) loses \(holder) and isn't marked")
                unheld.insert(entry.part)
            }
        }
        // q1 turns on the 2021 pictures' rod, a hypothetical part (step 41). e4 is one piece with
        // e3 and k2's bridge partly survives (step 33), and the fixed tube b1 and b2 turn on
        // survives (step 45), so none of those is left unheld any more.
        #expect(unheld.contains("q1") && unheld.isDisjoint(with: ["b1", "b2", "central arbor", "e4", "k2"]))
    }

    /// `--connections` prints a line for each part drawn with the options given, its driver and
    /// holder, the gaps with their steps, and marks what hiding hypothetical parts leaves unheld.
    @Test func printsEveryDrawnPartAndItsGaps() throws {
        let scene = try SharedScene.get().scene
        let parsed = try LaunchOptions.parse(["--connections", "--dragon-hand", "off"]).get()
        #expect(parsed.action == .connections)
        let options = parsed.reconstruction(at: Epoch.moment)
        #expect(!options.dragonHand)
        let drawn = ConnectionAudit.drawn(by: scene, options: options)
        let lines = ConnectionAudit.text(options: options, drawn: drawn).split(separator: "\n").map(String.init)
        // Columns are padded with at least two spaces, so "gear 52" doesn't match "52 arbor"'s row.
        for name in drawn { #expect(lines.contains { $0.hasPrefix(name + "  ") }, "no line for \(name)") }
        #expect(!lines.contains { $0.hasPrefix("Dragon Hand  ") }, "the Dragon Hand isn't drawn with --dragon-hand off")
        #expect(lines.contains { $0.hasPrefix("Not drawn with these options:") && $0.contains("Dragon Hand") })
        #expect(lines.contains { $0.hasPrefix("q1  ") && $0.hasSuffix("held only by a hypothetical part") })
        #expect(lines.contains { $0.hasPrefix("b2  ") && $0.hasSuffix("fixed tube") }, "the fixed tube survives (step 45)")
        #expect(lines.contains { $0.hasPrefix("e4  ") && $0.hasSuffix("e3") })
        #expect(!lines.contains { $0.hasPrefix("  step 22:") }, "step 22's gaps are filled")
        #expect(!lines.contains { $0.hasPrefix("  step 23:") }, "step 23a's gaps are filled: the case holds the plates and the crank")
        #expect(lines.contains { $0.hasPrefix("case  ") && $0.hasSuffix("itself") })
        #expect(lines.contains("Known gaps: none"))
        #expect(!lines.contains { $0.hasPrefix("  step 16:") }, "step 16's gaps are filled")
        // A gap the owner decided to leave comes last, unplanned: the lunar-day pointer's train.
        let lunar = try LaunchOptions.parse(["--connections", "--calendar-ring", "354"]).get().reconstruction(at: Epoch.moment)
        let lunarLines = ConnectionAudit.text(options: lunar, drawn: ConnectionAudit.drawn(by: scene, options: lunar))
            .split(separator: "\n").map(String.init)
        #expect(lunarLines.last { $0.hasPrefix("  ") }?.hasPrefix("  not planned:") == true)
        #expect(lunarLines.contains { $0.hasPrefix("  not planned:") && $0.hasSuffix("lunar-day pointer") })
        // Only the options that change what's drawn: a date means nothing to it.
        #expect(LaunchOptions.parse(["--connections", "--date", "-204-05-12"]).isFailure)
        #expect(LaunchOptions.parse(["--connections", "--readout"]).isFailure)
    }
}

private extension Result {
    var isFailure: Bool {
        if case .failure = self { return true }
        return false
    }
}
