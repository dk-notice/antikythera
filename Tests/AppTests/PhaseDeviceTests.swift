import Foundation
import Geometry
import Mechanism
import Renderer
import Testing
import simd
@testable import AntikytheraApp

/// The Moon's phase device as drawn (step 16a): q1's teeth mesh b0's, and the phase sphere turns
/// with q1 on its axle.
@MainActor @Suite struct PhaseDeviceTests {
    /// 60 moments from 500 BC to about AD 1100.
    static let moments: [Moment] = {
        let start = CalendarDate("-499-01-01")!.moment
        return (0..<60).map { start.adding(days: Fraction(Int128($0) * 9_734_513, 1000)) }
    }()

    /// Every tip of q1 in mesh, within b0's thickness and a tooth of b0 either side of the Moon
    /// pointer, reaches between b0's root and pitch circles and sits in a gap between two of its teeth, at
    /// 60 dates, with the default stack and with the 354 ring's pointer lifting it. Each tip is
    /// taken at the middle of q1's band of teeth, where b0's pitch circle meets it.
    @Test(arguments: [ReconstructionOptions.CalendarRingKind.egyptian365, .lunar354])
    func q1sTipsSitInB0sGaps(_ ring: ReconstructionOptions.CalendarRingKind) throws {
        let dial = try FrontDial(renderer: try FrameRenderer())
        var options = ReconstructionOptions.standard
        options.calendarRing = ring
        let q1 = FrontGearing.q1, b0 = FrontGearing.gear("b0").spec
        // q1's tips in its own frame (`CrownGearShape`): tooth k's at 90° + k · 18° counterclockwise
        // from +x, on the band's middle, one tooth depth above its face.
        let band = q1.tipRadius - FrontDialLayout.q1FaceWidth / 2, tipHeight = q1.thickness / 2 + 2 * q1.module
        let tips = (0..<q1.teeth).map { k -> SIMD4<Float> in
            let a = Double.pi / 2 + 2 * Double.pi * Double(k) / Double(q1.teeth)
            return SIMD4(Float(band * cos(a)), Float(band * sin(a)), Float(tipHeight), 1)
        }
        var checked = 0
        for moment in Self.moments {
            let items = dial.items(at: moment, options: options)
            let q1Place = try #require(items.first { $0.name == "q1" }).item.transform
            let b0Place = try #require(items.first { $0.name == "b0" }).item.transform
            let b0Middle = Double(b0Place.columns.3.z)
            // b0's tooth 0, unturned along +y, is turned to this angle, clockwise from 12.
            let tooth0 = b0Place * SIMD4(0, 1, 0, 0)
            let b0Angle = atan2(Double(tooth0.x), Double(tooth0.y))
            let pointer = FrontDials(at: moment, options: options).moonPointer * .pi / 180
            var inMesh = 0
            for tip in tips {
                let p = q1Place * tip
                let angle = atan2(Double(p.x), Double(p.y))
                // The tips in mesh: within b0's thickness and a tooth of b0 either side of the pointer.
                let fromPointer = (angle - pointer).remainder(dividingBy: 2 * .pi)
                guard abs(Double(p.z) - b0Middle) < b0.thickness / 2, abs(fromPointer) < 2 * .pi / Double(b0.teeth) else { continue }
                let r = (Double(p.x) * Double(p.x) + Double(p.y) * Double(p.y)).squareRoot()
                #expect(r > b0.rootRadius - 0.05 && r < b0.pitchRadius, "q1's tip between b0's root and pitch circles: \(r) mm out")
                let phase = ((angle - b0Angle) / (2 * .pi) * Double(b0.teeth)).truncatingRemainder(dividingBy: 1)
                let inTeeth = phase < 0 ? phase + 1 : phase  // 0 at one of b0's tips, ½ in a gap
                #expect(inTeeth > 0.4 && inTeeth < 0.6, "q1's tip at \(inTeeth) of a tooth from b0's at \(moment)")
                inMesh += 1
            }
            #expect(inMesh >= 1, "no tip of q1 in mesh at \(moment)")
            checked += inMesh
        }
        #expect(checked >= 60)
    }

    /// The sphere is fixed on q1's axle: q1's turn, set by b0's teeth, and the sphere's, set by the
    /// Moon's phase (`FrontDials.moonPhase`), keep the same difference at every date. Seen along the
    /// pointer from the center, q1 turns counterclockwise by its spin and the sphere clockwise by
    /// the phase, so the two turns about the axle add to a constant.
    @Test func sphereTurnsWithQ1() {
        let sums = Self.moments.map { moment in
            let dials = FrontDials(at: moment)
            let b0 = FrontGearAngles.angle(of: "b0", at: moment) * 180 / .pi
            return FrontDial.q1Spin(b0: b0, moonPointer: dials.moonPointer) + dials.moonPhase
        }
        for sum in sums {
            let apart = abs((sum - sums[0]).remainder(dividingBy: 360))
            #expect(apart < 1e-6, "q1 and the sphere \(apart)° apart from where they started")
        }
    }

    /// The cylinder's two arrangements as drawn (step 41): with the rod on the front the sphere,
    /// its rod, q1 and b0 all stand `phaseRodRise` higher than with the arbor behind the disc,
    /// on a drum and a rod of other shapes, while the drum, its spacer and the Moon pointer stay
    /// where they are. The rod is its own part, hypothetical; the arbor behind is reconstructed.
    @Test func theRodOnTheFrontLiftsTheSphereAndItsGearing() throws {
        let dial = try FrontDial(renderer: try FrameRenderer())
        let rod = dial.items(at: Epoch.moment, options: .standard)
        let behind = dial.items(at: Epoch.moment, options: ReconstructionOptions(moonCylinder: .arborBehind))
        func part(_ name: String, in items: [ScenePart]) throws -> DrawItem { try #require(items.first { $0.name == name }).item }
        func depth(_ item: DrawItem) -> Double { Double(item.transform.columns.3.z) }
        let pairs = [("Moon phase sphere", "Moon phase sphere"), ("q1", "q1"), ("b0", "b0"), (Connections.phaseRod, "Moon phase sphere arbor")]
        for (onFront, atBack) in pairs {
            let rise = depth(try part(onFront, in: rod)) - depth(try part(atBack, in: behind))
            #expect(abs(rise - FrontDialLayout.phaseRodRise) < 1e-4, "\(onFront) \(rise) mm higher")
        }
        #expect(abs(FrontDialLayout.phaseRodRise - 3.85) < 1e-9)
        for name in ["Moon phase cylinder", "Moon phase cylinder spacer", "Moon pointer"] {
            #expect(try part(name, in: rod).transform == part(name, in: behind).transform, "\(name)")
        }
        #expect(try part("Moon phase cylinder", in: rod).mesh != part("Moon phase cylinder", in: behind).mesh)
        #expect(try part(Connections.phaseRod, in: rod).mesh != part("Moon phase sphere arbor", in: behind).mesh)
        #expect(!rod.contains { $0.name == "Moon phase sphere arbor" } && !behind.contains { $0.name == Connections.phaseRod })
        #expect(Connections.evidence(of: Connections.phaseRod) == .hypothetical)
        #expect(Connections.evidence(of: "Moon phase sphere arbor") == .reconstructed)
        #expect(Connections.evidence(of: "Moon phase cylinder") == .survives)
    }

    /// The Moon phase cylinder as Fragment C has it [W2006 p.326]: the sphere's hole touches the
    /// rim's inner face, and the sphere turns in it; the arbor runs from q1 to the sphere's
    /// center, between the cheeks; q1 turns in its rectangular hole, which lies between the
    /// squared hole at the center and the cheeks; the cheeks lie between q1's hole and the
    /// sphere's; the Moon pointer starts in the rim's wall.
    @Test func q1AndTheSphereTurnInTheirOpenings() {
        typealias L = FrontDialLayout
        let q1 = FrontGearing.q1, opening = L.q1Opening, axle = L.phaseAxleSpan
        let rimInside = L.moonCylinderRadius - L.moonCylinderWall
        // The 7.6 mm hole touches the inner face of a 60 mm rim 1 mm thick: its center 25.2 mm out.
        #expect(abs(L.moonSphereRadiusOut - 25.2) < 1e-9, "the hole touches the rim")
        #expect(L.moonSphereDiameter < L.moonSphereHoleDiameter)
        #expect(axle.lowerBound > opening.along.lowerBound && axle.lowerBound < L.q1Out)
        #expect(axle.upperBound == L.moonSphereRadiusOut)
        #expect(L.phaseAxleRadius < L.moonCheekGap / 2, "the arbor between the cheeks")
        // q1's disc and teeth across the radius and along it, inside the hole with room to turn.
        #expect(q1.tipRadius < opening.halfWidth)
        #expect(L.q1Out - q1.thickness / 2 - 2 * q1.module > opening.along.lowerBound)
        #expect(L.q1Out + q1.thickness / 2 < opening.along.upperBound)
        // The squared hole, on the arbor's squared end, is the arbor's size corner to corner
        // [W2006 p.328], and clear of q1's hole.
        let diagonal = L.moonCylinderSquareHole * 2.0.squareRoot()
        #expect(abs(diagonal - 2 * BackLayout.centralArborRadius) < 0.5)
        #expect(opening.along.lowerBound - L.moonCylinderSquareHole / 2 > 0.5)
        #expect(L.moonCheeksAlong.lowerBound - opening.along.upperBound > 0.5)
        #expect(L.moonSphereRadiusOut - L.moonSphereHoleDiameter / 2 - L.moonCheeksAlong.upperBound > 0.5)
        #expect(L.moonCheekHeight < L.moonCylinderRimHeight)
        #expect(L.moonPointer.from > rimInside && L.moonPointer.from < L.moonCylinderRadius)
        #expect(L.moonPointer.thickness <= L.moonCylinderDiscThickness)
    }
}
