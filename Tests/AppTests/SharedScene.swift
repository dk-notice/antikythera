@testable import AntikytheraApp
import Scene
import Renderer

/// One renderer and one scene for every App test that only reads them. Building a scene uploads
/// every mesh, about 2 s each time (measured 2026-12-10; about 0.4 s since the lettering is built
/// when first drawn, 2026-12-13), and the App suites run one after another on the main actor, so
/// ~96 builds made a full run take ~4 minutes.
///
/// Sharing is safe because the scene's only state is caches that give the same answer whoever
/// fills them (the gear and part labels and the lettering, built once; the train last asked for, rebuilt when the
/// train or options differ), and the renderer's is the meshes uploaded and a texture per image
/// size. A test that reads the renderer's upload list (`CutawayTests/everyDrawnMeshIsClosed`)
/// builds its own.
@MainActor enum SharedScene {
    private static var built: (renderer: FrameRenderer, scene: MechanismScene)?

    static func get() throws -> (renderer: FrameRenderer, scene: MechanismScene) {
        if let built { return built }
        let renderer = try FrameRenderer()
        let made = (renderer: renderer, scene: try MechanismScene(renderer: renderer))
        built = made
        return made
    }
}
