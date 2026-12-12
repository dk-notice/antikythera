import Foundation
import simd

/// A shape turned on a lathe: a profile spun round the z axis. The profile is a list of
/// (radius, z) points from the axis at its top (highest z) out and down to the axis at its
/// bottom; consecutive points make one band each. Where two bands meet at a gentle angle their
/// normals are shared, so a curve looks smooth; at a sharp one (a shoulder) each keeps its own.
/// Closed, since both ends reach the axis. First used for the crank's knob (step 48).
public enum TurnedShape {
    /// Points round each ring (chosen: smooth at the sizes the window shows).
    static let steps = 48
    /// Bands meeting at less than this share their normals (chosen).
    static let smoothAngle = 35.0 * Double.pi / 180

    public static func mesh(profile: [(radius: Double, z: Double)]) -> Mesh {
        precondition(profile.count >= 3 && profile.first!.radius == 0 && profile.last!.radius == 0,
                     "a turned profile runs from the axis to the axis")
        // Each band's outward normal in the (radius, z) plane: the profile runs down the outside,
        // so outwards is its direction turned a quarter clockwise.
        let bands = profile.count - 1
        let normals: [SIMD2<Double>] = (0..<bands).map { i in
            let d = SIMD2(profile[i + 1].radius - profile[i].radius, profile[i + 1].z - profile[i].z)
            return simd_normalize(SIMD2(-d.y, d.x))
        }
        func shared(_ a: SIMD2<Double>, _ b: SIMD2<Double>) -> SIMD2<Double>? {
            acos(max(-1, min(1, simd_dot(a, b)))) < smoothAngle ? simd_normalize(a + b) : nil
        }
        let around = (0..<steps).map { 2 * Double.pi * Double($0) / Double(steps) }
        var mesh = Mesh()
        for i in 0..<bands {
            let n = normals[i]
            let topNormal = i > 0 ? shared(normals[i - 1], n) ?? n : n
            let bottomNormal = i < bands - 1 ? shared(n, normals[i + 1]) ?? n : n
            func ring(_ p: (radius: Double, z: Double), _ normal: SIMD2<Double>) -> [UInt32] {
                around.map { a in
                    mesh.addVertex(SIMD3(Float(p.radius * cos(a)), Float(p.radius * sin(a)), Float(p.z)),
                                   normal: SIMD3(Float(normal.x * cos(a)), Float(normal.x * sin(a)), Float(normal.y)))
                }
            }
            let top = ring(profile[i], topNormal), bottom = ring(profile[i + 1], bottomNormal)
            for k in 0..<steps {
                let a = top[k], b = top[(k + 1) % steps], c = bottom[k], d = bottom[(k + 1) % steps]
                // Counterclockwise seen from outside: a, c, d and a, d, b. A ring on the axis is
                // one point, so one of the two has no area there: left out.
                if profile[i + 1].radius > 0 { mesh.addTriangle(a, c, d) }
                if profile[i].radius > 0 { mesh.addTriangle(a, d, b) }
            }
        }
        return mesh
    }
}
