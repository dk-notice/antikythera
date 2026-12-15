import Testing
@testable import AntikytheraApp
import Mechanism
import Scene
import Renderer

/// The evidence view through `--render` (step 11). What each part's class is and how the tint
/// and hiding treat it reads only the scene: SceneTests' `EvidenceViewTests`.
@MainActor @Suite struct EvidenceViewTests {
    /// The parts drawn with everything shown: all plates, the Dragon Hand and the lunar ring with
    /// its pointer, the inscriptions' restored letters, at the epoch and a later date.
    static func parts() throws -> [ScenePart] {
        let scene = try SharedScene.get().scene
        let everything = ReconstructionOptions(calendarRing: .lunar354, dragonHand: true)
        let later = CalendarDate(year: -100, month: 3, day: 1)!.moment
        return [Epoch.moment, later].flatMap { moment in
            [ReconstructionOptions.standard, everything].flatMap {
                scene.parts(at: moment, plates: Set(Plate.allCases), options: $0, restored: true)
            }
        }
    }

    /// `--render` draws with the evidence view asked for: the By Evidence, Bronze and evidence-only
    /// frames differ from the plain one.
    @Test func renderDrawsWithTheEvidenceViewAskedFor() throws {
        let (renderer, scene) = try SharedScene.get()
        func frame(_ arguments: String) throws -> [UInt8] {
            let options = try LaunchOptions.parse(("--render a.png --date -204-05-12 " + arguments).split(separator: " ").map(String.init)).get()
            return try AntikytheraMain.frame(options, width: 160, height: 120, renderer: renderer, scene: scene).bgraBytes
        }
        let plain = try frame("")
        #expect(try frame("--colors evidence") != plain)
        #expect(try frame("--colors bronze") != plain)
        #expect(try frame("--hypothetical hidden") != plain)
        // Two 8-pass renders may differ by the GPU's rounding noise (`GPUNoise`).
        #expect(GPUNoise.sameUpToNoise(try frame("--colors marked --hypothetical shown"), plain))
    }
}
