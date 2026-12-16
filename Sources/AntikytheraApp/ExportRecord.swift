import AVFoundation
import Foundation
import ImageIO
import Mechanism
import Scene
import Renderer

/// The full record an exported picture keeps inside its file (step 56): the app's version and the
/// commit it was built from, every setting in its command-line form, the date or range shown, and
/// the credit uncut (`ExportCredit.fullText`). PNG stills and frames keep it as a text chunk, a
/// movie as a metadata item, both as the file's description, and an SVG drawing in its
/// `<metadata>` element. So a picture found later
/// says exactly how to draw it again, whatever its visible credit had to cut.
struct ExportRecord: Equatable {
    /// The settings as command-line arguments: `["--plates", "back,front", "--colors", "marked", …]`.
    var settings: [String]
    /// "2026-12-13 00:00:00 UT", or a movie's "-0204-05-12 00:00:00 UT to -0203-05-12 00:00:00 UT".
    var dates: String
    var credit: ExportCredit
    /// The window's camera when it is none of the three views, as the control channel's `camera`
    /// command sets it: no launch option can, so it stays out of `settings`, which read back.
    var camera: String? = nil

    /// The commit the app was built from: written into the app's Info.plist by
    /// `scripts/make-app.sh` (and so by `make-release.sh`); a plain `swift build` has none.
    static var commit: String {
        Bundle.main.object(forInfoDictionaryKey: "AntikytheraCommit") as? String ?? "unknown"
    }

    /// "Antikythera 0.6, commit 1a2b3c4d5e6f".
    static var software: String { "Antikythera \(AboutPanel.version), commit \(commit)" }

    /// The settings as one line a shell reads back, each argument with spaces quoted.
    var settingsLine: String {
        settings.map { $0.contains(" ") ? "\"\($0)\"" : $0 }.joined(separator: " ")
    }

    /// The whole record as plain text, a line for each part.
    var text: String {
        """
        \(credit.fullText)
        Software: \(Self.software)
        Date: \(dates)
        Settings: \(settingsLine)
        """ + (camera.map { "\nCamera: \($0)" } ?? "")
    }

    /// The record as PNG text chunks, keyed by ImageIO's PNG keys (`OffscreenImage.writePNG`): the
    /// software, and the whole record as the description (ImageIO keeps no comment chunk).
    var pngText: [String: String] {
        [kCGImagePropertyPNGSoftware as String: Self.software, kCGImagePropertyPNGDescription as String: text]
    }

    /// The record as a movie's metadata items: the software, and the whole record as its
    /// description (an MP4 keeps no QuickTime comment).
    var movieMetadata: [AVMetadataItem] {
        [(AVMetadataIdentifier.commonIdentifierSoftware, Self.software), (.commonIdentifierDescription, text)].map { identifier, value in
            let item = AVMutableMetadataItem()
            item.identifier = identifier
            item.value = value as NSString
            item.extendedLanguageTag = "und"
            return item
        }
    }

    /// The record as an SVG `<metadata>` element, its text escaped for XML.
    var svgMetadata: String {
        let escaped = text.replacing("&", with: "&amp;").replacing("<", with: "&lt;").replacing(">", with: "&gt;")
        return "<metadata>\n\(escaped)\n</metadata>"
    }

    // MARK: Stills

    /// The record of a still of `scene` drawn with these settings (`--render`, `capture`): its
    /// credit from the parts drawn, after the plates, the train, the hidden hypothetical parts and
    /// the single parts left out.
    @MainActor
    static func still(of scene: MechanismScene, at moment: Moment, camera: OrbitCamera, width: Int, height: Int,
                      plates: Set<Plate>, options: ReconstructionOptions, evidence: EvidenceView, train: Trains.Output?,
                      guide: GuideCard? = nil, exploded: ExplodedView, cutaway: Cutaway, labels: Bool, lettering: LetteringLanguage,
                      parts: PartFilter, occlusion: Bool, shadows: Bool, finishes: Bool, age: Age) -> ExportRecord {
        let names = scene.shownParts(at: moment, plates: plates, options: options, evidence: evidence, train: train,
                                     exploded: exploded, lettering: lettering, only: parts).map(\.name)
        var settings = ["--date", CalendarDate(moment).description] + arguments(camera) + ["--size", "\(width)x\(height)"]
        if exploded.amount != 0 { settings += ["--explode", Ramp.text(exploded.amount)] }
        if cutaway.open != 0 {
            settings += ["--cutaway", cutaway.kind.rawValue, "--cut-angle", String(format: "%g", cutaway.angle),
                         "--cut-open", Ramp.text(cutaway.open)]
        }
        settings += arguments(plates: plates, evidence: evidence, labels: labels, lettering: lettering, train: train,
                              guide: guide, parts: parts, options: options, occlusion: occlusion, shadows: shadows, finishes: finishes, age: age)
        return ExportRecord(settings: settings, dates: "\(CalendarDate(moment).description) UT",
                            credit: ExportCredit(drawn: names, options: options), camera: command(camera))
    }

    /// Writes `image` as a PNG with the credit drawn in its corner and this record in its text
    /// chunks; with `record` nil (`--credit off`), as it was drawn.
    static func writePNG(_ image: OffscreenImage, to url: URL, record: ExportRecord?) throws {
        guard let record else { return try image.writePNG(to: url) }
        try PictureCaption.drawn(on: image, date: nil, credit: record.credit.lines).writePNG(to: url, text: record.pngText)
    }

    // MARK: The settings

    /// The settings every scene picture shares, as `LaunchOptions.parse` reads them: what is
    /// drawn and how, and every reconstruction option, defaults included, so the record never
    /// depends on which defaults a later version has.
    static func arguments(plates: Set<Plate>, evidence: EvidenceView, labels: Bool, lettering: LetteringLanguage,
                          train: Trains.Output?, guide: GuideCard? = nil, parts: PartFilter, options: ReconstructionOptions,
                          occlusion: Bool, shadows: Bool, finishes: Bool, age: Age) -> [String] {
        var list = ["--plates", Plate.text(plates), "--colors", evidence.colors.rawValue,
                    "--hypothetical", evidence.hidesHypothetical ? "hidden" : "shown",
                    "--labels", labels ? "on" : "off", "--lettering", lettering.rawValue,
                    "--occlusion", occlusion ? "on" : "off", "--shadows", shadows ? "on" : "off",
                    "--finishes", finishes ? "on" : "off", "--age", age.rawValue]
        if let train { list += ["--train", train.rawValue] }
        if let guide { list += ["--guide", guide.rawValue] }
        if parts != .all { list += ["--parts", parts.text] }
        return list + arguments(options)
    }

    /// Every reconstruction option as command-line arguments, or only those named in `only`, each
    /// with its value.
    static func arguments(_ options: ReconstructionOptions, only: Set<String>) -> [String] {
        var kept: [String] = [], keeping = false
        for argument in arguments(options) {
            if argument.hasPrefix("--") { keeping = only.contains(argument) }
            if keeping { kept.append(argument) }
        }
        return kept
    }

    /// Every reconstruction option as command-line arguments.
    static func arguments(_ options: ReconstructionOptions) -> [String] {
        var list: [String] = []
        switch options.pointerReset {
        case .automatic: list += ["--pointer-reset", "auto"]
        case .manual(let last): list += ["--pointer-reset", "manual", "--last-reset", CalendarDate(last).description]
        }
        switch options.leapStep {
        case .automatic: list += ["--leap-step", "auto"]
        case .manual(let last): list += ["--leap-step", "manual", "--last-leap-step", CalendarDate(last).description]
        }
        switch options.moonPhase {
        case .differential: list += ["--moon-phase", "differential"]
        case .carmanDiCocco(let distance): list += ["--moon-phase", "carman-di-cocco", "--sun-distance", distance.description]
        }
        list += ["--calendar-ring", options.calendarRing == .lunar354 ? "354" : "365",
                 "--planet-calibration", options.planetCalibration == .exact ? "exact" : "whole-tooth",
                 "--dragon-hand", options.dragonHand ? "on" : "off",
                 "--moon-cylinder", options.moonCylinder == .arborBehind ? "wright" : "2021",
                 "--knob", options.knob == .wood ? "wood" : "bronze",
                 "--anchor", options.reanchor.map { CalendarDate($0.moment).description } ?? "faithful"]
        return list
    }

    /// The camera as `--view`, when it is one of the three views; else nothing (`command`).
    static func arguments(_ camera: OrbitCamera) -> [String] {
        view(of: camera).map { ["--view", $0.rawValue] } ?? []
    }

    /// The control channel's `camera` command that sets a camera none of the three views is; nil
    /// for a view.
    static func command(_ camera: OrbitCamera) -> String? {
        guard view(of: camera) == nil else { return nil }
        return String(format: "camera %.2f %.2f %.1f %.1f %.1f %.1f", camera.yaw * 180 / .pi, camera.pitch * 180 / .pi,
                      camera.distance, camera.target.x, camera.target.y, camera.target.z)
    }

    private static func view(of camera: OrbitCamera) -> OrbitCamera.View? {
        OrbitCamera.View.allCases.first { OrbitCamera($0) == camera }
    }
}
