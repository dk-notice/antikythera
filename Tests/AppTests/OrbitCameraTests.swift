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

    /// The web viewer's camera (`Web/renderer/camera.js`, step 76a) copies the named views and
    /// the limits by hand: each must stay the Mac's.
    @Test func theWebCopiesTheViewsAndLimits() throws {
        let file = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().appending(path: "Web/renderer/camera.js")
        let js = try String(contentsOf: file, encoding: .utf8)
        func constant(_ name: String) throws -> String {
            let pattern = try Regex<(Substring, Substring)>("const \(name) = ([^;]+);")
            return String(try #require(js.firstMatch(of: pattern), "camera.js has no \(name)").1)
        }
        #expect(try constant("TILT") == "20 * Math.PI / 180" && OrbitCamera.tilt == 20 * Double.pi / 180)
        #expect(try constant("FIELD_OF_VIEW") == "30 * Math.PI / 180" && OrbitCamera.fieldOfView == 30 * Double.pi / 180)
        #expect(try Double(constant("DEFAULT_DISTANCE")) == OrbitCamera.defaultDistance)
        #expect(try constant("VIEWS") == "{ front: 0, back: Math.PI, side: Math.PI / 2 }")
        #expect(OrbitCamera(.back).yaw == .pi && OrbitCamera(.side).yaw == .pi / 2 && OrbitCamera(.front).yaw == 0)
        let range = OrbitCamera.distanceRange
        #expect(try constant("DISTANCE_RANGE") == "[\(Int(range.lowerBound)), \(Int(range.upperBound))]")
        #expect(try constant("PITCH_RANGE") == "[-Math.PI / 2, Math.PI / 2]" && OrbitCamera.pitchRange == -Double.pi / 2...Double.pi / 2)
        #expect(try Double(constant("PAN_LIMIT")) == OrbitCamera.panLimit)
        #expect(try Double(constant("RADIANS_PER_POINT")) == OrbitCamera.radiansPerPoint)
        // The opening view, the camera moves' time and Explode's turn (step 79b).
        let o = OrbitCamera.opening
        #expect(try constant("OPENING") == "{ yaw: \(o.yaw), pitch: \(o.pitch), distance: \(Int(o.distance)) }")
        #expect(try Double(constant("CAMERA_EASE_SECONDS")) == OrbitCamera.easeSeconds)
        #expect(try constant("FACE_TURN") == "35 * Math.PI / 180" && OrbitCamera.faceTurn == 35 * Double.pi / 180)
        #expect(try constant("STRAIGHT_ON") == "15 * Math.PI / 180" && OrbitCamera.straightOn == 15 * Double.pi / 180)
    }
}
