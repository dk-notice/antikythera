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
    /// The reconstruction options shown; under the manual pointer reset, the window keeps the
    /// moment of the last reset here.
    var options: ReconstructionOptions
    /// The window's drawable size in pixels, so a capture matches what is on screen. Before the
    /// window draws, the default size.
    @ObservationIgnored var drawableSize = (width: AntikytheraApp.defaultSize.width,
                                            height: AntikytheraApp.defaultSize.height)
    @ObservationIgnored let renderer: FrameRenderer
    @ObservationIgnored let scene: MechanismScene

    init(renderer: FrameRenderer, scene: MechanismScene, moment: Moment, view: OrbitCamera.View,
         plates: Set<Plate> = Plate.shownByDefault, options: ReconstructionOptions = .standard) {
        self.renderer = renderer
        self.scene = scene
        self.moment = moment
        self.camera = OrbitCamera(view)
        self.plates = plates
        self.options = options
    }

    /// The dials' readings now, with the options shown.
    var dials: BackDials { BackDials(at: moment, options: options) }

    /// The calendar ring now, with the options shown.
    var calendarRing: CalendarRing { CalendarRing(at: moment, options: options) }

    /// The lunar ring now, with the options shown (read only with the 354 ring chosen).
    var lunarRing: LunarRing { LunarRing(at: moment, options: options) }

    /// The scene as the window draws it now.
    func currentScene() -> RenderScene {
        scene.scene(at: moment, camera: camera.camera, plates: plates, options: options)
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
            return Readout.text(at: moment, options: options)
        case .pointerReset(let manual):
            // Switching to manual counts as a reset now; asking for manual again keeps the last one.
            switch (manual, options.pointerReset) {
            case (false, _): options.pointerReset = .automatic
            case (true, .automatic): options.pointerReset = .manual(lastReset: moment)
            case (true, .manual): break
            }
            return "pointer-reset \(Readout.pointerReset(options.pointerReset))"
        case .reset:
            guard case .manual = options.pointerReset else {
                return "pointer reset is automatic: nothing to reset"
            }
            options.pointerReset = .manual(lastReset: moment)
            return "reset spiral pointers at \(CalendarDate(moment)) UT"
        case .leapStep(let manual):
            // As the pointer reset: switching to manual counts as setting the ring right now.
            switch (manual, options.leapStep) {
            case (false, _): options.leapStep = .automatic
            case (true, .automatic): options.leapStep = .manual(lastStep: moment)
            case (true, .manual): break
            }
            return "leap-step \(Readout.leapStep(options.leapStep))"
        case .stepRing:
            guard case .manual = options.leapStep else {
                return "leap step is automatic: the ring steps by itself"
            }
            options.leapStep = .manual(lastStep: moment)
            return "calendar ring set right at \(CalendarDate(moment)) UT"
        case .moonPhase(let phase):
            options.moonPhase = phase
            return "moon-phase \(Readout.moonPhase(phase))"
        case .calendarRing(let kind):
            options.calendarRing = kind
            return "calendar-ring \(Readout.calendarRing(kind))"
        case .planetCalibration(let calibration):
            options.planetCalibration = calibration
            return "planet-calibration \(Readout.planetCalibration(calibration))"
        case .dragonHand(let fitted):
            options.dragonHand = fitted
            return "dragon-hand \(fitted ? "on (hypothetical)" : "off")"
        }
    }
}
