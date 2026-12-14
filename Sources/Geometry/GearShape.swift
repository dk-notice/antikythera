#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(WASILibc)
import WASILibc
#endif
import Mechanism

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

    /// A spoked gear's sunk flats (b1's on Spoke A) are cut into its front face as pockets. A
    /// gear can have a round `bore` at its center for what passes through it (in a spoked gear,
    /// through its hub).
    public static func mesh(for gear: GearSpec, spokes: SpokeLayout?, bore: Double? = nil) -> Mesh {
        let pockets = spokes == nil ? [] : gear.flats.filter { $0.height < 0 }.map {
            Extrusion.Pocket(loop: flatOutline($0, gear), depth: -$0.height)
        }
        return Extrusion.mesh(of: outline(for: gear, spokes: spokes, bore: bore), thickness: gear.thickness, pockets: pockets)
    }

    /// The face `mesh(for:spokes:bore:)` extrudes, which a label is fitted to (`GearLabelShape`).
    public static func outline(for gear: GearSpec, spokes: SpokeLayout?, bore: Double?) -> Outline {
        var shape = outline(for: gear, spokes: spokes)
        if let bore { shape.holes.append(Outline.hole(radius: bore, maxStep: maxArcStep)) }
        return shape
    }

    /// A spoke flat's rectangle on the gear unturned, clockwise (as a hole runs).
    public static func flatOutline(_ flat: GearSpec.SpokeFlat, _ gear: GearSpec) -> [SIMD2<Double>] {
        let angle = spokeAngle(flat.spoke, count: gear.spokes, firstSpoke: gear.firstSpoke)
        let along = SIMD2(cos(angle), sin(angle)), across = SIMD2(-sin(angle), cos(angle))
        let middle = flat.radius * along
        let (l, w) = (flat.length / 2, flat.width / 2)
        // Counterclockwise in (along, across), then reversed.
        let corners = [(-l, -w), (l, -w), (l, w), (-l, w)].map { middle + $0.0 * along + $0.1 * across }
        return corners.reversed()
    }

    /// A solid gear with a straight radial slot cut through it, along +y (tooth 0's direction,
    /// 12 o'clock unturned), from `slot.lowerBound` to `slot.upperBound` out from the axis and
    /// `width` wide: k2, whose slot takes the pin on k1 (step 4b), and the superior planets' slot
    /// gears (step 7e). A `bore` cuts a round hole at the center for a hub the gear turns on.
    public static func mesh(for gear: GearSpec, slot: ClosedRange<Double>, width: Double, bore: Double? = nil) -> Mesh {
        Extrusion.mesh(of: outline(for: gear, slot: slot, width: width, bore: bore), thickness: gear.thickness)
    }

    /// The face `mesh(for:slot:width:bore:)` extrudes.
    public static func outline(for gear: GearSpec, slot: ClosedRange<Double>, width: Double, bore: Double? = nil) -> Outline {
        let half = width / 2
        // Clockwise, as a hole runs.
        let hole: [SIMD2<Double>] = [SIMD2(-half, slot.lowerBound), SIMD2(-half, slot.upperBound),
                                     SIMD2(half, slot.upperBound), SIMD2(half, slot.lowerBound)]
        let center = bore.map { [Outline.hole(radius: $0, maxStep: maxArcStep)] } ?? []
        return Outline(outer: teeth(gear), holes: [hole] + center)
    }

    /// A solid gear whose radial slot, along +y, runs from `inner` out through the rim, taking
    /// tooth 0 with it: k2 as Wright found it, the slot "originally closed at the outer end" by
    /// "a small piece that once closed the end of the slot and included the missing tooth"
    /// [W2005b p.61] (step 46). The slot's walls meet the root circle either side of tooth 0, so
    /// `width` may be no more than a tooth's width at its root. `closingPiece` is that piece.
    public static func outline(for gear: GearSpec, openSlotFrom inner: Double, width: Double) -> Outline {
        let half = width / 2, mouth = slotMouth(gear, half: half)
        // Tooth 0's tip is the outline's first point: the notch takes its place, from the root
        // before it (at +x) down the slot, across its square end and up to the root after it.
        let notch = [SIMD2(half, mouth), SIMD2(half, inner), SIMD2(-half, inner), SIMD2(-half, mouth)]
        return Outline(outer: notch + teeth(gear).dropFirst())
    }

    /// The piece that closes an open slot's outer end, from `inner` out to tooth 0's tip, in the
    /// gear's own frame (`outline(for:openSlotFrom:width:)`).
    public static func closingPiece(for gear: GearSpec, from inner: Double, width: Double) -> Outline {
        let half = width / 2, mouth = slotMouth(gear, half: half), all = teeth(gear)
        // Its tooth is tooth 0 whole, root to root: the roots lie a hair outside the slot's
        // walls, on the gear's own edge, so gear and piece meet with nothing between.
        return Outline(outer: [SIMD2(half, inner), SIMD2(half, mouth), all[all.count - 1], all[0], all[1],
                               SIMD2(-half, mouth), SIMD2(-half, inner)])
    }

    /// Where an open slot's walls, `half` either side of +y, meet the root circle.
    static func slotMouth(_ gear: GearSpec, half: Double) -> Double {
        precondition(half <= gear.rootRadius * sin(Double.pi / Double(gear.teeth)),
                     "GearShape: an open slot wider than a tooth would cut its neighbors")
        return (gear.rootRadius * gear.rootRadius - half * half).squareRoot()
    }

    /// Unturned, tooth 0's tip points along +y (12 o'clock seen from the front); spokes and
    /// bearings are where `gear` puts them, sized as `spokes` says.
    public static func outline(for gear: GearSpec, spokes: SpokeLayout?) -> Outline {
        guard let spokes else { return Outline(outer: teeth(gear)) }
        return Outline(outer: teeth(gear), holes: windows(gear, spokes) + bearings(gear))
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
    /// spoke, half that spoke's width off the spoke's center line. At radius r that line is
    /// asin(halfWidth / r) round from the spoke's center line. Where two neighboring sides meet
    /// outside the hub (b1's four wide spokes round its 9 mm hub), the opening ends in that
    /// corner; otherwise in an arc of the hub.
    static func windows(_ gear: GearSpec, _ spokes: SpokeLayout) -> [[SIMD2<Double>]] {
        let count = spokes.count ?? gear.spokes
        // No spokes: a toothed ring, open inside its rim.
        guard count > 0 else {
            return [Outline.hole(radius: spokes.rimInnerRadius, maxStep: maxArcStep)]
        }
        precondition(spokes.spokeWidths.count == count, "\(gear.label): \(count) spokes but \(spokes.spokeWidths.count) widths")
        let (hub, rim) = (spokes.hubRadius, spokes.rimInnerRadius)
        return (0..<count).map { k in
            // Spoke k is anticlockwise of the opening (angles here run anticlockwise), so the
            // opening runs from spoke k + 1's side round to spoke k's.
            let next = (k + 1) % count
            let half = spokes.spokeWidths[k] / 2, nextHalf = spokes.spokeWidths[next] / 2
            let first = spokeAngle(k, count: count, firstSpoke: gear.firstSpoke)
            let following = first - 2 * Double.pi / Double(count)
            // Counterclockwise round the opening: out along the following spoke, round the rim,
            // in along spoke k, back round the hub; then reversed into a hole.
            let rimArc = arc(radius: rim, from: following + asin(nextHalf / rim), to: first - asin(half / rim))
            // Spoke k's side: p · (sin a, −cos a) = half, a = first; the following spoke's:
            // p · (−sin b, cos b) = nextHalf, b = following. Solved for the point on both.
            let (a1, b1, a2, b2) = (sin(first), -cos(first), -sin(following), cos(following))
            let det = a1 * b2 - a2 * b1
            let corner = SIMD2((half * b2 - nextHalf * b1) / det, (a1 * nextHalf - a2 * half) / det)
            let inner = length(corner) > hub
                ? [corner]
                : arc(radius: hub, from: first - asin(half / hub), to: following + asin(nextHalf / hub))
            return Array((rimArc + inner).reversed())
        }
    }

    /// The round holes in the spokes, each a clockwise circle (a hole).
    static func bearings(_ gear: GearSpec) -> [[SIMD2<Double>]] {
        gear.bearings.map { bearing in
            let center = point(bearing.radius, spokeAngle(bearing.spoke, count: gear.spokes, firstSpoke: gear.firstSpoke))
            return Outline.hole(radius: bearing.diameter / 2, maxStep: 2 * Double.pi / 24).map { center + $0 }
        }
    }

    /// What shows of a round ring set into a spoke and wider than it (b1's on Spoke C, step 36):
    /// the two slivers of the ring beyond the spoke's sides, the ring's center at the origin and
    /// the spoke along y, centered on z = 0. Each is a closed solid lying against the spoke's side.
    public static func ringEars(radius: Double, spokeWidth: Double, thickness: Double) -> Mesh {
        let half = spokeWidth / 2, reach = acos(half / radius)
        // The right-hand ear, counterclockwise: the arc from below the +x axis to above it; the
        // spoke's side closes it.
        let right = arc(radius: radius, from: -reach, to: reach)
        var mesh = Extrusion.mesh(of: Outline(outer: right), thickness: thickness)
        mesh.append(Extrusion.mesh(of: Outline(outer: right.map { SIMD2(-$0.x, -$0.y) }), thickness: thickness))
        return mesh
    }

    /// Spoke k's direction as an angle counterclockwise from +x (the outline's own measure):
    /// `GearSpec.firstSpoke` and the spokes after it go clockwise from 12 o'clock, the opposite
    /// way round from +y.
    static func spokeAngle(_ k: Int, count: Int, firstSpoke: Double) -> Double {
        Double.pi / 2 - firstSpoke - 2 * Double.pi * Double(k) / Double(count)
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

/// How a spoked gear's rim, spokes and hub are proportioned (b1), or where a toothed ring's rim
/// ends. Where the spokes point, and where the holes in them are and how wide, is published, so
/// it is in Mechanism's `GearSpec`.
public struct SpokeLayout: Sendable, Equatable {
    public let rimInnerRadius: Double
    /// Each spoke's width, in the gear's spoke order; empty for a toothed ring.
    public let spokeWidths: [Double]
    public let hubRadius: Double
    /// 0 for a toothed ring with no spokes or hub; nil for the gear's own count (`GearSpec.spokes`).
    public let count: Int?

    public init(rimInnerRadius: Double, spokeWidths: [Double] = [], hubRadius: Double, count: Int? = nil) {
        self.rimInnerRadius = rimInnerRadius
        self.spokeWidths = spokeWidths
        self.hubRadius = hubRadius
        self.count = count
    }

    /// The gears that are toothed rings, open inside their rim: nil for every other gear, a
    /// solid disc (with a hole for its tube, where it has one: `GearShape.mesh`'s `bore`). No
    /// gear but b1 has spokes: no paper gives any other gear spokes, and e3, the largest, is a
    /// whole disc on Fragment A's CT (step 34; until then gears with roots of 12 mm or more had
    /// four chosen spokes, to show the gearing behind them).
    public static func ring(for gear: GearSpec) -> SpokeLayout? {
        // e4 lies on e3's back face, one piece with it (step 33), a ring round e5, k1 and k2
        // (step 4b), its inner edge as measured (`GearSpec.back`).
        if gear.label == "e4", let inner = gear.rimInnerRadius {
            return SpokeLayout(rimInnerRadius: inner, hubRadius: 0, count: 0)
        }
        // The Circular Plate's fixed 56 has a hole through its center big enough for all the
        // nested output tubes [F2021-SI p.50]: a solid ring round the Date tube (step 7d).
        if gear.label == "fixed gear 56" {
            return SpokeLayout(rimInnerRadius: CircularPlateLayout.boreRadius, hubRadius: 0, count: 0)  // [F2021-SI p.50]; bore chosen (step 7d)
        }
        // A superior planet's output gear sits on its own tube, the tubes inside it passing
        // through: a solid ring round its tube (step 7e).
        for planet in FrontGearing.superiorPlanets where gear.label == FrontGearing.superiorTrain(planet).output {
            return SpokeLayout(rimInnerRadius: CircularPlateLayout.outputBore(planet), hubRadius: 0, count: 0)  // chosen (step 7e)
        }
        return nil
    }

    /// b1: the rim and spokes as measured (`GearSpec.b1`, [FJ2012 §2.6]); the hub chosen, not
    /// published (step 1).
    public static let b1 = SpokeLayout(rimInnerRadius: GearSpec.b1.rimInnerRadius!, spokeWidths: GearSpec.b1.spokeWidths,
                                       hubRadius: 9.0)  // hub chosen (step 1)
}
