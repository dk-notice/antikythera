import Foundation
import Mechanism

/// The dials' pointers, in their own frame: lying in x, y, pointing along +y (12 o'clock
/// unturned, seen from the front), centered on z = 0 front to back, +z towards the front.
public enum PointerShape {
    /// A spiral pointer: a bar ending at the origin, where its follower pin stands and pokes
    /// `pinLength` forward into the slot. It is placed with the origin on the follower and slides
    /// through its hub as the pin moves from turn to turn [ASCE2014 §2.1].
    public static func spiralMesh(size: BackDialLayout.PointerSize, pinWidth: Double, pinLength: Double) -> Mesh {
        var mesh = bar(from: -size.length, to: 0, width: size.width, thickness: size.thickness)
        let pin = Extrusion.mesh(of: Outline(outer: rectangle(minX: -pinWidth / 2, maxX: pinWidth / 2,
                                                              minY: -pinWidth / 2, maxY: pinWidth / 2)),
                                 thickness: pinLength)
        mesh.append(pin.moved(byZ: Float(pinLength / 2)))
        return mesh
    }

    /// A small dial's pointer: a bar from `tail` behind its axis to its length, on a round hub.
    public static func smallMesh(size: BackDialLayout.PointerSize, tail: Double, hubRadius: Double) -> Mesh {
        var mesh = bar(from: -tail, to: size.length, width: size.width, thickness: size.thickness)
        mesh.append(Extrusion.mesh(of: Outline(outer: Outline.circle(radius: hubRadius, maxStep: GearShape.maxArcStep * 4)),
                                   thickness: size.thickness))
        return mesh
    }

    /// A front pointer (`FrontDialLayout.Pointer`): a bar out from the center, pointed at its tip;
    /// with a round hub at the center if `hubRadius` is given.
    public static func frontMesh(_ pointer: FrontDialLayout.Pointer, hubRadius: Double? = nil) -> Mesh {
        var mesh = bar(from: pointer.from, to: pointer.to, width: pointer.width, thickness: pointer.thickness)
        if let hubRadius {
            mesh.append(Extrusion.mesh(of: Outline(outer: Outline.circle(radius: hubRadius, maxStep: GearShape.maxArcStep * 4)),
                                       thickness: pointer.thickness))
        }
        return mesh
    }

    /// The Dragon Hand (`FrontDialLayout.dragonHand`): one bar through the center, the Head (the
    /// ascending node) along +y ending in a broad arrowhead, the Tail along −y ending in a fork;
    /// a round hub at the center.
    public static func dragonHandMesh() -> Mesh {
        let hand = FrontDialLayout.dragonHand
        let w = hand.width / 2, reach = hand.to
        let head = FrontDialLayout.dragonHeadWidth / 2, headStart = reach - FrontDialLayout.dragonHeadLength
        let fork = FrontDialLayout.dragonTailFork
        // Counterclockwise from the Tail's left prong: the fork's notch is the dip between the prongs.
        let outer: [SIMD2<Double>] = [[-w, -reach], [0, -(reach - fork)], [w, -reach],
                                      [w, headStart], [head, headStart], [0, reach], [-head, headStart], [-w, headStart]]
        var mesh = Extrusion.mesh(of: Outline(outer: outer), thickness: hand.thickness)
        mesh.append(Extrusion.mesh(of: Outline(outer: Outline.circle(radius: FrontDialLayout.dragonHubRadius,
                                                                     maxStep: GearShape.maxArcStep * 4)),
                                   thickness: hand.thickness))
        return mesh
    }

    /// A bar along y from `from` to `to`, its far end pointed so it reads as a pointer.
    static func bar(from: Double, to: Double, width: Double, thickness: Double) -> Mesh {
        let w = width / 2, point = min(width, (to - from) / 4)
        let outer: [SIMD2<Double>] = [[-w, from], [w, from], [w, to - point], [0, to], [-w, to - point]]
        return Extrusion.mesh(of: Outline(outer: outer), thickness: thickness)
    }

    static func rectangle(minX: Double, maxX: Double, minY: Double, maxY: Double) -> [SIMD2<Double>] {
        [[minX, minY], [maxX, minY], [maxX, maxY], [minX, maxY]]
    }
}

extension Mesh {
    /// The same mesh moved along z.
    func moved(byZ dz: Float) -> Mesh {
        Mesh(positions: positions.map { $0 + SIMD3(0, 0, dz) }, normals: normals, indices: indices)
    }
}
