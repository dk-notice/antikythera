import Testing
@testable import AntikytheraApp
import Mechanism

/// The window draws on every display refresh only while its picture changes by itself
/// (`Viewer.isMoving`), and otherwise only when something it shows changes (light session,
/// 2026-12-13; it once drew 120 times a second while nothing moved). Timed by the test's own
/// clock, moved by hand.
@MainActor @Suite struct IdleWindowTests {
    /// Moving while the date runs and while the exploded view, the cutaway or a camera move
    /// eases; still before, between and after, and while the date or a setting merely changes.
    @Test func movingOnlyWhileRunningOrEasing() throws {
        let (renderer, scene) = try SharedScene.get()
        let viewer = Viewer(renderer: renderer, scene: scene, moment: Epoch.moment, view: .front)
        var now = ContinuousClock.now
        viewer.clock = { now }
        func run(_ line: String) throws { _ = try viewer.perform(ControlCommand.parse(line).get()) }

        #expect(!viewer.isMoving)
        for still in ["step 1 day", "labels on", "lettering english", "plates back"] {
            try run(still)
            #expect(!viewer.isMoving, "\(still)")
        }
        try run("run 10")
        now += .seconds(5)
        #expect(viewer.isMoving)
        try run("stop")
        #expect(!viewer.isMoving)

        try run("explode 1")
        #expect(viewer.isMoving)
        now += .milliseconds(900)
        #expect(viewer.isMoving)
        now += .milliseconds(200)
        #expect(!viewer.isMoving)

        try run("cutaway quarter")
        #expect(viewer.isMoving)
        now += .seconds(2)
        #expect(!viewer.isMoving)

        // A view eases there over 0.6 s (step 79b); a drag sets the camera at once.
        try run("view back")
        #expect(viewer.isMoving)
        now += .milliseconds(700)
        #expect(!viewer.isMoving)
        try run("camera 30 20 400")
        #expect(!viewer.isMoving)
    }
}
