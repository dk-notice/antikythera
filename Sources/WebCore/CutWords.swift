import Scene

/// The cutaway as 32-bit words for JavaScript (step 78c): the renderer's `Cut` for a kind, an
/// angle and an amount open, worked out by Scene's `Cutaway` as the Mac's window works it out,
/// and the cut faces' colors and hatching (`Cut`), so the web copies none of them.
///
///      0  cut            1 if something is cut, 0 if not (amount 0): the rest is then the
///                        uncut frame's (the Mac's `FrameUniforms` defaults)
///      1  point          x y z, world millimeters, on the line where the planes meet
///      4  axis           x y z, that line's direction
///      7  normals        x y z twice, each pointing into the removed wedge
///     13  fills          r g b twice, sRGB 0 to 1 (`Cut.fillsSRGB`)
///     19  line           r g b, sRGB (`Cut.lineSRGB`)
///     22  hatch spacing  millimeters (`Cut.hatchSpacing`)
enum CutWords {
    static let count = 23

    /// The codes as JavaScript passes them: `kind` 0 half, 1 quarter (`Cutaway.Kind.allCases`),
    /// `angle` in degrees (`Cutaway.angles`), `open` from 0 to 1, each range-checked as the
    /// control channel's `cutaway` command checks them.
    static func cutaway(kind: Int32, angle: Double, open: Double) throws(Refusal) -> Cutaway {
        let kinds = Cutaway.Kind.allCases
        guard kind >= 0, Int(kind) < kinds.count else { throw Refusal("the cut's kind needs 0 (half) or 1 (quarter), not \(kind)") }
        guard Cutaway.angles.contains(angle) else { throw Refusal("the cut's angle needs 0 to 360 degrees, not \(angle)") }
        guard (0.0...1.0).contains(open) else { throw Refusal("the cut's amount open needs 0 to 1, not \(open)") }
        return Cutaway(kind: kinds[Int(kind)], angle: angle, open: open)
    }

    static func words(of cutaway: Cutaway) -> [UInt32] {
        let cut = cutaway.cut
        // The uncut frame's values, as `FrameUniforms` starts them.
        let point = cut?.point ?? .zero, axis = cut?.axis ?? SIMD3(0, 0, 1)
        let normals = cut?.normals ?? (SIMD3(1, 0, 0), SIMD3(1, 0, 0))
        let vectors = [point, axis, normals.0, normals.1, Cut.fillsSRGB.0, Cut.fillsSRGB.1, Cut.lineSRGB]
        return [cut == nil ? 0 : 1] + vectors.flatMap { [$0.x, $0.y, $0.z] }.map(\.bitPattern) + [Cut.hatchSpacing.bitPattern]
    }
}
