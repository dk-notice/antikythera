import AppKit
import Mechanism

/// Antikythera → About Antikythera: macOS's standard About panel, given the version and the
/// credits explicitly, so it reads the same from `swift run` (no app bundle) as from
/// `build/Antikythera.app`. Adapted from Lepine's.
enum AboutPanel {
    /// The version the panel and `--version` show. `scripts/make-app.sh` reads it from this line
    /// into the app's Info.plist, and `scripts/make-release.sh` refuses a tag that doesn't match
    /// it, so it is written in one place only.
    nonisolated static let version = "1.0.1"

    /// The credits and the license line are Mechanism's (`Credits`), shared with the web's About.
    nonisolated static var creditsMarkdown: String { Credits.markdown }
    nonisolated static var copyright: String { Credits.copyright }

    /// `--version`'s text: the version, then the credits as plain text, links written out.
    nonisolated static var text: String {
        let plain = creditsMarkdown.replacing(/\[([^\]]+)\]\(([^)]+)\)/) { match in
            match.output.1 == match.output.2.replacing("https://", with: "") ? match.output.1 : "\(match.output.1) (\(match.output.2))"
        }
        return "Antikythera \(version)\n\n\(plain)\n\n\(copyright)"
    }

    /// The credits as the panel shows them: small, centered, in the label color so they read in
    /// dark mode (Markdown alone would give black Helvetica). Paragraphs are kept apart by a
    /// blank line, which `inlineOnlyPreservingWhitespace` leaves in the text.
    static func credits() -> NSAttributedString {
        let parsed = (try? AttributedString(
            markdown: creditsMarkdown,
            options: .init(interpretedSyntax: .inlineOnlyPreservingWhitespace))) ?? AttributedString(creditsMarkdown)
        let text = NSMutableAttributedString(parsed)
        let paragraph = NSMutableParagraphStyle()
        paragraph.alignment = .center
        text.addAttributes([.font: NSFont.systemFont(ofSize: NSFont.smallSystemFontSize),
                            .foregroundColor: NSColor.labelColor,
                            .paragraphStyle: paragraph],
                           range: NSRange(location: 0, length: text.length))
        return text
    }

    /// Shows the panel when there is a window app to show it in; a viewer run by the tests has
    /// none.
    @MainActor static func showIfRunning() {
        guard NSApp?.isRunning == true else { return }
        NSApp.orderFrontStandardAboutPanel(options: [
            .applicationName: "Antikythera",
            .applicationVersion: version,
            // An empty build number, so the panel shows "Version 0.2" rather than "Version 0.2 (1)".
            .version: "",
            .credits: credits(),
            NSApplication.AboutPanelOptionKey(rawValue: "Copyright"): copyright,
        ])
        NSApp.activate()
    }
}
