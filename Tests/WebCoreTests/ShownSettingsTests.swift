import Mechanism
import Testing
@testable import WebCore

/// The web viewer's settings (`ShownSettings`): held as the Mac's `Viewer` holds its options, so a
/// by-hand reset or an anchor stays where it was set as the date moves on. Each command word's
/// effect on the readout is checked against the Mac's in WebAssembly (`Web/core/check.mjs`,
/// `Web/core/readouts.txt`).
@Suite struct ShownSettingsTests {
    static let set = CalendarDate("2026-12-07T12:00")!.moment
    static let later = CalendarDate("2031-06-01")!.moment

    /// The options' codes counted a by-hand reset as made at whatever date was shown, so the
    /// pointers never fell behind. Held, it stays at the moment it was made.
    @Test func aByHandResetAndAnchorStayWhereTheyWereSetAsTheDateMoves() throws {
        var settings = ShownSettings()
        try settings.perform("pointer-reset manual", at: Self.set)
        try settings.perform("leap-step manual", at: Self.set)
        try settings.perform("anchor 2026-12-07T12:00", at: Self.set)
        // Asking for by hand again, later, keeps the last reset, as the Mac's command does.
        try settings.perform("pointer-reset manual", at: Self.later)
        #expect(settings.options.pointerReset == .manual(lastReset: Self.set))
        #expect(settings.options.leapStep == .manual(lastStep: Self.set))
        #expect(settings.options.reanchor?.moment == Self.set)
        #expect(Readout.text(at: Self.later, options: settings.options).contains("last reset 2026-12-07 12:00:00 UT"))

        try settings.perform("reset", at: Self.later)
        try settings.perform("step-ring", at: Self.later)
        #expect(settings.options.pointerReset == .manual(lastReset: Self.later))
        #expect(settings.options.leapStep == .manual(lastStep: Self.later))
        #expect(settings.text(at: Self.later).contains("lastReset\t\(DateEntry.text(CalendarDate(Self.later)))"))
        try settings.perform("defaults", at: Self.later)
        #expect(settings.options == .standard)
    }

    @Test func aRefusedSettingChangesNothing() throws {
        var settings = ShownSettings()
        try settings.perform("moon-phase carman-di-cocco 40", at: Self.set)
        let before = settings.options
        for bad in ["", "dragon-hand maybe", "moon-phase carman-di-cocco 1", "moon-phase carman-di-cocco 19 2",
                    "calendar-ring 360", "reset", "step-ring", "anchor yesterday", "anchor -3000-01-01",
                    "anchor 3001-01-01", "reset now", "video"] {
            #expect(throws: Refusal.self, "\(bad)") { try settings.perform(bad, at: Self.set) }
            #expect(settings.options == before, "\(bad)")
        }
    }

    /// The drawer is built from these words, so every setting must have its line and as many
    /// choice lines as its picker has (`Setting.choices`), and its state a choice for each.
    @Test func theDrawersWordsAndStateCoverEverySetting() {
        let lines = ShownSettings.words.split(separator: "\n").map { $0.split(separator: "\t", omittingEmptySubsequences: false) }
        for setting in Setting.allCases {
            #expect(lines.contains { $0.count == 6 && $0[0] == "setting" && $0[1] == setting.rawValue }, "\(setting)")
            #expect(lines.filter { $0[0] == "choice" && $0[1] == setting.rawValue }.count == setting.choices.count, "\(setting)")
        }
        let state = ShownSettings().text(at: Self.set)
        for setting in Setting.allCases { #expect(state.contains("\(setting.rawValue)\t\(setting.choice(in: .standard))"), "\(setting)") }
        #expect(state.contains("anchorAllowed\t1"))
        #expect(ShownSettings().text(at: CalendarDate("3001-01-01")!.moment).contains("anchorAllowed\t0"))
    }
}
