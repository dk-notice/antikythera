import Geometry
import Mechanism
import Renderer
import simd

/// The mechanism as the renderer sees it: every part's mesh uploaded once, and for a given moment
/// each part placed at its angle. Holds no astronomy: the angles come from Mechanism.
///
/// Hypothetical gears (no physical evidence) are drawn in pale bronze, so they can be told from
/// the surviving ones (CLAUDE.md, "Code style for this project"); the window's label says so.
///
/// b1 and every gear behind it that turns about a fixed axis (`BackGearAngles`), each on its axis
/// (`BackLayout`) in its layer's plane; a shaft on every back axis; the back plate and the front
/// plates, each shown only when asked for.
@MainActor
final class MechanismScene {
    private struct Part {
        let mesh: MeshHandle
        /// Where its unturned frame sits: millimeters, +Z towards the front.
        let offset: SIMD3<Float>
    }

    private let gears: [(label: String, part: Part, isHypothetical: Bool)]
    private let shafts: [Part]
    private let plates: [Plate: [Part]]

    init(renderer: FrameRenderer) throws {
        gears = try BackGearAngles.gears.map { label in
            guard let spec = GearSpec.back(label) else { preconditionFailure("MechanismScene: no spec for \(label)") }
            let spokes = label == "b1" ? SpokeLayout.b1 : SpokeLayout.back(for: spec)
            let center = BackLayout.center(of: label)
            return (label, Part(mesh: try renderer.upload(GearShape.mesh(for: spec, spokes: spokes)),
                                offset: SIMD3(Float(center.x), Float(center.y), Float(BackLayout.middle(of: label)))),
                    spec.isHypothetical)
        }
        shafts = try BackLayout.axes.map { axis in
            let span = BackLayout.shaft(of: axis)
            return Part(mesh: try renderer.upload(ShaftShape.mesh(radius: BackLayout.shaftRadius,
                                                                  length: span.upperBound - span.lowerBound)),
                        offset: SIMD3(Float(axis.position.x), Float(axis.position.y),
                                      Float((span.lowerBound + span.upperBound) / 2)))
        }
        let back = BackLayout.plate
        let backPlate = Part(mesh: try renderer.upload(PlateShape.mesh(
            minX: back.minX, maxX: back.maxX, minY: back.minY, maxY: back.maxY, thickness: BackLayout.plateThickness)),
            offset: SIMD3(0, 0, Float(BackLayout.layerMiddles[BackLayout.plateLayer])))
        let frontZ = Float(FrontLayout.plateMiddle)
        let frontPlates = try [(FrontLayout.dialPlate, FrontLayout.dialPlateHole),
                               (FrontLayout.upperParapegmaPlate, nil), (FrontLayout.lowerParapegmaPlate, nil)]
            .map { rect, hole in
                Part(mesh: try renderer.upload(PlateShape.mesh(minX: rect.minX, maxX: rect.maxX, minY: rect.minY,
                                                               maxY: rect.maxY, thickness: FrontLayout.plateThickness,
                                                               holeRadius: hole)),
                     offset: SIMD3(0, 0, frontZ))
            }
        plates = [.back: [backPlate], .front: frontPlates]
    }

    func scene(at moment: Moment, camera: Camera, plates shown: Set<Plate> = Plate.shownByDefault) -> RenderScene {
        var items = gears.map { gear in
            DrawItem(mesh: gear.part.mesh,
                     transform: Self.placed(gear.part.offset, turnedBy: BackGearAngles.angle(of: gear.label, at: moment)),
                     material: gear.isHypothetical ? .paleBronze : .bronze)
        }
        items += shafts.map { DrawItem(mesh: $0.mesh, transform: Self.placed($0.offset, turnedBy: 0), material: .bronze) }
        for plate in Plate.allCases where shown.contains(plate) {
            items += plates[plate, default: []].map {
                DrawItem(mesh: $0.mesh, transform: Self.placed($0.offset, turnedBy: 0), material: .bronze)
            }
        }
        return RenderScene(camera: camera, items: items)
    }

    /// A part turned about its own +Z axis by `angle`, clockwise seen from the front, then moved to
    /// `offset`. The meshes' x, y plane is seen from +Z, where counterclockwise is the positive
    /// turn, so the sign flips.
    static func placed(_ offset: SIMD3<Float>, turnedBy angle: Double) -> simd_float4x4 {
        var transform = simd_float4x4(simd_quatf(angle: Float(-angle), axis: [0, 0, 1]))
        transform.columns.3 = SIMD4(offset, 1)
        return transform
    }
}
