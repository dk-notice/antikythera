import Testing
@testable import AntikytheraApp
import Mechanism
import Scene
import Renderer

/// The connection audit (step 15): every part the scene draws has an entry in `Connections`
/// saying what drives it and what holds it, each naming a part drawn beside it, or a gap naming
/// the step that adds what's missing. So no new part arrives floating, and the gaps only shrink.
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

    @Test func everyDrawnPartHasAnEntry() throws {
        // Each set of options against its own list: the Moon phase cylinder's two arrangements
        // draw the sphere's arbor under two names (step 41).
        for (options, names) in try Self.drawn() {
            let listed = Set(Connections.all(options).map(\.part))
            #expect(names.subtracting(listed).isEmpty, "drawn but not in Connections: \(names.subtracting(listed).sorted())")
        }
    }

    /// The class table (`Connections.evidence(of:)`) is built from its own few option sets, apart
    /// from `all(options)`: a part drawn only under another setting would be tinted hypothetical
    /// without a word (batch-end review, step 54).
    @Test func everyDrawnPartHasAClass() throws {
        let drawn = try Self.drawn().reduce(into: Set<String>()) { $0.formUnion($1.names) }
        let missing = drawn.filter { Connections.evidence(of: $0) == nil }
        #expect(missing.isEmpty, "drawn but without a class: \(missing.sorted())")
    }

    /// Two-way: an entry for a part that is never drawn is stale.
    @Test func everyEntryIsDrawnWithSomeOptions() throws {
        let drawn = try Self.drawn().reduce(into: Set<String>()) { $0.formUnion($1.names) }
        let listed = Connections.all().map(\.part)
        #expect(Set(listed).subtracting(drawn).isEmpty, "in Connections but never drawn: \(Set(listed).subtracting(drawn).sorted())")
        #expect(Set(listed).count == listed.count, "a part is listed twice")
    }

    /// The heart of the audit: each drawn part's driver and holder are parts drawn in the same
    /// scene; where there is none, a gap names the step that adds it.
    @Test func everyDrawnPartIsDrivenAndHeldOrAKnownGap() throws {
        for (options, names) in try Self.drawn() {
            for entry in Connections.all(options) where names.contains(entry.part) {
                // The case holds itself (step 23a): it is the one part with no holder and no gap.
                if entry.drive == nil || (entry.heldBy == nil && entry.part != "case") {
                    #expect(!entry.gaps.isEmpty, "\(entry.part) has no driver or holder and no gap")
                }
                if let source = entry.drive?.source {
                    #expect(names.contains(source), "\(entry.part) is driven by \(source), which isn't drawn")
                }
                if let holder = entry.heldBy {
                    #expect(names.contains(holder), "\(entry.part) is held by \(holder), which isn't drawn")
                }
                // A gap names a later step, or the owner's decision to leave it undrawn.
                for gap in entry.gaps {
                    if let step = gap.step {
                        #expect(step > 15, "\(entry.part): a gap must name a later step")
                    } else {
                        #expect(gap.missing.contains("owner, 20"), "\(entry.part): an unplanned gap must name the owner's decision")
                    }
                }
            }
        }
    }

    /// Following the drives from any part never loops, and ends at a part that is fixed, turned
    /// by hand (only the crank's knob and the calendar ring are) or a known gap (the lunar-day
    /// pointer). b1's chain ends at the knob: the
    /// gearing is one machine turned by one hand.
    @Test func everyChainOfDrivesEndsAtTheCrankOrSomethingFixed() {
        for options in Self.optionSets {
            let entries = Dictionary(uniqueKeysWithValues: Connections.all(options).map { ($0.part, $0) })
            func end(from start: Connections.Connection) -> Connections.Connection? {
                var seen: Set<String> = [], part = start
                while let source = part.drive?.source {
                    guard seen.insert(part.part).inserted else { Issue.record("the drives from \(start.part) loop"); return nil }
                    guard let next = entries[source] else { Issue.record("\(part.part) is driven by \(source), not in the table"); return nil }
                    part = next
                }
                return part
            }
            for start in entries.values {
                guard let last = end(from: start) else { continue }
                switch last.drive {
                case .byHand: #expect(["crank knob", "Egyptian calendar ring"].contains(last.part), "\(start.part) ends at \(last.part), by hand")
                case nil: #expect(!last.gaps.isEmpty, "\(start.part)'s chain stops at \(last.part) without a gap")
                default: break
                }
            }
            #expect(end(from: entries["b1"]!)?.part == "crank knob")
        }
    }

    /// Following the holders never loops, and ends at the wooden case (step 23a), which holds
    /// every plate and the crank's axle. A chain that ended at a gap instead would be a part
    /// left floating; none does today.
    @Test func everyChainOfHoldersEndsAtTheCase() {
        for options in Self.optionSets {
            let entries = Dictionary(uniqueKeysWithValues: Connections.all(options).map { ($0.part, $0) })
            for start in entries.values {
                var seen: Set<String> = [], part = start
                while let holder = part.heldBy, let next = entries[holder] {
                    #expect(seen.insert(part.part).inserted, "the holders from \(start.part) loop")
                    guard seen.count < entries.count else { break }
                    part = next
                }
                #expect(part.part == "case" && part.heldBy == nil, "\(start.part)'s holders end at \(part.part)")
            }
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

    /// The fixings on b1's spokes as the 2021 model has them [F2021-SI §5.4, §6.2.8]: Venus's
    /// long arbor held by its bracket on Spoke C's flat; Mercury's arbor fixed to b1, its 72 and 89
    /// turning together on a pipe round it; the spokes riveted to the central disk.
    @Test func spokeFixingsHoldWhatThe2021ModelSays() {
        let table = Dictionary(uniqueKeysWithValues: Connections.all().map { ($0.part, $0) })
        func holders(_ part: String) -> [String] {
            var chain: [String] = [], next = table[part]?.heldBy
            while let p = next { chain.append(p); next = table[p]?.heldBy }
            return chain
        }
        #expect(holders("Venus arbor") == ["Venus bracket", "raised flat area", "b1"] + holders("b1"))
        #expect(table["Mercury arbor"]?.drive == .turnsWith("b1"))
        #expect(table["Mercury pipe"]?.heldBy == "Mercury arbor")
        #expect(table["Mercury 72"]?.heldBy == "Mercury pipe" && table["Mercury 89"]?.heldBy == "Mercury pipe")
        #expect(table["Mercury 89"]?.drive == .turnsWith("Mercury pipe"))
        #expect(table["Mercury pipe"]?.drive == .turnsWith("Mercury 72"))
        #expect(holders("spoke rivet").prefix(2) == ["central disk", "b1"])
        #expect(Connections.all().allSatisfy { $0.gaps.allSatisfy { $0.step != 16 } })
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
