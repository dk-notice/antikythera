import Foundation
import Mechanism
import simd

/// A plate's or bracket's label (step 20c, docs/features/labels.md): its text (`PartLabel`) in a
/// straight line on a flat face, like a stamped maker's plate, in the same typeface and inlay as
/// the gears' labels (`GearLabelShape`), read from that face's own side.
///
/// A plate's face is not empty like a gear's: arbors, studs, pillars and the gears riveted to it
/// stand on it. So the fit is given the face as triangles and what stands on it as triangles too,
/// both in the part's own frame, and lays them on a grid of small square cells: a cell is free if
/// its middle is on the face and nothing standing on it touches the cell. A label fits where every
/// cell under its letters' box, with the margin round it, is free. Of the places that fit, the one
/// nearest the middle of the face is kept; the largest letters first, then a shorter text.
public enum PartLabelShape {
    /// A triangle in a part's xy plane, millimeters.
    public typealias Triangle = (SIMD2<Double>, SIMD2<Double>, SIMD2<Double>)

    /// The capitals' heights tried on a plate, largest first: up to 3 mm, so a plate's name can be
    /// read without zooming close (owner, 2026-12-08, step 20c proposal). Down to 0.5 mm since the
    /// labels' font became Routed Gothic Narrow, about a fifth wider than DIN Condensed: the
    /// Sub-Plate's front, its only labeled face, kept "· hyp." only at 0.5 (step 69).
    public static let plateHeights = [3.0, 2.0, 1.5] + GearLabelShape.heights + [0.5]  // chosen (step 20c); 0.5 (owner, 2026-12-14, step 69)
    /// A bracket or bar takes the gears' stamps.
    public static let bracketHeights = GearLabelShape.heights
    /// The finest and coarsest cells: fine enough on a bracket a few millimeters wide, coarse
    /// enough that the largest face, the Back Plate's, is about 1.5 million cells.
    static let finestCell = 0.05, coarsestCell = 0.2  // millimeters; chosen (step 20c)
    /// About how many cells across a face's grid has, between the finest and coarsest cells.
    static let cellsAcross = 500.0  // chosen (step 20c)
    /// How far apart the places tried for a label's middle are, at most: closer gains nothing seen.
    static let candidateSpacing = 0.2  // millimeters; chosen (step 20c)

    /// The triangles of a mesh's flat face at its top (+z, the front) or its bottom (−z, the back),
    /// in its own xy plane: every triangle lying in that plane.
    public static func face(of mesh: Mesh, back: Bool) -> [Triangle] {
        guard let level = back ? mesh.positions.map(\.z).min() : mesh.positions.map(\.z).max() else { return [] }
        return triangles(of: mesh) { corners in corners.allSatisfy { abs($0.z - level) < 1e-4 } }
    }

    /// Every triangle of a mesh, flattened onto its xy plane, that `keep` keeps.
    public static func triangles(of mesh: Mesh, where keep: ([SIMD3<Float>]) -> Bool = { _ in true }) -> [Triangle] {
        stride(from: 0, to: mesh.indices.count, by: 3).compactMap { t in
            let corners = (0..<3).map { mesh.positions[Int(mesh.indices[t + $0])] }
            guard keep(corners) else { return nil }
            let flat = corners.map { SIMD2(Double($0.x), Double($0.y)) }
            return (flat[0], flat[1], flat[2])
        }
    }

    /// The label for one face: the first of `texts`, at the largest of `heights`, whose letters'
    /// box sits on `face` with the margin round it (`GearLabelShape.margin`) and clear of every
    /// triangle of `keepOut`; along the face's longer side first, then across. `seenFromBack` for
    /// the face towards −z, whose letters are mirrored so they read from behind. Nil if none fits.
    public static func fit(_ texts: [String], heights: [Double], face: [Triangle], keepOut: [Triangle],
                           seenFromBack: Bool) -> GearLabelShape.Label? {
        // Fitted as read: the back face mirrored first, the letters mirrored back after.
        func asRead(_ p: SIMD2<Double>) -> SIMD2<Double> { seenFromBack ? SIMD2(-p.x, p.y) : p }
        func asRead(_ t: Triangle) -> Triangle { (asRead(t.0), asRead(t.1), asRead(t.2)) }
        guard !face.isEmpty, let grid = Grid(face: face.map(asRead), keepOut: keepOut.map(asRead)) else { return nil }
        let orientations = grid.width >= grid.height ? [0.0, 90] : [90.0, 0]
        let margin = GearLabelShape.margin
        for text in texts {
            for height in heights {
                for degrees in orientations {
                    // The letters turned counterclockwise as read, so a label across a face reads
                    // from bottom to top.
                    let loops = LetteringShape.letterLoops(text, height: height, font: GearLabelShape.font)
                        .map { $0.map { degrees == 0 ? $0 : SIMD2(-$0.y, $0.x) } }
                    let points = loops.flatMap { $0 }
                    guard let minX = points.map(\.x).min(), let maxX = points.map(\.x).max(),
                          let minY = points.map(\.y).min(), let maxY = points.map(\.y).max(),
                          let center = grid.nearestFree(box: (SIMD2(minX - margin, minY - margin), SIMD2(maxX + margin, maxY + margin)))
                    else { continue }
                    let placed = loops.map { $0.map { p in asRead(p + center) }.map { PlanePoint(x: $0.x, y: $0.y) } }
                    return GearLabelShape.Label(text: text, height: height, outlines: LetteringShape.outlines(from: placed))
                }
            }
        }
        return nil
    }

    /// The face laid on square cells: which are free, counted so that any box of cells can be
    /// checked at once (a summed-area table of the cells that aren't).
    struct Grid {
        let origin: SIMD2<Double>, cell: Double
        let columns: Int, rows: Int
        /// Cells not free in the box below and left of each corner: (columns + 1) × (rows + 1).
        let blocked: [Int32]
        /// The middle of the face, by area: labels go as near it as they fit.
        let middle: SIMD2<Double>
        var width: Double { Double(columns) * cell }
        var height: Double { Double(rows) * cell }

        init?(face: [Triangle], keepOut: [Triangle]) {
            let corners = face.flatMap { [$0.0, $0.1, $0.2] }
            guard let first = corners.first else { return nil }
            let low = corners.reduce(first, simd_min), high = corners.reduce(first, simd_max)
            let size = high - low
            cell = min(PartLabelShape.coarsestCell, max(PartLabelShape.finestCell, (size.x * size.y).squareRoot() / PartLabelShape.cellsAcross))
            origin = low
            columns = Int((size.x / cell).rounded(.up)) + 1
            rows = Int((size.y / cell).rounded(.up)) + 1
            var free = [Bool](repeating: false, count: columns * rows)
            var area = 0.0, moment = SIMD2<Double>(0, 0)
            for t in face {
                let a = abs(Triangulation.cross(t.1 - t.0, t.2 - t.0)) / 2
                area += a
                moment += a * (t.0 + t.1 + t.2) / 3
            }
            middle = area > 0 ? moment / area : (low + high) / 2
            let (origin, cell, columns, rows) = (origin, cell, columns, rows)
            // Every cell whose middle is inside the triangle, plus, for what stands on the face,
            // every cell a corner falls in, so a sliver narrower than a cell still blocks.
            func cover(_ t: Triangle, corners: Bool, _ mark: (Int) -> Void) {
                let lo = (simd_min(simd_min(t.0, t.1), t.2) - origin) / cell
                let hi = (simd_max(simd_max(t.0, t.1), t.2) - origin) / cell
                let i0 = max(0, Int(lo.x.rounded(.down))), i1 = min(columns - 1, Int(hi.x.rounded(.down)))
                let j0 = max(0, Int(lo.y.rounded(.down))), j1 = min(rows - 1, Int(hi.y.rounded(.down)))
                guard i0 <= i1, j0 <= j1 else { return }
                for j in j0...j1 {
                    for i in i0...i1 where Self.contains(t, origin + SIMD2(Double(i) + 0.5, Double(j) + 0.5) * cell) {
                        mark(j * columns + i)
                    }
                }
                if corners {
                    for p in [t.0, t.1, t.2] {
                        let c = (p - origin) / cell
                        let i = Int(c.x.rounded(.down)), j = Int(c.y.rounded(.down))
                        if (0..<columns).contains(i), (0..<rows).contains(j) { mark(j * columns + i) }
                    }
                }
            }
            for t in face { cover(t, corners: false) { free[$0] = true } }
            for t in keepOut { cover(t, corners: true) { free[$0] = false } }
            var sums = [Int32](repeating: 0, count: (columns + 1) * (rows + 1))
            for j in 0..<rows {
                var row: Int32 = 0
                for i in 0..<columns {
                    if !free[j * columns + i] { row += 1 }
                    sums[(j + 1) * (columns + 1) + i + 1] = sums[j * (columns + 1) + i + 1] + row
                }
            }
            blocked = sums
        }

        /// The point nearest the face's middle, on the cells' middles, where a box spanning
        /// `box` about it lies on free cells only; nil if there is none.
        func nearestFree(box: (low: SIMD2<Double>, high: SIMD2<Double>)) -> SIMD2<Double>? {
            // The cells a box about cell (i, j)'s middle covers run from i + lo to i + hi.
            let lo = ((box.low / cell) + 0.5).rounded(.down), hi = ((box.high / cell) + 0.5).rounded(.down)
            let (li, lj, hi_, hj) = (Int(lo.x), Int(lo.y), Int(hi.x), Int(hi.y))
            // Every box inside the grid: i + li ≥ 0 and i + hi < columns, and the same for rows.
            let i0 = max(0, -li), i1 = columns - hi_, j0 = max(0, -lj), j1 = rows - hj
            guard i0 < i1, j0 < j1 else { return nil }
            let iRange = i0..<i1, jRange = j0..<j1
            var best: (distance: Double, point: SIMD2<Double>)?
            // Rows outward from the middle's, stopping once a row is farther than the best so far
            // (a row `step` away is at least `step - 1` cells from the middle).
            // Places tried every `spacing` cells (`candidateSpacing`) on fine grids. The row below
            // before the row above, so a tie between them goes the same way on every run.
            let spacing = max(1, Int((PartLabelShape.candidateSpacing / cell).rounded(.down)))
            let middleRow = Int(((middle.y - origin.y) / cell).rounded(.down))
            let reach = max(middleRow - jRange.lowerBound, jRange.upperBound - 1 - middleRow)
            for step in stride(from: 0, through: max(0, reach), by: spacing) {
                let dy = Double(max(0, step - 1)) * cell
                if let best, dy * dy >= best.distance { break }
                for j in (step == 0 ? [middleRow] : [middleRow - step, middleRow + step]) where jRange.contains(j) {
                    for i in stride(from: iRange.lowerBound, to: iRange.upperBound, by: spacing)
                    where count(i + li, j + lj, i + hi_ + 1, j + hj + 1) == 0 {
                        let p = origin + SIMD2(Double(i) + 0.5, Double(j) + 0.5) * cell
                        let d = simd_length_squared(p - middle)
                        if best == nil || d < best!.distance { best = (d, p) }
                    }
                }
            }
            return best?.point
        }

        /// The cells not free in columns i0..<i1, rows j0..<j1.
        private func count(_ i0: Int, _ j0: Int, _ i1: Int, _ j1: Int) -> Int32 {
            let w = columns + 1
            return blocked[j1 * w + i1] - blocked[j0 * w + i1] - blocked[j1 * w + i0] + blocked[j0 * w + i0]
        }

        /// Inside or on the edge, either way round.
        static func contains(_ t: Triangle, _ p: SIMD2<Double>) -> Bool {
            let d0 = Triangulation.cross(t.1 - t.0, p - t.0), d1 = Triangulation.cross(t.2 - t.1, p - t.1)
            let d2 = Triangulation.cross(t.0 - t.2, p - t.2)
            let e = 1e-12
            return (d0 >= -e && d1 >= -e && d2 >= -e) || (d0 <= e && d1 <= e && d2 <= e)
        }
    }
}
