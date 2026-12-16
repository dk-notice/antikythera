import Foundation
import Mechanism
import Scene
import Renderer

/// A movie of a date range: what `--video`, the `video` command and File → Export Video make
/// (step 9a). Each frame's moment is worked out exactly from the start and end dates, never added
/// up frame by frame, so the movie keeps step with the gearing over any range (CLAUDE.md, "Exact
/// arithmetic").
///
/// Frame 0 shows `from` and the last frame `to`, so the movie's dates are exactly the ones asked
/// for. With `orbit`, the camera turns that many times round the vertical over the movie, frame
/// `i` at `i ÷ frames` of the way, so a whole number of turns loops without a repeated frame.
struct Movie: Equatable {
    enum Format: String, CaseIterable {
        /// 8-bit H.264: plays anywhere.
        case h264
        /// 8-bit HEVC: about half H.264's size for the same look.
        case hevc
        /// ProRes 422: for editing.
        case prores
        /// One PNG a frame in a folder, `frame-00001.png` on.
        case png

        var label: String {
            switch self {
            case .h264: "H.264"
            case .hevc: "HEVC"
            case .prores: "ProRes 422"
            case .png: "PNG frames"
            }
        }

        /// The file names each format may be written to; the PNG sequence's is a folder.
        var allowedExtensions: [String] {
            switch self {
            case .h264, .hevc: ["mp4", "mov"]
            case .prores: ["mov"]
            case .png: [""]
            }
        }
    }

    /// The movie file, or the PNG sequence's folder.
    var path: String
    var from: Moment
    var to: Moment
    /// Seconds of movie.
    var duration: Fraction
    var framesPerSecond = 30
    var width = 1920
    var height = 1080
    var format = Format.h264
    /// The camera at the first frame.
    var camera = OrbitCamera(.front)
    /// Turns round the vertical over the movie; 0 keeps the camera still.
    var orbit = Fraction(0)
    /// The date drawn in the bottom left corner (`DateCaption`).
    var caption = true
    /// The credit under it and the record in the file (`ExportCredit`, `ExportRecord`, step 56).
    var credit = true
    /// How far apart the parts are over the movie (`ExplodedView`, step 19a); nil: as the window
    /// shows them when it writes the movie, or assembled from the command line.
    var explode: Ramp?
    /// The cut over the movie (`Cutaway`, step 19b): its kind and angle, and how far open from the
    /// first frame to the last; nil: as the window shows it, or nothing cut from the command line.
    var cutaway: Cutaway?
    var cutOpen: Ramp?

    /// Defaults the command line, the command and the dialog share.
    static let defaultDuration = Fraction(10)
    static let defaultSize = (width: 1920, height: 1080)
    static let framesPerSecondRange = 1...120
    /// About an hour at 30 frames a second: far beyond any use, short of filling a disk by a typo.
    static let maximumFrames = 108_000
    /// Hardware encoders stop at 8K; PNG frames could go further but needn't.
    static let maximumSide = 8192

    /// Whole frames: the duration times the frame rate, rounded to the nearest. Only for a movie
    /// whose `problem` is nil: a huge duration would not fit an `Int`.
    var frameCount: Int {
        Int(exactFrameCount)
    }

    /// The frames as an exact count, checked against `maximumFrames` before it becomes an `Int`.
    private var exactFrameCount: Int128 {
        (duration * Fraction(Int128(framesPerSecond)) + Fraction(1, 2)).floor
    }

    /// The moment of frame `index`: `from`, plus the range's `index ÷ (frames − 1)`.
    func moment(ofFrame index: Int) -> Moment {
        let last = frameCount - 1
        return from.adding(days: (to.julianDay - from.julianDay) * Fraction(Int128(index), Int128(last)))
    }

    /// The camera at frame `index`.
    func camera(ofFrame index: Int) -> OrbitCamera {
        guard orbit != Fraction(0) else { return camera }
        let turns = orbit.doubleValue * Double(index) / Double(frameCount)
        var turned = camera  // round the panned target, if the window was panned
        turned.yaw += 2 * .pi * turns
        return turned.limited
    }

    /// How far apart the parts are at frame `index`: from the first frame's amount to exactly the
    /// last's.
    func exploded(ofFrame index: Int) -> ExplodedView {
        ExplodedView(amount: (explode ?? .still(0)).amount(at: Double(index) / Double(frameCount - 1)))
    }

    /// The cut at frame `index`: open from the first frame's amount to exactly the last's.
    func cutaway(ofFrame index: Int) -> Cutaway {
        var cut = cutaway ?? .closed
        cut.open = (cutOpen ?? .still(0)).amount(at: Double(index) / Double(frameCount - 1))
        return cut
    }

    /// Why this movie can't be made, or nil.
    var problem: CommandError? {
        if to == from { return CommandError("the movie's start and end dates are the same") }
        if let problem = Viewer.outOfRange(from) ?? Viewer.outOfRange(to) { return problem }
        if !Self.framesPerSecondRange.contains(framesPerSecond) {
            return CommandError("frames a second must be 1 to 120")
        }
        let frames = exactFrameCount
        if frames < 2 { return CommandError("the movie needs at least two frames: make it longer") }
        if frames > Int128(Self.maximumFrames) {
            return CommandError("the movie would have \(frames) frames; at most \(Self.maximumFrames)")
        }
        if !(1...Self.maximumSide).contains(width) || !(1...Self.maximumSide).contains(height) {
            return CommandError("the size must be 1 to \(Self.maximumSide) pixels each way")
        }
        // H.264 and HEVC store color at half resolution, two pixels by two.
        if format != .png && (width % 2 != 0 || height % 2 != 0) {
            return CommandError("\(format.label) needs an even width and height")
        }
        let ext = URL(fileURLWithPath: path).pathExtension.lowercased()
        if !format.allowedExtensions.contains(ext) {
            return CommandError(format == .png
                ? "PNG frames go in a folder: give a name without an extension"
                : "\(format.label) is written to a \(format.allowedExtensions.map { "." + $0 }.joined(separator: " or ")) file")
        }
        return nil
    }

    /// The movie's own settings as `--video` takes them, for its record (`ExportRecord`).
    var arguments: [String] {
        func ramp(_ ramp: Ramp) -> String { ramp.from == ramp.to ? Ramp.text(ramp.from) : "\(Ramp.text(ramp.from)):\(Ramp.text(ramp.to))" }
        var list = ["--from", CalendarDate(from).description, "--to", CalendarDate(to).description,
                    "--duration", String(format: "%g", duration.doubleValue), "--fps", String(framesPerSecond),
                    "--format", format.rawValue, "--size", "\(width)x\(height)"] + ExportRecord.arguments(camera)
        if orbit != Fraction(0) { list += ["--orbit", String(format: "%g", orbit.doubleValue)] }
        list += ["--caption", caption ? "on" : "off", "--credit", credit ? "on" : "off"]
        if let explode { list += ["--explode", ramp(explode)] }
        if let cutaway, (cutOpen ?? .still(0)) != .still(0) {
            list += ["--cutaway", cutaway.kind.rawValue, "--cut-angle", String(format: "%g", cutaway.angle),
                     "--cut-open", ramp(cutOpen ?? .still(1))]
        }
        return list
    }

    /// One line for replies and the dialog: "300 frames (10 s at 30 a second), 1920x1080 H.264".
    var summary: String {
        "\(frameCount) frames (\(duration.doubleValue.formatted()) s at \(framesPerSecond) a second), \(width)x\(height) \(format.label)"
    }
}

extension Movie {
    /// Draws every frame and writes the movie, reporting each frame done to `progress`.
    /// Canceling the task stops it, and on any failure what was written is removed: a movie is
    /// either whole or absent. On the main actor, as the scene is; each frame takes about 10 ms at
    /// 1280 × 720 (eight passes with shadows), and the loop yields between frames so a window stays responsive.
    @MainActor
    func write(scene: MechanismScene, renderer: FrameRenderer, plates: Set<Plate>, options: ReconstructionOptions,
               evidence: EvidenceView = .standard, train: Trains.Output? = nil, guide: GuideCard? = nil, labels: Bool = false,
               lettering: LetteringLanguage = .greek, occlusion: Bool = true, shadows: Bool = true, finishes: Bool = true,
               age: Age = .used, parts: PartFilter = .all,
               progress: (Int) -> Void = { _ in }) async throws {
        if let problem { throw problem }
        // The credit is decided once, from the parts drawn at the first frame: a movie shows the
        // same parts throughout.
        let names = scene.shownParts(at: from, plates: plates, options: options, evidence: evidence, train: train,
                                     exploded: exploded(ofFrame: 0), lettering: lettering, only: parts).map(\.name)
        let credit = ExportCredit(drawn: names, options: options)
        let record = ExportRecord(settings: arguments + ExportRecord.arguments(plates: plates, evidence: evidence, labels: labels,
                                                                               lettering: lettering, train: train, guide: guide, parts: parts,
                                                                               options: options, occlusion: occlusion, shadows: shadows,
                                                                               finishes: finishes, age: age),
                                  dates: "\(CalendarDate(from).description) UT to \(CalendarDate(to).description) UT", credit: credit,
                                  camera: ExportRecord.command(camera))
        let output = try MovieWriter(self, record: self.credit ? record : nil)
        do {
            for index in 0..<frameCount {
                try Task.checkCancellation()
                let moment = moment(ofFrame: index)
                var drawn = scene.scene(at: moment, camera: camera(ofFrame: index).camera, plates: plates, options: options,
                                        evidence: evidence, train: train, guide: guide, exploded: exploded(ofFrame: index),
                                        cutaway: cutaway(ofFrame: index), labels: labels, lettering: lettering, only: parts)
                drawn.occlusion = occlusion
                drawn.shadows = shadows
                drawn.finishes = finishes
                drawn.age = age
                var image = try renderer.renderOffscreen(drawn, width: width, height: height,
                                                         passes: Supersampling.stillPasses)
                image = PictureCaption.drawn(on: image, date: caption ? DateCaption.text(at: moment) : nil,
                                             credit: self.credit ? credit.lines : [])
                try await output.append(image, index: index)
                progress(index + 1)
                await Task.yield()
            }
            try await output.finish()
        } catch {
            output.discard()
            throw error
        }
    }
}
