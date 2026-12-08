import Geometry
import Mechanism
import Renderer
import simd

/// The five back pointers, placed for a moment: each small dial's pointer turning on its axis,
/// and each spiral pointer with its follower pin in the slot, at the turn its reading is in
/// (`BackDialLayout.followerPoint`), sliding through a hub on its axis. The angles and the
/// follower's place come from Mechanism (`BackDials`); this only draws them.
///
/// Depths, front to back, all chosen (step 5b): the engraved lines lie on the plate's back face;
/// behind it, a 0.3 mm gap, the small pointers, another 0.3 mm, the spiral pointers, whose pins
/// reach forward into the slot to the plate's middle, then their hubs. A short shaft carries
/// each hub out from the plate.
@MainActor
struct BackDialPointers {
    static let plateBack = BackLayout.layerMiddles[BackLayout.plateLayer] - BackLayout.plateThickness / 2
    static let gap = 0.3  // chosen: not published (step 5b)

    /// The engraved lines: 0.25 mm wide, 0.06 mm deep, standing 0.05 mm proud of the plate.
    static let engravingWidth = 0.25   // chosen: not published (step 5b)
    static let engravingDepth = 0.06   // chosen (step 5b)
    static let engravingMiddle = plateBack - 0.02  // chosen (step 5b)

    /// The thickest small pointer, so none reaches into the plate or the spiral pointers.
    static let smallThickness = BackDialLayout.subsidiaryDials.map { BackDialLayout.pointerSize(of: $0).thickness }.max()!
    static var smallMiddle: Double { plateBack - gap - smallThickness / 2 }
    static var spiralMiddle: Double { plateBack - 2 * gap - smallThickness - BackDialLayout.spiralPointer.thickness / 2 }
    static let hubThickness = 1.2  // chosen (step 5b)
    static var hubMiddle: Double { spiralMiddle - BackDialLayout.spiralPointer.thickness / 2 - hubThickness / 2 }
    /// The follower pin: 1.0 mm square in the 1.5 mm slot.
    static let pinWidth = 1.0  // chosen: not published (step 5b)

    private let small: [(dial: BackDialLayout.SubsidiaryDial, mesh: MeshHandle)]
    private let spiral: MeshHandle
    private let hub: MeshHandle
    private let hubShaft: MeshHandle

    init(renderer: FrameRenderer) throws {
        small = try BackDialLayout.subsidiaryDials.map { dial in
            (dial, try renderer.upload(PointerShape.smallMesh(size: BackDialLayout.pointerSize(of: dial),
                                                              tail: BackDialLayout.smallPointerTail,
                                                              hubRadius: BackDialLayout.smallPointerHubRadius)))
        }
        let plateMiddle = BackLayout.layerMiddles[BackLayout.plateLayer]
        spiral = try renderer.upload(PointerShape.spiralMesh(size: BackDialLayout.spiralPointer, pinWidth: Self.pinWidth,
                                                             pinLength: plateMiddle - Self.spiralMiddle))
        hub = try renderer.upload(ShaftShape.mesh(radius: BackDialLayout.spiralPointerHubRadius, length: Self.hubThickness))
        hubShaft = try renderer.upload(ShaftShape.mesh(radius: BackLayout.shaftRadius, length: plateMiddle - Self.hubMiddle))
    }

    func items(at moment: Moment, options: ReconstructionOptions) -> [ScenePart] {
        let dials = BackDials(at: moment, options: options)
        let plateMiddle = BackLayout.layerMiddles[BackLayout.plateLayer]
        var items: [ScenePart] = []
        for (dial, mesh) in small {
            let angle = dials.pointerAngle(on: dial)
            items.append(ScenePart(DrawItem(mesh: mesh, transform: Self.placed(dial.center, z: Self.smallMiddle, dialAngle: angle),
                                            material: dial.isHypothetical ? .paleBronze : .darkBronze),
                                   Evidence.part(dial.isHypothetical ? .callippicPointer
                                                 : dial == BackDialLayout.exeligmos ? .exeligmosPointer : .smallPointer)))
        }
        let spirals = [(BackDialLayout.metonic, dials.metonicCell.doubleValue, dials.metonicPointerAngle, Evidence.Part.metonicPointer),
                       (BackDialLayout.saros, dials.sarosCell.doubleValue, dials.sarosPointerAngle, .sarosPointer)]
        for (layout, reading, angle, pointer) in spirals {
            items.append(ScenePart(DrawItem(mesh: spiral, transform: Self.placed(layout.followerPoint(cells: reading),
                                                                                 z: Self.spiralMiddle, dialAngle: angle),
                                            material: .darkBronze), Evidence.part(pointer)))
            items.append(ScenePart(DrawItem(mesh: hub, transform: Self.placed(layout.center, z: Self.hubMiddle, dialAngle: angle),
                                            material: .darkBronze), Evidence.part(.spiralPointerHub)))
            items.append(ScenePart(DrawItem(mesh: hubShaft, transform: Self.placed(layout.center, z: (plateMiddle + Self.hubMiddle) / 2,
                                                                                   dialAngle: 0),
                                            material: .bronze), Evidence.part(.backArbor)))
        }
        return items
    }

    /// A pointer's mesh (pointing +y unturned) turned to a dial angle, degrees clockwise from 12
    /// seen from the back, which is anticlockwise seen from the front, and moved to `point`.
    static func placed(_ point: PlanePoint, z: Double, dialAngle: Double) -> simd_float4x4 {
        MechanismScene.placed(SIMD3(Float(point.x), Float(point.y), Float(z)), turnedBy: -dialAngle * .pi / 180)
    }
}
