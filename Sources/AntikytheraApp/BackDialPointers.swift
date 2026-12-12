import Geometry
import Mechanism
import Renderer
import simd

/// The five back pointers, placed for a moment: each small dial's pointer turning on its axis,
/// and each spiral pointer with its guiding pin in the slot, at the turn its reading is in
/// (`BackDialLayout.followerPoint`), sliding through the bracket on its shaft's head cap
/// (`SpiralPointerFixing`, step 35). The angles and the pin's place come from Mechanism
/// (`BackDials`); this only draws them.
///
/// Depths, front to back: the engraved lines lie on the plate's back face; behind it, a 0.3 mm
/// gap (chosen, step 5b), the small pointers; the spiral pointers' caps, brackets and bars stand
/// at `SpiralPointerFixing`'s heights from the plate, the bars well behind the small pointers,
/// their tips turned down to the plate and their pins reaching into the slot to its middle.
@MainActor
struct BackDialPointers {
    static let plateBack = BackLayout.backPlateBack
    static let gap = 0.3  // chosen: not published (step 5b)

    /// The engraved lines: 0.25 mm wide, 0.06 mm deep, standing 0.05 mm proud of the plate.
    static let engravingDepth = 0.06   // chosen (step 5b)
    static let engravingMiddle = plateBack - 0.02  // chosen (step 5b)

    /// The thickest small pointer, so none reaches into the plate or the spiral pointers.
    static let smallThickness = BackDialLayout.subsidiaryDials.map { BackDialLayout.pointerSize(of: $0).thickness }.max()!
    static var smallMiddle: Double { plateBack - gap - smallThickness / 2 }
    /// The follower pin: 1.0 mm square in the 1.5 mm slot.
    static let pinWidth = 1.0  // chosen: not published (step 5b)

    private let small: [(dial: BackDialLayout.SubsidiaryDial, mesh: MeshHandle)]
    private let spiral: MeshHandle
    /// Each spiral dial's shaft end, by its axis: the stub in the plate is as wide as its arbor.
    private let shaftEnds: [String: MeshHandle]
    private let headCap: MeshHandle
    private let bracket: MeshHandle
    private let bracketPin: MeshHandle

    init(renderer: FrameRenderer) throws {
        small = try BackDialLayout.subsidiaryDials.map { dial in
            (dial, try renderer.upload(PointerShape.smallMesh(size: BackDialLayout.pointerSize(of: dial),
                                                              tail: BackDialLayout.smallPointerTail,
                                                              hubRadius: BackDialLayout.smallPointerHubRadius)))
        }
        spiral = try renderer.upload(PointerShape.spiralMesh(size: BackDialLayout.spiralPointer, pinWidth: Self.pinWidth,
                                                             pinDepth: BackLayout.plateThickness / 2))
        shaftEnds = try Dictionary(uniqueKeysWithValues: [BackDialLayout.metonic, BackDialLayout.saros].map {
            ($0.axis, try renderer.upload(SpiralPointerFixingShape.shaftEnd(onAxis: $0.axis)))
        })
        headCap = try renderer.upload(SpiralPointerFixingShape.headCap())
        bracket = try renderer.upload(SpiralPointerFixingShape.bracket())
        bracketPin = try renderer.upload(SpiralPointerFixingShape.pin())
    }

    func items(at moment: Moment, options: ReconstructionOptions) -> [ScenePart] {
        let dials = BackDials(at: moment, options: options)
        var items: [ScenePart] = []
        for (dial, mesh) in small {
            let angle = dials.pointerAngle(on: dial)
            items.append(ScenePart(DrawItem(mesh: mesh, transform: Self.placed(dial.center, z: Self.smallMiddle, dialAngle: angle),
                                            material: dial.isHypothetical ? .paleBronze : .darkBronze),
                                   Connections.pointer(dial.name)))
        }
        let spirals = [(BackDialLayout.metonic, dials.metonicCell.doubleValue, dials.metonicPointerAngle),
                       (BackDialLayout.saros, dials.sarosCell.doubleValue, dials.sarosPointerAngle)]
        // Every piece is built in one frame, its origin on the plate's back face
        // (`SpiralPointerFixingShape`): the pointer's at its guiding pin, the others' on the axis.
        for (layout, reading, angle) in spirals {
            func add(_ mesh: MeshHandle, at point: PlanePoint, _ material: Material, _ name: String) {
                items.append(ScenePart(DrawItem(mesh: mesh, transform: Self.placed(point, z: Self.plateBack, dialAngle: angle),
                                                material: material), name))
            }
            add(spiral, at: layout.followerPoint(cells: reading), .darkBronze, Connections.pointer(layout.name))
            add(shaftEnds[layout.axis]!, at: layout.center, .bronze, Connections.pointerArbor(layout.name))
            add(headCap, at: layout.center, .bronze, Connections.pointerHeadCap(layout.name))
            add(bracket, at: layout.center, .darkBronze, Connections.pointerBracket(layout.name))
            add(bracketPin, at: layout.center, .bronze, Connections.pointerBracketPin(layout.name))
        }
        return items
    }

    /// A pointer's mesh (pointing +y unturned) turned to a dial angle, degrees clockwise from 12
    /// seen from the back, which is anticlockwise seen from the front, and moved to `point`.
    static func placed(_ point: PlanePoint, z: Double, dialAngle: Double) -> simd_float4x4 {
        MechanismScene.placed(SIMD3(Float(point.x), Float(point.y), Float(z)), turnedBy: -dialAngle * .pi / 180)
    }
}
