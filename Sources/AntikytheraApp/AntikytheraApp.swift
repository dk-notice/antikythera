import AppKit
import Mechanism
import Renderer
import SwiftUI

/// The window app: one window showing the mechanism at a moment, with the date and b1's angle in
/// a corner. Drag to orbit, scroll or pinch to zoom. With `--control`, commands sent to the
/// control channel change what it shows.
struct AntikytheraApp: App {
    /// The window's size on first launch, in points; also `--render`'s default size in pixels.
    nonisolated static let defaultSize = (width: 1280, height: 800)

    /// Set by `AntikytheraMain` before the app starts.
    @MainActor static var launchOptions = LaunchOptions()

    @NSApplicationDelegateAdaptor private var appDelegate: AppDelegate
    /// One renderer, scene and viewer for the one window. If Metal can't start, the window says
    /// why instead of staying blank.
    @State private var viewer = Result { () throws -> Viewer in
        let renderer = try FrameRenderer()
        let options = AntikytheraApp.launchOptions
        let moment = options.moment
        let viewer = Viewer(renderer: renderer, scene: try MechanismScene(renderer: renderer),
                            moment: moment, view: options.view, plates: options.plates,
                            options: options.reconstruction(at: moment), evidence: options.evidence, labels: options.labels,
                            lettering: options.lettering)
        if let speed = options.run { _ = try viewer.perform(.run(daysPerSecond: speed)) }
        viewer.settingsShown = options.settings
        viewer.barShown = options.bar
        if options.savedSettings { viewer.savedSettings = .app }
        return viewer
    }

    var body: some Scene {
        Window("Antikythera", id: "mechanism") {
            switch viewer {
            case .success(let viewer):
                MechanismView(viewer: viewer)
                    .ignoresSafeArea()
                    .overlay(alignment: .bottom) {
                        VStack(alignment: .leading, spacing: 0) {
                            // The label sits above the bar's left end; with the bar hidden, at
                            // the window's bottom left rather than centered on its own.
                            MomentLabel(viewer: viewer)
                                .frame(maxWidth: viewer.barShown ? nil : .infinity, alignment: .leading)
                            if viewer.barShown { ControlBar(viewer: viewer) }
                        }
                    }
                    .inspector(isPresented: Bindable(viewer).settingsShown) {
                        SettingsPanel(viewer: viewer)
                            .inspectorColumnWidth(min: 260, ideal: 300, max: 420)
                    }
                    .sheet(isPresented: Bindable(viewer).videoSheetShown) { VideoExportSheet(viewer: viewer) }
                    .task { appDelegate.startControlChannel(for: viewer) }
            case .failure(let error):
                Text("Antikythera can't draw: \(String(describing: error))")
                    .padding()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .defaultSize(width: CGFloat(Self.defaultSize.width), height: CGFloat(Self.defaultSize.height))
        .commands {
            CommandGroup(replacing: .appInfo) {
                // Through the `about` command, as the control channel sends it; directly when
                // Metal couldn't start, so the version can still be seen.
                switch viewer {
                case .success(let viewer): Button("About Antikythera") { _ = try? viewer.perform(.about) }
                case .failure: Button("About Antikythera") { AboutPanel.showIfRunning() }
                }
            }
            CommandGroup(replacing: .importExport) {
                if case .success(let viewer) = viewer {
                    Button("Export Video…") { viewer.videoSheetShown = true }
                        .keyboardShortcut("e", modifiers: .command)
                }
            }
            CommandGroup(after: .toolbar) {
                if case .success(let viewer) = viewer {
                    Button(viewer.settingsShown ? "Hide Settings" : "Show Settings") { viewer.settingsShown.toggle() }
                        .keyboardShortcut("i", modifiers: [.command, .control])
                    Button(viewer.barShown ? "Hide Control Bar" : "Show Control Bar") { viewer.barShown.toggle() }
                        .keyboardShortcut("b", modifiers: [.command, .option])
                    PlatesMenu(viewer: viewer)
                    Menu("Show Train") { TrainPicker(viewer: viewer).pickerStyle(.inline).labelsHidden() }
                    Toggle("Exploded View", isOn: Binding(get: { viewer.exploded.amount > 0 },
                                                          set: { _ = try? viewer.perform(.explode(ExplodedView(amount: $0 ? 1 : 0))) }))
                        .keyboardShortcut("x", modifiers: [.command, .option])
                    Toggle("Cutaway", isOn: Binding(get: { viewer.cutaway.open > 0 },
                                                    set: { _ = try? viewer.perform(.cutaway(kind: $0 ? viewer.cutaway.kind : nil, angle: nil, open: nil)) }))
                        .keyboardShortcut("k", modifiers: [.command, .option])
                    Toggle("Tint by Evidence", isOn: Binding(get: { viewer.evidence.tint },
                                                             set: { _ = try? viewer.perform(.evidence($0)) }))
                    Toggle("Hide Hypothetical Parts", isOn: Binding(get: { viewer.evidence.hidesHypothetical },
                                                                    set: { _ = try? viewer.perform(.hypothetical(!$0)) }))
                    Toggle("Labels", isOn: Binding(get: { viewer.labels }, set: { _ = try? viewer.perform(.labels($0)) }))
                        .keyboardShortcut("l", modifiers: [.command, .option])
                    Toggle("English Lettering", isOn: Binding(get: { viewer.lettering == .english },
                                                              set: { _ = try? viewer.perform(.lettering($0 ? .english : .greek)) }))
                    Button("Reset Spiral Pointers") { _ = try? viewer.perform(.reset) }
                        .keyboardShortcut("r", modifiers: [.command, .shift])
                        .disabled(viewer.options.pointerReset == .automatic)
                    Button("Step Calendar Ring") { _ = try? viewer.perform(.stepRing) }
                        .disabled(viewer.options.leapStep == .automatic)
                }
            }
        }
    }
}

/// View → Plates: a checkbox for each plate. Each click runs the `plates` command, as the control
/// channel does.
private struct PlatesMenu: View {
    let viewer: Viewer

    var body: some View {
        Menu("Plates") {
            ForEach(Plate.allCases, id: \.self) { plate in
                Toggle(plate.label, isOn: Binding(
                    get: { viewer.plates.contains(plate) },
                    set: { on in
                        var shown = viewer.plates
                        if on { shown.insert(plate) } else { shown.remove(plate) }
                        _ = try? viewer.perform(.plates(shown))
                    }))
            }
        }
    }
}

/// The moment shown and b1's angle, in the window's corner; under the manual pointer reset, which
/// spiral pointers are stopped waiting for one, and under the manual leap step, how far the
/// calendar ring (or the lunar ring) is off.
private struct MomentLabel: View {
    let viewer: Viewer

    var body: some View {
        let date = CalendarDate(viewer.moment)
        let degrees = MainDrive.angle(at: viewer.moment) * 180 / .pi
        VStack(alignment: .leading, spacing: 2) {
            Text("\(date.description) UT · \(date.historicalYear)")
            // Cut, not rounded, so 359.999° never reads 360.00°.
            Text("b1 \(String(format: "%.2f", (degrees * 100).rounded(.down) / 100))°")
            if let waiting = Self.resetNeeded(viewer.dials) {
                Text("Reset needed: \(waiting) (View → Reset Spiral Pointers)")
                    .foregroundStyle(.orange)
            }
            if viewer.options.calendarRing == .egyptian365, viewer.calendarRing.stepsDue != 0 {
                Text("Calendar ring off by \(abs(viewer.calendarRing.stepsDue)) day(s) (View → Step Calendar Ring)")
                    .foregroundStyle(.orange)
            }
            if viewer.options.calendarRing == .lunar354, viewer.lunarRing.intercalationsDue != 0 {
                Text("Lunar ring off by \(abs(viewer.lunarRing.intercalationsDue)) month(s) (View → Step Calendar Ring)")
                    .foregroundStyle(.orange)
            }
            if let train = viewer.train {
                Text("One train shown: \(TrainListing.label(train, options: viewer.options)), from the crank (View → Show Train)")
            }
            Text(viewer.evidence.legend)
        }
        .font(.system(size: 12).monospacedDigit())
        .foregroundStyle(.white.opacity(0.85))
        .padding(10)
        .allowsHitTesting(false)
    }

    /// "Metonic", "Saros" or "Metonic and Saros" while stopped; nil while both run.
    static func resetNeeded(_ dials: BackDials) -> String? {
        let names = [dials.metonicStop.map { _ in "Metonic" }, dials.sarosStop.map { _ in "Saros" }].compactMap { $0 }
        return names.isEmpty ? nil : names.joined(separator: " and ")
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var channel: ControlChannel?
    /// The window's viewer, so quitting can stop a movie being written.
    private weak var viewer: Viewer?

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Run from `swift run` or the bare executable there is no app bundle, so macOS would treat
        // it as a background tool: no Dock icon and the window behind the terminal.
        NSApp.setActivationPolicy(.regular)
        NSApp.activate()
    }

    /// Keeps the viewer, and listens for commands if `--control` asked for it; once only.
    func startControlChannel(for viewer: Viewer) {
        self.viewer = viewer
        guard channel == nil, case .window(let path?) = AntikytheraApp.launchOptions.action else { return }
        do {
            channel = try ControlChannel(path: path) { line in
                await viewer.respond(to: line)
            }
            print("Listening for commands at \(path)")
        } catch {
            AntikytheraMain.report(error)
        }
    }

    /// Quitting (or closing the window) while a movie is written cancels it first, so its
    /// half-written file is removed rather than left behind.
    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        guard let video = viewer?.video, video.isWriting, let task = video.task else { return .terminateNow }
        task.cancel()
        Task {
            await task.value
            NSApp.reply(toApplicationShouldTerminate: true)
        }
        return .terminateLater
    }

    func applicationWillTerminate(_ notification: Notification) {
        channel?.close()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }
}
