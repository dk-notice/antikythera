import AppKit
import Mechanism
import Scene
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
        let viewer = Viewer(renderer: renderer, scene: try MechanismScene(),
                            moment: moment, view: options.view ?? .threeQuarter, plates: options.plates,
                            options: options.reconstruction(at: moment), evidence: options.evidence, labels: options.labels,
                            lettering: options.lettering)
        if let speed = options.run { _ = try viewer.perform(.run(daysPerSecond: speed)) }
        viewer.settingsShown = options.settings
        viewer.barShown = options.bar
        viewer.credit = options.credit
        viewer.occlusion = options.occlusion
        viewer.shadows = options.shadows
        viewer.finishes = options.finishes
        viewer.age = options.age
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
                if case .success(let viewer) = viewer { ViewMenu(viewer: viewer) }
            }
            CommandMenu("Mechanism") {
                if case .success(let viewer) = viewer { MechanismMenu(viewer: viewer) }
            }
            CommandMenu("Moments") {
                if case .success(let viewer) = viewer { MomentsMenu(viewer: viewer) }
            }
        }
    }
}

/// The View menu's own items, in groups (step 55): the faces; how parts are colored and whether
/// the hypothetical ones show; what is drawn; the two ways of looking inside; the window's panel
/// and bar. Each item runs a command through `Viewer.perform`, as the control channel does.
private struct ViewMenu: View {
    let viewer: Viewer

    var body: some View {
        Button("Front") { run(.view(.front)) }.keyboardShortcut("1", modifiers: .command)
        Button("Back") { run(.view(.back)) }.keyboardShortcut("2", modifiers: .command)
        Button("Side") { run(.view(.side)) }.keyboardShortcut("3", modifiers: .command)
        Button("Three-Quarter") { run(.view(.threeQuarter)) }.keyboardShortcut("4", modifiers: .command)
        Divider()
        Menu("Evidence") { ColorsChoice(viewer: viewer) }
        Menu("Hypothetical Parts") {
            Toggle("Show", isOn: Binding(get: { !viewer.evidence.hidesHypothetical }, set: { _ in run(.hypothetical(true)) }))
            Toggle("Hide", isOn: Binding(get: { viewer.evidence.hidesHypothetical }, set: { _ in run(.hypothetical(false)) }))
        }
        Divider()
        PlatesMenu(viewer: viewer)
        Menu("Show Train") { TrainPicker(viewer: viewer).pickerStyle(.inline).labelsHidden() }
        Toggle("Part Stamps", isOn: Binding(get: { viewer.labels }, set: { run(.labels($0)) }))
            .keyboardShortcut("l", modifiers: [.command, .option])
        Toggle("English Lettering", isOn: Binding(get: { viewer.lettering == .english },
                                                  set: { run(.lettering($0 ? .english : .greek)) }))
        Toggle("Ambient Occlusion", isOn: Binding(get: { viewer.occlusion }, set: { run(.occlusion($0)) }))
        Toggle("Shadows", isOn: Binding(get: { viewer.shadows }, set: { run(.shadows($0)) }))
        Toggle("Finishes", isOn: Binding(get: { viewer.finishes }, set: { run(.finishes($0)) }))
        Menu("Age") {
            Picker("Age", selection: Binding(get: { viewer.age }, set: { run(.age($0)) })) {
                ForEach(Age.allCases, id: \.self) { Text($0.title).tag($0) }
            }
            .pickerStyle(.inline).labelsHidden()
        }
        Divider()
        Toggle("Exploded View", isOn: Binding(get: { viewer.exploded.amount > 0 },
                                              set: { run(.explode(ExplodedView(amount: $0 ? 1 : 0))) }))
            .keyboardShortcut("x", modifiers: [.command, .option])
        Toggle("Cutaway", isOn: Binding(get: { viewer.cutaway.open > 0 },
                                        set: { run(.cutaway(kind: $0 ? viewer.cutaway.kind : nil, angle: nil, open: nil)) }))
            .keyboardShortcut("k", modifiers: [.command, .option])
        Divider()
        Button(viewer.settingsShown ? "Hide Settings" : "Show Settings") { viewer.settingsShown.toggle() }
            .keyboardShortcut("i", modifiers: [.command, .control])
        Button(viewer.barShown ? "Hide Control Bar" : "Show Control Bar") { viewer.barShown.toggle() }
            .keyboardShortcut("b", modifiers: [.command, .option])
    }

    private func run(_ command: ControlCommand) { _ = try? viewer.perform(command) }
}

/// The three looks as checked items, in the View menu and the Settings panel (step 55). All three
/// stay enabled while hypothetical parts are hidden: Mark Hypothetical then still draws the
/// inferred parts pale and leaves out the restored letters, so it isn't Bronze (it was grayed out
/// from 2026-12-10 on that belief; enabled again, recommended, owner OK'd, 2026-12-13).
struct ColorsChoice: View {
    let viewer: Viewer

    var body: some View {
        ForEach(EvidenceView.Colors.allCases, id: \.self) { colors in
            Toggle(colors.label, isOn: Binding(get: { viewer.evidence.colors == colors },
                                               set: { _ in _ = try? viewer.perform(.colors(colors)) }))
        }
    }
}

/// The Mechanism menu (step 55): actions on the machine rather than on the view. The arrow keys
/// and space do the day and month steps and Run/Stop in the window (`DateKeys`); the menu gives
/// them no key of its own, so typing in the date field keeps its arrows.
private struct MechanismMenu: View {
    let viewer: Viewer

    var body: some View {
        Button("Now") { run(.now) }
        Button("Epoch") { run(.epoch) }
        Divider()
        ForEach([ControlCommand.StepUnit.day, .month, .year], id: \.self) { unit in
            Button("\(unit.rawValue.capitalized) Back") { run(.step(count: -1, unit: unit)) }
            Button("\(unit.rawValue.capitalized) Forward") { run(.step(count: 1, unit: unit)) }
        }
        Divider()
        Button(viewer.running == nil ? "Run" : "Stop") {
            run(viewer.running == nil ? .run(daysPerSecond: viewer.speed) : .stop)
        }
        Divider()
        Button("Reset Spiral Pointers") { run(.reset) }
            .keyboardShortcut("r", modifiers: [.command, .shift])
            .disabled(viewer.options.pointerReset == .automatic)
        Button("Step Calendar Ring") { run(.stepRing) }
            .disabled(viewer.options.leapStep == .automatic)
    }

    private func run(_ command: ControlCommand) { _ = try? viewer.perform(command) }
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
                Text("Reset needed: \(waiting) (Mechanism → Reset Spiral Pointers)")
                    .foregroundStyle(.orange)
            }
            if viewer.options.calendarRing == .egyptian365, viewer.calendarRing.stepsDue != 0 {
                Text("Calendar ring off by \(abs(viewer.calendarRing.stepsDue)) day(s) (Mechanism → Step Calendar Ring)")
                    .foregroundStyle(.orange)
            }
            if viewer.options.calendarRing == .lunar354, viewer.lunarRing.intercalationsDue != 0 {
                Text("Lunar ring off by \(abs(viewer.lunarRing.intercalationsDue)) month(s) (Mechanism → Step Calendar Ring)")
                    .foregroundStyle(.orange)
            }
            if let train = viewer.train {
                Text("One train shown: \(train.label(options: viewer.options)), from the crank (View → Show Train)")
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
