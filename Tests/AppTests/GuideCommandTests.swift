import Foundation
import Testing
@testable import AntikytheraApp
import Mechanism
import Scene
import Renderer

/// Guide mode in the window and on the command line (step 80a): the `guide` command and the
/// Guide drawer reach the same spotlight, and `--guide` draws it in a picture. Which parts a card
/// lights: MechanismTests' `GuideCardTests`; how they are drawn: SceneTests' `SpotlightTests`.
@MainActor @Suite struct GuideCommandTests {
    /// `guide saros` spotlights the Saros dial, opens the Guide drawer, turns the view to the back,
    /// and replies with the card and its reading; `guide off` draws the machine as before, frame
    /// for frame. Closing the drawer turns the guide off; `defaults` does too; an unknown card is
    /// refused. While apart, the face is seen at Explode's angle.
    @Test func guideCommand() throws {
        let (renderer, scene) = try SharedScene.get()
        let viewer = Viewer(renderer: renderer, scene: scene, moment: Epoch.moment, view: .back)
        func frame() throws -> [UInt8] { try renderer.renderOffscreen(viewer.currentScene(), width: 160, height: 100).bgraBytes }
        func run(_ line: String) throws -> String { try viewer.perform(ControlCommand.parse(line).get()) }

        let everything = try frame()
        let reply = try run("guide saros")
        #expect(reply.hasPrefix("Saros dial\n\n") && reply.contains("223 months") && reply.contains("\nNext eclipse: "))
        #expect(viewer.guide == .saros && viewer.drawer == .guide)
        #expect(viewer.camera == OrbitCamera(.back))
        #expect(try frame() != everything)
        #expect(try run("guide off") == "guide off")
        #expect(viewer.guide == nil && viewer.drawer == .guide)
        #expect(try frame() == everything)

        _ = try run("guide moon")
        #expect(viewer.camera == OrbitCamera(.front))
        viewer.show(nil)
        #expect(viewer.guide == nil && viewer.drawer == nil)
        // Apart, a card turns to its face at Explode's angle, so the layers still read.
        _ = try run("explode 1")
        _ = try run("guide saros")
        #expect(viewer.camera == OrbitCamera(.back).angledFromFace())
        _ = try run("guide help")
        _ = try run("defaults")
        #expect(viewer.guide == nil)
        #expect(throws: CommandError.self) { try ControlCommand.parse("guide pluto").get() }
    }

    /// The window reads the cards file from its own bundle, as the built app does: the same text
    /// as the file in the repository (whose cards `GuideCardTests` checks).
    @Test func cardsFileIsBundled() throws {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().appendingPathComponent("Sources/AntikytheraApp/Resources/guide.md")
        #expect(GuideFile.text == GuideText(markdown: try String(contentsOf: url, encoding: .utf8)))
        #expect(!GuideFile.text.paragraphs.isEmpty)
    }

    /// `--guide` with `--render` or `--video` turns to the card's face unless `--view` says
    /// otherwise, draws the spotlight, and is kept in the picture's record; elsewhere it is
    /// refused.
    @Test func guideOption() throws {
        func parse(_ text: String) -> Result<LaunchOptions, CommandError> { LaunchOptions.parse(text.split(separator: " ").map(String.init)) }
        let saros = try parse("--render a.png --date -204-05-12 --guide saros").get()
        #expect(saros.guide == .saros && saros.view == .back)
        #expect(try parse("--render a.png --guide saros --view side").get().view == .side)
        #expect(try parse("--render a.png --guide help").get().view == nil)
        #expect(try parse("--video a.mp4 --from -204-05-12 --to -204-06-12 --guide moon").get().view == .front)
        #expect(try parse("--render a.png --guide off").get().guide == nil)
        for refused in ["--guide saros", "--readout --guide saros", "--render a.png --guide pluto", "--render a.png --guide"] {
            guard case .failure = parse(refused) else { Issue.record("accepted: \(refused)"); continue }
        }
        let (renderer, scene) = try SharedScene.get()
        let plain = try parse("--render a.png --date -204-05-12 --view back").get()
        let lit = try AntikytheraMain.frame(saros, width: 160, height: 120, renderer: renderer, scene: scene, passes: 1).bgraBytes
        #expect(lit != (try AntikytheraMain.frame(plain, width: 160, height: 120, renderer: renderer, scene: scene, passes: 1).bgraBytes))
        let arguments = ExportRecord.arguments(plates: saros.plates, evidence: saros.evidence, labels: false, lettering: .greek,
                                               train: nil, guide: .saros, parts: .all, options: .standard,
                                               occlusion: true, shadows: true, finishes: true, age: .used)
        #expect(arguments.joined(separator: " ").contains("--guide saros"))
    }

    /// Apart or cut, `--guide` sees its face at Explode's angle, as the window's `guide` command
    /// turns it (`guideCommand`), so the layers don't hide one another; a cut whose opening faces
    /// away from the crank turns the other way, as in the window. `--view` still wins.
    @Test func guideOptionTurnsFromTheFaceWhenApartOrCut() throws {
        func parse(_ text: String) throws -> LaunchOptions { try LaunchOptions.parse(text.split(separator: " ").map(String.init)).get() }
        #expect(try parse("--render a.png --guide saros").camera == OrbitCamera(.back))
        #expect(try parse("--render a.png --guide saros --explode 1").camera == OrbitCamera(.back).angledFromFace())
        #expect(try parse("--render a.png --guide zodiac --cutaway half").camera == OrbitCamera(.front).angledFromFace())
        #expect(try parse("--render a.png --guide zodiac --cutaway half --cut-angle 270").camera
                == OrbitCamera(.front).angledFromFace(towardsCrank: false))
        #expect(try parse("--render a.png --guide zodiac --cutaway half --cut-open 0").camera == OrbitCamera(.front))
        #expect(try parse("--render a.png --guide saros --explode 1 --view side").camera == OrbitCamera(.side))
        #expect(try parse("--render a.png --explode 1").camera == OrbitCamera(.front))
        // A movie that comes apart part-way through is turned from its first frame.
        let movie = try parse("--video a.mp4 --from -204-05-12 --to -204-06-12 --guide moon --explode 0:1")
        guard case .video(let made) = movie.action else { Issue.record("not a video"); return }
        #expect(made.camera == OrbitCamera(.front).angledFromFace())
    }
}
