import Geometry
import Mechanism
import Renderer
import simd

/// The crank as drawn: the crown gear a1 at b1's 3 o'clock with its teeth towards b1's center, the
/// axle out of the box's right side, and the knob on its end, all turning with a1
/// (`Crank.angle`). Where each part is comes from Mechanism (`Crank`); this only draws them
/// (docs/features/crank.md).
///
/// a1 survives, so it is bronze; the axle, lost, is bronze too, since a1's socket shows there was one (reconstructed); the knob is
/// pale bronze, as hypothetical (CLAUDE.md, "Code style for this project").
@MainActor
struct CrankParts {
    private let a1: MeshHandle, axle: MeshHandle, axleEnd: MeshHandle, knob: MeshHandle, grip: MeshHandle

    /// a1: Price's block with the toothed band standing proud of its inner face and the
    /// rectangular socket through it (`Crank.a1`, step 46).
    nonisolated static var a1Mesh: Mesh {
        CrownGearShape.mesh(for: Crank.a1, faceWidth: Crank.faceWidth, bandHeight: Crank.bandHeight, socket: Crank.socket)
    }

    /// a1's flat back face, away from b1, for its label (step 20b): its teeth stand on its front.
    let gearFaces: [GearLabels.Face]

    init(renderer: FrameRenderer) throws {
        a1 = try renderer.upload(Self.a1Mesh)
        // The label keeps off the socket and the axle's end in it, corner to corner.
        let socket = Crank.socket
        let corner = (socket.short * socket.short + socket.long * socket.long).squareRoot() / 2
        var a1Face = GearLabels.Face(mesh: a1, spec: Crank.a1, radius: Crank.a1.tipRadius, clearOf: max(Crank.axleRadius, corner))
        a1Face.faces = [true]
        gearFaces = [a1Face]
        let span = Crank.axleSpan
        axle = try renderer.upload(ShaftShape.mesh(radius: Crank.axleRadius, length: span.upperBound - span.lowerBound))
        axleEnd = try renderer.upload(PlateShape.mesh(minX: -socket.short / 2, maxX: socket.short / 2,
                                                      minY: -socket.long / 2, maxY: socket.long / 2, thickness: Crank.a1.thickness))
        knob = try renderer.upload(ShaftShape.mesh(radius: Crank.knobRadius, length: Crank.knobThickness))
        grip = try renderer.upload(PlateShape.mesh(minX: -Crank.gripLength / 2, maxX: Crank.gripLength / 2,
                                                   minY: -Crank.gripWidth / 2, maxY: Crank.gripWidth / 2,
                                                   thickness: Crank.gripHeight))
    }

    /// Where a part on a1's axle stands at `moment`: its own frame turned so +z points at b1's
    /// center (world −x) and +y up the front (world +z), then spun by a1's angle and moved `out`
    /// from b1's axis, and `along` its own axis. In its own frame each part has its axis along z,
    /// a1's teeth rising towards +z and tooth 0 at +y; so a turn counterclockwise about its own z
    /// is clockwise seen from the right, as `Crank.angle` counts, and with a1 unturned tooth 24 is
    /// at the bottom, where the teeth meet b1's.
    nonisolated static func placement(out: Double, along: Double = 0, at moment: Moment) -> simd_float4x4 {
        let facingB1 = simd_float4x4(columns: (SIMD4(0, -1, 0, 0), SIMD4(0, 0, 1, 0), SIMD4(-1, 0, 0, 0), SIMD4(0, 0, 0, 1)))
        let spin = simd_float4x4(simd_quatf(angle: Float(Crank.angle(at: moment)), axis: [0, 0, 1]))
        var place = facingB1 * spin
        place.columns.3 = SIMD4(Float(out), 0, Float(Crank.a1Center.front), 1)
        var shift = matrix_identity_float4x4
        shift.columns.3 = SIMD4(0, 0, Float(along), 1)
        return place * shift
    }

    func items(at moment: Moment) -> [ScenePart] {
        let span = Crank.axleSpan
        let knobMiddle = span.upperBound + Crank.knobThickness / 2
        // The grip stands out from the knob's outer face: its own −z, since +z points at b1.
        let gripOut = -(Crank.knobThickness / 2 + Crank.gripHeight / 2)
        return [
            ScenePart(DrawItem(mesh: a1, transform: Self.placement(out: Crank.a1Center.out, at: moment), material: .bronze),
                      "a1"),
            ScenePart(DrawItem(mesh: axle, transform: Self.placement(out: (span.lowerBound + span.upperBound) / 2, at: moment),
                               material: .bronze), "crank axle"),
            // The axle's rectangular end in a1's socket, turning with it.
            ScenePart(DrawItem(mesh: axleEnd, transform: Self.placement(out: Crank.a1Center.out, at: moment), material: .bronze),
                      "crank axle"),
            ScenePart(DrawItem(mesh: knob, transform: Self.placement(out: knobMiddle, at: moment), material: .paleBronze),
                      "crank knob"),
            ScenePart(DrawItem(mesh: grip, transform: Self.placement(out: knobMiddle, along: gripOut, at: moment), material: .paleBronze),
                      "crank knob"),
        ]
    }
}
