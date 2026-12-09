import Geometry
import Mechanism
import Renderer

/// Every gear's label (step 20b, docs/features/labels.md): its text from Mechanism's `GearLabel`,
/// fitted to each face by Geometry's `GearLabelShape`, uploaded the first time labels are shown
/// (they are off by default, so a window that never shows them never builds them). A label is
/// drawn with its gear (`ScenePart.label`), in the same place, so it turns, explodes, is cut and is
/// left out with it.
@MainActor
final class GearLabels {
    /// A gear's face as the scene draws it, which its labels are fitted to.
    struct Face {
        /// The gear's own mesh, by which its draw item is found.
        let mesh: MeshHandle
        let spec: GearSpec
        /// How far out its metal reaches on the face: the teeth's roots.
        let radius: Double
        /// The holes through it (`GearShape.outline`).
        let holes: [[SIMD2<Double>]]
        /// The radius of what passes through its center.
        let clearOf: Double
        /// What stands on its front (+z) face and on its back face.
        var frontKeepOuts: [GearLabelShape.KeepOut] = []
        var backKeepOuts: [GearLabelShape.KeepOut] = []
        /// Its faces that can carry a label: both for a flat gear, only the back for a crown gear,
        /// whose teeth stand on its front.
        var faces: [Bool] = [false, true]  // seen from the back

        init(mesh: MeshHandle, spec: GearSpec, radius: Double? = nil, outline: Outline? = nil, clearOf: Double) {
            self.mesh = mesh
            self.spec = spec
            self.radius = radius ?? spec.rootRadius
            holes = outline?.holes ?? []
            self.clearOf = clearOf
        }
    }

    private let renderer: FrameRenderer
    private let faces: [MeshHandle: Face]
    /// Each gear's label mesh once built; nil where no text fits either face.
    private var built: [MeshHandle: MeshHandle?] = [:]

    init(renderer: FrameRenderer, faces: [Face]) {
        self.renderer = renderer
        self.faces = Dictionary(uniqueKeysWithValues: faces.map { ($0.mesh, $0) })
    }

    /// The label mesh for the gear drawn with `gearMesh`, built on first use; nil for a part
    /// that isn't a gear, or a gear too small for any of its texts. All are built together the
    /// first time labels are shown, about 0.3 s on the owner's Mac (step 20b). A label the GPU
    /// can't take is left off for good, not retried every frame: a label is an aid, and the
    /// gear itself is drawn whatever happens to it.
    func mesh(for gearMesh: MeshHandle) -> MeshHandle? {
        if let mesh = built[gearMesh] { return mesh }
        guard let face = faces[gearMesh] else { return nil }
        let labels = Self.labels(for: face)
        let handle = labels.isEmpty ? nil : try? renderer.upload(GearLabelShape.mesh(labels, face: face.spec.thickness / 2))
        built[gearMesh] = handle
        return handle
    }

    /// The labels fitted to each of the gear's faces: false for the front, true for the back.
    nonisolated static func labels(for face: Face) -> [(seenFromBack: Bool, label: GearLabelShape.Label)] {
        face.faces.compactMap { seenFromBack in
            GearLabelShape.fit(GearLabel.texts(for: face.spec), within: face.radius, holes: face.holes, clearOf: face.clearOf,
                               keepOuts: seenFromBack ? face.backKeepOuts : face.frontKeepOuts, seenFromBack: seenFromBack)
                .map { (seenFromBack, $0) }
        }
    }

    /// Every gear's face, for the tests.
    var allFaces: [Face] { Array(faces.values) }

    /// A label is a darker shade of its gear's metal, as an inlay of darker alloy would be.
    nonisolated static func material(on gear: Material) -> Material {
        switch gear {
        case .bronze: .darkBronze
        case .paleBronze: .darkPaleBronze
        case .blueSteel: .darkBlueSteel
        default: gear
        }
    }
}
