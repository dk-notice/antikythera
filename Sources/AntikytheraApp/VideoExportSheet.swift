import AppKit
import Mechanism
import SwiftUI

/// File → Export Video (⌘E): the movie's dates, length, size, format, camera, caption and credit, then a
/// save panel, then the `video` command, so the sheet makes exactly the movie the control channel
/// would (step 9a). While it writes, the sheet shows its progress and a Cancel button (`video
/// cancel`); the window can still be used, but its changes don't reach the movie.
struct VideoExportSheet: View {
    let viewer: Viewer

    @State private var fromText = ""
    @State private var toText = ""
    @State private var seconds = 10.0
    @State private var framesPerSecond = 30
    @State private var size = Self.sizes[1]
    @State private var format = Movie.Format.h264
    /// Nil: the window's camera as it is now.
    @State private var view: OrbitCamera.View?
    @State private var orbit = 0.0
    @State private var caption = true
    @State private var credit = true
    /// Why the last Export was refused.
    @State private var problem: String?

    static let sizes = [(label: "1280 × 720", width: 1280, height: 720),
                        (label: "1920 × 1080", width: 1920, height: 1080),
                        (label: "3840 × 2160", width: 3840, height: 2160)]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Export Video").font(.headline)
            if let video = viewer.video, video.isWriting {
                progress(video)
            } else {
                form
                if let outcome = viewer.video?.outcome { result(outcome) }
                if let problem { Text(problem).foregroundStyle(.red).fixedSize(horizontal: false, vertical: true) }
                HStack {
                    Spacer()
                    Button("Close") { viewer.videoSheetShown = false }
                        .keyboardShortcut(.cancelAction)
                    Button("Export…") { export() }
                        .keyboardShortcut(.defaultAction)
                }
            }
        }
        .padding(20)
        .frame(width: 440)
        .onAppear {
            let date = CalendarDate(viewer.moment)
            fromText = DateEntry.text(date)
            toText = DateEntry.text(date.adding(months: 12) ?? date)
        }
    }

    private var form: some View {
        Form {
            TextField("From", text: $fromText)
            TextField("To", text: $toText)
            TextField("Seconds", value: $seconds, format: .number)
            Picker("Frames a second", selection: $framesPerSecond) {
                ForEach([24, 30, 60], id: \.self) { Text("\($0)").tag($0) }
            }
            Picker("Size", selection: Binding(get: { size.label }, set: { label in
                size = Self.sizes.first { $0.label == label } ?? size
            })) {
                ForEach(Self.sizes, id: \.label) { Text($0.label).tag($0.label) }
            }
            Picker("Format", selection: $format) {
                ForEach(Movie.Format.allCases, id: \.self) { Text($0.label).tag($0) }
            }
            Picker("Camera", selection: $view) {
                Text("As in the window").tag(OrbitCamera.View?.none)
                ForEach(OrbitCamera.View.allCases, id: \.self) { Text($0.rawValue.capitalized).tag(Optional($0)) }
            }
            TextField("Turns round", value: $orbit, format: .number)
                .help("How many times the camera circles the mechanism during the movie; 0 keeps it still")
            Toggle("Date caption", isOn: $caption)
            Toggle("Credit line", isOn: $credit)
                .help("Under the date: who reconstructed it, which parts shown are hypothetical, and any alternative chosen; with it, the full record goes in the file")
        }
        .help("Dates in UT: \(DateEntry.example)")
    }

    private func progress(_ video: VideoExport) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(URL(fileURLWithPath: video.movie.path).lastPathComponent)
            ProgressView(value: Double(video.framesDone), total: Double(video.movie.frameCount))
            Text("\(video.framesDone) of \(video.movie.frameCount) frames").monospacedDigit()
            HStack {
                Spacer()
                Button("Cancel") { _ = try? viewer.perform(.videoCancel) }
                    .keyboardShortcut(.cancelAction)
            }
        }
    }

    @ViewBuilder
    private func result(_ outcome: VideoExport.Outcome) -> some View {
        switch outcome {
        case .finished:
            HStack {
                Text("Saved \(URL(fileURLWithPath: viewer.video?.movie.path ?? "").lastPathComponent)")
                Button("Show in Finder") {
                    if let path = viewer.video?.movie.path {
                        NSWorkspace.shared.activateFileViewerSelecting([URL(fileURLWithPath: path)])
                    }
                }
            }
        case .canceled:
            Text("Canceled: nothing was kept.")
        case .failed(let message):
            Text("Failed: \(message)").foregroundStyle(.red)
        }
    }

    /// Checks what can be checked before asking where to save, then runs the `video` command.
    private func export() {
        problem = nil
        guard let from = DateEntry.parse(fromText), let to = DateEntry.parse(toText) else {
            problem = "Type both dates as \(DateEntry.example)."
            return
        }
        // Seconds past the longest movie (all its frames at 1 a second) are refused here, before
        // `exact` turns them into a fraction that could overflow.
        guard seconds.isFinite, seconds > 0, seconds <= Double(Movie.maximumFrames), orbit.isFinite, abs(orbit) <= 100 else {
            problem = "Seconds must be above 0 and at most \(Movie.maximumFrames), and turns round at most 100 either way."
            return
        }
        // A stand-in path with the right extension, so everything but the path is checked before
        // the save panel asks for the real one.
        var movie = Movie(path: "/" + format.rawValue + (format == .png ? "" : ".mov"), from: from.moment, to: to.moment,
                          duration: Self.exact(seconds), framesPerSecond: framesPerSecond,
                          width: size.width, height: size.height, format: format, orbit: Self.exact(orbit),
                          caption: caption, credit: credit)
        if let early = movie.problem {
            problem = early.description
            return
        }
        guard let path = savePath(suggesting: "Antikythera \(CalendarDate(from.moment).historicalYear)") else { return }
        movie.path = path
        do {
            _ = try viewer.perform(.video(movie, view: view))
        } catch {
            problem = String(describing: error)
        }
    }

    /// The file (or, for PNG frames, the folder) to write, from a save panel; nil if canceled.
    private func savePath(suggesting name: String) -> String? {
        let panel = NSSavePanel()
        panel.canCreateDirectories = true
        if format == .png {
            panel.nameFieldStringValue = name + " frames"
            panel.message = "The PNG frames go in a new folder with this name."
        } else {
            let ext = format == .prores ? "mov" : "mp4"
            panel.nameFieldStringValue = name + "." + ext
            // H.264 and HEVC go in either container, as `Movie` writes both; ProRes only in .mov.
            panel.allowedContentTypes = format == .prores ? [.quickTimeMovie] : [.mpeg4Movie, .quickTimeMovie]
        }
        guard panel.runModal() == .OK, let url = panel.url else { return nil }
        return url.path
    }

    /// A typed number as an exact fraction, to the thousandth: what the field shows.
    private static func exact(_ value: Double) -> Fraction {
        Fraction(Int128((value * 1000).rounded()), 1000)
    }
}
