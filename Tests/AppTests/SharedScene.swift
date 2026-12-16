@testable import AntikytheraApp
@testable import Scene
import Renderer

/// One renderer and one scene for every App test that only reads them. Building a scene builds
/// every mesh, about 2 s each time (measured 2026-12-10; about 0.4 s since the lettering is built
/// when first drawn, 2026-12-13), and the App suites run one after another on the main actor, so
/// ~96 builds made a full run take ~4 minutes.
///
/// Sharing is safe because the scene's only state is caches that give the same answer whoever
/// fills them (the gear and part labels and the lettering, built once; the train and the guide card's spotlight last asked
/// for, each rebuilt when the train or card or the options differ), and the renderer's is its GPU copy of the scene's meshes and a
/// texture per image size. A test that reads the whole mesh list
/// (`CutawayTests/everyDrawnMeshIsClosed`) builds its own scene, so it knows what was added.
@MainActor enum SharedScene {
    private static var built: (renderer: FrameRenderer, scene: MechanismScene)?

    static func get() throws -> (renderer: FrameRenderer, scene: MechanismScene) {
        if let built { return built }
        let renderer = try FrameRenderer()
        let made = (renderer: renderer, scene: try MechanismScene())
        built = made
        return made
    }
}
