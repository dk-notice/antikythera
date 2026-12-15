import Foundation
import Geometry
import Mechanism
@testable import Scene
import Testing

/// The Moon's phase device as drawn (step 16a): q1's teeth mesh b0's, and the phase sphere turns
/// with q1 on its axle; and Carman & Di Cocco's gears in b0's stead (step 43).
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
        let dial = try FrontDial(meshes: MeshList())
        var options = ReconstructionOptions.standard
        options.calendarRing = ring
        let q1 = FrontGearing.q1, b0 = FrontGearing.gear("b0").spec
        // q1's tips in its own frame (`CrownGearShape`): tooth k's at 90° + k · 18° counterclockwise
        // from +x, where b0 meets them (`b0BelowAxle`), one tooth depth above its face.
        let band = FrontDialLayout.b0BelowAxle, tipHeight = q1.thickness / 2 + 2 * q1.module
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
    /// its rod, q1 and b0 all stand `phaseRodRise` above the disc's inside face, and with the
    /// arbor behind the disc `phaseArborSunk` (step 50), so they differ by the two,
    /// on a drum and a rod of other shapes, while the drum, its spacer and the Moon pointer stay
    /// where they are. The rod is its own part, hypothetical; the arbor behind is reconstructed.
    @Test func theRodOnTheFrontLiftsTheSphereAndItsGearing() throws {
        let scene = try SharedScene.get()
        let rod = scene.parts(at: Epoch.moment, options: .standard)
        let behind = scene.parts(at: Epoch.moment, options: ReconstructionOptions(moonCylinder: .arborBehind))
        func part(_ name: String, in items: [ScenePart]) throws -> DrawItem { try #require(items.first { $0.name == name }).item }
        func depth(_ item: DrawItem) -> Double { Double(item.transform.columns.3.z) }
        let pairs = [("Moon phase sphere", "Moon phase sphere"), ("q1", "q1"), ("b0", "b0"), (Connections.phaseRod, "Moon phase sphere arbor")]
        for (onFront, atBack) in pairs {
            let rise = depth(try part(onFront, in: rod)) - depth(try part(atBack, in: behind))
            let expected = FrontDialLayout.phaseAxleRise(.rodOnFront) - FrontDialLayout.phaseAxleRise(.arborBehind)
            #expect(abs(rise - expected) < 1e-4, "\(onFront) \(rise) mm higher")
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

    /// Hiding the Moon phase cylinder (owner, 2026-12-15) takes exactly the drum, its spacer and
    /// the Earth's dome on it, and leaves the phase gearing where it was, under each phase gearing
    /// and with the sphere on the rod or behind the disc.
    @Test(arguments: [ReconstructionOptions.standard, ReconstructionOptions(moonCylinder: .arborBehind),
                      ReconstructionOptions(moonPhase: .carmanDiCocco(sunDistanceInMoonDistances: ReconstructionOptions.aristarchusDistanceRatio))])
    func hidingTheCylinderShowsThePhaseGearing(_ options: ReconstructionOptions) throws {
        let scene = try SharedScene.get()
        var plates = Plate.shownByDefault
        let shown = scene.parts(at: Epoch.moment, plates: plates, options: options)
        plates.remove(.moonCylinder)
        let hidden = scene.parts(at: Epoch.moment, plates: plates, options: options)
        let gone = Set(shown.map(\.name)).subtracting(hidden.map(\.name))
        #expect(gone == ["Moon phase cylinder", "Moon phase cylinder spacer", "Earth's dome"])
        #expect(shown.count - hidden.count == 3)
        for part in hidden {
            #expect(shown.contains { $0.name == part.name && $0.item.transform == part.item.transform }, "\(part.name) moved")
        }
        #expect(hidden.contains { $0.name == "q1" } && hidden.contains { $0.name == "Moon phase sphere" })
        #expect(hidden.contains { $0.name == "Moon pointer" })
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
        // The hole is turned 19.5° (step 50), so it reaches out by half its side times cos + sin.
        let turn = L.moonCylinderSquareHoleTurn * .pi / 180
        #expect(opening.along.lowerBound - L.moonCylinderSquareHole / 2 * (cos(turn) + sin(turn)) > 0.5)
        #expect(L.moonCheeksAlong.lowerBound - opening.along.upperBound > 0.5)
        // The holders, the cheeks' outer ends, stop short of the sphere's hole.
        #expect(L.moonSphereRadiusOut - L.moonSphereHoleDiameter / 2 - L.moonHoldersAlong.upperBound >= 0.1 - 1e-9)
        #expect(L.moonHoldersAlong.upperBound - L.moonCheekPinAlong > L.moonCheekPinRadius, "the pin inside the holders")
        #expect(L.moonCheekHeight < L.moonCylinderRimHeight)
        #expect(L.moonPointer.from > rimInside && L.moonPointer.from < L.moonCylinderRadius)
        #expect(L.moonPointer.thickness <= L.moonCylinderDiscThickness)
    }

    // MARK: Carman & Di Cocco's gears (step 43)

    static func carman(_ cylinder: ReconstructionOptions.MoonCylinder) -> ReconstructionOptions {
        ReconstructionOptions(moonPhase: .carmanDiCocco(sunDistanceInMoonDistances: ReconstructionOptions.aristarchusDistanceRatio),
                              moonCylinder: cylinder)
    }

    /// Carman & Di Cocco's gears mesh as drawn, in both arrangements, at 60 dates: where the
    /// input gear's teeth meet the pin gear's on the line of their centers, a tip of one faces a
    /// gap of the other; the pin stands in the slot gear's slot, on its tooth 0's line; and each
    /// tip of q1 in mesh, turned round with its teeth towards the sphere, reaches between the
    /// slot gear's root and pitch circles in a gap between two of its teeth.
    @Test(arguments: FrontDial.cylinders)
    func carmanDiCoccosGearsMesh(_ cylinder: ReconstructionOptions.MoonCylinder) throws {
        typealias A = MoonPhaseAnomaly
        let scene = try SharedScene.get(), options = Self.carman(cylinder)
        let q1 = FrontGearing.q1, slotSpec = A.slotGearSpec
        let band = FrontDialLayout.b0BelowAxle, tipHeight = q1.thickness / 2 + 2 * q1.module
        let tips = (0..<q1.teeth).map { k -> SIMD4<Float> in
            let a = Double.pi / 2 + 2 * Double.pi * Double(k) / Double(q1.teeth)
            return SIMD4(Float(band * cos(a)), Float(band * sin(a)), Float(tipHeight), 1)
        }
        // A flat gear's center, and its tooth 0's direction clockwise from 12, as drawn.
        func center(_ t: Transform) -> SIMD2<Double> { SIMD2(Double(t.columns.3.x), Double(t.columns.3.y)) }
        func tooth0(_ t: Transform) -> Double { let d = t * SIMD4(0, 1, 0, 0); return atan2(Double(d.x), Double(d.y)) }
        func fraction(_ x: Double) -> Double { x - x.rounded(.down) }
        var checked = 0
        for moment in Self.moments {
            let items = scene.parts(at: moment, options: options)
            func place(_ name: String) throws -> Transform { try #require(items.first { $0.name == name }, "\(name)").item.transform }
            let input = try place(A.inputGear), pinGear = try place(A.pinGear), slotGear = try place(A.slotGear)
            // The input gear's teeth past the line of centers and the pin gear's past it the
            // other way add to half a tooth: tip to gap (`BackGearAngles.meshingAngle`).
            let between = center(pinGear) - center(input), line = atan2(between.x, between.y)
            let teeth = Double(A.inputGearSpec.teeth) / (2 * .pi)
            let meshing = fraction((tooth0(input) - line) * teeth + (tooth0(pinGear) - line - .pi) * teeth)
            #expect(abs(meshing - 0.5) < 0.02, "the input and pin gears' teeth \(meshing) of a tooth apart at \(moment)")
            // The pin, in the slot gear's own frame: on tooth 0's line, inside the slot.
            let pin = slotGear.inverse * (try place(A.pin)).columns.3
            #expect(abs(Double(pin.x)) < 1e-3, "the pin \(pin.x) mm off the slot's middle")
            #expect(A.slot.contains(Double(pin.y) - A.pinRadius) && A.slot.contains(Double(pin.y) + A.pinRadius))
            // q1's tips in the slot gear's frame.
            let q1Place = slotGear.inverse * (try place("q1"))
            let towardsCenter = slotGear.inverse * SIMD4(0, 0, slotGear.columns.3.z, 1)
            let centerAngle = atan2(Double(towardsCenter.x), Double(towardsCenter.y))
            var inMesh = 0
            for tip in tips {
                let p = q1Place * tip
                let angle = atan2(Double(p.x), Double(p.y))
                guard abs(Double(p.z)) < slotSpec.thickness / 2,
                      abs((angle - centerAngle).remainder(dividingBy: 2 * .pi)) < 2 * .pi / Double(slotSpec.teeth) else { continue }
                let r = (Double(p.x) * Double(p.x) + Double(p.y) * Double(p.y)).squareRoot()
                #expect(r > slotSpec.rootRadius - 0.05 && r < slotSpec.pitchRadius, "q1's tip \(r) mm from the slot gear's axis")
                let inTeeth = fraction(angle / (2 * .pi) * Double(slotSpec.teeth))  // 0 at a tip, ½ in a gap
                #expect(inTeeth > 0.4 && inTeeth < 0.6, "q1's tip at \(inTeeth) of a tooth from the slot gear's at \(moment)")
                inMesh += 1
            }
            #expect(inMesh >= 1, "no tip of q1 in mesh at \(moment)")
            checked += inMesh
        }
        #expect(checked >= 60)
    }

    /// What the setting draws, in both arrangements: the three gears, the pin (iron, step 61) and
    /// the stud's two lengths, pale as hypothetical parts, with the bridge only where the drum has cheeks; q1,
    /// still Fragment C's, nearer the center; no b0; the mean Sun's tube up to the input gear;
    /// the slot gear over the pin gear, both between the disc and the rim's edge.
    @Test(arguments: FrontDial.cylinders)
    func carmanDiCoccosGearsAreDrawnInsideTheCylinder(_ cylinder: ReconstructionOptions.MoonCylinder) throws {
        typealias A = MoonPhaseAnomaly
        let items = try SharedScene.get().parts(at: Epoch.moment, options: Self.carman(cylinder))
        func all(_ name: String) -> [DrawItem] { items.filter { $0.name == name }.map(\.item) }
        func depth(_ name: String) throws -> Double { Double(try #require(all(name).first, "\(name)").transform.columns.3.z) }
        for name in [A.inputGear, A.pinGear, A.slotGear] {
            #expect(all(name).count == 1 && all(name)[0].material == .paleBronze, "\(name)")
            #expect(Connections.evidence(of: name) == .hypothetical)
        }
        #expect(all(A.pin).count == 1 && all(A.pin)[0].material == .paleIron && Connections.evidence(of: A.pin) == .hypothetical)
        #expect(all(A.stud).count == 2 && all(A.bridge).count == (cylinder == .arborBehind ? 1 : 0) && all("b0").isEmpty)
        #expect(Connections.evidence(of: A.stud) == .hypothetical && Connections.evidence(of: A.bridge) == .hypothetical)
        #expect(all("q1").count == 1 && all("q1")[0].material == .bronze && Connections.evidence(of: "q1") == .survives)
        let q1 = all("q1")[0].transform.columns.3
        #expect(abs(Double(length(SIMD2(q1.x, q1.y))) - A.q1Out) < 1e-4)
        let inside = try depth("Moon phase cylinder"), half = A.thickness / 2
        #expect(try depth(A.inputGear) == depth(A.pinGear))
        #expect(try depth(A.slotGear) - depth(A.pinGear) > 2 * half)
        #expect(try inside - (depth(A.slotGear) + half) > FrontDial.gap - 1e-4, "the slot gear under the disc")
        #expect(try depth(A.pinGear) - half > inside - FrontDialLayout.moonCylinderRimHeight, "the pin gear above the rim's edge")
        let tube = try #require(all(Connections.tube(.meanSun)).first).transform
        #expect(abs(Double(tube.columns.3.z + tube.columns.2.z / 2) - (try depth(A.inputGear))) < 1e-4, "the tube ends in the input gear")
        // The stud hangs from the disc's back, or from the bridge on the cheeks.
        let studTop = all(A.stud).map { Double($0.transform.columns.3.z) }.max()! + (FrontDial.anomalyStudTop(cylinder) - FrontDial.anomalyStudStep) / 2
        let holder = cylinder == .rodOnFront ? inside : try depth(A.bridge) - A.bridgeThickness / 2
        #expect(abs(studTop - holder) < 1e-4, "the stud's top \(studTop - holder) mm from what holds it")
    }
}
