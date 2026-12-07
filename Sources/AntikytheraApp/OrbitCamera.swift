import Foundation
import Renderer
import simd

/// The viewer's position round the mechanism: turned about the vertical (yaw) and tilted
/// (pitch), at a distance from b1's center. Dragging changes the angles, scrolling or pinching the
/// distance; `--view` and the control channel's `view` pick a preset. Adapted from Lepine.
///
/// Angles in radians. At yaw 0 and pitch 0 the camera looks straight at the front (from +Z),
/// +Y up; yaw π looks at the back. Positive pitch moves the camera down.
struct OrbitCamera: Equatable {
    var yaw: Double
    var pitch: Double
    var distance: Double

    /// The named views: each looking at one face, or at the right side, where the crank comes out
    /// and turns face on (step 8c).
    enum View: String, CaseIterable {
        case front, back, side
    }

    init(yaw: Double, pitch: Double, distance: Double) {
        self.yaw = yaw
        self.pitch = pitch
        self.distance = distance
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

    /// After a drag: yaw follows horizontal movement, pitch vertical.
    func dragged(dx: Double, dy: Double) -> OrbitCamera {
        let radiansPerPoint = 0.01
        return OrbitCamera(yaw: yaw + dx * radiansPerPoint, pitch: pitch + dy * radiansPerPoint, distance: distance)
            .limited
    }

    /// Zoomed by a factor: above 1 moves closer.
    func zoomed(by factor: Double) -> OrbitCamera {
        OrbitCamera(yaw: yaw, pitch: pitch, distance: distance / factor).limited
    }

    /// The same, with pitch and distance held in their ranges and yaw brought into −180° ... 180°.
    var limited: OrbitCamera {
        OrbitCamera(yaw: remainder(yaw, 2 * .pi),
                    pitch: min(max(pitch, Self.pitchRange.lowerBound), Self.pitchRange.upperBound),
                    distance: min(max(distance, Self.distanceRange.lowerBound), Self.distanceRange.upperBound))
    }

    /// The renderer's camera. The offset from the target is +Z turned by pitch about X, then yaw
    /// about Y; "up" is +Y turned the same way, so it is never parallel to the view direction.
    var camera: Camera {
        let turn = simd_quatd(angle: yaw, axis: [0, 1, 0]) * simd_quatd(angle: pitch, axis: [1, 0, 0])
        let offset = SIMD3<Float>(turn.act([0, 0, distance]))
        let up = SIMD3<Float>(turn.act([0, 1, 0]))
        return Camera(position: offset, target: .zero, up: up, fieldOfView: 30 * .pi / 180, near: 1, far: 5000)
    }
}
