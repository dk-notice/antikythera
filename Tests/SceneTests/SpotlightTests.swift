import Testing
import Mechanism
import Scene

/// Guide mode's spotlight (step 80a): a card's parts keep their colors, another dial's engraving
/// on a lit plate or ring fades into it, everything else is dimmed, and nothing moves or goes
/// missing.
@MainActor @Suite struct SpotlightTests {
    /// The Saros card, in the default look at the epoch: the Saros Scale and pointer and the Back
    /// Plate as they were; the Metonic Scale the Back Plate's color; the Metonic pointer and the
    /// case dimmed; the same parts, in the same places and order, as without the spotlight.
    @Test func lightsTheCardAndDimsTheRest() throws {
        let scene = try SharedScene.get()
        let look = EvidenceView.standard
        let parts = look.parts(scene.shownParts(at: Epoch.moment, exploded: .assembled))
        let spotlit = scene.spotlit(parts, card: .saros, options: .standard)
        #expect(spotlit.map(\.name) == parts.map(\.name))
        #expect(zip(spotlit, parts).allSatisfy { $0.item.transform == $1.item.transform && $0.item.mesh == $1.item.mesh })
        func material(_ name: String, _ list: [ScenePart]) throws -> Material { try #require(list.first { $0.name == name }).item.material }
        for name in ["Saros Scale", "Saros pointer", "Back Plate", "eclipse glyphs"] {
            #expect(try material(name, spotlit) == material(name, parts), "\(name)")
        }
        #expect(try material("Metonic Scale", spotlit) == material("Back Plate", parts))
        #expect(try material("Metonic pointer", spotlit) == Spotlight.dimmed(material("Metonic pointer", parts)))
        #expect(try material("case", spotlit) == Spotlight.dimmed(material("case", parts)))
        // Dimmed is darker: a fraction of its color.
        let pointer = try material("Metonic pointer", parts)
        #expect(Spotlight.dimmed(pointer).baseColor.x < pointer.baseColor.x / 10)
    }

    /// General help, and no card, change nothing.
    @Test func helpAndNoCardChangeNothing() throws {
        let scene = try SharedScene.get()
        let parts = EvidenceView.standard.parts(scene.shownParts(at: Epoch.moment, exploded: .assembled))
        for card: GuideCard? in [nil, .help] {
            let shown = scene.spotlit(parts, card: card, options: .standard)
            #expect(zip(shown, parts).allSatisfy { $0.item.material == $1.item.material })
        }
    }

    /// The reconstruction options that change which parts are drawn.
    static let options = [ReconstructionOptions.standard, ReconstructionOptions(dragonHand: false),
                          ReconstructionOptions(calendarRing: .lunar354), ReconstructionOptions(moonPhase: .carmanDiCocco(sunDistanceInMoonDistances: Fraction(19))),
                          ReconstructionOptions(moonCylinder: .arborBehind)]

    /// Mechanism's list of engraved markings is what the scene draws as engraving, both ways,
    /// before any look: every plate shown, the restored letters too, in each language.
    @Test func markingsAreWhatIsDrawnAsEngraving() throws {
        let scene = try SharedScene.get()
        var drawn: Set<String> = []
        for options in Self.options {
            for language in LetteringLanguage.allCases {
                for part in scene.parts(at: Epoch.moment, plates: Set(Plate.allCases), options: options, restored: true, lettering: language) {
                    let engraving = part.item.material == .engraving || part.item.material == .paleEngraving
                    #expect(engraving == Connections.markings.contains(part.name), "\(part.name)")
                    drawn.insert(part.name)
                }
            }
        }
        #expect(drawn.isSuperset(of: Connections.markings), "\(Connections.markings.subtracting(drawn).sorted())")
    }

    /// Over every card and those options, before any look: every part the spotlight fades is
    /// drawn as engraving, but the sink floor's reconstructed half, which is the plate itself,
    /// and takes the color of the part it is engraved on; every part neither lit nor faded is
    /// dimmed. So a solid part fixed to a lit plate is never drawn bright: with a front card
    /// the Front Cover's molding and the Sub-Plate's bar are dimmed.
    @Test func fadesOnlyEngraving() throws {
        let scene = try SharedScene.get()
        for options in Self.options {
            let parts = scene.parts(at: Epoch.moment, plates: Set(Plate.allCases), options: options, restored: true)
            for card in GuideCard.allCases where card != .help {
                let chosen = try #require(card.spotlit(options: options))
                let spotlit = scene.spotlit(parts, card: card, options: options)
                var fadedParts = 0
                for (shown, part) in zip(spotlit, parts) {
                    if chosen.lit.contains(part.name) {
                        #expect(shown.item.material == part.item.material, "\(card): \(part.name)")
                    } else if let holder = chosen.faded[part.name] {
                        fadedParts += 1
                        let engraving = part.item.material == .engraving || part.item.material == .paleEngraving
                        #expect(engraving || part.name == Connections.reconstructedSinkFloor, "\(card): \(part.name)")
                        #expect(shown.item.material == parts.first { $0.name == holder }?.item.material, "\(card): \(part.name)")
                    } else {
                        #expect(shown.item.material == Spotlight.dimmed(part.item.material), "\(card): \(part.name)")
                    }
                }
                #expect(fadedParts > 0, "\(card)")
                guard card.face == .front else { continue }
                for name in ["Front Cover molding", "Sub-Plate bar"] {
                    let part = try #require(parts.first { $0.name == name })
                    let shown = try #require(spotlit.first { $0.name == name })
                    #expect(shown.item.material == Spotlight.dimmed(part.item.material), "\(card): \(name)")
                }
            }
        }
    }

    /// The Moon card lights the true Sun's ring under its Age of the Moon scale, so the scale
    /// reads; the Sun card, which lights the ring with the Sun's train, gives the scale the
    /// ring's color.
    @Test func theMoonsScaleReadsOnItsRing() throws {
        let scene = try SharedScene.get()
        let parts = scene.shownParts(at: Epoch.moment, exploded: .assembled)
        func material(_ name: String, _ list: [ScenePart]) throws -> Material { try #require(list.first { $0.name == name }).item.material }
        let moon = scene.spotlit(parts, card: .moon, options: .standard)
        for name in ["true Sun ring", "Age of the Moon scale", "eclipse limits"] {
            #expect(try material(name, moon) == material(name, parts), "\(name)")
        }
        #expect(try material("Age of the Moon scale", parts) != material("true Sun ring", parts))
        let sun = scene.spotlit(parts, card: .sun, options: .standard)
        #expect(try material("true Sun ring", sun) == material("true Sun ring", parts))
        #expect(try material("Age of the Moon scale", sun) == material("true Sun ring", parts))
        #expect(try material("eclipse limits", sun) == material("true Sun ring", parts))
    }
}
