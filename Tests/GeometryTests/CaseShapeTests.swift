import simd
import Testing
@testable import Geometry
@testable import Mechanism

/// The case as drawn (`CaseShape`) against its numbers (`Case`). The plates are not centered top to
/// bottom on b1 (150 mm above it, 164.5 mm below), so a part mirrored from the top lands in the
/// wrong place at the bottom: these tests look at where the drawn meshes are, not at the numbers.
@Suite struct CaseShapeTests {
    /// The extent of a mesh's points: (min, max).
    static func bounds(_ mesh: Mesh) -> (min: SIMD3<Float>, max: SIMD3<Float>) {
        mesh.positions.reduce((SIMD3<Float>(repeating: .infinity), SIMD3<Float>(repeating: -.infinity))) {
            (simd_min($0.0, $1), simd_max($0.1, $1))
        }
    }

    /// The box fills exactly the case's outline and depth: each wall is at its own edge of the
    /// plates, the bottom one too.
    @Test func boxFillsTheCasesOutline() {
        let b = Self.bounds(CaseShape.box()), o = Case.outside, d = Case.depth
        let tolerance: Float = 0.001
        #expect(abs(b.min.x - Float(o.minX)) < tolerance && abs(b.max.x - Float(o.maxX)) < tolerance)
        #expect(abs(b.min.y - Float(o.minY)) < tolerance, "the bottom wall at the plates' bottom edge")
        #expect(abs(b.max.y - Float(o.maxY)) < tolerance, "the top wall at the plates' top edge")
        #expect(abs(b.min.z - Float(d.lowerBound)) < tolerance && abs(b.max.z - Float(d.upperBound)) < tolerance)
    }

    /// The bottom wall is drawn across the whole width at the bottom: a slab of wood covers the
    /// strip just below the plates' bottom edge, away from the slots.
    @Test func bottomWallIsBelowThePlates() {
        let box = CaseShape.box(), i = Case.inside
        let below = box.positions.filter { $0.y < Float(i.minY) - 0.001 }
        #expect(!below.isEmpty, "wood below the plates' bottom edge")
        // Inside the ledge's opening, where the plates and the gearing are, the box has no corner.
        let w = Float(Case.ledgeWidth) + 0.001
        let inside = box.positions.filter { $0.x > Float(i.minX) + w && $0.x < Float(i.maxX) - w
                                             && $0.y > Float(i.minY) + w && $0.y < Float(i.maxY) - w }
        #expect(inside.isEmpty, "no wall across the plates")
    }

    /// Each Back Cover catch's bolt runs past its own edge of the cover, top or bottom, into the
    /// slot in that wall: its end past the inside of the wall and short of the slot's bottom.
    @Test func eachBackCoverBoltEndsInItsWallsSlot() {
        let i = Case.inside
        for c in Case.backCoverCatches {
            let b = Self.bounds(CaseShape.backCoverCatch(c))
            if c.side > 0 {
                #expect(b.max.y > Float(i.maxY) && b.max.y < Float(i.maxY + Case.slotDepth), "top bolt at x \(c.x) in its slot")
            } else {
                #expect(b.min.y < Float(i.minY) && b.min.y > Float(i.minY - Case.slotDepth), "bottom bolt at x \(c.x) in its slot")
            }
        }
    }

    /// The Front Cover's moulding (step 40): one closed piece, from the Dial Plate to the bead
    /// 38.3 mm and a bead's height in front of it, its outside the Dial Plate's height. Its
    /// outside is moulded as [F2021-SI Fig. S5c] draws it: full width up the band, stepped in by
    /// the hollow at the narrow flat, back out to full width at the round's middle. Inside, up to
    /// where the wall slopes in under the hollow, nothing stands inside the wall's inner face,
    /// so what turns on the dial has the room it had.
    @Test func frontCoverMouldingIsClosedAndMoulded() {
        let moulding = CaseShape.frontCoverMoulding()
        #expect(moulding.edgeProblems().isEmpty)
        let o = Case.mouldingOutside, back = FrontLayout.plateFront
        let reach = moulding.positions.map { Double(max(abs($0.x), abs($0.y))) }
        let depth = moulding.positions.map { Double($0.z) }
        #expect(abs(reach.max()! - o) < 1e-4 && abs(reach.min()! - Case.frontCoverSide / 2) < 1e-4)
        #expect(abs(depth.min()! - back) < 1e-4 && abs(depth.max()! - (back + 38.3 + Case.beadHeight)) < 1e-4)
        // The section's outside at three depths: the widest point there.
        func outside(at z: Double) -> Double {
            let section = CaseShape.mouldingSection()
            var widest = 0.0
            for k in section.indices {
                let p = section[k], q = section[(k + 1) % section.count]
                guard (p.y - z) * (q.y - z) <= 0, p.y != q.y else { continue }
                widest = max(widest, p.x + (q.x - p.x) * (z - p.y) / (q.y - p.y))
            }
            return widest
        }
        let flat = back + Case.mouldingBand + Case.mouldingHollow + 0.5
        #expect(abs(outside(at: back + Case.mouldingBand / 2) - o) < 1e-9)
        #expect(abs(outside(at: flat) - (o - Case.mouldingHollow)) < 1e-9)
        #expect(abs(outside(at: back + Case.mouldingDepth - Case.mouldingRound) - o) < 1e-9)
        #expect(flat < back + Case.mouldingDepth - 2 * Case.mouldingRound, "a narrow flat between the hollow and the round")
        let slopeFrom = back + Case.mouldingBand - Case.mouldingWall - 0.2
        for (r, z) in zip(reach, depth) where z < slopeFrom - 1e-4 {
            #expect(r >= o - Case.mouldingWall - 1e-4)
        }
    }
}
