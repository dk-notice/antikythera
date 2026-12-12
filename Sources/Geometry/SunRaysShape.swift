import Foundation
import Mechanism
import simd

/// The Sun's rays (`FrontDialLayout.sunRayCount`): a flat star round the little golden sphere,
/// as [F2021 Fig. 7] draws it, centered on the origin in x, y and on z = 0 front to back. Each
/// ray is a point from the collar's circle (`sunRaysRoot`) out to `sunRaysTip`; the first
/// points along +y, the pointer's own direction.
public enum SunRaysShape {
    public static func mesh(thickness: Double) -> Mesh {
        let count = FrontDialLayout.sunRayCount
        // Counterclockwise from +y: a tip, then the root halfway to the next tip.
        let outline = (0..<2 * count).map { k -> SIMD2<Double> in
            let angle = Double(k) * .pi / Double(count)
            let radius = k.isMultiple(of: 2) ? FrontDialLayout.sunRaysTip : FrontDialLayout.sunRaysRoot
            return SIMD2(-radius * sin(angle), radius * cos(angle))
        }
        return Extrusion.mesh(of: Outline(outer: outline), thickness: thickness)
    }
}
