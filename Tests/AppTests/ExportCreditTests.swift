import AVFoundation
import Foundation
import ImageIO
import Testing
@testable import AntikytheraApp
import Mechanism
import Scene
import Renderer

/// The credit and record on exported pictures (step 56): the lines built from the evidence data
/// and the options, the hypothetical line exactly when a hypothetical part is drawn, the settings
/// written so they read back, and the record kept in a PNG, a movie and an SVG. A class, not a
/// struct, so each test's instance removes the temporary folder when it ends, as `MovieTests` does.
@MainActor @Suite(.serialized) final class ExportCreditTests {
    nonisolated static let folder = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("antikythera-credit-tests-\(getpid())")

    deinit { try? FileManager.default.removeItem(at: Self.folder) }

    static func credit(_ options: LaunchOptions) throws -> ExportCredit {
        let scene = try SharedScene.get().scene
        let moment = Epoch.moment
        let names = scene.shownParts(at: moment, plates: options.plates, options: options.reconstruction(at: moment),
                                     evidence: options.evidence, train: options.train, exploded: .assembled,
                                     only: options.parts).map(\.name)
        return ExportCredit(drawn: names, options: options.reconstruction(at: moment))
    }

    static func parsed(_ arguments: String) -> LaunchOptions {
        guard case .success(let options) = LaunchOptions.parse(arguments.split(separator: " ").map(String.init)) else {
            preconditionFailure(arguments)
        }
        return options
    }

    /// A PNG's text chunks, by ImageIO's keys; empty when it has none.
    static func pngText(_ url: URL) -> [String: String] {
        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil),
              let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
              let png = properties[kCGImagePropertyPNGDictionary] as? [CFString: Any] else { return [:] }
        return Dictionary(uniqueKeysWithValues: [kCGImagePropertyPNGSoftware, kCGImagePropertyPNGDescription]
            .compactMap { key in (png[key] as? String).map { (key as String, $0) } })
    }

    /// The default picture names the five groups it shows, cut to fit; every line of every mix of
    /// groups and alternatives fits 60 characters, and the full text keeps all of them.
    @Test func linesFitAndTheFullTextKeepsEverything() {
        let standard = ExportCredit(hypothetical: [.planets, .dragonHand, .callippic, .crankKnob, .dialDetails], options: .standard)
        #expect(standard.lines == ["Modern reconstruction (Freeth et al. 2021)",
                                   "Hypothetical: planets, Dragon Hand, Callippic dial, +2 more"])
        #expect(standard.fullText == "Modern reconstruction (Freeth et al. 2021)\n"
            + "Hypothetical: planets, Dragon Hand, Callippic dial, crank knob, dial details")
        #expect(ExportCredit(hypothetical: [], options: .standard).lines == ["Modern reconstruction (Freeth et al. 2021)"])

        let allOptions = ReconstructionOptions(moonPhase: .carmanDiCocco(sunDistanceInMoonDistances: Fraction(19)), calendarRing: .lunar354,
                                               planetCalibration: .exact, dragonHand: false, moonCylinder: .arborBehind)
        let groups = HypotheticalGroup.allCases
        for mask in 0..<(1 << groups.count) {
            let chosen = Set(groups.indices.filter { mask & (1 << $0) != 0 }.map { groups[$0] })
            for options in [ReconstructionOptions.standard, ReconstructionOptions(calendarRing: .lunar354), allOptions] {
                let credit = ExportCredit(hypothetical: chosen, options: options)
                #expect(credit.lines.allSatisfy { $0.count <= ExportCredit.lineLength }, "\(credit.lines)")
                for name in chosen.map(\.rawValue) + ReconstructionCredit.departures(options) {
                    #expect(credit.fullText.contains(name))
                }
            }
        }
        #expect(ExportCredit(hypothetical: [.crankKnob], options: allOptions).lines.last
            == "Alternatives: 354-day calendar ring [BTDR2020], +4 more")
    }

    /// The hypothetical line appears exactly when a hypothetical part is drawn: by default; not
    /// with them hidden; for the Metonic train only its crank knob (one-train view draws the
    /// crank), none once that is left out; for the Callippic train, naming it.
    @Test func hypotheticalLineExactlyWhenAHypotheticalPartIsDrawn() throws {
        let standard = try Self.credit(Self.parsed("--render x.png"))
        #expect(standard.lines.count == 2)
        #expect(standard.lines[1] == "Hypothetical: planets, Dragon Hand, Callippic dial, +2 more")
        #expect(try Self.credit(Self.parsed("--render x.png --hypothetical hidden")).lines
            == ["Modern reconstruction (Freeth et al. 2021)"])
        let metonic = try Self.credit(Self.parsed("--render x.png --train metonic"))
        #expect(metonic.lines == ["Modern reconstruction (Freeth et al. 2021)", "Hypothetical: crank knob"])
        var withoutKnob = Self.parsed("--render x.png --train metonic")
        withoutKnob.parts = .hidden(["crank knob"])
        #expect(try Self.credit(withoutKnob).lines == ["Modern reconstruction (Freeth et al. 2021)"])
        let callippic = try Self.credit(Self.parsed("--render x.png --train callippic"))
        #expect(callippic.lines == ["Modern reconstruction (Freeth et al. 2021)", "Hypothetical: Callippic dial, crank knob"])
        // An alternative gets its line too, and the parts it draws their group.
        let lunar = try Self.credit(Self.parsed("--render x.png --hypothetical hidden --calendar-ring 354"))
        #expect(lunar.lines == ["Modern reconstruction (Freeth et al. 2021)", "Alternatives: 354-day calendar ring [BTDR2020]"])
    }

    /// The settings a record keeps read back through `LaunchOptions.parse` as the same settings,
    /// for a still and a movie, every reconstruction option among them.
    @Test func recordedSettingsReadBackAsTheSameSettings() throws {
        let given = Self.parsed("--render x.png --date -100-03-01 --plates back,front --colors evidence --hypothetical hidden "
            + "--labels on --lettering english --occlusion off --shadows off --finishes off --age polished --train venus --pointer-reset manual --last-reset -101-01-01 "
            + "--leap-step manual --moon-phase carman-di-cocco --sun-distance 40 --calendar-ring 354 "
            + "--planet-calibration exact --dragon-hand off --moon-cylinder wright --knob bronze --anchor 1900-01-01")
        let moment = given.moment
        let options = given.reconstruction(at: moment)
        let arguments = ExportRecord.arguments(plates: given.plates, evidence: given.evidence, labels: given.labels,
                                               lettering: given.lettering, train: given.train, parts: given.parts, options: options,
                                               occlusion: given.occlusion, shadows: given.shadows,
                                               finishes: given.finishes, age: given.age)
        guard case .success(let back) = LaunchOptions.parse(["--render", "x.png", "--date", CalendarDate(moment).description] + arguments) else {
            Issue.record("\(arguments) didn't read back")
            return
        }
        #expect(back.reconstruction(at: moment) == options)
        #expect(back.plates == given.plates && back.evidence == given.evidence && back.labels && back.lettering == .english)
        #expect(!back.occlusion && !back.shadows && !back.finishes)
        #expect(back.age == .polished)
        #expect(back.train == .venus)

        var movie = Movie(path: "/m.mp4", from: CalendarDate("-204-05-12")!.moment, to: CalendarDate("-203-05-12")!.moment,
                          duration: Fraction(5, 2), framesPerSecond: 24, width: 640, height: 360, format: .hevc,
                          camera: OrbitCamera(.back), orbit: Fraction(1, 2), caption: false, credit: true)
        movie.explode = Ramp(from: 0, to: 1)
        movie.cutaway = Cutaway(kind: .quarter, angle: 45)
        movie.cutOpen = .still(1)
        guard case .success(let readMovie) = LaunchOptions.parse(["--video", "/m.mp4"] + movie.arguments),
              case .video(let backMovie) = readMovie.action else {
            Issue.record("\(movie.arguments) didn't read back")
            return
        }
        #expect(backMovie == movie)
    }

    /// A still keeps the record as PNG text chunks, drawn with the credit in its corner.
    @Test func aStillKeepsItsRecord() throws {
        try FileManager.default.createDirectory(at: Self.folder, withIntermediateDirectories: true)
        let (renderer, scene) = try SharedScene.get()
        let plain = try renderer.renderOffscreen(scene.scene(at: Epoch.moment, camera: OrbitCamera(.front).camera), width: 320, height: 200)
        let record = ExportRecord.still(of: scene, at: Epoch.moment, camera: OrbitCamera(.front), width: 320, height: 200,
                                        plates: Plate.shownByDefault, options: .standard, evidence: .standard, train: nil,
                                        exploded: .assembled, cutaway: .closed, labels: false, lettering: .greek, parts: .all,
                                        occlusion: true, shadows: true, finishes: true, age: .used)
        let url = Self.folder.appendingPathComponent("still.png")
        try ExportRecord.writePNG(plain, to: url, record: record)
        let text = Self.pngText(url)
        #expect(text[kCGImagePropertyPNGSoftware as String] == ExportRecord.software)
        #expect(text[kCGImagePropertyPNGDescription as String] == record.text)
        #expect(record.text.hasPrefix(record.credit.fullText + "\nSoftware: " + ExportRecord.software + "\nDate: -0204-05-12 13:21:00 UT\n"))
        #expect(record.text.contains("\nSettings: --date \"-0204-05-12 13:21:00\" --view front --size 320x200 --plates "))
        #expect(ExportRecord.software.hasPrefix("Antikythera \(AboutPanel.version), commit "))
        // A camera none of the views is goes on a line of its own, so the settings still read back.
        var turned = OrbitCamera(.front)
        turned.yaw = .pi / 6
        #expect(ExportRecord.arguments(turned).isEmpty)
        let command = try #require(ExportRecord.command(turned))
        #expect(command.hasPrefix("camera 30.00 "))
        #expect(ExportRecord(settings: [], dates: "", credit: record.credit, camera: command).text.hasSuffix("\nCamera: " + command))
        #expect(ExportRecord.command(OrbitCamera(.back)) == nil)
    }

    /// A movie keeps the record as metadata items; with `credit` off, none.
    @Test func aMovieKeepsItsRecord() async throws {
        try FileManager.default.createDirectory(at: Self.folder, withIntermediateDirectories: true)
        let (renderer, scene) = try SharedScene.get()
        func written(credit: Bool) async throws -> [AVMetadataItem] {
            let movie = Movie(path: Self.folder.appendingPathComponent("credit-\(credit).mp4").path, from: Epoch.moment,
                              to: Epoch.moment.adding(days: Fraction(30)), duration: Fraction(2, 30), width: 320, height: 200,
                              credit: credit)
            try await movie.write(scene: scene, renderer: renderer, plates: Plate.shownByDefault, options: .standard)
            return try await AVURLAsset(url: URL(fileURLWithPath: movie.path)).load(.metadata)
        }
        func value(_ items: [AVMetadataItem], _ identifier: AVMetadataIdentifier) async throws -> String? {
            guard let item = AVMetadataItem.metadataItems(from: items, filteredByIdentifier: identifier).first else { return nil }
            return try await item.load(.stringValue)
        }
        let items = try await written(credit: true)
        var description = try await value(items, .commonIdentifierDescription)
        if description == nil { description = try await value(items, .quickTimeMetadataDescription) }
        #expect(description?.hasPrefix("Modern reconstruction (Freeth et al. 2021)\nHypothetical: planets") == true)
        #expect(description?.contains("\nDate: -0204-05-12 13:21:00 UT to -0204-06-11 13:21:00 UT\n") == true)
        #expect(description?.contains("--caption on --credit on") == true)
        #expect(try await value(items, .commonIdentifierSoftware) == ExportRecord.software)
        #expect(try await written(credit: false).isEmpty)
    }

    /// Every picture output carries the credit by default and drops it with `--credit off`:
    /// `--render`, the window's `capture`, and the three `--layout` drawings.
    @Test func everyPictureOutputCarriesTheCreditUnlessTurnedOff() throws {
        try FileManager.default.createDirectory(at: Self.folder, withIntermediateDirectories: true)
        let (renderer, scene) = try SharedScene.get()
        let url = Self.folder.appendingPathComponent("render.png")
        for credit in [true, false] {
            let options = Self.parsed("--render \(url.path) --date -204-05-12 --size 320x200 --credit \(credit ? "on" : "off")")
            #expect(AntikytheraMain.render(options, to: url.path, width: 320, height: 200, renderer: renderer, scene: scene) == 0)
            #expect((Self.pngText(url)[kCGImagePropertyPNGDescription as String] != nil) == credit)

            let viewer = Viewer(renderer: renderer, scene: scene, moment: Epoch.moment, view: .front)
            viewer.drawableSize = (320, 200)
            viewer.credit = credit
            _ = try viewer.perform(.capture(path: url.path))
            #expect((Self.pngText(url)[kCGImagePropertyPNGDescription as String] != nil) == credit)

            for svg in [LayoutDrawing.svg(at: Epoch.moment, credit: credit), FrontLayoutDrawing.svg(at: Epoch.moment, credit: credit),
                        TrainDrawing.svg(.metonic, at: Epoch.moment, options: .standard, credit: credit)!] {
                #expect(svg.contains(#"<text class="credit""#) == credit)
                #expect(svg.contains("<metadata>\nModern reconstruction (Freeth et al. 2021)") == credit)
            }
        }
        // A drawing's hypothetical line is what it shows: the back's Callippic dial, the front's
        // planets and nodes' train, a back train's pale Callippic gears and its crank's knob.
        #expect(LayoutDrawing.svg(at: Epoch.moment).contains(">Hypothetical: Callippic dial</text>"))
        #expect(FrontLayoutDrawing.svg(at: Epoch.moment).contains(">Hypothetical: planets, Dragon Hand</text>"))
        #expect(TrainDrawing.svg(.metonic, at: Epoch.moment, options: .standard)!.contains(">Hypothetical: Callippic dial, crank knob</text>"))
        // The option is for pictures only.
        #expect(Self.parsed("--layout a.svg --credit off").credit == false)
        #expect(Self.parsed("--video a.mp4 --from -204-05-12 --to -203-05-12 --credit off").credit == false)
        if case .success = LaunchOptions.parse(["--readout", "--credit", "off"]) { Issue.record("--readout took --credit") }
    }
}
