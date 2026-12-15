import Foundation
import Testing
@testable import AntikytheraApp
import Mechanism
@testable import Scene
import Renderer
import simd

/// The exploded view through the window and the command line (step 19a): `explode` eases it,
/// `--explode` reaches pictures and movies, and it isn't kept between launches. Where each part
/// goes reads only the scene: SceneTests' `ExplodedViewTests`.
@MainActor @Suite struct ExplodedViewTests {
    static let later = CalendarDate(year: -100, month: 3, day: 1)!.moment

    /// `explode 1` eases the window apart over a second, timed by the window's clock: at once it
    /// still shows the parts assembled, halfway through it shows them on the way, after a second
    /// fully apart; `explode 0` brings them back frame for frame, and `defaults` assembles them.
    @Test func explodeCommandEasesTheWindowApart() throws {
        let (renderer, scene) = try SharedScene.get()
        let viewer = Viewer(renderer: renderer, scene: scene, moment: Self.later, view: .side)
        var now = ContinuousClock.now
        viewer.clock = { now }
        func frame() throws -> [UInt8] { try renderer.renderOffscreen(viewer.currentScene(), width: 160, height: 100).bgraBytes }
        func run(_ line: String) throws -> String { try viewer.perform(ControlCommand.parse(line).get()) }

        let assembled = try frame()
        #expect(try run("explode 1") == "explode 1")
        #expect(viewer.shownExploded.amount == 0)
        now += .milliseconds(500)
        #expect(viewer.shownExploded.amount > 0 && viewer.shownExploded.amount < 1)
        now += .milliseconds(600)
        #expect(viewer.shownExploded.amount == 1)
        let apart = try frame()
        #expect(apart != assembled)
        _ = try run("explode 0")
        now += .seconds(2)
        #expect(try frame() == assembled)
        _ = try run("explode 0.5")
        now += .seconds(2)
        _ = try run("defaults")
        #expect(viewer.exploded == .assembled && viewer.shownExploded == .assembled)
        for refused in ["explode", "explode 2", "explode -0.5", "explode 0:1", "explode apart", "explode nan"] {
            #expect(throws: CommandError.self, "\(refused)") { try ControlCommand.parse(refused).get() }
        }
    }

    /// `--render --explode 1` draws the parts apart; `--video --explode 0:1` comes apart over the
    /// movie, its first frame assembled and its last fully apart, as does `video … explode 0:1`;
    /// a ramp for a picture, an amount past 1 and `--explode` with anything else are refused.
    @Test func renderAndVideoTakeTheAmount() throws {
        func parse(_ text: String) -> Result<LaunchOptions, CommandError> { LaunchOptions.parse(text.split(separator: " ").map(String.init)) }
        let (renderer, scene) = try SharedScene.get()
        func frame(_ arguments: String) throws -> [UInt8] {
            try AntikytheraMain.frame(parse("--render a.png --date -100-03-01 --view side " + arguments).get(), width: 160, height: 100,
                                      renderer: renderer, scene: scene).bgraBytes
        }
        #expect(try frame("--explode 1") != frame(""))
        // Two 8-pass renders may differ by the GPU's rounding noise (`GPUNoise`).
        #expect(GPUNoise.sameUpToNoise(try frame("--explode 0"), try frame("")))

        guard case .video(let movie) = try parse("--video a.mp4 --from -204-05-12 --to -204-06-12 --explode 0:1").get().action else {
            Issue.record("not a video"); return
        }
        #expect(movie.exploded(ofFrame: 0) == ExplodedView(amount: 0))
        #expect(movie.exploded(ofFrame: movie.frameCount - 1) == ExplodedView(amount: 1))
        guard case .video(let still) = try parse("--video a.mp4 --from -204-05-12 --to -204-06-12").get().action else { return }
        #expect(still.exploded(ofFrame: still.frameCount - 1) == .assembled)
        guard case .video(let commanded, _) = try ControlCommand.parse("video /tmp/a.mp4 from -204-05-12 to -204-06-12 explode 1:0").get() else {
            Issue.record("not a video"); return
        }
        #expect(commanded.explode == Ramp(from: 1, to: 0))

        for refused in ["--render a.png --explode 0:1", "--render a.png --explode 1.5", "--readout --explode 1", "--explode 1",
                        "--render a.png --explode"] {
            guard case .failure = parse(refused) else { Issue.record("accepted: \(refused)"); continue }
        }
    }

    /// The window opens assembled however it was left (owner, 2026-12-08): `explode` saves nothing.
    @Test func explodedIsNotKeptBetweenLaunches() throws {
        let store = SavedSettingsTests.Store()
        let viewer = try SavedSettingsTests.viewer(saving: store)
        _ = try viewer.perform(.explode(ExplodedView(amount: 1)))
        #expect(store.defaults.persistentDomain(forName: store.name)?.isEmpty ?? true)
    }
}
