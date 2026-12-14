#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(WASILibc)
import WASILibc
#endif
import Mechanism

/// The case's parts as solids (`Case`, step 23a), each built where it stands in the scene, so it
/// is drawn with no offset: the box (four walls, the right one with the crank's hole), the
/// back plate's ledge, the Main Plate's battens, the rails behind the Parapegma Plates, and the
/// Dial Plate's catches with their bearings on the Parapegma Plates; and the covers (step 23b):
/// the Back Cover with its catches, and the Front Cover's plate and molding. The rivets are
/// shafts (`ShaftShape`).
public enum CaseShape {
    /// The box's four walls: top and bottom the whole width, with the slots the Back Cover's
    /// bolts run into, and the side walls between them. Touching closed solids.
    public static func box() -> Mesh { joined(boxWalls()) }

    /// The box's walls, each one board: top, bottom, left, right.
    static func boxWalls() -> [Mesh] {
        let o = Case.outside, i = Case.inside, depth = Case.depth
        return [slottedWall(side: 1), slottedWall(side: -1), slab(x: o.minX...i.minX, y: i.minY...i.maxY, z: depth), rightWall()]
    }

    // The boards of the wooden parts: each separate piece of wood as a box round it, in the
    // scene's frame like the solids. Each part is drawn as one mesh (the design manifest counts
    // pieces by name), so the finish is told where its boards are, and runs each board's grain
    // along its longest side on every face, round its edges too (`Finish.Board`). A wall is built
    // from several slabs (round its slots, round the crank's hole), but it is one board.

    /// The box's four walls.
    public static func boxBoards() -> [Box] { boxWalls().map(\.bounds) }

    /// The ledge's four strips: top and bottom the whole width, the sides between them. Drawn as
    /// one frame, so its strips are given as boxes.
    public static func ledgeBoards() -> [Box] {
        let i = Case.inside, w = Case.ledgeWidth, span = Case.ledgeSpan
        func box(_ x: ClosedRange<Double>, _ y: ClosedRange<Double>) -> Box {
            Box(min: SIMD3(Float(x.lowerBound), Float(y.lowerBound), Float(span.lowerBound)),
                max: SIMD3(Float(x.upperBound), Float(y.upperBound), Float(span.upperBound)))
        }
        return [box(i.minX...i.maxX, (i.maxY - w)...i.maxY), box(i.minX...i.maxX, i.minY...(i.minY + w)),
                box(i.minX...(i.minX + w), (i.minY + w)...(i.maxY - w)), box((i.maxX - w)...i.maxX, (i.minY + w)...(i.maxY - w))]
    }

    /// The two battens, each one board with the strip that rises beside the plate's edge.
    public static func battenBoards() -> [Box] { battenPieces().map(\.bounds) }

    /// The two rails.
    public static func railBoards() -> [Box] { railPieces().map(\.bounds) }

    /// Meshes drawn as one.
    static func joined(_ meshes: [Mesh]) -> Mesh {
        meshes.reduce(into: Mesh()) { $0.append($1) }
    }

    /// The ledge round the box's inside, in front of the back plate: a mesh of its own, so the
    /// exploded view can take it out of the walls with the back plate (step 44).
    public static func ledge() -> Mesh {
        let i = Case.inside
        let ledge = Outline(outer: Outline.rectangle(minX: i.minX, maxX: i.maxX, minY: i.minY, maxY: i.maxY),
                            holes: [Outline.rectangle(minX: i.minX + Case.ledgeWidth, maxX: i.maxX - Case.ledgeWidth,
                                                      minY: i.minY + Case.ledgeWidth, maxY: i.maxY - Case.ledgeWidth).reversed()])
        let span = Case.ledgeSpan
        return Extrusion.mesh(of: ledge, thickness: span.upperBound - span.lowerBound)
            .moved(by: SIMD3(0, 0, Float((span.lowerBound + span.upperBound) / 2)))
    }

    /// The right wall, with the round hole the crank's axle turns in: plain slabs round a small
    /// square block that holds the hole, so the hole's fan of thin triangles stays in the block
    /// (a ray along a long, thin triangle's edge counts badly in the label tests' inside check).
    /// The block's outline is drawn in the wall's own plane (across: back to front, reversed; up:
    /// y), pushed out to the wall's thickness, then turned a quarter turn about y so the push runs
    /// along x.
    static func rightWall() -> Mesh {
        let i = Case.inside, depth = Case.depth, hole = Case.crankHole, s = blockHalfSide
        let x = i.maxX...(i.maxX + Case.wallThickness)
        var wall = slab(x: x, y: (hole.y + s)...i.maxY, z: depth)
        wall.append(slab(x: x, y: i.minY...(hole.y - s), z: depth))
        wall.append(slab(x: x, y: (hole.y - s)...(hole.y + s), z: depth.lowerBound...(hole.z - s)))
        wall.append(slab(x: x, y: (hole.y - s)...(hole.y + s), z: (hole.z + s)...depth.upperBound))
        let square = Outline.rectangle(minX: -hole.z - s, maxX: -hole.z + s, minY: hole.y - s, maxY: hole.y + s)
        let crank = Outline.hole(radius: Case.crankHoleRadius, maxStep: GearShape.maxArcStep).map { SIMD2(-hole.z, hole.y) + $0 }
        var block = Extrusion.mesh(of: Outline(outer: square, holes: [crank]), thickness: Case.wallThickness)
        // A quarter turn about +y: (x, y, z) → (z, y, −x), so the outline's x is −z, as built.
        block.positions = block.positions.map { SIMD3($0.z, $0.y, -$0.x) }
        block.normals = block.normals.map { SIMD3($0.z, $0.y, -$0.x) }
        wall.append(block.moved(by: SIMD3(Float(i.maxX + Case.wallThickness / 2), 0, 0)))
        return wall
    }

    /// The top wall (`side` +1) or the bottom one (−1), the whole width, with a slot in its inside
    /// face for each of the Back Cover's bolts on that side: plain slabs round each slot.
    static func slottedWall(side: Double) -> Mesh {
        let o = Case.outside, face = Case.wallFace(side: side), depth = Case.depth
        func y(_ from: Double, _ to: Double) -> ClosedRange<Double> {
            // Distances out from this wall's inside face, turned into y.
            let a = face + side * from, b = face + side * to
            return min(a, b)...max(a, b)
        }
        let wall = y(0, Case.wallThickness), beyondSlot = y(Case.slotDepth, Case.wallThickness), slotDepth = y(0, Case.slotDepth)
        let half = Case.boltWidth / 2 + Case.slotClearance
        let slots = Case.backCoverCatches.filter { $0.side == side }.map { ($0.x - half)...($0.x + half) }.sorted { $0.lowerBound < $1.lowerBound }
        var mesh = Mesh()
        var x = o.minX
        for slot in slots {
            mesh.append(slab(x: x...slot.lowerBound, y: wall, z: depth))
            mesh.append(slab(x: slot, y: beyondSlot, z: depth))
            mesh.append(slab(x: slot, y: slotDepth, z: depth.lowerBound...Case.slotSpan.lowerBound))
            mesh.append(slab(x: slot, y: slotDepth, z: Case.slotSpan.upperBound...depth.upperBound))
            x = slot.upperBound
        }
        mesh.append(slab(x: x...o.maxX, y: wall, z: depth))
        return mesh
    }

    /// Half the side of the block round the crank's hole.
    static var blockHalfSide: Double { Case.crankHoleRadius + 1.5 }  // chosen (step 23a; follows the hole, step 46)

    /// The Main Plate's two battens, along its side edges on its back, each rising beside the
    /// plate's edge to its front face (`Case.battenEdgeX`).
    public static func battens() -> Mesh { joined(battenPieces()) }

    /// Each batten, right then left.
    static func battenPieces() -> [Mesh] {
        let x = Case.battenX, edge = Case.battenEdgeX, y = Case.battenY
        return [(x, edge), (-x.upperBound...(-x.lowerBound), -edge.upperBound...(-edge.lowerBound))].map { back, beside in
            var batten = slab(x: back, y: y, z: Case.battenSpan)
            batten.append(slab(x: beside, y: y, z: Case.battenEdgeSpan))
            return batten
        }
    }

    /// The rails across the box behind the Parapegma Plates' dial-side edges, above and below.
    public static func rails() -> Mesh { joined(railPieces()) }

    /// Each rail, upper then lower.
    static func railPieces() -> [Mesh] {
        let x = Case.inside.minX...Case.inside.maxX, y = Case.railY
        return [slab(x: x, y: y, z: Case.railSpan), slab(x: x, y: -y.upperBound...(-y.lowerBound), z: Case.railSpan)]
    }

    /// A Back Cover catch: the same, its button on the cover's back face and its bolt on the inside
    /// face, running past the cover's top or bottom edge into a slot in the wall. In two meshes
    /// (step 44): the bearing's cheeks, fixed to the cover, and the button with its bolt, which
    /// the exploded view slides back out of the slot.
    public static func backCoverCatch(_ c: Case.Catch) -> (bearing: Mesh, bolt: Mesh) {
        sliding(c, edge: Case.backCoverEdge(side: c.side), button: Case.backCoverButtonSpan, bolt: Case.backCoverBoltSpan)
    }

    /// A Dial Plate catch: the thumb button on the plate's front, the bolt on its back reaching
    /// past the edge, and the bearing's cheeks either side of the bolt. The button's shaft, inside
    /// the plate, isn't drawn.
    public static func dialPlateCatch(_ c: Case.Catch) -> Mesh {
        let (bearing, bolt) = sliding(c, edge: c.side * Case.dialEdge, button: Case.buttonSpan, bolt: Case.boltSpan)
        var mesh = bolt
        mesh.append(bearing)
        return mesh
    }

    /// A sliding catch on a plate's top edge (`c.side` +1) or bottom edge (−1), the edge at height
    /// `edge`: the bearing's cheeks, and the button and the bolt, at their depths.
    static func sliding(_ c: Case.Catch, edge: Double, button: ClosedRange<Double>, bolt: ClosedRange<Double>) -> (bearing: Mesh, bolt: Mesh) {
        func y(_ fromEdge: Double, _ toEdge: Double) -> ClosedRange<Double> {
            // Distances in from the edge (negative: past it), turned into y.
            let a = edge - c.side * fromEdge, b = edge - c.side * toEdge
            return min(a, b)...max(a, b)
        }
        var sliding = ShaftShape.mesh(radius: Case.buttonRadius, length: button.upperBound - button.lowerBound)
            .moved(by: SIMD3(Float(c.x), Float(edge - c.side * Case.buttonFromEdge), Float((button.lowerBound + button.upperBound) / 2)))
        let w = Case.boltWidth / 2
        sliding.append(slab(x: (c.x - w)...(c.x + w), y: y(Case.boltFromEdge, -Case.boltPast), z: bolt))
        var bearing = Mesh()
        for cheek in cheeks(c) {
            bearing.append(slab(x: cheek, y: y(Case.dialBearing.upperBound, Case.dialBearing.lowerBound), z: bolt))
        }
        return (bearing, sliding)
    }

    /// The Back Cover: a plain plate in the case's back.
    public static func backCover() -> Mesh {
        let r = Case.backCover
        return slab(x: r.minX...r.maxX, y: r.minY...r.maxY, z: Case.backCoverSpan)
    }

    /// The Front Cover's plate, square, centered on the dial.
    public static func frontCover() -> Mesh {
        let h = Case.frontCoverSide / 2
        return slab(x: -h...h, y: -h...h, z: Case.frontCoverSpan)
    }

    /// The Front Cover's molding (`Case`, "The Front Cover"): one section carried round the
    /// square, mitred at the corners. The section, in (half-width from the dial's center, depth):
    /// up the molded outside from the Dial Plate (the band, the hollow, the narrow flat, the
    /// round), in across the front to the bead round the opening, down the opening's edge, and
    /// back out under the lip and down the wall's inside.
    public static func frontCoverMolding() -> Mesh {
        // The hollow and the round are shaded as curves between their ends. The section's points:
        // 0 and 1 the band, 2...7 the hollow after its ledge at 1, 8...18 the round. The ends
        // stay crisp: the ledge is a right angle, and a flat face whose edge took part in a
        // curve's shading would look bent.
        squareSweep(moldingSection(), smoothAt: Set(2...6).union(9...17))
    }

    /// The molding's section, counterclockwise with the half-width to the right and the depth up.
    static func moldingSection() -> [SIMD2<Double>] {
        let o = Case.moldingOutside, h = Case.frontCoverSide / 2, back = Case.moldingWallSpan.lowerBound, lip = Case.lipSpan
        let hollow = Case.moldingHollow, round = Case.moldingRound, band = back + Case.moldingBand
        let stepped = o - hollow, roundMiddle = lip.upperBound - round
        var section: [SIMD2<Double>] = [SIMD2(o, back), SIMD2(o, band)]
        // The hollow: a quarter circle about a center outside the metal, level with its top.
        for i in 1...6 {
            let t = Double(i) / 6 * .pi / 2
            section.append(SIMD2(o - hollow * sin(t), band + hollow * (1 - cos(t))))
        }
        // The narrow flat, then the round: a half circle bulging back out to the outside.
        for i in 0...10 {
            let t = -Double.pi / 2 + Double(i) / 10 * .pi
            section.append(SIMD2(stepped + round * cos(t), roundMiddle + round * sin(t)))
        }
        // The front, in to the bead round the opening; the opening's edge; the lip's back; the
        // wall's inside, sloping out under the hollow.
        let inside = stepped - Case.moldingWall
        section += [SIMD2(h + Case.beadWidth, lip.upperBound), SIMD2(h + Case.beadWidth, lip.upperBound + Case.beadHeight),
                    SIMD2(h, lip.upperBound + Case.beadHeight), SIMD2(h, lip.lowerBound), SIMD2(inside, lip.lowerBound),
                    SIMD2(inside, band + hollow - Case.moldingWall), SIMD2(o - Case.moldingWall, back + Case.moldingSlopeFrom),
                    SIMD2(o - Case.moldingWall, back)]
        return section
    }

    /// A section carried round a square centered on the dial: each of its points, at half-width
    /// `x` and depth `y`, becomes the four corners (±x, ±x) at that depth, and each of its edges
    /// a flat face along each side. The section runs counterclockwise (half-width to the right,
    /// depth up), so the faces look away from the metal. Closed if the section is. At the points
    /// in `smoothAt` the two edges that meet are shaded as one curve.
    static func squareSweep(_ section: [SIMD2<Double>], smoothAt: Set<Int> = []) -> Mesh {
        let corners: [SIMD2<Double>] = [[1, 1], [-1, 1], [-1, -1], [1, -1]]
        var mesh = Mesh()
        let n = section.count
        // Each edge's outward normal in the section's plane: its direction turned clockwise.
        let outs = section.indices.map { k -> SIMD2<Double> in
            let p = section[k], q = section[(k + 1) % n]
            return normalize(SIMD2(q.y - p.y, -(q.x - p.x)))
        }
        for k in section.indices {
            let next = (k + 1) % n
            let p = section[k], q = section[next]
            let atP = smoothAt.contains(k) ? normalize(outs[(k + n - 1) % n] + outs[k]) : outs[k]
            let atQ = smoothAt.contains(next) ? normalize(outs[k] + outs[next]) : outs[k]
            for side in 0..<4 {
                let c0 = corners[side], c1 = corners[(side + 1) % 4]
                // The side between two corners faces the way their sum points.
                let facing = normalize(c0 + c1)
                func normal(_ out: SIMD2<Double>) -> SIMD3<Float> { SIMD3(Float(facing.x * out.x), Float(facing.y * out.x), Float(out.y)) }
                func point(_ c: SIMD2<Double>, _ s: SIMD2<Double>) -> SIMD3<Float> { SIMD3(Float(c.x * s.x), Float(c.y * s.x), Float(s.y)) }
                let a = point(c0, p), b = point(c0, q), c = point(c1, q), d = point(c1, p)
                // Wind each triangle so it faces along the edge's own normal.
                let flip = dot(cross(b - a, c - a), normal(outs[k])) < 0
                let v = [mesh.addVertex(a, normal: normal(atP)), mesh.addVertex(b, normal: normal(atQ)),
                         mesh.addVertex(c, normal: normal(atQ)), mesh.addVertex(d, normal: normal(atP))]
                if flip {
                    mesh.addTriangle(v[0], v[2], v[1]); mesh.addTriangle(v[0], v[3], v[2])
                } else {
                    mesh.addTriangle(v[0], v[1], v[2]); mesh.addTriangle(v[0], v[2], v[3])
                }
            }
        }
        return mesh
    }

    /// The bearing on a Parapegma Plate's back that a catch's bolt runs into: cheeks either side
    /// of the bolt and a bridge behind it, from `bearingPast` past the plate's edge (behind the
    /// Dial Plate) to `bearingOnPlate` over the plate.
    public static func catchBearing(_ c: Case.Catch) -> Mesh {
        let edge = Case.dialEdge
        let a = c.side * (edge - Case.bearingPast), b = c.side * (edge + Case.bearingOnPlate)
        let y = min(a, b)...max(a, b)
        var mesh = Mesh()
        for cheek in cheeks(c) { mesh.append(slab(x: cheek, y: y, z: Case.boltSpan)) }
        let outer = Case.boltWidth / 2 + Case.bearingCheek
        mesh.append(slab(x: (c.x - outer)...(c.x + outer), y: y, z: Case.bridgeSpan))
        return mesh
    }

    /// Across the face, the two cheeks either side of a catch's bolt.
    static func cheeks(_ c: Case.Catch) -> [ClosedRange<Double>] {
        let w = Case.boltWidth / 2
        return [(c.x - w - Case.bearingCheek)...(c.x - w), (c.x + w)...(c.x + w + Case.bearingCheek)]
    }

    /// A box between the given spans.
    static func slab(x: ClosedRange<Double>, y: ClosedRange<Double>, z: ClosedRange<Double>) -> Mesh {
        PlateShape.mesh(minX: x.lowerBound, maxX: x.upperBound, minY: y.lowerBound, maxY: y.upperBound,
                        thickness: z.upperBound - z.lowerBound)
            .moved(byZ: Float((z.lowerBound + z.upperBound) / 2))
    }
}
