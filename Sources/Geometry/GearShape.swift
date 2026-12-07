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

    /// Unturned, tooth 0's tip points along +y (12 o'clock seen from the front); spokes and
    /// bearings are where `gear` puts them, sized as `spokes` says.
    public static func outline(for gear: GearSpec, spokes: SpokeLayout?) -> Outline {
        guard let spokes else { return Outline(outer: teeth(gear)) }
        return Outline(outer: teeth(gear), holes: windows(gear, spokes) + bearings(gear, spokes))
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
    static func windows(_ gear: GearSpec, _ spokes: SpokeLayout) -> [[SIMD2<Double>]] {
        let halfWidth = spokes.spokeWidth / 2
        let (hub, rim) = (spokes.hubRadius, spokes.rimInnerRadius)
        let atHub = asin(halfWidth / hub), atRim = asin(halfWidth / rim)
        return (0..<gear.spokes).map { k in
            let first = spokeAngle(k, of: gear)
            let next = first + 2 * Double.pi / Double(gear.spokes)
            // Counterclockwise round the opening: out along the first spoke, round the rim,
            // in along the next spoke, back round the hub; then reversed into a hole.
            let rimArc = arc(radius: rim, from: first + atRim, to: next - atRim)
            let hubArc = arc(radius: hub, from: next - atHub, to: first + atHub)
            return Array((rimArc + hubArc).reversed())
        }
    }

    /// The round holes in the spokes, each a clockwise circle (a hole).
    static func bearings(_ gear: GearSpec, _ spokes: SpokeLayout) -> [[SIMD2<Double>]] {
        gear.bearings.map { bearing in
            let center = point(bearing.radius, spokeAngle(bearing.spoke, of: gear))
            return Outline.circle(radius: spokes.bearingDiameter / 2, maxStep: 2 * Double.pi / 24)
                .reversed().map { center + $0 }
        }
    }

    /// Spoke k's direction as an angle counterclockwise from +x (the outline's own measure):
    /// `GearSpec.firstSpoke` and the spokes after it go clockwise from 12 o'clock, the opposite
    /// way round from +y.
    static func spokeAngle(_ k: Int, of gear: GearSpec) -> Double {
        Double.pi / 2 - gear.firstSpoke - 2 * Double.pi * Double(k) / Double(gear.spokes)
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

/// How a spoked gear's rim, spokes and hub are proportioned, and how big the holes in its spokes
/// are. Where the spokes point and where the holes are is published, so it is in Mechanism's
/// `GearSpec`; these sizes are not.
public struct SpokeLayout: Sendable, Equatable {
    public let rimInnerRadius: Double
    public let spokeWidth: Double
    public let hubRadius: Double
    public let bearingDiameter: Double

    public init(rimInnerRadius: Double, spokeWidth: Double, hubRadius: Double, bearingDiameter: Double) {
        self.rimInnerRadius = rimInnerRadius
        self.spokeWidth = spokeWidth
        self.hubRadius = hubRadius
        self.bearingDiameter = bearingDiameter
    }

    /// b1: chosen, not published (step 1). The spokes are wider than the widest feature measured
    /// on them, Spoke C's 14.2 mm raised flat, and the rim's inside is beyond that flat's outer end
    /// (46.2 + 6.0 mm) [F2021-SI Fig. S12]; step 3b checks them against the fragment images.
    public static let b1 = SpokeLayout(rimInnerRadius: 57.0, spokeWidth: 15.0, hubRadius: 9.0, bearingDiameter: 2.0)
}
