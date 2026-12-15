import Foundation
import Scene
import Renderer
import simd

/// The viewer's position round the mechanism: turned about the vertical (yaw) and tilted
/// (pitch), at a distance from a target point, b1's center until panned. Dragging changes the
/// angles, shift- or right-dragging moves the target, scrolling or pinching the distance; `--view`
/// and the control channel's `view` pick a preset, which also takes the target back to the
/// center. Adapted from Lepine.
///
/// Angles in radians. At yaw 0 and pitch 0 the camera looks straight at the front (from +Z),
/// +Y up; yaw π looks at the back. Positive pitch moves the camera down.
struct OrbitCamera: Equatable {
    var yaw: Double
    var pitch: Double
    var distance: Double
    /// The point the camera looks at and turns round, in millimeters: b1's center (the origin)
    /// until panned.
    var target: SIMD3<Double> = .zero

    /// The named views: each looking at one face, or at the right side, where the crank comes out
    /// and turns face on (step 8c).
    enum View: String, CaseIterable {
        case front, back, side
    }

    init(yaw: Double, pitch: Double, distance: Double, target: SIMD3<Double> = .zero) {
        self.yaw = yaw
        self.pitch = pitch
        self.distance = distance
        self.target = target
    }

    init(_ view: View) {
        switch view {
        case .front: self.init(yaw: 0, pitch: Self.tilt, distance: Self.defaultDistance)
        case .back: self.init(yaw: .pi, pitch: Self.tilt, distance: Self.defaultDistance)
        case .side: self.init(yaw: .pi / 2, pitch: Self.tilt, distance: Self.defaultDistance)
        }
    }

    /// The named views look up at the face from a little below, so the parts' thickness and the
    /// studio's light across them show; little enough that the dials still read as if face on.
    /// Chosen by eye (step 1).
    static let tilt = 20 * Double.pi / 180

    /// Fits the back gearing, about 200 mm from the top of p1 to the bottom of h1, in the 30°
    /// field of view with a margin (step 4a; b1 alone fitted at 300).
    static let defaultDistance = 400.0
    /// Close enough to see single teeth; far enough to see the whole mechanism small.
    static let distanceRange = 40.0...1200.0
    /// Pitch stops at straight above and straight below, so dragging never flips the picture.
    static let pitchRange = -Double.pi / 2...Double.pi / 2
    /// How far panning may move the target from b1's center: the back plate's bottom corners are
    /// about 185 mm from it (its bottom edge 165 mm below, `BackLayout.plate`) and the crank's knob
    /// about 100 mm to the right, so any part can be brought to the middle of the picture, but
    /// the mechanism can't be lost off screen. Chosen: not published (pan step).
    static let panLimit = 200.0
    /// Vertical field of view, 30°.
    static let fieldOfView = 30 * Double.pi / 180

    /// How far a drag turns the camera. Chosen: not published (from Lepine).
    static let radiansPerPoint = 0.01

    /// After a drag: yaw follows horizontal movement, pitch vertical.
    func dragged(dx: Double, dy: Double) -> OrbitCamera {
        var camera = self
        camera.yaw += dx * Self.radiansPerPoint
        camera.pitch += dy * Self.radiansPerPoint
        return camera.limited
    }

    /// After a pan: the picture moves `right` and `up` points in a view `viewHeight` points tall,
    /// the target moving the other way across the screen. Scaled by the field's height at the
    /// target, so the point under the pointer stays under it at any zoom. From Lepine.
    func panned(right: Double, up: Double, viewHeight: Double) -> OrbitCamera {
        guard viewHeight > 0 else { return self }
        let millimetersPerPoint = 2 * distance * tan(Self.fieldOfView / 2) / viewHeight
        let move = orientation.act([1, 0, 0]) * right + orientation.act([0, 1, 0]) * up
        var camera = self
        camera.target -= move * millimetersPerPoint
        return camera.limited
    }

    /// Zoomed by a factor: above 1 moves closer.
    func zoomed(by factor: Double) -> OrbitCamera {
        var camera = self
        camera.distance /= factor
        return camera.limited
    }

    /// The same, with pitch and distance held in their ranges, yaw brought into −180° ... 180°
    /// and the target within `panLimit` of b1's center (moved straight back towards it).
    var limited: OrbitCamera {
        let length = simd_length(target)
        return OrbitCamera(yaw: remainder(yaw, 2 * .pi),
                           pitch: min(max(pitch, Self.pitchRange.lowerBound), Self.pitchRange.upperBound),
                           distance: min(max(distance, Self.distanceRange.lowerBound), Self.distanceRange.upperBound),
                           target: length > Self.panLimit ? target * (Self.panLimit / length) : target)
    }

    /// The renderer's camera. The offset from the target is +Z turned by pitch about X, then yaw
    /// about Y; "up" is +Y turned the same way, so it is never parallel to the view direction.
    var camera: Camera {
        let position = SIMD3<Float>(target + orientation.act([0, 0, distance]))
        let up = SIMD3<Float>(orientation.act([0, 1, 0]))
        return Camera(position: position, target: SIMD3<Float>(target), up: up, fieldOfView: Float(Self.fieldOfView),
                      near: 1, far: 5000)
    }

    /// Pitch about X, then yaw about Y: turns the camera's own axes (+X right, +Y up, +Z back
    /// towards the viewer) into the mechanism's.
    private var orientation: simd_quatd {
        simd_quatd(angle: yaw, axis: [0, 1, 0]) * simd_quatd(angle: pitch, axis: [1, 0, 0])
    }
}
