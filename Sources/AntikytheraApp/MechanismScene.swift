import Geometry
import Mechanism
import Renderer
import simd

/// The plates that can be shown or hidden, so the gearing behind them can be seen.
enum Plate: String, CaseIterable, Comparable {
    case front, back

    static func < (a: Plate, b: Plate) -> Bool { a.rawValue < b.rawValue }

    /// Hidden until steps 5 and 6 put dials on them: blank plates would only hide the gearing
    /// (owner, 2026-12-06).
    static let shownByDefault: Set<Plate> = []

    /// A list such as `front,back`, or `none`; nil if a name is unknown.
    static func set(from text: String) -> Set<Plate>? {
        if text == "none" { return [] }
        let plates = text.split(separator: ",").map { Plate(rawValue: String($0)) }
        guard !plates.isEmpty, plates.allSatisfy({ $0 != nil }) else { return nil }
        return Set(plates.compactMap { $0 })
    }

    /// The set written as `set(from:)` reads it.
    static func text(_ plates: Set<Plate>) -> String {
        plates.isEmpty ? "none" : plates.sorted().map(\.rawValue).joined(separator: ",")
    }
}

/// The mechanism as the renderer sees it: every part's mesh uploaded once, and for a given moment
/// each part placed at its angle. Holds no astronomy: the angles come from Mechanism.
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

    private let gears: [(label: String, part: Part)]
    private let shafts: [Part]
    private let plates: [Plate: [Part]]

    init(renderer: FrameRenderer) throws {
        gears = try BackGearAngles.gears.map { label in
            guard let spec = GearSpec.back(label) else { preconditionFailure("MechanismScene: no spec for \(label)") }
            let spokes = label == "b1" ? SpokeLayout.b1 : SpokeLayout.back(for: spec)
            let center = BackLayout.center(of: label)
            return (label, Part(mesh: try renderer.upload(GearShape.mesh(for: spec, spokes: spokes)),
                                offset: SIMD3(Float(center.x), Float(center.y), Float(BackLayout.middle(of: label)))))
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
                     material: .bronze)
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
