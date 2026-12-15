import Testing
import Mechanism
import Scene

/// The evidence view (step 11): every drawn part has a class that agrees with how the plain look
/// draws it, hiding drops exactly the hypothetical parts, and the tint colors each metal part by
/// its class.
@MainActor @Suite struct EvidenceViewTests {
    /// The parts drawn with everything shown: all plates, the Dragon Hand and the lunar ring with
    /// its pointer, the inscriptions' restored letters, at the epoch and a later date.
    static func parts() throws -> [ScenePart] {
        let scene = try SharedScene.get()
        let everything = ReconstructionOptions(calendarRing: .lunar354, dragonHand: true)
        let later = CalendarDate(year: -100, month: 3, day: 1)!.moment
        return [Epoch.moment, later].flatMap { moment in
            [ReconstructionOptions.standard, everything].flatMap {
                scene.parts(at: moment, plates: Set(Plate.allCases), options: $0, restored: true)
            }
        }
    }

    /// Bronze is never hypothetical, pale never survives: the plain look agrees with the classes.
    /// Pale but reconstructed are only the three lost gears the surviving trains need (m3, n1, n3)
    /// and the Strap, the Circular Plate and its Date tube, inferred from the pillars.
    @Test func paleMeansHypotheticalAndBronzeMeansNot() throws {
        var paleReconstructed = 0
        for part in try Self.parts() {
            switch part.item.material {
            case .bronze, .darkBronze:
                #expect(part.evidence != .hypothetical)
            case .paleBronze, .darkPaleBronze:
                #expect(part.evidence != .survives)
                if part.evidence == .reconstructed { paleReconstructed += 1 }
            case .paleEngraving:
                #expect(part.evidence == .hypothetical, "\(part.name)")
            default: break
            }
        }
        // Each of the six, at two dates with two sets of options.
        #expect(paleReconstructed == (Evidence.forcedGears.count + 3) * 4)
    }

    @Test func hidingLeavesOutTheHypotheticalPartsAndNothingElse() throws {
        let parts = try Self.parts()
        let shown = EvidenceView(hidesHypothetical: true).items(parts)
        #expect(shown.count == parts.filter { $0.evidence != .hypothetical }.count)
        #expect(shown.count < parts.count)
        // Mark Hypothetical is the plain look but for hypothetical parts in colors of their own
        // (owner, 2026-12-15): `everyPartTakesItsClassColor`.
        #expect(EvidenceView(colors: .marked).items(parts).map(\.material) == parts.map { EvidenceView.marked($0.item.material, $0.evidence) })
    }

    /// Hidden, Mark Hypothetical still draws pale parts, all inferred and none gray, unlike Bronze:
    /// so it stays a choice of its own, and its legend says what the pale parts are.
    @Test func markedWithHypotheticalHiddenIsNotBronze() throws {
        let parts = try Self.parts()
        let marked = EvidenceView(colors: .marked, hidesHypothetical: true)
        let bronze = EvidenceView(colors: .bronze, hidesHypothetical: true)
        let shown = parts.filter { $0.evidence != .hypothetical }
        let pale = zip(shown, marked.items(parts)).filter { $0.1.material == .paleBronze }
        #expect(!pale.isEmpty && pale.allSatisfy { $0.0.evidence == .reconstructed })
        #expect(!marked.items(parts).contains { $0.material == .darkPaleBronze })
        #expect(marked.items(parts).map(\.material) != bronze.items(parts).map(\.material))
        #expect(marked.legend.hasPrefix("Pale parts: inferred, not hypothetical"))
        #expect(marked.legend != bronze.legend)
    }

    @Test func tintColorsEachMetalPartByItsClass() throws {
        let parts = try Self.parts()
        let tinted = EvidenceView(colors: .evidence).items(parts)
        #expect(tinted.count == parts.count)
        for (part, item) in zip(parts, tinted) {
            // The case's wood keeps its color where it survives; the rails, reconstructed, are tinted
            // (step 23a), and so is the wooden knob, hypothetical (step 48).
            if part.item.material == .turnedWood { #expect(part.evidence == .hypothetical, "\(part.name)") }
            if part.item.material == .wood || part.item.material == .turnedWood {
                let expected: Material = switch part.evidence {
                case .survives: .wood  // only the case's walls survive; the knob's turned wood never does
                case .reconstructed: .blueSteel
                case .hypothetical: .paleBronze
                }
                #expect(item.material == expected, "\(part.name)")
                continue
            }
            // Engraving keeps its own color where it survives, else its class's dark shade (step 27e);
            // the Callippic Scale's pale lines are engraving too.
            if part.item.material == .engraving || part.item.material == .paleEngraving {
                let expected: Material = switch part.evidence {
                case .survives: .engraving
                case .reconstructed: .darkBlueSteel
                case .hypothetical: .darkPaleBronze
                }
                #expect(item.material == expected, "\(part.name)")
                continue
            }
            let metal: [Material] = [.bronze, .paleBronze, .darkBronze, .darkPaleBronze, .iron, .paleIron]
            guard metal.contains(part.item.material) else { continue }  // stones, spheres: `everyPartTakesItsClassColor`
            let dark = part.item.material == .darkBronze || part.item.material == .darkPaleBronze
            let expected: Material = switch part.evidence {
            case .survives: dark ? .darkBronze : .bronze
            case .reconstructed: dark ? .darkBlueSteel : .blueSteel
            case .hypothetical: dark ? .darkPaleBronze : .paleBronze
            }
            #expect(item.material == expected)
        }
        #expect(tinted.contains { $0.material == .blueSteel })
        #expect(zip(parts, tinted).contains { $0.name == "Parapegma rail" && $1.material == .blueSteel })
        #expect(zip(parts, tinted).contains { $0.name == "case" && $1.material == .wood })
        #expect(zip(parts, tinted).contains { $0.name == "Back Plate Inscription, restored" && $1.material == .darkBlueSteel })
        #expect(zip(parts, tinted).contains { $0.name == "Back Plate Inscription" && $1.material == .engraving })
    }

    /// One rule through the whole mechanism (owner, 2026-12-15): By Evidence draws every part in
    /// its class's colors, with no part keeping a color of its own (the case's surviving wood and
    /// surviving engraving are bronze's class); Mark Hypothetical draws every hypothetical part pale
    /// but its engraving, and keeps the stones, the golden Sun and the phase sphere in their own
    /// colors in Bronze. The phase sphere's halves stay two shades, so the phase still reads.
    @Test func everyPartTakesItsClassColor() throws {
        let parts = try Self.parts()
        let colors: [Evidence: [Material]] = [.survives: [.bronze, .darkBronze, .wood, .engraving],
                                              .reconstructed: [.blueSteel, .darkBlueSteel],
                                              .hypothetical: [.paleBronze, .darkPaleBronze]]
        for (part, item) in zip(parts, EvidenceView(colors: .evidence).items(parts)) {
            #expect(colors[part.evidence]!.contains(item.material), "\(part.name) by evidence")
        }
        let pale: [Material] = [.paleBronze, .darkPaleBronze, .paleIron, .paleEngraving, .engraving]
        for (part, item) in zip(parts, EvidenceView(colors: .marked).items(parts)) where part.evidence == .hypothetical {
            #expect(pale.contains(item.material), "\(part.name) marked")
        }
        let sphere = zip(parts, EvidenceView(colors: .evidence).items(parts)).filter { $0.0.name == "Moon phase sphere" }.map(\.1.material)
        #expect(sphere.contains(.blueSteel) && sphere.contains(.darkBlueSteel) && sphere.allSatisfy { $0 == .blueSteel || $0 == .darkBlueSteel })
        let bronze = EvidenceView(colors: .bronze).items(parts).map(\.material)
        for material in [Material.gold, .silver, .phaseDark, .turquoise, .lapisLazuli, .redOnyx, .whiteCrystal, .obsidian, .turnedWood] {
            #expect(bronze.contains(material), "Bronze keeps its own colors")
        }
    }

    /// The Bronze look: every pale metal takes bronze's shade, light or dark, the pale engraving
    /// takes engraving's, and nothing else changes: engraving, wood, stones and spheres keep their
    /// own, so it is the plain look with nothing marked hypothetical (step 55).
    @Test func bronzeTurnsEveryPaleMetalBronzeAndNothingElse() throws {
        let parts = try Self.parts()
        let bronzed = EvidenceView(colors: .bronze).items(parts)
        #expect(bronzed.count == parts.count)
        for (part, item) in zip(parts, bronzed) {
            let expected: Material = switch part.item.material {
            case .paleEngraving: .engraving
            case .paleBronze: .bronze
            case .darkPaleBronze: .darkBronze
            case .paleIron: .iron
            default: part.item.material
            }
            #expect(item.material == expected, "\(part.name)")
        }
        #expect(parts.contains { $0.item.material == .paleBronze } && parts.contains { $0.item.material == .darkPaleBronze })
        #expect(parts.contains { $0.item.material == .paleEngraving })
        #expect(!bronzed.contains { [.paleBronze, .darkPaleBronze, .paleIron, .paleEngraving].contains($0.material) })
    }

    /// The hypothetical dials' markings (the Callippic Scale on the Back Plate; the planets'
    /// synodic scales, the eclipse limits and the Age of the Moon scale on their rings) are cut
    /// lines like every other marking: dark engraving in Bronze, the machine as it might have
    /// looked new, and gray in By Evidence, as the other hypothetical engraving. In Mark
    /// Hypothetical the Callippic Scale alone is pale, as it lies on the bronze Back Plate; those
    /// on the pale rings stay dark there, or they would vanish into the ring.
    @Test func hypotheticalMarkingsAreEngravedInEveryLook() throws {
        let parts = try Self.parts()
        let markings = parts.indices.filter {
            parts[$0].evidence == .hypothetical
                && ([.engraving, .paleEngraving].contains(parts[$0].item.material) || parts[$0].name == "Callippic Scale")
        }
        let names = Set(markings.map { parts[$0].name })
        #expect(names.isSuperset(of: ["Callippic Scale", "eclipse limits", "Age of the Moon scale", "Venus synodic scale"]), "\(names)")
        let marked = EvidenceView(colors: .marked).items(parts)
        let bronze = EvidenceView(colors: .bronze).items(parts)
        let evidence = EvidenceView(colors: .evidence).items(parts)
        for i in markings {
            let name = parts[i].name
            #expect(bronze[i].material == .engraving, "\(name) in Bronze")
            #expect(evidence[i].material == .darkPaleBronze, "\(name) in By Evidence")
            if name == "Callippic Scale" {
                #expect(marked[i].material.baseColor == Material.paleBronze.baseColor, "\(name) in Mark Hypothetical")
            } else {
                #expect(marked[i].material == .engraving, "\(name) in Mark Hypothetical")
            }
        }
    }

    /// Every pin is iron, pale only where it is hypothetical (step 61), and nothing else is: the
    /// k1 pin survives, the pillars' pins are reconstructed, the planets' pins hypothetical.
    @Test func pinsAndOnlyPinsAreIron() throws {
        let parts = try Self.parts()
        for part in parts {
            let iron = part.item.material == .iron || part.item.material == .paleIron
            #expect(iron == ScenePart.isPin(part.name), "\(part.name)")
            if iron { #expect((part.item.material == .paleIron) == (part.evidence == .hypothetical), "\(part.name)") }
        }
        for name in ["k1 pin", "long pillar pin", "Mars pin"] { #expect(parts.contains { $0.name == name }, "\(name)") }
    }

    /// The inscriptions' restored letters are drawn in the Bronze and By Evidence looks, one part
    /// for each inscription, reconstructed; the plain look, hiding or not, doesn't add them
    /// (step 27e; Bronze since step 55).
    @Test func restoredLettersInBronzeAndByEvidence() throws {
        let scene = try SharedScene.get()
        let restored = ["Back Plate Inscription, restored", "Parapegma Inscription, restored",
                        "Back Cover Inscription, restored", "Front Cover Inscription, restored"]
        for colors in EvidenceView.Colors.allCases {
            for hides in [false, true] {
                let evidence = EvidenceView(colors: colors, hidesHypothetical: hides)
                let names = Set(scene.shownParts(at: Epoch.moment, plates: Set(Plate.allCases), evidence: evidence, exploded: .assembled).map(\.name))
                #expect(names.isSuperset(of: restored) == (colors != .marked), "\(evidence)")
                #expect(names.isDisjoint(with: restored) == (colors == .marked), "\(evidence)")
            }
        }
        for name in restored { #expect(Connections.evidence(of: name) == .reconstructed, "\(name)") }
    }

    /// The dials' markings are drawn in two parts, what survives and what is lost (step 27f): each
    /// lost part reconstructed, in the plain look the same as its surviving half (so the plain look
    /// is unchanged), with the tint blue beside the surviving half's own color.
    @Test func lostMarkingsShowBlueWithTheTint() throws {
        let halves = [("eclipse glyphs", Material.engraving), ("back dial inscriptions", .engraving),
                      ("Zodiac Scale", .engraving), ("Egyptian Calendar Scale", .engraving)]
        let parts = try Self.parts()
        let tinted = EvidenceView(colors: .evidence).items(parts)
        func drawn(_ name: String) -> [(ScenePart, DrawItem)] { zip(parts, tinted).filter { $0.0.name == name } }
        for (name, plain) in halves {
            let lost = name + ", reconstructed"
            #expect(Connections.evidence(of: name) == .survives && Connections.evidence(of: lost) == .reconstructed)
            #expect(!drawn(name).isEmpty && !drawn(lost).isEmpty, "\(name)")
            for (part, item) in drawn(name) { #expect(part.item.material == plain && item.material == .engraving, "\(name)") }
            for (part, item) in drawn(lost) { #expect(part.item.material == plain && item.material == .darkBlueSteel, "\(lost)") }
        }
        // The Saros dial's three presumed fiducial marks, apart from the scales (step 37).
        let marks = "Saros fiducial marks, reconstructed"
        #expect(Connections.evidence(of: marks) == .reconstructed && !drawn(marks).isEmpty)
        #expect(drawn(marks).allSatisfy { $0.0.item.material == .engraving && $0.1.material == .darkBlueSteel })
        // The floor under the ring: round the 81 holes that survive bronze, the rest blue.
        #expect(drawn("Dial Plate holes, reconstructed").allSatisfy { $0.0.item.material == .bronze && $0.1.material == .blueSteel })
        #expect(!drawn("Dial Plate holes, reconstructed").isEmpty)
    }

    /// Fragment 20's rivet stood at the middle of the lower plate's upper edge [IAM2016 §3.9]:
    /// the rivet named as surviving is the one drawn below the dial, the other above it (step 45).
    @Test func theSurvivingRivetIsTheLowerPlates() throws {
        let parts = try Self.parts()
        func heights(_ lowerPlate: Bool) -> [Float] {
            parts.filter { $0.name == Connections.parapegmaRivet(lowerPlate: lowerPlate) }.map(\.item.transform.columns.3.y)
        }
        #expect(!heights(true).isEmpty && heights(true).allSatisfy { $0 < 0 })
        #expect(!heights(false).isEmpty && heights(false).allSatisfy { $0 > 0 })
        #expect(Connections.evidence(of: Connections.parapegmaRivet(lowerPlate: true)) == .survives)
    }
}
