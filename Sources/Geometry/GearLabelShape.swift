import Foundation
import simd
import Mechanism

/// A gear's label (step 20b, docs/features/labels.md): its text (`GearLabel`) stamped round the
/// rim like a modern maker's mark, a thin inlay on each face, read from that face's own side.
/// In the gear's frame (`GearShape`), so it turns with the gear.
///
/// The letters run clockwise round the rim just inside the teeth's roots, their tops outward.
/// Each face is fitted on its own: the longest of the gear's texts at the largest letter height
/// that stays on metal (inside the roots, clear of every hole in the face and of what passes
/// through the center), tried at 12, 6, 3 and 9 o'clock; failing
/// that a shorter text; failing every one, no label on that face.
public enum GearLabelShape {
    /// Routed Gothic Narrow (Darren Embry, SIL OFL 1.1; `ASSETS.md`), Leroy-style technical
    /// lettering: plain and clearly modern, unlike the Aegean of the Greek glyphs
    /// (`LetteringShape`); narrow, so more fits on a thin rim. Shipped with the app, as DIN
    /// Condensed, its font until step 69, comes with macOS and can't be shipped (owner,
    /// 2026-12-14); baked as "Antikythera Labels" (step 70), the name OFL 1.1 asks of a modified
    /// copy.
    static let font = BakedFont.antikytheraLabels
    /// The capitals' heights tried, largest first, millimeters: one size where the rim allows, as
    /// a set of stamps would be, smaller only on thin rims.
    public static let heights = [1.0, 0.8, 0.6]  // chosen: not published (step 20b)
    /// The clear metal kept round a label: from the teeth's roots, a hole's edge, the center.
    static let margin = 0.25  // millimeters; chosen (step 20b)
    /// The inlay: this thick, its top standing this far proud of the face, the rest sunk into
    /// the gear, so it never stands into a part pressed against the face.
    static let thickness = 0.05  // chosen (step 20b)
    static let proud = 0.01      // chosen (step 20b)
    /// A label sweeps at most this far round the gear, so it stays a line round the rim rather
    /// than a ring of letters round a tiny gear.
    static let maxSweep = Double.pi  // chosen (step 20b)
    /// Where a label's middle is tried, degrees clockwise from 12 o'clock as read: the first that
    /// fits is kept.
    static let directions = [0.0, 180, 90, 270]  // chosen (step 20b)
    /// A letter's straight edges are checked at points this far apart, so a long stroke can't
    /// cross a hole's corner between its two ends.
    static let checkStep = 0.05  // millimeters; chosen (step 20b), as `LetteringShape.maxCurveStep`

    /// One face's label as fitted: its text, the capitals' height, and its letters' outlines in
    /// the gear's frame.
    public struct Label: Sendable {
        public let text: String
        public let height: Double
        public let outlines: [Outline]
    }

    /// The label for one face of a gear whose metal reaches out to `radius` (its roots), with
    /// `holes` through it (`GearShape.outline`) and something `clearOf` this radius through its
    /// center; `seenFromBack` for the face towards −z, whose
    /// letters are mirrored so they read from behind. Nil if none of `texts` fits.
    /// A round plate is fitted the same way, at the plates' `heights` (`PartLabelShape`).
    public static func fit(_ texts: [String], within radius: Double, holes: [[SIMD2<Double>]], clearOf center: Double,
                           seenFromBack: Bool, heights: [Double] = heights) -> Label? {
        // Fitted as read: the back face's holes mirrored first, the letters mirrored back after.
        func asRead(_ p: SIMD2<Double>) -> SIMD2<Double> { seenFromBack ? SIMD2(-p.x, p.y) : p }
        let holes = holes.map { $0.map(asRead) }
        // Each hole's box, a margin wider: a point outside it is neither in the hole nor within the
        // margin of it, so only the holes whose box holds a point are checked exactly. The same
        // answer, quicker where many holes are given (a part's triangles, step 24).
        var boxes: [(min: SIMD2<Double>, max: SIMD2<Double>)] = []
        for hole in holes {
            var low = SIMD2<Double>(repeating: .infinity), high = SIMD2<Double>(repeating: -.infinity)
            for p in hole { low = simd_min(low, p); high = simd_max(high, p) }
            boxes.append((low - margin, high + margin))
        }
        func near(_ p: SIMD2<Double>) -> [[SIMD2<Double>]] {
            var found: [[SIMD2<Double>]] = []
            for (hole, box) in zip(holes, boxes) {
                guard p.x >= box.min.x, p.x <= box.max.x, p.y >= box.min.y, p.y <= box.max.y else { continue }
                found.append(hole)
            }
            return found
        }
        for text in texts {
            for height in heights {
                let loops = LetteringShape.letterLoops(text, height: height, font: font)
                // The letters' tops just inside the roots: by the highest point drawn, as round
                // letters and digits rise a little above the capitals' height.
                guard let top = loops.flatMap({ $0.map(\.y) }).max() else { continue }
                // A hair inside, so rounding can't put the top just past the limit it was placed at.
                let middle = radius - margin - top - 1e-9
                guard middle > 0 else { continue }
                let xs = loops.flatMap { $0.map(\.x) }
                guard let left = xs.min(), let right = xs.max(), (right - left) / middle <= maxSweep else { continue }
                for direction in directions {
                    let line = Lettering(text: text, around: PlanePoint(x: 0, y: 0), radius: middle,
                                         clockwiseFromTwelve: direction, height: height)
                    let placed = loops.map { $0.map { LetteringShape.place($0, on: line) } }
                    let points = placed.flatMap { along(Array($0.map { SIMD2($0.x, $0.y) })) }
                    guard points.allSatisfy({ fits($0, within: radius, holes: near($0), clearOf: center) }) else { continue }
                    // A hole small enough to lie inside a letter's stroke has no letter point in
                    // it: so no hole's corner may be inside a letter either (a round plate's
                    // keep-out boxes, step 20c).
                    let letters = placed.map { $0.map { SIMD2($0.x, $0.y) } }
                    let all = letters.flatMap { $0 }
                    let lo = all.reduce(SIMD2(repeating: Double.infinity)) { simd_min($0, $1) }
                    let hi = all.reduce(SIMD2(repeating: -Double.infinity)) { simd_max($0, $1) }
                    func inLetter(_ p: SIMD2<Double>) -> Bool {
                        guard p.x >= lo.x, p.x <= hi.x, p.y >= lo.y, p.y <= hi.y else { return false }
                        return letters.contains { LetteringShape.contains($0, p) }
                    }
                    guard !holes.contains(where: { $0.contains(where: inLetter) }) else { continue }
                    let inGear = placed.map { $0.map { p in asRead(SIMD2(p.x, p.y)) }.map { PlanePoint(x: $0.x, y: $0.y) } }
                    return Label(text: text, height: height, outlines: LetteringShape.outlines(from: inGear))
                }
            }
        }
        return nil
    }

    /// The labels' inlays on a gear's faces at ±`face` (its half thickness): the front face's
    /// label on +z, the back's on −z, each a slab of its letters mostly sunk into the gear.
    public static func mesh(_ labels: [(seenFromBack: Bool, label: Label)], face: Double) -> Mesh {
        mesh(labels, front: face, back: -face)
    }

    /// The same for a part whose faces are at `front` and `back` (step 20c): each label at its
    /// own face's depth.
    public static func mesh(_ labels: [(seenFromBack: Bool, label: Label)], front: Double, back: Double) -> Mesh {
        var mesh = Mesh()
        for (seenFromBack, label) in labels {
            let z = Float(seenFromBack ? back - proud + thickness / 2 : front + proud - thickness / 2)
            for outline in label.outlines {
                mesh.append(Extrusion.mesh(of: outline, thickness: thickness).moved(byZ: z))
            }
        }
        return mesh
    }

    /// Points round a closed loop, at most `checkStep` apart.
    static func along(_ loop: [SIMD2<Double>]) -> [SIMD2<Double>] {
        zip(loop, loop.dropFirst() + loop.prefix(1)).flatMap { a, b -> [SIMD2<Double>] in
            let d = b - a
            let steps = max(1, Int(((d * d).sum().squareRoot() / checkStep).rounded(.up)))
            return (0..<steps).map { a + d * (Double($0) / Double(steps)) }
        }
    }

    /// Whether a point of a letter is on metal with the margin round it.
    static func fits(_ p: SIMD2<Double>, within radius: Double, holes: [[SIMD2<Double>]], clearOf center: Double) -> Bool {
        let r = (p * p).sum().squareRoot()
        guard r <= radius - margin, r >= center + margin else { return false }
        for hole in holes {
            if LetteringShape.contains(hole, p) || distance(from: p, to: hole) < margin { return false }
        }
        return true
    }

    /// The shortest distance from `p` to a closed loop's edges.
    static func distance(from p: SIMD2<Double>, to loop: [SIMD2<Double>]) -> Double {
        var best = Double.infinity
        for (a, b) in zip(loop, loop.dropFirst() + [loop[0]]) {
            let ab = b - a, ap = p - a
            let length = (ab * ab).sum()
            let t = length > 0 ? min(1, max(0, (ap * ab).sum() / length)) : 0
            let d = ap - t * ab
            best = min(best, (d * d).sum().squareRoot())
        }
        return best
    }
}
