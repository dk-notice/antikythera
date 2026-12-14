import Foundation
import Testing
@testable import AntikytheraApp
import Scene
import Renderer
import simd

/// Panning (shift- or right-dragging): the point under the pointer stays under it at any zoom
/// and from any side, the target stops at `OrbitCamera.panLimit`, and orbiting and zooming
/// afterwards keep the panned target.
@Suite struct OrbitCameraTests {
    /// Where `point` lands in a view `height` points tall, in points right and up from its middle.
    static func onScreen(_ point: SIMD3<Double>, _ orbit: OrbitCamera, height: Double) -> SIMD2<Double> {
        let camera = orbit.camera
        let position = SIMD3<Double>(camera.position), up = SIMD3<Double>(camera.up)
        let forward = simd_normalize(SIMD3<Double>(camera.target) - position)
        let right = simd_normalize(simd_cross(forward, up))
        let trueUp = simd_cross(right, forward)
        let offset = point - position
        let pointsPerUnit = height / 2 / (simd_dot(offset, forward) * tan(Double(camera.fieldOfView) / 2))
        return [simd_dot(offset, right) * pointsPerUnit, simd_dot(offset, trueUp) * pointsPerUnit]
    }

    @Test(arguments: [OrbitCamera(.front), OrbitCamera(.back),
                      OrbitCamera(yaw: 0.7, pitch: -0.4, distance: 60, target: [10, -20, 5]),
                      OrbitCamera(yaw: -2.5, pitch: 1.2, distance: 1100)])
    func pointUnderThePointerStaysUnderIt(start: OrbitCamera) {
        // The point in the middle of the picture before the pan moves exactly as far as the
        // pointer did: 40 points right and 25 up in a view 900 points tall.
        let panned = start.panned(right: 40, up: 25, viewHeight: 900)
        let moved = Self.onScreen(start.target, panned, height: 900)
        #expect(simd_distance(moved, [40, 25]) < 1e-3, "\(moved)")
        // Panning keeps the angles and the distance.
        #expect(panned.yaw == start.yaw && panned.pitch == start.pitch && panned.distance == start.distance)
    }

    @Test func panStopsAtTheLimit() {
        let far = OrbitCamera(.front).panned(right: -1e6, up: 3e5, viewHeight: 500)
        #expect(abs(simd_length(far.target) - OrbitCamera.panLimit) < 1e-9)
        // Straight back towards b1's center: the direction of the pan is kept.
        #expect(far.target.x > 0 && far.target.y < 0)
        // The same limit on a camera set directly (the `camera` command).
        let set = OrbitCamera(yaw: 0, pitch: 0, distance: 400, target: [0, 0, 1000]).limited
        #expect(set.target == [0, 0, OrbitCamera.panLimit])
    }

    @Test func orbitAndZoomKeepThePannedTarget() {
        let panned = OrbitCamera(.front).panned(right: 100, up: 0, viewHeight: 800)
        #expect(panned.target != .zero)
        #expect(panned.dragged(dx: 30, dy: -20).target == panned.target)
        #expect(panned.zoomed(by: 2).target == panned.target)
        // The camera turns round the target: its distance from the target is the camera's.
        let camera = panned.dragged(dx: 80, dy: 10).camera
        #expect(abs(Double(simd_distance(camera.position, camera.target)) - panned.distance) < 1e-3)
        #expect(simd_distance(SIMD3<Double>(camera.target), panned.target) < 1e-4)  // the renderer's Floats
    }

    /// A view preset looks at b1's center again.
    @Test func presetsAreCentered() {
        for view in OrbitCamera.View.allCases {
            #expect(OrbitCamera(view).target == .zero)
        }
    }
}
