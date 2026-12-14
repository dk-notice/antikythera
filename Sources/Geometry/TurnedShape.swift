#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(WASILibc)
import WASILibc
#endif

/// A shape turned on a lathe: a profile spun round the z axis. The profile is a list of
/// (radius, z) points from the axis at its top (highest z) out and down to the axis at its
/// bottom; consecutive points make one band each. Where two bands meet at a gentle angle their
/// normals are shared, so a curve looks smooth; at a sharp one (a shoulder) each keeps its own.
/// Closed, since both ends reach the axis. First used for the crank's knob (step 48).
///
/// Flutes, if asked for, are grooves carved along the profile after turning: at each point the
/// radius is cut by `depth` times that point's `weight` (0 to 1, so a groove can fade in and
/// out) times the groove's shape round the axis, deepest at each of `count` evenly spaced
/// angles, `((1 + cos(count·θ)) / 2)³`, which leaves broad ribs between narrow grooves.
public enum TurnedShape {
    /// Points round each ring (chosen: smooth at the sizes the window shows; a fluted shape takes
    /// eight to a flute, at least this many).
    static let steps = 48
    /// Bands meeting at less than this share their normals (chosen).
    static let smoothAngle = 35.0 * Double.pi / 180

    public static func mesh(profile: [(radius: Double, z: Double)],
                            flutes: (count: Int, depth: Double, weight: [Double])? = nil) -> Mesh {
        precondition(profile.count >= 3 && profile.first!.radius == 0 && profile.last!.radius == 0,
                     "a turned profile runs from the axis to the axis")
        precondition(flutes.map { $0.weight.count == profile.count && $0.weight.first == 0 && $0.weight.last == 0 } ?? true,
                     "a flute weight for each profile point, none on the axis")
        // Each band's outward normal in the (radius, z) plane: the profile runs down the outside,
        // so outwards is its direction turned a quarter clockwise.
        let bands = profile.count - 1
        let normals: [SIMD2<Double>] = (0..<bands).map { i in
            let d = SIMD2(profile[i + 1].radius - profile[i].radius, profile[i + 1].z - profile[i].z)
            return normalize(SIMD2(-d.y, d.x))
        }
        func shared(_ a: SIMD2<Double>, _ b: SIMD2<Double>) -> SIMD2<Double>? {
            acos(max(-1, min(1, dot(a, b)))) < smoothAngle ? normalize(a + b) : nil
        }
        let count = flutes?.count ?? 1
        let ringSteps = flutes == nil ? steps : max(steps, 8 * count)
        let around = (0..<ringSteps).map { 2 * Double.pi * Double($0) / Double(ringSteps) }
        // The groove's shape round the axis and its rate of change with the angle.
        func groove(_ a: Double) -> (cut: Double, slope: Double) {
            let half = (1 + cos(Double(count) * a)) / 2
            return (half * half * half, -1.5 * Double(count) * half * half * sin(Double(count) * a))
        }
        var mesh = Mesh()
        for i in 0..<bands {
            let n = normals[i]
            let topNormal = i > 0 ? shared(normals[i - 1], n) ?? n : n
            let bottomNormal = i < bands - 1 ? shared(n, normals[i + 1]) ?? n : n
            func ring(_ point: Int, _ normal: SIMD2<Double>) -> [UInt32] {
                let p = profile[point], cut = (flutes?.depth ?? 0) * (flutes?.weight[point] ?? 0)
                return around.map { a in
                    let (shape, slope) = groove(a)
                    let r = p.radius - cut * shape
                    let position = SIMD3(Float(r * cos(a)), Float(r * sin(a)), Float(p.z))
                    guard cut > 0 else {
                        return mesh.addVertex(position, normal: SIMD3(Float(normal.x * cos(a)), Float(normal.x * sin(a)), Float(normal.y)))
                    }
                    // Fluted: the surface's normal from its two directions, down the profile
                    // (the turned shape's, at this angle) and round the axis (the cut radius's).
                    let down = SIMD3(normal.y * cos(a), normal.y * sin(a), -normal.x)
                    let dr = -cut * slope
                    let round = SIMD3(dr * cos(a) - r * sin(a), dr * sin(a) + r * cos(a), 0)
                    let outward = normalize(cross(down, round))
                    return mesh.addVertex(position, normal: SIMD3<Float>(outward))
                }
            }
            let top = ring(i, topNormal), bottom = ring(i + 1, bottomNormal)
            for k in 0..<ringSteps {
                let a = top[k], b = top[(k + 1) % ringSteps], c = bottom[k], d = bottom[(k + 1) % ringSteps]
                // Counterclockwise seen from outside: a, c, d and a, d, b. A ring on the axis is
                // one point, so one of the two has no area there: left out.
                if profile[i + 1].radius > 0 { mesh.addTriangle(a, c, d) }
                if profile[i].radius > 0 { mesh.addTriangle(a, d, b) }
            }
        }
        return mesh
    }
}
