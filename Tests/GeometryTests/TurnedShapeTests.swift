import Foundation
import simd
import Testing
@testable import Geometry
@testable import Mechanism

/// A turned shape (`TurnedShape`), checked on the crank's knob (`Crank.knobProfile`, step 48): one
/// closed shell facing out, as wide, as long and as narrow at its neck as its numbers say, plain
/// and with its flutes cut.
@Suite struct TurnedShapeTests {
    static var profile: [(radius: Double, z: Double)] { Crank.knobProfile.map { (radius: $0.radius, z: -$0.out) } }
    static var plain: Mesh { TurnedShape.mesh(profile: profile) }
    static var fluted: Mesh { TurnedShape.mesh(profile: profile, flutes: (Crank.knobFlutes, Crank.knobFluteDepth, Crank.knobFluteWeights)) }

    @Test func knobIsClosedAndAsLargeAsItsNumbers() {
        let mesh = Self.plain
        #expect(MeshChecks.edgeProblems(mesh).isEmpty)
        // Its volume, by the divergence theorem, against the profile's own by Pappus's rule
        // (each band's area times the distance its middle travels round): positive, so it faces
        // out, and within the 48-sided rings' shortfall of the round shape (under 1%).
        let profile = Crank.knobProfile
        var turned = 0.0
        for i in 1..<profile.count {
            let (r0, z0) = (profile[i - 1].radius, profile[i - 1].out), (r1, z1) = (profile[i].radius, profile[i].out)
            turned += Double.pi * (z1 - z0) * (r0 * r0 + r0 * r1 + r1 * r1) / 3  // a cone's frustum
        }
        let volume = MeshChecks.volume(mesh)
        #expect(volume > 0 && abs(volume - turned) / turned < 0.01, "\(volume) mm³ against \(turned)")
        let radii = mesh.positions.map { Double(simd_length(SIMD2($0.x, $0.y))) }
        #expect(abs(radii.max()! - Crank.knobRadius) < 1e-4, "40 mm across")
        let zs = mesh.positions.map { Double($0.z) }
        #expect(abs(zs.max()!) < 1e-5 && abs(zs.min()! + Crank.knobLength) < 1e-4)
        // The neck: no wider than its radius from the inner face to where the bulb starts.
        let neck = mesh.positions.filter { Double(-$0.z) < Crank.knobNeckLength - 1e-3 }
        #expect(neck.allSatisfy { Double(simd_length(SIMD2($0.x, $0.y))) <= Crank.knobNeckRadius + 1e-4 })
        #expect(Crank.knobNeckRadius > Crank.axleRadius + 2, "wood enough round the axle")
    }

    /// The fluted knob is still closed and facing out, its ribs at the turned radius, with one
    /// groove a flute round its widest point, as deep as the flutes are cut; the neck and the end's
    /// middle are left smooth.
    @Test func flutedKnobHasItsGroovesWhereTheyAreCut() {
        let mesh = Self.fluted
        #expect(MeshChecks.edgeProblems(mesh).isEmpty)
        let cut = MeshChecks.volume(mesh), whole = MeshChecks.volume(Self.plain)
        #expect(cut > 0.95 * whole && cut < whole, "\(cut) mm³ fluted against \(whole) plain")
        func ring(atOut out: Double) -> [Double] {
            mesh.positions.filter { abs(Double(-$0.z) - out) < 1e-4 }.map { Double(simd_length(SIMD2($0.x, $0.y))) }
        }
        let widest = ring(atOut: Crank.knobBulbFromFace)
        #expect(abs(widest.max()! - Crank.knobRadius) < 1e-3, "ribs at the turned radius")
        #expect(abs(widest.min()! - (Crank.knobRadius - Crank.knobFluteDepth)) < 1e-3, "grooves as deep as cut")
        // One groove a flute: the angles round the widest ring where the radius is at its least.
        let points = mesh.positions.filter { abs(Double(-$0.z) - Crank.knobBulbFromFace) < 1e-4 }
        let deepest = Set(points.filter { Double(simd_length(SIMD2($0.x, $0.y))) < Crank.knobRadius - Crank.knobFluteDepth + 1e-3 }
            .map { Int((atan2(Double($0.y), Double($0.x)) * 180 / .pi).rounded()) })
        #expect(deepest.count == Crank.knobFlutes, "\(deepest.sorted())")
        let weights = Crank.knobFluteWeights, outs = Crank.knobProfile.map(\.out)
        #expect(zip(outs, weights).allSatisfy { $0 > Crank.knobNeckLength + 1 || $1 == 0 }, "the neck smooth")
        #expect(zip(outs, weights).allSatisfy { $0 < Crank.knobLength - 2 || $1 == 0 }, "the end's middle smooth")
    }
}
