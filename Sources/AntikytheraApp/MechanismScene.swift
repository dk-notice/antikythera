import Geometry
import Mechanism
import Renderer
import simd

/// The mechanism as the renderer sees it: every part's mesh uploaded once, and for a given moment
/// each part placed at its angle. Holds no astronomy: the angles come from Mechanism.
///
/// Step 1 has one part, b1, centered on the origin (CLAUDE.md, "Units").
@MainActor
final class MechanismScene {
    private let b1: MeshHandle

    init(renderer: FrameRenderer) throws {
        b1 = try renderer.upload(GearShape.mesh(for: .b1, spokes: .b1))
    }

    func scene(at moment: Moment, camera: Camera) -> RenderScene {
        RenderScene(camera: camera, items: [
            DrawItem(mesh: b1, transform: Self.turned(by: MainDrive.angle(at: moment)), material: .bronze),
        ])
    }

    /// A part turned about the +Z axis by `angle`, clockwise seen from the front: the meshes'
    /// x, y plane is seen from +Z, where counterclockwise is the positive turn, so the sign flips.
    static func turned(by angle: Double) -> simd_float4x4 {
        simd_float4x4(simd_quatf(angle: Float(-angle), axis: [0, 0, 1]))
    }
}
