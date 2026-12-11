import simd

/// A cut through the scene (step 19b): everything in the wedge between two planes that meet
/// along one line is left out, and where a part is cut, its inside shows as a flat, hatched cut
/// face. Defined once, as data, so any renderer draws the same cut (a ray tracer too, if one is added).
///
/// The wedge is the space on the `normals` side of both planes. Two equal normals make one plane,
/// removing half of everything (a half-section); normals 90° apart remove a quarter.
///
/// The cut faces need closed meshes: where a closed part is cut, a ray through the opening meets
/// the inside of its far wall, and that is drawn as the cut face.
public struct Cut: Equatable, Sendable {
    /// A point on the line where the two planes meet, in world millimeters.
    public var point: SIMD3<Float>
    /// The line's direction: it lies in both planes.
    public var axis: SIMD3<Float>
    /// Each plane's unit normal, pointing into the removed wedge.
    public var normals: (SIMD3<Float>, SIMD3<Float>)

    public init(point: SIMD3<Float>, axis: SIMD3<Float>, normals: (SIMD3<Float>, SIMD3<Float>)) {
        self.point = point
        self.axis = simd_normalize(axis)
        self.normals = (simd_normalize(normals.0), simd_normalize(normals.1))
    }

    /// Whether a point is left out: on the removed side of both planes.
    public func removes(_ p: SIMD3<Float>) -> Bool {
        simd_dot(p - point, normals.0) > 0 && simd_dot(p - point, normals.1) > 0
    }

    public static func == (a: Cut, b: Cut) -> Bool {
        a.point == b.point && a.axis == b.axis && a.normals.0 == b.normals.0 && a.normals.1 == b.normals.1
    }

    /// The fill and hatching of the cut faces, sRGB: a flat red-orange no bronze, gold or stone
    /// comes near, so a cut face is never taken for part of the mechanism; two fills, so neighboring
    /// parts differ, and dark lines.
    public static let fillsSRGB: (SIMD3<Float>, SIMD3<Float>) = (SIMD3(224, 96, 72) / 255, SIMD3(184, 64, 52) / 255)  // chosen (step 19b)
    public static let lineSRGB = SIMD3<Float>(80, 24, 20) / 255  // chosen (step 19b)
    /// Millimeters between hatching lines, on the cut plane.
    public static let hatchSpacing: Float = 0.8  // chosen (step 19b)

    /// The hatching's angle on the cut plane, from the axis, and which fill, for the `index`-th
    /// item drawn: each item differs from the one drawn before it, so parts that touch (nested
    /// tubes, a gear on its tube) can be told apart, as on an engineering drawing.
    public static func pattern(ofItem index: Int) -> (hatch: Float, fill: Float) {
        let golden: Float = 0.618034
        let turn = (Float(index) * golden).truncatingRemainder(dividingBy: 1)
        return (Float.pi * (0.15 + 0.7 * turn), Float(index % 2))
    }
}
