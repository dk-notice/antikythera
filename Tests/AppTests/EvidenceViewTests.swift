import Testing
@testable import AntikytheraApp
import Mechanism
import Scene
import Renderer

/// The evidence view through `--render` (step 11). What each part's class is and how the tint
/// and hiding treat it reads only the scene: SceneTests' `EvidenceViewTests`.
@MainActor @Suite struct EvidenceViewTests {
    /// `--render` draws with the evidence view asked for: the By Evidence, Mark Hypothetical and
    /// evidence-only frames differ from the standard one, all bronze (owner, 2026-12-14).
    @Test func renderDrawsWithTheEvidenceViewAskedFor() throws {
        let (renderer, scene) = try SharedScene.get()
        func frame(_ arguments: String) throws -> [UInt8] {
            let options = try LaunchOptions.parse(("--render a.png --date -204-05-12 " + arguments).split(separator: " ").map(String.init)).get()
            return try AntikytheraMain.frame(options, width: 160, height: 120, renderer: renderer, scene: scene).bgraBytes
        }
        let standard = try frame("")
        #expect(try frame("--colors evidence") != standard)
        #expect(try frame("--colors marked") != standard)
        #expect(try frame("--hypothetical hidden") != standard)
        // Two 8-pass renders may differ by the GPU's rounding noise (`GPUNoise`).
        #expect(GPUNoise.sameUpToNoise(try frame("--colors bronze --hypothetical shown"), standard))
    }
}
