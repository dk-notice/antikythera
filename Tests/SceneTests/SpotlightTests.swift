import Testing
import Mechanism
import Scene

/// Guide mode's spotlight (step 80a): a card's parts keep their colors, its plate's other engraving
/// fades into the plate, everything else is dimmed, and nothing moves or goes missing.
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
}
