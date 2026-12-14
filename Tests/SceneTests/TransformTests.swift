import Testing
import Scene
#if canImport(simd)
import simd
#endif

/// Scene's `Transform` (step 72) places every part. Its turns and products copy Apple's `simd`
/// formulas, so moving the placing out of the App moved no part by a bit; on the Mac these tests
/// hold it to that. The inverse is checked by what it is for, not against Apple's.
@Suite struct TransformTests {
    /// Angles a part is turned by: whole and odd degrees, the quarter turns, and odd radians
    /// a running date gives, both ways round.
    static let angles: [Float] = (-720...720).map { Float($0) * .pi / 360 }
        + [0.1, 1e-3, 1e-6, 2.5, 3.1, 1000.123, -0.7071, 17.3].flatMap { [$0, -$0] }
    /// The axes the scene turns about: the arbors' z, the crosswise x and y.
    static let axes: [SIMD3<Float>] = [[0, 0, 1], [1, 0, 0], [0, 1, 0]]

    #if canImport(simd)
    static func same(_ t: Transform, _ m: simd_float4x4) -> Bool {
        let a = [t.columns.0, t.columns.1, t.columns.2, t.columns.3]
        let b = [m.columns.0, m.columns.1, m.columns.2, m.columns.3]
        return zip(a, b).allSatisfy { x, y in (0..<4).allSatisfy { x[$0].bitPattern == y[$0].bitPattern } }
    }

    static func matrix(_ t: Transform) -> simd_float4x4 { simd_float4x4(columns: t.columns) }

    @Test func turnsAreApplesToTheLastBit() {
        for axis in Self.axes {
            for angle in Self.angles {
                #expect(Self.same(Transform(turn: angle, about: axis), simd_float4x4(simd_quatf(angle: angle, axis: axis))),
                        "turn \(angle) about \(axis)")
            }
        }
    }

    /// Products of turns and shifts as the scene chains them (a crank's axle facing b1, then its
    /// spin, then shifted), and a point carried by one.
    @Test func productsAreApplesToTheLastBit() {
        var shifted = Transform(turn: 0.3, about: [0, 0, 1])
        shifted.translation = [12.5, -3.25, 7.75]
        var stretched = Transform.identity
        stretched.columns.2 *= 1.37
        stretched.columns.3.z = -4.1
        for angle in Self.angles {
            for axis in Self.axes {
                let turn = Transform(turn: angle, about: axis)
                let chain = stretched * shifted * turn
                let apple = Self.matrix(stretched) * Self.matrix(shifted) * simd_float4x4(simd_quatf(angle: angle, axis: axis))
                #expect(Self.same(chain, apple), "product at \(angle) about \(axis)")
                let p = SIMD4<Float>(3.3, -7.1, 0.9, 1)
                #expect((chain * p).x.bitPattern == (apple * p).x.bitPattern
                        && (chain * p).y.bitPattern == (apple * p).y.bitPattern
                        && (chain * p).z.bitPattern == (apple * p).z.bitPattern, "point at \(angle)")
            }
        }
    }
    #endif

    /// The inverse undoes a part's place, stretch included, to within a Float's rounding.
    @Test func theInverseUndoesAPlace() {
        for angle in Self.angles {
            var place = Transform(turn: angle, about: [0, 0, 1]) * Transform(turn: 0.4, about: [1, 0, 0])
            place.translation = [40, -12, 6]
            place.columns.2 *= 1.6
            let back = place.inverse * place
            let id = Transform.identity
            for (x, y) in zip([back.columns.0, back.columns.1, back.columns.2, back.columns.3],
                              [id.columns.0, id.columns.1, id.columns.2, id.columns.3]) {
                #expect(((x - y) * (x - y)).sum() < 1e-10, "inverse at \(angle)")
            }
        }
    }
}
