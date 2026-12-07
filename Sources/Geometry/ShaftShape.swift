import Foundation

/// A round shaft along z, centered on z = 0 in its own frame: an arbor's axle, or tubes nested on
/// one axis drawn as one.
public enum ShaftShape {
    public static func mesh(radius: Double, length: Double) -> Mesh {
        Extrusion.mesh(of: Outline(outer: Outline.circle(radius: radius, maxStep: 2 * Double.pi / 24)),
                       thickness: length)
    }
}
