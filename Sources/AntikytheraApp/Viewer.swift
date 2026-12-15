import Foundation
import Mechanism
import Observation
import Scene
import Renderer

/// What a window shows: the moment, the camera, and the size it is drawn at. Every change a user
/// or the control channel makes goes through `perform`, so both take the same path.
@MainActor @Observable
final class Viewer {
    var moment: Moment
    var camera: OrbitCamera
    /// Which plates are drawn (`Plate`).
    var plates: Set<Plate>
    /// How parts are colored (`EvidenceView.Colors`) and whether hypothetical ones are hidden.
    var evidence: EvidenceView
    /// Whether each gear is drawn with its label (`GearLabels`, step 20b).
    var labels: Bool
    /// The language the dials' words are engraved in (step 27h).
    var lettering: LetteringLanguage
    /// Whether nearby parts darken the studio's light (`ScreenSpaceOcclusion`, step 59).
    var occlusion = true
    /// Whether parts cast shadows from the studio's brightest lights (`ShadowMaps`, step 60).
    var shadows = true
    /// Whether each part is drawn with the marks of how it was made (`Finish`, step 62).
    var finishes = true
    /// How old the bronze looks (`Age`, step 63).
    var age = Age.used
    /// The one output whose train alone is drawn (`Trains`, step 17); nil draws every part. Not
    /// kept between launches: the window opens on the whole machine.
    var train: Trains.Output?
    /// Which single parts are drawn (`PartFilter`, step 38a), a debugging aid. As the train, not
    /// kept between launches.
    var parts = PartFilter.all
    /// How far apart the parts are, or are easing to (`ExplodedView`, step 19a). As the train,
    /// not kept between launches: the window opens assembled.
    var exploded = ExplodedView.assembled
    /// The ease under way to `exploded`: the amount it started from, and when.
    @ObservationIgnored private var easing: (from: Double, startedAt: ContinuousClock.Instant)?
    /// The wedge cut away, or being opened or closed to (`Cutaway`, step 19b). Not kept between
    /// launches: the window opens with nothing cut.
    var cutaway = Cutaway.closed
    /// The ease under way to `cutaway`'s opening: the amount open it started from, and when.
    @ObservationIgnored private var cutEasing: (from: Double, startedAt: ContinuousClock.Instant)?
    /// The reconstruction options shown; under the manual pointer reset, the window keeps the
    /// moment of the last reset here.
    var options: ReconstructionOptions
    /// Set while the window runs on by itself (`run`); nil while it stands still.
    var running: Running?
    /// The speed the window last ran at, or 1 day a second: what Play starts at.
    var speed = Fraction(1)
    /// Whether the window shows its Settings panel. Only how the window looks, not what it shows,
    /// so not a command: every setting in the panel is one.
    var settingsShown = false
    /// Whether the window shows its control bar (View → Hide Control Bar, `--no-bar`); as
    /// `settingsShown`, not a command, and not remembered between launches.
    var barShown = true
    /// Whether the window shows File → Export Video's sheet; as `settingsShown`, not a command.
    var videoSheetShown = false
    /// The movie being written or last written (`video`); nil before the first.
    var video: VideoExport?
    /// Where the settings are kept for the next launch; nil keeps nothing (`--defaults`, and
    /// every test that doesn't set its own).
    @ObservationIgnored var savedSettings: SavedSettings?
    /// The window's drawable size in pixels, so a capture matches what is on screen. Before the
    /// window draws, the default size.
    @ObservationIgnored var drawableSize = (width: AntikytheraApp.defaultSize.width,
                                            height: AntikytheraApp.defaultSize.height)
    /// The app's monotonic clock, which a run is timed by; a test sets its own.
    @ObservationIgnored var clock: () -> ContinuousClock.Instant = { .now }
    /// Whether `capture` draws the credit and keeps the record (`--credit`, step 56); not a
    /// setting of the window, which never shows the credit, so not kept between launches.
    @ObservationIgnored var credit = true
    @ObservationIgnored let renderer: FrameRenderer
    @ObservationIgnored let scene: MechanismScene

    init(renderer: FrameRenderer, scene: MechanismScene, moment: Moment, view: OrbitCamera.View,
         plates: Set<Plate> = Plate.shownByDefault, options: ReconstructionOptions = .standard,
         evidence: EvidenceView = .off, labels: Bool = false, lettering: LetteringLanguage = .greek) {
        self.renderer = renderer
        self.scene = scene
        self.moment = moment
        self.camera = OrbitCamera(view)
        self.plates = plates
        self.options = options
        self.evidence = evidence
        self.labels = labels
        self.lettering = lettering
    }

    /// The earliest moment shown: the start of the first day `CalendarDate` can name, 1 January
    /// 4713 BC. A run backwards stops there.
    nonisolated static let earliest = CalendarDate(year: -4712, month: 1, day: 1)!.moment

    /// The latest moment shown: the last second `CalendarDate` can name, at the end of
    /// `CalendarDate.latestYear`. A run forwards stops there; a crank or step past it is refused,
    /// as far beyond it the gear trains' arithmetic would overflow.
    nonisolated static let latest = CalendarDate(year: CalendarDate.latestYear, month: 12, day: 31,
                                                 hour: 23, minute: 59, second: 59)!.moment

    /// Why `target` can't be shown, or nil.
    nonisolated static func outOfRange(_ target: Moment) -> CommandError? {
        if target < earliest { return CommandError("before \(CalendarDate(earliest)), the earliest date shown") }
        if latest < target { return CommandError("after \(CalendarDate(latest)), the latest date shown") }
        return nil
    }

    /// While running, brings the moment up to where the run has got to: the window calls this
    /// before each frame, and `perform` before each command.
    func advance() {
        guard let running else { return }
        let reached = running.moment(at: clock())
        if reached < Self.earliest {
            moment = Self.earliest
            self.running = nil
        } else if Self.latest < reached {
            moment = Self.latest
            self.running = nil
        } else if reached != moment {
            moment = reached
        }
    }

    /// Shows `target`; a run carries on from there at the same speed.
    private func show(_ target: Moment) throws -> String {
        if let problem = Self.outOfRange(target) { throw problem }
        moment = target
        if let running {
            self.running = Running(from: target, startedAt: clock(), daysPerSecond: running.daysPerSecond)
        }
        return "date \(CalendarDate(target))"
    }

    /// The dials' readings now, with the options shown.
    var dials: BackDials { BackDials(at: moment, options: options) }

    /// The calendar ring now, with the options shown.
    var calendarRing: CalendarRing { CalendarRing(at: moment, options: options) }

    /// The lunar ring now, with the options shown (read only with the 354 ring chosen).
    var lunarRing: LunarRing { LunarRing(at: moment, options: options) }

    /// How far apart the parts are drawn now: on the way to `exploded`, eased in and out over
    /// `ExplodedView.secondsPerAmount` a whole amount, so a change is seen as movement.
    var shownExploded: ExplodedView {
        ExplodedView(amount: eased(to: exploded.amount, from: easing, secondsPerAmount: ExplodedView.secondsPerAmount))
    }

    /// The cut as drawn now: opening or closing towards `cutaway`, eased as the exploded view is.
    var shownCutaway: Cutaway {
        var shown = cutaway
        shown.open = eased(to: cutaway.open, from: cutEasing, secondsPerAmount: Cutaway.secondsPerAmount)
        return shown
    }

    /// Whether the picture changes by itself from one frame to the next: while the date runs, or
    /// while the exploded view or the cutaway eases. The window draws on every display refresh
    /// only then, and otherwise only when something it shows changes (`MechanismView`; light
    /// session, 2026-12-13).
    var isMoving: Bool {
        running != nil
            || progress(to: exploded.amount, from: easing, secondsPerAmount: ExplodedView.secondsPerAmount) < 1
            || progress(to: cutaway.open, from: cutEasing, secondsPerAmount: Cutaway.secondsPerAmount) < 1
    }

    /// How far through an ease to `target` is, from 0 to 1, by the window's clock; 1 with none.
    private func progress(to target: Double, from easing: (from: Double, startedAt: ContinuousClock.Instant)?,
                          secondsPerAmount: Double) -> Double {
        guard let easing else { return 1 }
        let seconds = abs(target - easing.from) * secondsPerAmount
        let elapsed = clock() - easing.startedAt
        return min(1, (Double(elapsed.components.seconds) + Double(elapsed.components.attoseconds) * 1e-18) / max(seconds, 1e-9))
    }

    /// An amount on its way to `target` from where an ease started, over `secondsPerAmount` a
    /// whole amount, by the window's clock.
    private func eased(to target: Double, from easing: (from: Double, startedAt: ContinuousClock.Instant)?,
                       secondsPerAmount: Double) -> Double {
        guard let easing else { return target }
        let t = progress(to: target, from: easing, secondsPerAmount: secondsPerAmount)
        guard t < 1 else { return target }
        let smooth = t * t * (3 - 2 * t)  // smoothstep: starts and stops gently
        return easing.from + (target - easing.from) * smooth
    }

    /// The scene as the window draws it now.
    func currentScene() -> RenderScene {
        var drawn = scene.scene(at: moment, camera: camera.camera, plates: plates, options: options, evidence: evidence,
                                train: train, exploded: shownExploded, cutaway: shownCutaway, labels: labels,
                                lettering: lettering, only: parts)
        drawn.occlusion = occlusion
        drawn.shadows = shadows
        drawn.finishes = finishes
        drawn.age = age
        return drawn
    }

    /// Runs one command and returns the reply: what it did, or the readout. A settings command
    /// that succeeds is kept for the next launch.
    func perform(_ command: ControlCommand) throws -> String {
        let reply = try run(command)
        // An option that takes away the train shown (the Dragon Hand's, unfitted) shows everything.
        if let train, !train.isFitted(options) { self.train = nil }
        savedSettings?.remember(command)
        return reply
    }

    private func run(_ command: ControlCommand) throws -> String {
        advance()
        switch command {
        case .date(let date):
            return try show(date.moment)
        case .step(let count, let unit):
            switch unit {
            case .day:
                return try show(moment.adding(days: Fraction(count)))
            case .month, .year:
                guard let date = CalendarDate(moment).adding(months: unit == .year ? count * 12 : count) else {
                    let beyond = count < 0 ? Self.earliest.adding(days: Fraction(-1)) : Self.latest.adding(days: Fraction(1))
                    throw Self.outOfRange(beyond)!
                }
                return try show(date.moment)
            }
        case .now:
            return try show(Moment(Date()))
        case .epoch:
            return try show(Epoch.moment)
        case .run(let daysPerSecond):
            running = Running(from: moment, startedAt: clock(), daysPerSecond: daysPerSecond)
            speed = daysPerSecond
            return "running \(daysPerSecond) days a second from \(CalendarDate(moment))"
        case .stop:
            guard running != nil else { return "not running; date \(CalendarDate(moment))" }
            running = nil
            return "stopped at \(CalendarDate(moment))"
        case .crank(let turns):
            return try show(Crank.moment(moment, turnedBy: turns))
        case .view(let view):
            camera = OrbitCamera(view)
            return "view \(view.rawValue)"
        case .camera(let requested):
            camera = requested.limited
            let reply = String(format: "camera %.2f %.2f %.1f", camera.yaw * 180 / .pi, camera.pitch * 180 / .pi,
                               camera.distance)
            // The point looked at only once panned, so an orbit's reply reads as it always has.
            guard camera.target != .zero else { return reply }
            return reply + String(format: " at %.1f %.1f %.1f", camera.target.x, camera.target.y, camera.target.z)
        case .capture(let path):
            let image = try renderer.renderOffscreen(currentScene(),
                                                     width: drawableSize.width, height: drawableSize.height)
            let record = credit ? ExportRecord.still(
                of: scene, at: moment, camera: camera, width: image.width, height: image.height, plates: plates,
                options: options, evidence: evidence, train: train, exploded: shownExploded, cutaway: shownCutaway,
                labels: labels, lettering: lettering, parts: parts, occlusion: occlusion, shadows: shadows,
                finishes: finishes, age: age) : nil
            try ExportRecord.writePNG(image, to: URL(fileURLWithPath: path), record: record)
            return "captured \(image.width)x\(image.height) to \(path)"
        case .plates(let shown):
            plates = shown
            return "plates \(Plate.text(shown))"
        case .colors(let colors):
            evidence.colors = colors
            return "colors \(colors.rawValue)"
        case .hypothetical(let shown):
            evidence.hidesHypothetical = !shown
            return "hypothetical \(shown ? "shown" : "hidden")"
        case .labels(let shown):
            labels = shown
            return "labels \(shown ? "on" : "off")"
        case .lettering(let language):
            lettering = language
            return "lettering \(language.rawValue)"
        case .occlusion(let on):
            occlusion = on
            return "occlusion \(on ? "on" : "off")"
        case .shadows(let on):
            shadows = on
            if !on { renderer.letGoOfShadowMaps() }
            return "shadows \(on ? "on" : "off")"
        case .finishes(let on):
            finishes = on
            return "finishes \(on ? "on" : "off")"
        case .age(let age):
            self.age = age
            return "age \(age.rawValue)"
        case .train(let output):
            if let output, !output.isFitted(options) { throw CommandError("the nodes' train needs the Dragon Hand fitted: dragon-hand on") }
            train = output
            return "train \(output?.rawValue ?? "all")"
        case .parts(let filter):
            parts = filter
            // What the other settings draw, so the reply can say which names take nothing away
            // or show nothing: a part of a hidden plate, or one outside the train shown.
            let drawn = scene.shownParts(at: moment, plates: plates, options: options, evidence: evidence, train: train,
                                         exploded: .assembled, lettering: lettering)
            let left = drawn.filter(filter.shows).count
            let missing = filter.names.filter { name in !drawn.contains { $0.name == name } }
            let note = missing.isEmpty ? "" : "; not drawn now, whatever this says: \(missing.joined(separator: ", "))"
            return "parts \(filter.text): \(left) of \(drawn.count) pieces drawn\(note)"
        case .explode(let target):
            easing = (shownExploded.amount, clock())
            exploded = target
            return "explode \(Ramp.text(target.amount))"
        case .cutaway(let kind, let angle, let open):
            // Kind and angle change at once; only the opening eases. Changing the kind or angle
            // of an open cut jumps to it.
            cutEasing = (shownCutaway.open, clock())
            if let kind { cutaway.kind = kind }
            if let angle { cutaway.angle = angle }
            cutaway.open = kind == nil ? 0 : open ?? 1
            return "cutaway \(cutaway.text)"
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
            return "planet-calibration \(Readout.planetCalibration(calibration, reanchored: options.reanchor != nil))"
        case .dragonHand(let fitted):
            options.dragonHand = fitted
            return "dragon-hand \(fitted ? "on (hypothetical)" : "off")"
        case .moonCylinder(let cylinder):
            options.moonCylinder = cylinder
            return "moon-cylinder \(Readout.moonCylinder(cylinder))"
        case .knob(let material):
            options.knob = material
            return "knob \(material == .wood ? "wood" : "bronze") (hypothetical)"
        case .anchor(let date):
            if let date, let refusal = Anchoring.refusal(for: date) { throw refusal }
            options.time = date.map { .reanchored(Anchoring.reanchor(at: $0.moment)) } ?? .faithful
            return "anchor \(Readout.time(options.time))"
        case .defaults:
            options = .standard
            evidence = .off
            labels = false
            lettering = .greek
            occlusion = true
            shadows = true
            finishes = true
            age = .used
            plates = Plate.shownByDefault
            train = nil
            parts = .all
            exploded = .assembled
            easing = nil
            cutaway = .closed
            cutEasing = nil
            return "settings at their defaults"
        case .video(var movie, let view):
            if let video, video.isWriting { throw CommandError("a movie is already being written: video cancel stops it") }
            movie.camera = view.map(OrbitCamera.init) ?? camera
            if movie.explode == nil { movie.explode = .still(exploded.amount) }
            if movie.cutaway == nil {
                movie.cutaway = cutaway
                movie.cutOpen = .still(cutaway.open)
            }
            startVideo(movie)
            return "writing \(movie.summary) to \(movie.path)"
        case .videoStatus:
            return video?.status ?? "no movie written yet"
        case .videoCancel:
            guard let video, video.isWriting else { return "no movie is being written" }
            video.task?.cancel()
            return "canceling \(video.movie.path)"
        case .about:
            AboutPanel.showIfRunning()
            return AboutPanel.text
        }
    }

    /// Writes `movie` with the plates, settings, evidence view and single parts shown now, as a task the window serves between
    /// frames. Settings changed while it runs don't reach it: a movie is drawn as it was asked for.
    private func startVideo(_ movie: Movie) {
        let export = VideoExport(movie: movie)
        let (plates, options, evidence, train, labels, lettering, parts) = (plates, options, evidence, train, labels, lettering, parts)
        let (occlusion, shadows, finishes, age) = (occlusion, shadows, finishes, age)
        video = export
        export.task = Task { [scene, renderer] in
            do {
                try await movie.write(scene: scene, renderer: renderer, plates: plates, options: options, evidence: evidence,
                                     train: train, labels: labels, lettering: lettering, occlusion: occlusion, shadows: shadows,
                                     finishes: finishes, age: age, parts: parts) { done in
                    export.framesDone = done
                }
                export.outcome = .finished
            } catch is CancellationError {
                export.outcome = .canceled
            } catch {
                export.outcome = .failed(String(describing: error))
            }
        }
    }
}
