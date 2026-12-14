/// One thing to draw: a mesh, where it stands, what it is made of and how it was made. A list of
/// them, with a camera, is a frame (the Renderer's `RenderScene`). Copied from Lepine; in Scene
/// since step 71, so any renderer, the web version's too, draws the same list.
public struct DrawItem: Sendable {
    public var mesh: MeshHandle
    /// Part frame to world: rotation and translation, and at most a stretch along the world's
    /// z axis (the exploded view lengthens shafts and tubes). The shader turns normals with it
    /// and normalizes them, which is exact for a stretch only where a normal lies along z or
    /// across it, as on a cylinder.
    public var transform: Transform
    public var material: Material
    /// How the part was made, drawn as marks on its surface (step 62).
    public var finish: Finish

    public init(mesh: MeshHandle, transform: Transform, material: Material, finish: Finish = .plain) {
        self.mesh = mesh
        self.transform = transform
        self.material = material
        self.finish = finish
    }
}

/// A mesh by its place in the scene's `MeshList`, which a renderer copies in the same order. Only
/// `MeshList.add` hands one out; a handle made up from a number may index past the list and stop
/// the app when drawn. Its initializer is public for the Renderer, in another module.
public struct MeshHandle: Hashable, Sendable {
    public let index: Int

    public init(index: Int) {
        self.index = index
    }
}
