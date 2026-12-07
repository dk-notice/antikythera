import Foundation
import Mechanism
import Observation
import Renderer

/// What a window shows: the moment, the camera, and the size it is drawn at. Every change a user
/// or the control channel makes goes through `perform`, so both take the same path.
@MainActor @Observable
final class Viewer {
    var moment: Moment
    var camera: OrbitCamera
    /// Which plates are drawn (`Plate`).
    var plates: Set<Plate>
    /// The window's drawable size in pixels, so a capture matches what is on screen. Before the
    /// window draws, the default size.
    @ObservationIgnored var drawableSize = (width: AntikytheraApp.defaultSize.width,
                                            height: AntikytheraApp.defaultSize.height)
    @ObservationIgnored let renderer: FrameRenderer
    @ObservationIgnored let scene: MechanismScene

    init(renderer: FrameRenderer, scene: MechanismScene, moment: Moment, view: OrbitCamera.View,
         plates: Set<Plate> = Plate.shownByDefault) {
        self.renderer = renderer
        self.scene = scene
        self.moment = moment
        self.camera = OrbitCamera(view)
        self.plates = plates
    }

    /// The scene as the window draws it now.
    func currentScene() -> RenderScene {
        scene.scene(at: moment, camera: camera.camera, plates: plates)
    }

    /// Runs one command and returns the reply: what it did, or the readout.
    func perform(_ command: ControlCommand) throws -> String {
        switch command {
        case .date(let date):
            moment = date.moment
            return "date \(date)"
        case .view(let view):
            camera = OrbitCamera(view)
            return "view \(view.rawValue)"
        case .camera(let requested):
            camera = requested.limited
            return String(format: "camera %.2f %.2f %.1f", camera.yaw * 180 / .pi, camera.pitch * 180 / .pi,
                          camera.distance)
        case .capture(let path):
            let image = try renderer.renderOffscreen(currentScene(),
                                                     width: drawableSize.width, height: drawableSize.height)
            try image.writePNG(to: URL(fileURLWithPath: path))
            return "captured \(image.width)x\(image.height) to \(path)"
        case .plates(let shown):
            plates = shown
            return "plates \(Plate.text(shown))"
        case .readout:
            return Readout.text(at: moment)
        }
    }
}
