import Foundation
import Geometry
import Mechanism
@testable import Scene
import Renderer
import Testing
import simd
@testable import AntikytheraApp

/// a1's teeth as drawn mesh with b1's: every tip of a1 in mesh, within b1's thickness and a
/// tooth either side of 3 o'clock, sits in a gap between two of b1's teeth, at 60 dates from 500 BC
/// to about AD 1070. This checks the drawing's turn and direction (`CrankParts.placement`) as well as
/// `Crank`'s numbers. Further out the tips drift from b1's gaps by about 0.06 of a tooth per tooth,
/// as a1's teeth are 3% closer than b1's on the band's middle (`Crank.a1`), and leave the mesh.
@Suite struct CrankMeshTests {
    @Test func a1sTipsSitInB1sGaps() {
        let mesh = CrankParts.a1Mesh
        let tipHeight = Float(Crank.a1.thickness / 2 + Crank.bandHeight)
        let tips = mesh.positions.filter { abs($0.z - tipHeight) < 1e-4 }
        #expect(tips.count >= 2 * Crank.a1.teeth)
        let start = CalendarDate("-499-01-01")!.moment
        var checked = 0
        for k in 0..<60 {
            let moment = start.adding(days: Fraction(Int128(k) * 9_734_513, 1000))
            let place = CrankParts.placement(out: Crank.a1Center.out, at: moment)
            let b1 = MainDrive.angle(at: moment)
            for tip in tips {
                let p = place * SIMD4(tip, 1)
                // The tips in mesh: within b1's thickness and a tooth of b1 (1.81 mm) from 3 o'clock.
                guard abs(p.z) < Float(GearSpec.b1.thickness / 2), abs(p.y) < 2 else { continue }
                let clockwiseFromTwelve = atan2(Double(p.x), Double(p.y)) - b1
                let phase = (clockwiseFromTwelve / (2 * .pi) * Double(GearSpec.b1.teeth)).truncatingRemainder(dividingBy: 1)
                let inTeeth = phase < 0 ? phase + 1 : phase  // 0 at one of b1's tips, ½ in a gap
                // At a1's tips' radius, 0.2 mm out from b1's root, b1's triangular teeth fill all
                // but the middle 0.17 of each gap on either side: [0.39, 0.61] is clear.
                #expect(inTeeth > 0.4 && inTeeth < 0.6, "a1's tip at \(inTeeth) of a tooth from b1's, \(k): y \(p.y), z \(p.z)")
                checked += 1
            }
        }
        #expect(checked >= 60)
    }

    /// The knob's material is the one option that changes its look only: turned wood by default, pale
    /// bronze with `knob bronze`, the same mesh in the same place either way; its pin pale bronze
    /// in both (step 48).
    @MainActor @Test func knobIsWoodOrBronzeAsTheSettingSays() throws {
        let scene = try SharedScene.get().scene
        func knob(_ material: ReconstructionOptions.KnobMaterial) -> [DrawItem] {
            scene.parts(at: Epoch.moment, options: ReconstructionOptions(knob: material)).filter { $0.name == "crank knob" }.map(\.item)
        }
        let wood = knob(.wood), bronze = knob(.bronze)
        #expect(wood.count == 2 && bronze.count == 2)
        let woodLooks: [Material] = wood.map(\.material), bronzeLooks: [Material] = bronze.map(\.material)
        #expect(woodLooks == [Material.turnedWood, Material.paleBronze])
        #expect(bronzeLooks == [Material.paleBronze, Material.paleBronze])
        let woodMeshes: [MeshHandle] = wood.map(\.mesh), bronzeMeshes: [MeshHandle] = bronze.map(\.mesh)
        let woodPlaces: [simd_float4x4] = wood.map(\.matrix), bronzePlaces: [simd_float4x4] = bronze.map(\.matrix)
        #expect(woodMeshes == bronzeMeshes)
        #expect(woodPlaces == bronzePlaces)
        #expect(ReconstructionOptions.standard.knob == .wood)
    }
}
