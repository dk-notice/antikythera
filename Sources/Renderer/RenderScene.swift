import Scene

/// What to draw in one frame: a camera and a list of meshes, each placed by a transform with a
/// material. Built fresh for every frame by the app; the meshes themselves are built once, in
/// Scene's `MeshList`, and copied to the GPU the first time they are drawn
/// (`FrameRenderer.renderFrame`). Copied from Lepine.
public struct RenderScene {
    /// The meshes the items' handles name.
    public var meshes: MeshList
    public var camera: Camera
    public var items: [DrawItem]
    /// What is cut away, if anything (`Cut`, step 19b).
    public var cut: Cut?
    /// Whether nearby parts darken the studio's light (`ScreenSpaceOcclusion`, step 59).
    public var occlusion: Bool
    /// Whether parts cast shadows from the studio's three brightest lights (`ShadowMaps`, step 60).
    public var shadows: Bool
    /// Whether each part's finish is drawn (`Finish`, step 62); off, every part is drawn plain.
    public var finishes: Bool
    /// How old the bronze looks (`Age`, step 63). Lightly toned unless set: the bronze as
    /// `Material` gives it. The app's own default is used (`LaunchOptions.age`).
    public var age: Age

    public init(meshes: MeshList, camera: Camera, items: [DrawItem], cut: Cut? = nil, occlusion: Bool = true, shadows: Bool = true,
                finishes: Bool = true, age: Age = .toned) {
        self.meshes = meshes
        self.camera = camera
        self.items = items
        self.cut = cut
        self.occlusion = occlusion
        self.shadows = shadows
        self.finishes = finishes
        self.age = age
    }
}
