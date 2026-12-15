import Foundation
import Testing
@testable import AntikytheraApp
import Mechanism
@testable import Scene
import Renderer
import simd

/// The cutaway view in pictures, the window and the command line (step 19b). Closed meshes and
/// the solid axis read only the scene: SceneTests' `CutawayTests`.
@MainActor @Suite struct CutawayTests {
    static let later = ExplodedViewTests.later

    /// Cut faces show in the cut's own red, which nothing else drawn comes near: a picture of the
    /// whole machine cut in half has cut-colored pixels, the same picture uncut has none; cut but
    /// fully closed, it is the uncut picture exactly. Drawn in one pass, as the window draws: a
    /// still's shifted passes (step 59) blend the thin cut faces seen from the side with what is
    /// beside them, which halves the pixels left at the fill's own color.
    @Test func cutFacesShowOnlyWhereSomethingIsCut() throws {
        func parse(_ text: String) throws -> LaunchOptions { try LaunchOptions.parse(text.split(separator: " ").map(String.init)).get() }
        let (renderer, scene) = try SharedScene.get()
        func image(_ arguments: String) throws -> OffscreenImage {
            try AntikytheraMain.frame(parse("--render a.png --date -100-03-01 --view side " + arguments), width: 320, height: 200,
                                      renderer: renderer, scene: scene, passes: 1)
        }
        // Within a few levels of either fill, as a cut face's pixels away from its hatching lines
        // and edges are.
        let fills = [Cut.fillsSRGB.0, Cut.fillsSRGB.1].map { c in SIMD3<Int>((0..<3).map { Int((c[$0] * 255).rounded()) }) }
        func cutPixels(_ image: OffscreenImage) -> Int {
            var count = 0
            for y in 0..<image.height {
                for x in 0..<image.width {
                    let p = image.pixel(x: x, y: y)
                    let color = SIMD3(Int(p.red), Int(p.green), Int(p.blue))
                    if fills.contains(where: { fill in (0..<3).allSatisfy { abs(color[$0] - fill[$0]) <= 6 } }) { count += 1 }
                }
            }
            return count
        }
        let uncut = try image("")
        #expect(cutPixels(uncut) == 0)
        #expect(cutPixels(try image("--cutaway half")) > 1000)
        // Occlusion doesn't darken the fill away, and the cut faces don't need it to show.
        #expect(cutPixels(try image("--cutaway half --occlusion off")) > 1000)
        #expect(cutPixels(try image("--cutaway quarter --cut-angle 45 --plates none --colors evidence")) > 100)
        #expect(try image("--cutaway half --cut-open 0").bgraBytes == uncut.bgraBytes)
    }

    /// `cutaway quarter 45` eases the window open over a second by the window's clock, the kind
    /// and angle at once; `cutaway off` closes it frame for frame, keeping kind and angle, and
    /// `defaults` closes it; bad words, angles and amounts are refused.
    @Test func cutawayCommandEasesTheWindowOpen() throws {
        let (renderer, scene) = try SharedScene.get()
        let viewer = Viewer(renderer: renderer, scene: scene, moment: Self.later, view: .side)
        var now = ContinuousClock.now
        viewer.clock = { now }
        func frame() throws -> [UInt8] { try renderer.renderOffscreen(viewer.currentScene(), width: 160, height: 100).bgraBytes }
        func run(_ line: String) throws -> String { try viewer.perform(ControlCommand.parse(line).get()) }

        let closed = try frame()
        #expect(try run("cutaway quarter 45") == "cutaway quarter 45 1")
        #expect(viewer.shownCutaway.open == 0 && viewer.shownCutaway.kind == .quarter)
        now += .milliseconds(500)
        #expect(viewer.shownCutaway.open > 0 && viewer.shownCutaway.open < 1)
        now += .milliseconds(600)
        #expect(viewer.shownCutaway == Cutaway(kind: .quarter, angle: 45, open: 1))
        #expect(try frame() != closed)
        #expect(try run("cutaway half") == "cutaway half 45 1")
        #expect(try run("cutaway off") == "cutaway off")
        now += .seconds(2)
        #expect(viewer.cutaway == Cutaway(kind: .half, angle: 45, open: 0))
        #expect(try frame() == closed)
        #expect(try run("cutaway half 300 0.5") == "cutaway half 300 0.5")
        now += .seconds(2)
        _ = try run("defaults")
        #expect(viewer.cutaway == .closed && viewer.shownCutaway == .closed)
        for refused in ["cutaway", "cutaway sideways", "cutaway half 400", "cutaway half -10", "cutaway half 45 2",
                        "cutaway half 45 0:1", "cutaway off 45", "cutaway half 45 1 more"] {
            #expect(throws: CommandError.self, "\(refused)") { try ControlCommand.parse(refused).get() }
        }
    }

    /// `--render --cutaway` takes a kind, an angle and an amount open; `--video --cut-open 0:1`
    /// opens over the movie, as does `video … cutaway … cut-open 0:1`; without them a movie from
    /// the command line is uncut, and one from the window cut as the window is. A ramp for a
    /// picture, an angle or amount out of range, a cut word without `--cutaway`, and the flags
    /// with anything but `--render` and `--video` are refused.
    @Test func renderAndVideoTakeTheCut() async throws {
        func parse(_ text: String) -> Result<LaunchOptions, CommandError> { LaunchOptions.parse(text.split(separator: " ").map(String.init)) }
        let render = try parse("--render a.png --cutaway quarter --cut-angle 30 --cut-open 0.5").get()
        #expect(render.cutaway == Cutaway(kind: .quarter, angle: 30, open: 0.5))
        #expect(try parse("--render a.png --cutaway half").get().cutaway == Cutaway(kind: .half, angle: 90, open: 1))
        #expect(try parse("--render a.png").get().cutaway == .closed)

        guard case .video(let movie) = try parse("--video a.mp4 --from -204-05-12 --to -204-06-12 --cutaway half --cut-open 0:1").get().action else {
            Issue.record("not a video"); return
        }
        #expect(movie.cutaway(ofFrame: 0).open == 0 && movie.cutaway(ofFrame: 0).kind == .half)
        #expect(movie.cutaway(ofFrame: movie.frameCount - 1) == Cutaway(kind: .half, angle: 90, open: 1))
        guard case .video(let uncut) = try parse("--video a.mp4 --from -204-05-12 --to -204-06-12").get().action else {
            Issue.record("not a video"); return
        }
        #expect(uncut.cutaway(ofFrame: uncut.frameCount - 1).cut == nil)
        guard case .video(let commanded, _) = try ControlCommand.parse("video /tmp/a.mp4 from -204-05-12 to -204-06-12 cutaway quarter 30 cut-open 1:0").get() else {
            Issue.record("not a video"); return
        }
        #expect(commanded.cutaway == Cutaway(kind: .quarter, angle: 30, open: 0) && commanded.cutOpen == Ramp(from: 1, to: 0))

        let (renderer, scene) = try SharedScene.get()
        let viewer = Viewer(renderer: renderer, scene: scene, moment: Self.later, view: .side)
        _ = try viewer.perform(ControlCommand.parse("cutaway quarter 120").get())
        _ = try viewer.perform(ControlCommand.parse("video \(NSTemporaryDirectory())cut.mp4 from -204-05-12 to -204-05-13 seconds 1 fps 10 size 64x64").get())
        _ = try viewer.perform(.videoCancel)
        await viewer.video?.task?.value  // the canceled movie stops here, not in a later test
        #expect(viewer.video?.movie.cutaway(ofFrame: 0) == Cutaway(kind: .quarter, angle: 120, open: 1))

        for refused in ["--render a.png --cutaway half --cut-open 0:1", "--render a.png --cutaway third", "--render a.png --cutaway half --cut-angle 361",
                        "--render a.png --cutaway half --cut-open 1.5", "--render a.png --cut-angle 45", "--render a.png --cut-open 1",
                        "--readout --cutaway half", "--cutaway half", "--render a.png --cutaway"] {
            guard case .failure = parse(refused) else { Issue.record("accepted: \(refused)"); continue }
        }
        for refused in ["video /tmp/a.mp4 from -204-05-12 to -204-06-12 cut-open 1",
                        "video /tmp/a.mp4 from -204-05-12 to -204-06-12 cutaway half 400",
                        "video /tmp/a.mp4 from -204-05-12 to -204-06-12 cutaway half cut-open 2"] {
            #expect(throws: CommandError.self, "\(refused)") { try ControlCommand.parse(refused).get() }
        }
    }

    /// The window opens with nothing cut however it was left (owner, 2026-12-08): `cutaway` saves
    /// nothing.
    @Test func cutawayIsNotKeptBetweenLaunches() throws {
        let store = SavedSettingsTests.Store()
        let viewer = try SavedSettingsTests.viewer(saving: store)
        _ = try viewer.perform(.cutaway(kind: .half, angle: 30, open: 1))
        #expect(store.defaults.persistentDomain(forName: store.name)?.isEmpty ?? true)
    }
}
