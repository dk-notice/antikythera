import Foundation
import Mechanism
import simd

/// The shape of a gear: a ring of even triangular teeth round a rim, spokes to a hub, and the solid
/// mesh made from it. In the gear's own frame: centered on the origin, lying in x, y with +z
/// towards the front face, unturned (its angle is applied when it is drawn).
///
/// Teeth are even triangles from the root circle to the tip circle, as the 2021 model takes
/// them: the originals were "roughly equilateral" but unevenly divided, and nobody has published
/// the dividing tooth by tooth (`state.md`, "Mechanics settled before building").
public enum GearShape {
    /// The longest step along a circular edge (a rim's inside, a hub).
    static let maxArcStep = 2.0 * Double.pi / 180

    public static func mesh(for gear: GearSpec, spokes: SpokeLayout?) -> Mesh {
        Extrusion.mesh(of: outline(for: gear, spokes: spokes), thickness: gear.thickness)
    }

    /// Unturned, tooth 0's tip points along +y (12 o'clock seen from the front) and, with spokes,
    /// the first spoke too.
    public static func outline(for gear: GearSpec, spokes: SpokeLayout?) -> Outline {
        Outline(outer: teeth(gear), holes: spokes.map { windows(between: $0, count: gear.spokes) } ?? [])
    }

    /// Counterclockwise: for each tooth, its tip, then the root halfway to the next tooth.
    static func teeth(_ gear: GearSpec) -> [SIMD2<Double>] {
        let pitch = 2 * Double.pi / Double(gear.teeth)
        return (0..<gear.teeth).flatMap { i -> [SIMD2<Double>] in
            let tip = Double.pi / 2 + Double(i) * pitch
            return [point(gear.tipRadius, tip), point(gear.rootRadius, tip + pitch / 2)]
        }
    }

    /// The openings between the spokes, each a clockwise loop (a hole). A spoke is a straight bar
    /// of even width along a radius, so each side of an opening is a straight line parallel to its
    /// spoke, half the spoke's width off the spoke's center line. At radius r that line is
    /// asin(halfWidth / r) round from the spoke's center line.
    static func windows(between spokes: SpokeLayout, count: Int) -> [[SIMD2<Double>]] {
        let halfWidth = spokes.spokeWidth / 2
        let (hub, rim) = (spokes.hubRadius, spokes.rimInnerRadius)
        let atHub = asin(halfWidth / hub), atRim = asin(halfWidth / rim)
        return (0..<count).map { k in
            let first = Double.pi / 2 + 2 * Double.pi * Double(k) / Double(count)
            let next = first + 2 * Double.pi / Double(count)
            // Counterclockwise round the opening: out along the first spoke, round the rim,
            // in along the next spoke, back round the hub; then reversed into a hole.
            let rimArc = arc(radius: rim, from: first + atRim, to: next - atRim)
            let hubArc = arc(radius: hub, from: next - atHub, to: first + atHub)
            return Array((rimArc + hubArc).reversed())
        }
    }

    /// Points along a circular arc from angle `from` to `to` (either way round), both ends included.
    static func arc(radius: Double, from: Double, to: Double) -> [SIMD2<Double>] {
        let steps = max(1, Int((abs(to - from) / maxArcStep).rounded(.up)))
        return (0...steps).map { point(radius, from + (to - from) * Double($0) / Double(steps)) }
    }

    static func point(_ radius: Double, _ angle: Double) -> SIMD2<Double> {
        SIMD2(radius * cos(angle), radius * sin(angle))
    }
}

/// How a spoked gear's rim, spokes and hub are proportioned. Not published as numbers: chosen
/// to look like the photographs and to carry the features measured on b1's spokes.
public struct SpokeLayout: Sendable, Equatable {
    public let rimInnerRadius: Double
    public let spokeWidth: Double
    public let hubRadius: Double

    public init(rimInnerRadius: Double, spokeWidth: Double, hubRadius: Double) {
        self.rimInnerRadius = rimInnerRadius
        self.spokeWidth = spokeWidth
        self.hubRadius = hubRadius
    }

    /// b1: chosen, not published (step 1). The spokes are wider than Spoke A's 10.5 mm flat and
    /// the rim's inside is beyond Spoke C's raised flat at 46.2 mm [F2021-SI Fig. S12], so every
    /// measured spoke feature has a spoke under it; step 3 checks these against the fragment
    /// images.
    public static let b1 = SpokeLayout(rimInnerRadius: 57.0, spokeWidth: 12.0, hubRadius: 9.0)
}
