import Testing
import simd
@testable import AntikytheraApp
import Geometry
import Mechanism
import Scene
@testable import Renderer

/// The finishes in pictures (step 62, `Finish`, `Finishes.h`): they move with their parts and are
/// faint in a whole view. Drawn without occlusion and shadows, so only the finishes differ. Which
/// finish each part takes reads only the scene: SceneTests' `FinishTests`.
@MainActor @Suite struct FinishTests {
    static let size = (width: 640, height: 400)

    static func picture(_ view: OrbitCamera.View, finishes: Bool, moved offset: SIMD3<Float> = .zero) throws -> OffscreenImage {
        let (renderer, scene) = try SharedScene.get()
        var drawn = scene.scene(at: Epoch.moment, camera: OrbitCamera(view).camera)
        drawn.occlusion = false
        drawn.shadows = false
        drawn.finishes = finishes
        drawn.camera.position += offset
        drawn.camera.target += offset
        for i in drawn.items.indices { drawn.items[i].matrix.columns.3 += SIMD4(offset, 0) }
        return try renderer.renderOffscreen(drawn, width: size.width, height: size.height)
    }

    /// The marks are laid out in each part's own frame, so they turn and move with it: the whole
    /// scene moved, camera and all, draws the same picture, finishes and all. Laid out in the
    /// world instead, each part would slide under its marks as it turned.
    @Test func finishesMoveWithTheirParts() throws {
        func changed(finishes: Bool) throws -> (count: Int, of: Int) {
            let here = try Self.picture(.back, finishes: finishes)
            let moved = try Self.picture(.back, finishes: finishes, moved: [37, -21, 5])
            let changes = AmbientOcclusionTests.changes(from: here, to: moved)
            return (changes.filter { abs($0) > 2 }.count, changes.count)
        }
        // Moving the scene shifts its edges by a fraction of a pixel, finished or not: 220 of
        // 151,000 pixels with finishes, 189 without (measured, step 62). Marks laid out in the world
        // changed tens of thousands.
        let finished = try changed(finishes: true), plain = try changed(finishes: false)
        #expect(finished.count <= plain.count + finished.of / 1000, "\(finished.count) changed, \(plain.count) plain")
    }

    /// Faint, as agreed (owner, 2026-12-13: clear close up, barely there in a whole view): on
    /// both faces the finishes change many pixels a little and few by much. Off, the switch
    /// overrides every part's own finish: the same picture as every part given none.
    @Test func finishesAreFaintInAWholeView() throws {
        for view in [OrbitCamera.View.front, .back] {
            let plain = try Self.picture(view, finishes: false)
            let finished = try Self.picture(view, finishes: true)
            let changes = AmbientOcclusionTests.changes(from: plain, to: finished).map(abs)
            let changed = changes.filter { $0 > 2 }.count, strong = changes.filter { $0 > 20 }.count
            #expect(Double(changed) / Double(changes.count) > 0.2, "\(view): \(changed) of \(changes.count) changed")
            // Measured at 640 × 400 (step 62): 43% (front) and 58% (back) changed by over 2
            // levels, 0.5% and 1.7% by over 20; the limits are about half and twice that. Hammer
            // dents four times as deep changed 5.6% of the back by over 20.
            #expect(Double(strong) / Double(changes.count) < 0.035, "\(view): \(strong) of \(changes.count) changed by over 20")
        }
        let (renderer, scene) = try SharedScene.get()
        var drawn = scene.scene(at: Epoch.moment, camera: OrbitCamera(.back).camera)
        drawn.occlusion = false
        drawn.shadows = false
        for i in drawn.items.indices { drawn.items[i].finish = .plain }
        let allPlain = try renderer.renderOffscreen(drawn, width: Self.size.width, height: Self.size.height)
        #expect(allPlain.bgraBytes == (try Self.picture(.back, finishes: false)).bgraBytes)
    }
}
