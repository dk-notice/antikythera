#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(WASILibc)
import WASILibc
#endif
import Mechanism

/// The parts that carry a spiral pointer on its shaft (`SpiralPointerFixing`, step 35): the
/// shaft's end, the head cap, the bracket and its pin, each a closed solid. All in one frame, so
/// they are placed alike: the pointer's axis is z, z = 0 is the back plate's back face, a height
/// h in `SpiralPointerFixing` is z = −h (+z points to the front), and the pointer lies along y.
public enum SpiralPointerFixingShape {
    typealias Fixing = SpiralPointerFixing
    static let arcStep = 2 * Double.pi / 48

    /// The shaft's end: a stub in the plate's hole (as thick as the shaft inside the machine), the
    /// round shaft from the plate to the cap, and the square tip up through the cap's narrow end
    /// and middle segment [ASCE2014 §2.1].
    public static func shaftEnd(onAxis axis: String) -> Mesh {
        let inPlate = BackLayout.plateThickness / 2
        var mesh = Extrusion.mesh(of: Outline(outer: Outline.circle(radius: BackLayout.shaftRadius(of: axis), maxStep: arcStep)),
                                  thickness: inPlate).moved(byZ: Float(inPlate / 2))
        mesh.append(slab(Outline(outer: Outline.circle(radius: Fixing.shaftRadius, maxStep: arcStep)), 0...Fixing.standOff))
        mesh.append(slab(Outline(outer: square(Fixing.squareTip)), Fixing.standOff...Fixing.middleSegment.height.upperBound))
        return mesh
    }

    /// The head cap: the narrow end and the middle segment, each with the square hole the shaft's
    /// tip fills, and the disc. The disc is three layers: solid under the pin; two halves either
    /// side of the pin's channel; and its outer face with the four cavities.
    public static func headCap() -> Mesh {
        let hole = Array(square(Fixing.squareTip).reversed())
        var mesh = slab(Outline(outer: Outline.circle(radius: Fixing.narrowEnd.radius, maxStep: arcStep), holes: [hole]),
                        Fixing.narrowEnd.height)
        mesh.append(slab(Outline(outer: Outline.circle(radius: Fixing.middleSegment.radius, maxStep: arcStep), holes: [hole]),
                         Fixing.middleSegment.height))
        let disc = discOutline()
        let channel = (Fixing.pin.lowerBound - Fixing.holePlay / 2)...(Fixing.pin.upperBound + Fixing.holePlay / 2)
        let halfChannel = (Fixing.pinSide + Fixing.holePlay) / 2
        mesh.append(slab(Outline(outer: disc), Fixing.disc.lowerBound...channel.lowerBound))
        mesh.append(slab(Outline(outer: clipped(disc, minX: halfChannel)), channel))
        mesh.append(slab(Outline(outer: clipped(disc.map { SIMD2(-$0.x, -$0.y) }, minX: halfChannel).map { SIMD2(-$0.x, -$0.y) }), channel))
        // `Extrusion` sinks pockets into its +z face; the cavities are in the face away from the
        // plate, −z here, so the layer is built facing +z and turned over about the y axis. The
        // disc is the same either way round.
        let top = channel.upperBound...Fixing.disc.upperBound
        let pockets = (0..<4).map { Extrusion.Pocket(loop: cavity(quadrant: $0), depth: Fixing.cavityDepth) }
        let layer = Extrusion.mesh(of: Outline(outer: disc), thickness: top.upperBound - top.lowerBound, pockets: pockets)
        mesh.append(turned(layer) { SIMD3(-$0.x, $0.y, -$0.z) }.moved(byZ: -Float((top.lowerBound + top.upperBound) / 2)))
        return mesh
    }

    /// The bracket: the base under the disc, with a round hole for the cap's middle segment, and
    /// the two sides, each with the pointer's hole above the pin's [ASCE2014 §2.1].
    public static func bracket() -> Mesh {
        let w = Fixing.halfWidth, l = Fixing.halfLength, play = Fixing.holePlay
        let baseHole = Outline.hole(radius: Fixing.middleSegment.radius + play / 2, maxStep: arcStep)
        var mesh = slab(Outline(outer: Outline.rectangle(minX: -w, maxX: w, minY: -l, maxY: l), holes: [baseHole]), Fixing.base)
        // A side, drawn in the plane across the pointer (x across, v up from the plate), then
        // stood up: its outline's v becomes −z and its thickness runs along y.
        let pointerHalf = (BackDialLayout.spiralPointer.width + play) / 2, pinHalf = (Fixing.pinSide + play) / 2
        let upper = Outline.rectangle(minX: -pointerHalf, maxX: pointerHalf,
                                      minY: Fixing.pointer.lowerBound - play / 2, maxY: Fixing.pointer.upperBound + play / 2)
        let lower = Outline.rectangle(minX: -pinHalf, maxX: pinHalf,
                                      minY: Fixing.pin.lowerBound - play / 2, maxY: Fixing.pin.upperBound + play / 2)
        let side = Extrusion.mesh(of: Outline(outer: Outline.rectangle(minX: -w, maxX: w, minY: Fixing.base.upperBound, maxY: Fixing.sideTop),
                                              holes: [Array(upper.reversed()), Array(lower.reversed())]),
                                  thickness: Fixing.sideThickness)
        let stood = turned(side) { SIMD3($0.x, $0.z, -$0.y) }
        let middle = Float(Fixing.discFlat + Fixing.sideThickness / 2)
        mesh.append(stood.moved(by: SIMD3(0, middle, 0)))
        mesh.append(stood.moved(by: SIMD3(0, -middle, 0)))
        return mesh
    }

    /// The square pin, lying along the pointer.
    public static func pin() -> Mesh {
        let half = Fixing.pinSide / 2
        return slab(Outline(outer: Outline.rectangle(minX: -half, maxX: half, minY: -Fixing.pinLength / 2, maxY: Fixing.pinLength / 2)),
                    Fixing.pin)
    }

    // MARK: Pieces

    /// An outline pushed out between two heights from the plate.
    static func slab(_ outline: Outline, _ height: ClosedRange<Double>) -> Mesh {
        Extrusion.mesh(of: outline, thickness: height.upperBound - height.lowerBound)
            .moved(byZ: -Float((height.lowerBound + height.upperBound) / 2))
    }

    static func square(_ side: Double) -> [SIMD2<Double>] {
        Outline.rectangle(minX: -side / 2, maxX: side / 2, minY: -side / 2, maxY: side / 2)
    }

    /// The disc seen along the axis: a circle cut to two flats facing along the pointer (±y),
    /// counterclockwise: the arc on the right, then the arc on the left.
    static func discOutline() -> [SIMD2<Double>] {
        let r = Fixing.discRadius, a = asin(Fixing.discFlat / r)
        let steps = Int((2 * a / arcStep).rounded(.up))
        return [0.0, Double.pi].flatMap { middle in
            (0...steps).map { i in
                let angle = middle - a + 2 * a * Double(i) / Double(steps)
                return SIMD2(r * cos(angle), r * sin(angle))
            }
        }
    }

    /// One of the disc's four cavities, as a pocket's loop (clockwise): a quarter ring between
    /// `cavityRadii`, kept `cavityRibHalfWidth` from the two axes beside it.
    static func cavity(quadrant: Int) -> [SIMD2<Double>] {
        let rib = Fixing.cavityRibHalfWidth, inner = Fixing.cavityRadii.lowerBound, outer = Fixing.cavityRadii.upperBound
        func arc(_ r: Double) -> [SIMD2<Double>] {
            let from = asin(rib / r), to = Double.pi / 2 - from
            let steps = Int(((to - from) / arcStep).rounded(.up))
            return (0...steps).map { i in
                let angle = from + (to - from) * Double(i) / Double(steps) + Double(quadrant) * .pi / 2
                return SIMD2(r * cos(angle), r * sin(angle))
            }
        }
        // Counterclockwise is out along the outer arc and back along the inner; a pocket runs the
        // other way.
        return Array((arc(outer) + arc(inner).reversed()).reversed())
    }

    /// The part of a convex loop with x ≥ `minX`, in the same order.
    static func clipped(_ loop: [SIMD2<Double>], minX: Double) -> [SIMD2<Double>] {
        var result: [SIMD2<Double>] = []
        for i in loop.indices {
            let a = loop[i], b = loop[(i + 1) % loop.count]
            if a.x >= minX { result.append(a) }
            if (a.x >= minX) != (b.x >= minX) {
                let t = (minX - a.x) / (b.x - a.x)
                result.append(SIMD2(minX, a.y + t * (b.y - a.y)))
            }
        }
        return result
    }

    /// A mesh with every position and normal put through a rotation.
    static func turned(_ mesh: Mesh, _ rotation: (SIMD3<Float>) -> SIMD3<Float>) -> Mesh {
        Mesh(positions: mesh.positions.map(rotation), normals: mesh.normals.map(rotation), indices: mesh.indices)
    }
}
