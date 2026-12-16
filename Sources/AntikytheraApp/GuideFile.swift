import Foundation
import Mechanism

/// The guide's cards file (`Resources/guide.md`, step 80a), read once from the app's bundle. A
/// file missing from the bundle reads as empty: every card then shows its title and reading
/// only, and `GuideTests` fails, as it reads the same file.
enum GuideFile {
    static let text: GuideText = {
        guard let url = Bundle.module.url(forResource: "guide", withExtension: "md"),
              let markdown = try? String(contentsOf: url, encoding: .utf8) else { return GuideText(markdown: "") }
        return GuideText(markdown: markdown)
    }()
}
