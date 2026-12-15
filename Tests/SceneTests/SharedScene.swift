@testable import Scene

/// One scene for every Scene test that only reads it. Building a scene builds every mesh, about
/// 0.4 s each time on an M4 Max (2026-12-13), and these suites run one after another on the main
/// actor, so dozens of builds would add up.
///
/// Sharing is safe because the scene's only state is caches that give the same answer whoever
/// fills them (the gear and part labels and the lettering, built once; the train last asked for,
/// rebuilt when the train or options differ). A test that reads the whole mesh list
/// (`CutawayTests/everyDrawnMeshIsClosed`) builds its own scene, so it knows what was added.
/// AppTests keeps its own, with a renderer beside the scene.
@MainActor enum SharedScene {
    private static var built: MechanismScene?

    static func get() throws -> MechanismScene {
        if let built { return built }
        let made = try MechanismScene()
        built = made
        return made
    }
}
