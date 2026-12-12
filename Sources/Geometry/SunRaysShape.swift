import Foundation
import Mechanism
import simd

/// The Sun's rays (`FrontDialLayout.sunRaysOutline`): a flat star round the little golden sphere,
/// as [F2021 Fig. 7] draws it, centered on the origin in x, y and on z = 0 front to back; the
/// first ray points along +y, the pointer's own direction.
public enum SunRaysShape {
    public static func mesh(thickness: Double) -> Mesh {
        let outline = FrontDialLayout.sunRaysOutline().map { SIMD2($0.x, $0.y) }
        return Extrusion.mesh(of: Outline(outer: outline), thickness: thickness)
    }
}
