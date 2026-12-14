import Foundation
import Mechanism
import Scene
import Renderer

/// Entry point: `--render`, `--video`, `--readout`, `--glyphs`, `--layout`, `--connections`, `--train`, `--version` and `--design-manifest` run without a window and exit; anything else opens
/// the window (`LaunchOptions` lists the options).
@main
enum AntikytheraMain {
    static func main() {
        let options: LaunchOptions
        switch LaunchOptions.parse(Array(CommandLine.arguments.dropFirst())) {
        case .success(let parsed):
            options = parsed
        case .failure(let error):
            FileHandle.standardError.write(Data("Antikythera: \(error)\n\(LaunchOptions.usage)\n".utf8))
            exit(2)
        }
        switch options.action {
        case .readout:
            let moment = options.moment
            print(Readout.text(at: moment, options: options.reconstruction(at: moment)))
        case .glyphs:
            print(Readout.glyphs(at: options.moment))
        case .version:
            print(AboutPanel.text)
        case .designManifest:
            exit(MainActor.assumeIsolated { designManifest() })
        case .connections:
            exit(MainActor.assumeIsolated { ConnectionAudit.print(options.reconstruction(at: Epoch.moment)) })
        case .train(let output):
            print(TrainListing.text(output, options: options.reconstruction(at: Epoch.moment))!)
        case .layout(let path, let face):
            let url = URL(fileURLWithPath: path)
            do {
                let moment = options.moment
                if let train = options.train {
                    try TrainDrawing.svg(train, at: moment, options: options.reconstruction(at: moment), credit: options.credit)!.write(to: url, atomically: true, encoding: .utf8)
                    print("Wrote the \(train.rawValue) train's layout to \(url.path)")
                } else {
                    let svg = face == .front ? FrontLayoutDrawing.svg(at: moment, credit: options.credit)
                        : LayoutDrawing.svg(at: moment, credit: options.credit)
                    try svg.write(to: url, atomically: true, encoding: .utf8)
                    print("Wrote the \(face.rawValue) face's layout to \(url.path)")
                }
            } catch {
                report(error)
                exit(1)
            }
        case .video(let movie):
            // The writer waits for the encoder, so the work runs as a task on the main actor and
            // the main thread serves it until the task exits.
            Task { @MainActor in exit(await video(movie, options)) }
            dispatchMain()
        case .render(let path, let width, let height):
            exit(MainActor.assumeIsolated { render(options, to: path, width: width, height: height) })
        case .window:
            AntikytheraApp.launchOptions = withSavedSettings(options)
            AntikytheraApp.main()
        }
    }

    /// Prints the design manifest (`DesignManifest`). Returns the exit code.
    @MainActor
    static func designManifest() -> Int32 {
        do {
            let renderer = try FrameRenderer()
            let scene = try MechanismScene(renderer: renderer)
            print(DesignManifest.text(DesignManifest.tables(renderer: renderer, scene: scene)), terminator: "")
            return 0
        } catch {
            report(error)
            return 1
        }
    }

    /// Writes `error` to standard error as `Antikythera: <error>`: how every action reports a failure.
    static func report(_ error: any Error) {
        FileHandle.standardError.write(Data("Antikythera: \(error)\n".utf8))
    }

    /// The window's options: the settings saved at its last use, replaced by any the command line
    /// gives (`SavedSettings`); as given under `--defaults`.
    static func withSavedSettings(_ options: LaunchOptions, saved: SavedSettings = .app,
                                  arguments: [String] = Array(CommandLine.arguments.dropFirst())) -> LaunchOptions {
        guard case .window = options.action, options.savedSettings,
              case .success(let combined) = LaunchOptions.parse(saved.arguments(except: arguments) + arguments) else {
            return options
        }
        return combined
    }

    /// Draws one frame offscreen, exactly as the window would, and writes it with its credit and
    /// record (`ExportRecord`, step 56) unless `--credit off`. Returns the exit code. Tests pass a
    /// scene already built over `renderer`, as for `frame`.
    @MainActor
    static func render(_ options: LaunchOptions, to path: String, width: Int, height: Int,
                       renderer: FrameRenderer? = nil, scene: MechanismScene? = nil) -> Int32 {
        // "Now" read once, so the picture and its record show the same second.
        var options = options
        if options.date == nil { options.date = CalendarDate(options.moment) }
        do {
            let renderer = try renderer ?? FrameRenderer()
            let scene = try scene ?? MechanismScene(renderer: renderer)
            let image = try frame(options, width: width, height: height, renderer: renderer, scene: scene)
            let url = URL(fileURLWithPath: path)
            let moment = options.moment
            let record = options.credit ? ExportRecord.still(
                of: scene, at: moment, camera: OrbitCamera(options.view), width: width, height: height, plates: options.plates,
                options: options.reconstruction(at: moment), evidence: options.evidence, train: options.train,
                exploded: options.exploded, cutaway: options.cutaway, labels: options.labels, lettering: options.lettering,
                parts: options.parts, occlusion: options.occlusion, shadows: options.shadows, finishes: options.finishes, age: options.age) : nil
            try ExportRecord.writePNG(image, to: url, record: record)
            print("Wrote \(width)x\(height) frame to \(url.path)")
            return 0
        } catch {
            report(error)
            return 1
        }
    }

    /// Writes `--video`'s movie, printing progress every tenth of the way. Returns the exit code.
    @MainActor
    static func video(_ movie: Movie, _ options: LaunchOptions) async -> Int32 {
        do {
            let renderer = try FrameRenderer()
            let scene = try MechanismScene(renderer: renderer)
            print("Writing \(movie.summary) to \(movie.path)")
            let step = max(1, movie.frameCount / 10)
            try await movie.write(scene: scene, renderer: renderer, plates: options.plates,
                                  options: options.reconstruction(at: movie.from), evidence: options.evidence,
                                  train: options.train, labels: options.labels, lettering: options.lettering,
                                  occlusion: options.occlusion, shadows: options.shadows, finishes: options.finishes, age: options.age) { done in
                if done % step == 0 || done == movie.frameCount { print("  \(done)/\(movie.frameCount) frames") }
            }
            print("Wrote \(movie.path)")
            return 0
        } catch {
            report(error)
            return 1
        }
    }

    /// The frame `--render` writes, averaged over `Supersampling.stillPasses` shifted passes; also
    /// how the reference-image tests draw. Tests pass a scene already built over `renderer`, since
    /// building one takes about 2 s, and one pass where they look at single pixels, as the window
    /// draws them.
    @MainActor
    static func frame(_ options: LaunchOptions, width: Int, height: Int, renderer: FrameRenderer? = nil,
                      scene: MechanismScene? = nil, passes: Int = Supersampling.stillPasses) throws -> OffscreenImage {
        precondition(scene == nil || renderer != nil, "a scene is drawn by the renderer it was built over")
        let renderer = try renderer ?? FrameRenderer()
        let scene = try scene ?? MechanismScene(renderer: renderer)
        let moment = options.moment
        var drawn = scene.scene(at: moment, camera: OrbitCamera(options.view).camera, plates: options.plates,
                                options: options.reconstruction(at: moment), evidence: options.evidence, train: options.train,
                                exploded: options.exploded, cutaway: options.cutaway, labels: options.labels,
                                lettering: options.lettering, only: options.parts)
        drawn.occlusion = options.occlusion
        drawn.shadows = options.shadows
        drawn.finishes = options.finishes
        drawn.age = options.age
        return try renderer.renderOffscreen(drawn, width: width, height: height, passes: passes)
    }
}
