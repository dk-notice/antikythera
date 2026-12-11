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
        let count = spokes.count ?? gear.spokes
        // No spokes: a toothed ring, open inside its rim.
        guard count > 0 else {
            return [Outline.hole(radius: spokes.rimInnerRadius, maxStep: maxArcStep)]
        }
        let halfWidth = spokes.spokeWidth / 2
        let (hub, rim) = (spokes.hubRadius, spokes.rimInnerRadius)
        let atHub = asin(halfWidth / hub), atRim = asin(halfWidth / rim)
        return (0..<count).map { k in
            let first = spokeAngle(k, count: count, firstSpoke: gear.firstSpoke)
            let next = first + 2 * Double.pi / Double(count)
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
            let center = point(bearing.radius, spokeAngle(bearing.spoke, count: gear.spokes, firstSpoke: gear.firstSpoke))
            return Outline.hole(radius: spokes.bearingDiameter / 2, maxStep: 2 * Double.pi / 24).map { center + $0 }
        }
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

/// How a spoked gear's rim, spokes and hub are proportioned, and how big the holes in its spokes
/// are. Where the spokes point and where the holes are is published, so it is in Mechanism's
/// `GearSpec`; these sizes are not.
public struct SpokeLayout: Sendable, Equatable {
    public let rimInnerRadius: Double
    public let spokeWidth: Double
    public let hubRadius: Double
    public let bearingDiameter: Double
    /// How many spokes, where the count is chosen rather than published (`GearSpec.spokes`);
    /// 0 for a toothed ring with no spokes or hub.
    public let count: Int?

    public init(rimInnerRadius: Double, spokeWidth: Double, hubRadius: Double, bearingDiameter: Double,
                count: Int? = nil) {
        self.rimInnerRadius = rimInnerRadius
        self.spokeWidth = spokeWidth
        self.hubRadius = hubRadius
        self.bearingDiameter = bearingDiameter
        self.count = count
    }

    /// A back gear's spokes, all chosen: no paper counts the back gears' spokes. Gears whose root
    /// circle is 12 mm or more get four, so the gearing behind them shows; smaller ones are solid
    /// discs (nil), and so are k1 and k2. e4 shares its layer with e5 on the same axis, so it is a toothed ring with a
    /// 4 mm rim, held to e3 by four posts (step 8e), leaving room for k1 and k2 inside it (step 4b).
    public static func back(for gear: GearSpec) -> SpokeLayout? {
        if gear.label == "e4" {
            return SpokeLayout(rimInnerRadius: gear.rootRadius - 4, spokeWidth: 0, hubRadius: 0,
                               bearingDiameter: 0, count: 0)  // chosen (step 4a)
        }
        // The Circular Plate's fixed 56 has a hole through its center big enough for all the
        // nested output tubes [F2021-SI p.50]: a solid ring round the Date tube (step 7d).
        if gear.label == "fixed gear 56" {
            return SpokeLayout(rimInnerRadius: CircularPlateLayout.boreRadius, spokeWidth: 0, hubRadius: 0,
                               bearingDiameter: 0, count: 0)  // [F2021-SI p.50]; bore chosen (step 7d)
        }
        // A superior planet's output gear sits on its own tube, the tubes inside it passing
        // through: a solid ring round its tube (step 7e).
        for planet in FrontGearing.superiorPlanets where gear.label == FrontGearing.superiorTrain(planet).output {
            return SpokeLayout(rimInnerRadius: CircularPlateLayout.outputBore(planet), spokeWidth: 0, hubRadius: 0,
                               bearingDiameter: 0, count: 0)  // chosen (step 7e)
        }
        guard gear.rootRadius >= 12 else { return nil }  // chosen (step 4a)
        // k1 carries the pin and k2 the slot, both within 11 mm of their axes, where spokes'
        // openings would be: solid discs (step 4b).
        if gear.label == "k1" || gear.label == "k2" { return nil }  // chosen (step 4b)
        let r = gear.rootRadius
        // A gear on the central axis keeps 1.5 mm of hub round the hole for its tube (step 32).
        let bore = FrontGearLayout.centralBore(of: gear.label) ?? 0
        return SpokeLayout(rimInnerRadius: r - max(1.5, 0.1 * r), spokeWidth: max(1.5, 0.12 * r),
                           hubRadius: max(2.5, 0.15 * r, bore + 1.5), bearingDiameter: 0, count: 4)  // chosen (step 4a)
    }

    /// b1: the rim and spokes as measured (`GearSpec.b1`, [FJ2012 §2.6]); the hub and the holes
    /// chosen, not published (step 1).
    public static let b1 = SpokeLayout(rimInnerRadius: GearSpec.b1.rimInnerRadius!, spokeWidth: GearSpec.b1.spokeWidth!,
                                       hubRadius: 9.0, bearingDiameter: 2.0)  // hub and holes chosen (step 1)
}
