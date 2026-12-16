import Mechanism
import Testing
@testable import WebCore

/// The text the core hands JavaScript is split on newlines into lines and on tabs into fields
/// (`Web/core/core.js`), so a field holding either would cut a note short or make a line of
/// junk with no error. Each kind of line has its count of fields, checked here for every line
/// written, so a tab or a paragraph break slipped into a setting's note, a label or a reading
/// fails (fresh-eyes review, step 79).
@Suite struct TextAnswersTests {
    /// Every line of `text` starts with a kind `fields` knows and has its count of fields.
    static func expectFields(_ text: String, _ fields: [String: Int], _ what: String) {
        for line in text.split(separator: "\n", omittingEmptySubsequences: false) {
            let parts = line.split(separator: "\t", omittingEmptySubsequences: false)
            #expect(fields[String(parts[0])] == parts.count, "\(what): \(line)")
        }
    }

    @Test func everyFieldHoldsNoTabOrNewline() {
        Self.expectFields(ShownSettings.words, ["setting": 6, "choice": 3, "alternativesNote": 2, "anchorRangeNote": 2], "settings' words")
        let options = [ReconstructionOptions.standard, ReconstructionOptions(dragonHand: false)]
        for option in options {
            Self.expectFields(ShownView.words(options: option), ["plate": 3, "look": 3, "legend": 4, "train": 3], "views' words")
        }
        // The notables' lines are named by their command words, each three fields.
        let notables = Dictionary(uniqueKeysWithValues: NotableMoment.allCases.map { ($0.rawValue, 3) })
        Self.expectFields(ShownMoment().notables(options: .standard), notables, "moments")
        let stopped = ReconstructionOptions(pointerReset: .manual(lastReset: Epoch.moment))
        Self.expectFields(ShownMoment(Epoch.moment.adding(days: Fraction(20_000))).notables(options: stopped), notables, "moments, stopped")
        // The readings, at a date a glyph is near and with both spiral pointers stopped.
        for (moment, option) in [(CalendarDate("2026-12-20")!.moment, ReconstructionOptions.standard),
                                 (Epoch.moment.adding(days: Fraction(20_000)), stopped)] {
            let r = Readings(at: moment, options: option)
            for field in [r.setting, r.moon, r.sun, r.metonic, r.games, r.saros, r.nextEclipse, r.b1] {
                #expect(!field.contains("\t") && !field.contains("\n"), "reading: \(field)")
            }
        }
    }
}
