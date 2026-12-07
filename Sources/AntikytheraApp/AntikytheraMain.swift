import Foundation
import Renderer

/// Entry point: `--render`, `--readout`, `--glyphs` and `--layout` run without a window and exit; anything else opens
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
        case .layout(let path, let face):
            let url = URL(fileURLWithPath: path)
            do {
                let svg = face == .front ? FrontLayoutDrawing.svg(at: options.moment) : LayoutDrawing.svg(at: options.moment)
                try svg.write(to: url, atomically: true, encoding: .utf8)
                print("Wrote the \(face.rawValue) face's layout to \(url.path)")
            } catch {
                FileHandle.standardError.write(Data("Antikythera: \(error)\n".utf8))
                exit(1)
            }
        case .render(let path, let width, let height):
            exit(MainActor.assumeIsolated { render(options, to: path, width: width, height: height) })
        case .window:
            AntikytheraApp.launchOptions = options
            AntikytheraApp.main()
        }
    }

    /// Draws one frame offscreen, exactly as the window would, and writes it. Returns the exit code.
    @MainActor
    static func render(_ options: LaunchOptions, to path: String, width: Int, height: Int) -> Int32 {
        do {
            let image = try frame(options, width: width, height: height)
            let url = URL(fileURLWithPath: path)
            try image.writePNG(to: url)
            print("Wrote \(width)x\(height) frame to \(url.path)")
            return 0
        } catch {
            FileHandle.standardError.write(Data("Antikythera: \(error)\n".utf8))
            return 1
        }
    }

    /// The frame `--render` writes; also how the reference-image tests draw.
    @MainActor
    static func frame(_ options: LaunchOptions, width: Int, height: Int,
                      renderer: FrameRenderer? = nil) throws -> OffscreenImage {
        let renderer = try renderer ?? FrameRenderer()
        let scene = try MechanismScene(renderer: renderer)
        let moment = options.moment
        return try renderer.renderOffscreen(scene.scene(at: moment, camera: OrbitCamera(options.view).camera,
                                                        plates: options.plates, options: options.reconstruction(at: moment)),
                                            width: width, height: height)
    }
}
