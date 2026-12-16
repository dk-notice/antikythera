import Foundation
import Testing
@testable import AntikytheraApp
import Mechanism
import Scene

/// The window's camera moves (step 79b, the web's since step 78): a view eases there over
/// 0.6 s and a drag stops it where it has got to; Explode and an opening cut turn the camera 35°
/// from a face seen straight on, towards the cut's side. Timed by the window's clock, no frame drawn.
@MainActor @Suite struct CameraMoveTests {
    static func viewer(_ view: OrbitCamera.View) throws -> (Viewer, (Duration) -> Void) {
        let (renderer, scene) = try SharedScene.get()
        let viewer = Viewer(renderer: renderer, scene: scene, moment: Epoch.moment, view: view)
        var now = ContinuousClock.now
        viewer.clock = { now }
        return (viewer, { now += $0 })
    }

    @Test func aViewEasesThereAndADragStopsIt() throws {
        let (viewer, wait) = try Self.viewer(.front)
        _ = try viewer.perform(.view(.back))
        #expect(viewer.camera == OrbitCamera(.back) && viewer.shownCamera == OrbitCamera(.front) && viewer.isMoving)
        wait(.milliseconds(300))
        let halfway = viewer.shownCamera
        #expect(abs(abs(halfway.yaw) - .pi / 2) < 1e-9)  // smoothstep's middle, the short way round
        // A drag starts from where the move has got to, and the move stops there.
        _ = try viewer.perform(.camera(viewer.shownCamera.dragged(dx: 10, dy: 0)))
        wait(.milliseconds(300))
        #expect(viewer.shownCamera == halfway.dragged(dx: 10, dy: 0) && !viewer.isMoving)
        _ = try viewer.perform(.view(.threeQuarter))
        wait(.milliseconds(600))
        #expect(viewer.shownCamera == OrbitCamera(.threeQuarter) && !viewer.isMoving)
    }

    @Test func explodeAndAnOpeningCutTurnFromAFace() throws {
        let (front, _) = try Self.viewer(.front)
        _ = try front.perform(.explode(ExplodedView(amount: 1)))
        #expect(front.camera.yaw == OrbitCamera.faceTurn)
        _ = try front.perform(.explode(ExplodedView(amount: 0.5)))  // already apart: no further turn
        #expect(front.camera.yaw == OrbitCamera.faceTurn)

        let (back, _) = try Self.viewer(.back)
        _ = try back.perform(.cutaway(kind: .half, angle: 270, open: nil))  // the wedge away from the crank
        #expect(abs(back.camera.yaw - (-Double.pi + OrbitCamera.faceTurn)) < 1e-12)
        let (backToCrank, _) = try Self.viewer(.back)
        _ = try backToCrank.perform(.cutaway(kind: .half, angle: 90, open: nil))
        #expect(abs(backToCrank.camera.yaw - (Double.pi - OrbitCamera.faceTurn)) < 1e-12)

        let (angled, _) = try Self.viewer(.threeQuarter)  // not straight on: stays
        _ = try angled.perform(.explode(ExplodedView(amount: 1)))
        #expect(angled.camera == OrbitCamera(.threeQuarter))
    }
}

/// The Moments through the window (step 79b): `moment` moves the date only, as on the web;
/// `jump` runs a whole line, as the Moments menu does, keeping nothing for the next launch;
/// `moments` lists them. Every line's commands are the window's own words.
@MainActor @Suite struct MomentsCommandTests {
    @Test func everyLineIsMadeOfTheWindowsCommands() {
        for line in MomentLine.all {
            for text in line.commands { #expect((try? ControlCommand.parse(text).get()) != nil, "\(line.name): \(text)") }
        }
    }

    @Test func momentAndJumpGoWhereMechanismFindsThem() throws {
        let (renderer, scene) = try SharedScene.get()
        let start = CalendarDate("2026-12-15")!.moment
        let viewer = Viewer(renderer: renderer, scene: scene, moment: start, view: .front)
        let store = SavedSettingsTests.Store()
        viewer.savedSettings = store.saved
        func run(_ line: String) throws -> String { try viewer.perform(ControlCommand.parse(line).get()) }

        _ = try run("moment full-moon")
        #expect(viewer.moment == NotableMoment.fullMoon.next(after: start) && viewer.camera == OrbitCamera(.front))
        viewer.moment = start
        _ = try run("jump lunar-eclipse")
        #expect(viewer.moment == NotableMoment.lunarEclipse.next(after: start) && viewer.camera == OrbitCamera(.back))
        _ = try run("jump moon-motion")
        #expect(viewer.plates == Plate.Layers.gears.plates(seenFromBack: true) && viewer.running?.daysPerSecond == Fraction(1))
        _ = try run("stop")
        _ = try run("jump epoch")
        #expect(viewer.moment == Epoch.moment && viewer.options.time == .faithful)
        #expect(store.saved.arguments(except: []).isEmpty)  // a jump, not a choice: nothing kept

        // Today goes Live (step 79c); re-anchored, the time is re-anchored to the moment it shows.
        _ = try run("anchor 2026-12-15")
        _ = try run("jump today")
        #expect(viewer.live && viewer.options.time == .reanchored(Anchoring.reanchor(at: viewer.moment)))
        #expect(viewer.moments.count == MomentLine.all.count)

        let list = try run("moments")
        #expect(list.split(separator: "\n").count == MomentLine.all.count && list.hasPrefix("today: Today\n"))
        #expect(throws: CommandError.self) { try run("jump sirius") }
    }
}
