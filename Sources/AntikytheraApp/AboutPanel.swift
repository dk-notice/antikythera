import AppKit

/// Antikythera → About Antikythera: macOS's standard About panel, given the version and the
/// credits explicitly, so it reads the same from `swift run` (no app bundle) as from
/// `build/Antikythera.app`. Adapted from Lepine's.
enum AboutPanel {
    /// The version the panel and `--version` show. `scripts/make-app.sh` reads it from this line
    /// into the app's Info.plist, and `scripts/make-release.sh` refuses a tag that doesn't match
    /// it, so it is written in one place only.
    nonisolated static let version = "1.0.1"

    /// What the app is and whose work it rests on (the README's credits; every source:
    /// `docs/research.md`, every outside file and its license: `ASSETS.md`). Markdown, so the
    /// links can be clicked.
    nonisolated static let creditsMarkdown = """
        The Antikythera Mechanism as Freeth et al. reconstructed it in 2021, every gear, pointer \
        and dial moved from the published tooth counts. Parts with no surviving evidence are \
        labeled hypothetical.

        Reconstruction: T. Freeth, D. Higgon, A. Dacanalis, L. MacDonald, M. Georgakopoulou and \
        A. Wojcik, [Scientific Reports 11:5821](https://doi.org/10.1038/s41598-021-84310-w) (2021), \
        with the back gearing of the Antikythera Mechanism Research Project (2006, 2008). Every \
        other source is listed in the project's research notes.

        English lettering: the editors' translations of the inscriptions, the Back Plate's from \
        P. Iversen and A. Jones, [Archive for History of Exact Sciences 73](https://archive.nyu.edu/bitstream/2451/48012/2/Iversen%20and%20Jones%202019%20BPI%20AHES.pdf) \
        (2019), CC BY 4.0; the Back Cover's, Front Cover's and Parapegma's from \
        [Almagest 7(1)](https://archive.nyu.edu/handle/2451/71597) (2016), CC BY-NC 4.0.

        Greek letters: the Aegean font by George Douros, free for any use. \
        Labels: Antikythera Labels, from Routed Gothic Narrow by Darren Embry, SIL Open Font License 1.1. \
        Studio lighting: "Studio Small 09" by Sergej Majboroda, [Poly Haven](https://polyhaven.com/a/studio_small_09), CC0. \
        Renderer adapted from [Lepine](https://github.com/dk-notice/lepine).

        [github.com/dk-notice/antikythera](https://github.com/dk-notice/antikythera)
        """

    /// The copyright and license line, as in `LICENSE`: the code is MIT, but the app compiles in
    /// the editors' translations, each under its own license (decided in the light session of
    /// 2026-12-13: recommended, owner OK'd).
    nonisolated static let copyright = "© 2026 dk-notice. Code: MIT License. Inscription translations: CC BY 4.0 (Iversen & Jones 2019) and CC BY-NC 4.0 (Almagest 2016); see credits."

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
