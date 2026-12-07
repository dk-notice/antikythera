import Testing
@testable import AntikytheraApp
import Mechanism
import Renderer

/// The front dial's parts lie in layers front to back (`FrontDial`). Each turns about the center
/// on its own, so two parts can meet only if their depths overlap where their reaches do: each
/// layer must be clear of the next, at every date, with every combination of the optional
/// pointers (the 354 ring's lunar-day pointer, the Dragon Hand).
@MainActor @Suite struct FrontDialStackTests {
    /// A part's depth from its back to its front, in millimeters.
    struct Layer {
        let name: String
        let back: Double
        let front: Double
    }

    static func layers(lunarDay: Bool, dragonHand: Bool) -> [Layer] {
        let lifts = FrontDial.lifts(lunarDay: lunarDay, dragonHand: dragonHand)
        func centered(_ name: String, _ middle: Double, _ thickness: Double) -> Layer {
            Layer(name: name, back: middle - thickness / 2, front: middle + thickness / 2)
        }
        let mercuryFace = FrontDial.discMiddle("mercury") + FrontDial.discThickness / 2
        var layers = [Layer(name: "highest stone", back: mercuryFace, front: mercuryFace + FrontDialLayout.stoneHeight),
                      centered("date pointer", FrontDial.dateMiddle, FrontDialLayout.datePointer.thickness)]
        if lunarDay { layers.append(centered("lunar-day pointer", FrontDial.lunarDayMiddle, FrontDialLayout.lunarDayPointer.thickness)) }
        if dragonHand {
            layers.append(centered("dragon hand", FrontDial.dragonMiddle + lifts.dragonHand, FrontDialLayout.dragonHand.thickness))
        }
        // The golden sphere sits on the Sun's pointer: one part, from the pointer's back to the sphere's top.
        let sun = centered("sun pointer", FrontDial.sunMiddle + lifts.sunAndMoon, FrontDialLayout.sunPointer.thickness)
        let sphere = centered("golden sphere", FrontDial.sunSphereMiddle + lifts.sunAndMoon, FrontDialLayout.sunSphereDiameter)
        layers.append(Layer(name: "sun pointer and golden sphere", back: sun.back, front: sphere.front))
        layers.append(centered("moon pointer", FrontDial.moonMiddle + lifts.sunAndMoon, FrontDialLayout.moonPointer.thickness))
        return layers
    }

    /// Every layer at least a gap clear of the one below it, in each of the four combinations; the
    /// stones lie on the frontmost ring, with every other ring's stones lower.
    @Test(arguments: [(false, false), (true, false), (false, true), (true, true)])
    func layersAreClearOfEachOther(_ fitted: (lunarDay: Bool, dragonHand: Bool)) {
        let layers = Self.layers(lunarDay: fitted.lunarDay, dragonHand: fitted.dragonHand)
        for (lower, upper) in zip(layers, layers.dropFirst()) {
            #expect(upper.back - lower.front > FrontDial.gap - 1e-9, "\(upper.name) over \(lower.name)")
        }
        #expect(FrontDial.displayOrder.last == "mercury")
    }

    /// With neither optional pointer, the Sun's and Moon's parts aren't lifted, so the default
    /// picture is unchanged by the switches' existence.
    @Test func defaultStackIsNotLifted() {
        let lifts = FrontDial.lifts(lunarDay: false, dragonHand: false)
        #expect(lifts.dragonHand == 0 && lifts.sunAndMoon == 0)
    }

    /// The Dragon Hand and the eclipse-limit triangles are drawn only when the hand is fitted: the
    /// hand and the nodes' tube that carries it with the pointers, the triangles with the plate.
    @Test func handAndTrianglesOnlyWhenFitted() throws {
        let dial = try FrontDial(renderer: try FrameRenderer())
        let moment = try #require(CalendarDate("-204-12-20T00:54")).moment
        var fitted = ReconstructionOptions.standard
        fitted.dragonHand = true
        #expect(dial.items(at: moment, options: fitted).count == dial.items(at: moment, options: .standard).count + 2)
        #expect(dial.plateItems(at: moment, options: fitted).count == dial.plateItems(at: moment, options: .standard).count + 1)
    }

    /// b0 sits under the Moon pointer, meshing q1, and clears the parts on the central axis below
    /// it, the lunar-day pointer's hub and the Dragon Hand's, with either fitted.
    @Test(arguments: [(false, false), (true, false), (false, true), (true, true)])
    func b0ClearsTheHubsBelowIt(_ fitted: (lunarDay: Bool, dragonHand: Bool)) {
        let lifts = FrontDial.lifts(lunarDay: fitted.lunarDay, dragonHand: fitted.dragonHand)
        let b0Bottom = FrontDial.b0Middle + lifts.sunAndMoon - FrontGearing.gear("b0").spec.thickness / 2
        var below = FrontDial.dateMiddle + FrontDialLayout.datePointer.thickness / 2
        if fitted.lunarDay { below = FrontDial.lunarDayMiddle + FrontDialLayout.lunarDayPointer.thickness / 2 }
        if fitted.dragonHand { below = FrontDial.dragonMiddle + lifts.dragonHand + FrontDialLayout.dragonHand.thickness / 2 }
        #expect(b0Bottom - below > FrontDial.gap - 1e-9, "b0 \(b0Bottom - below) mm above the hub below it")
        // b0's top stays under the Moon pointer's hub.
        let b0Top = FrontDial.b0Middle + FrontGearing.gear("b0").spec.thickness / 2
        #expect(b0Top < FrontDial.moonMiddle - FrontDialLayout.moonPointer.thickness / 2)
    }
}
