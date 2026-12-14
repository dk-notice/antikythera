#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(WASILibc)
import WASILibc
#endif

/// The cutaway view (step 19b, docs/features/cutaway-view.md): a wedge cut out of the mechanism
/// along b1's axis, so the nested tubes on that axis can be seen from their gears to their rings.
/// A half-section removes everything on one side of a plane through the axis; a quarter-section
/// removes a 90° wedge.
///
/// `open`, from 0 to 1, says how much of the wedge is gone: the wedge widens from nothing to its
/// full 180° or 90° about its middle, so the cut can be seen opening. The cut itself is the
/// renderer's `Cut`, so the same data serves any renderer.
public struct Cutaway: Equatable, Sendable {
    public enum Kind: String, CaseIterable, Sendable {
        case half, quarter

        /// The wedge's full width, in degrees.
        public var degrees: Double { self == .half ? 180 : 90 }
    }

    public var kind: Kind
    /// The middle of the removed wedge: degrees clockwise from 12 o'clock seen from the front,
    /// as the front dial's angles run. 90 (3 o'clock, the crank's side) faces the side view.
    public var angle: Double
    /// How open: 0 nothing cut, 1 the whole wedge removed.
    public var open: Double

    public init(kind: Kind = .half, angle: Double = 90, open: Double = 0) {
        self.kind = kind
        self.angle = angle
        self.open = open
    }

    public static let closed = Cutaway()

    /// The angles there are, in degrees.
    public static let angles = 0.0...360.0
    /// The window eases to a new opening over this many seconds per whole amount (0 to 1).
    public static let secondsPerAmount = 1.0

    /// The renderer's cut, or nil when nothing is cut.
    public var cut: Cut? {
        guard open > 0 else { return nil }
        let half = kind.degrees * open / 2
        // Each plane's normal points into the wedge: at the wedge's middle direction turned by
        // half its width less 90°, one way for each plane. At 180° both are the middle direction.
        func direction(_ degrees: Double) -> SIMD3<Float> {
            let a = degrees * .pi / 180
            return SIMD3(Float(sin(a)), Float(cos(a)), 0)
        }
        return Cut(point: .zero, axis: [0, 0, 1],
                   normals: (direction(angle + half - 90), direction(angle - half + 90)))
    }

    /// A wedge's middle from text: degrees from 0 to 360.
    public static func angle(_ text: String) -> Double? {
        Double(text).flatMap { angles.contains($0) ? $0 : nil }
    }
}
