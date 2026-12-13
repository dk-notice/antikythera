import Foundation
import Testing
@testable import AntikytheraApp

/// The design lock (step 53, docs/features/design-lock.md).
@MainActor @Suite struct DesignLockTests {
    static let stored = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        .appendingPathComponent("References/design-manifest.txt")
    static let output = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        .appendingPathComponent("build/design-manifest.txt")

    /// Every drawn part has the place, size, triangles and volume the approved manifest gives,
    /// under every setting that changes what is drawn, so no part moves, grows or changes shape
    /// unnoticed. A failure lists each changed part, old and new, and writes the drawn model's
    /// manifest to build/design-manifest.txt: replace the stored one only after the owner has
    /// seen the list and agreed (CLAUDE.md, "Fidelity"). Over a second: seventeen settings measured,
    /// each mesh read back from the GPU once.
    @Test func theDrawnModelMatchesTheApprovedManifest() throws {
        // A setting that changes which parts are drawn but isn't in the manifest would leave its
        // parts unlocked.
        for options in PartLabels.optionSets {
            #expect(DesignManifest.settings.contains { $0.options == options && $0.lettering == .greek },
                    "PartLabels.optionSets has a setting DesignManifest.settings lacks: \(options)")
        }
        let (renderer, scene) = try SharedScene.get()
        let drawn = DesignManifest.tables(renderer: renderer, scene: scene)
        let text = DesignManifest.text(drawn)
        let storedText = try? String(contentsOf: Self.stored, encoding: .utf8)
        let stored = storedText.flatMap(DesignManifest.tables(from:))
        let differences = stored.map { DesignManifest.differences(stored: $0, drawn: drawn) }
        if differences?.isEmpty != true {
            try FileManager.default.createDirectory(at: Self.output.deletingLastPathComponent(), withIntermediateDirectories: true)
            try text.write(to: Self.output, atomically: true, encoding: .utf8)
        }
        guard let differences else {
            Issue.record("No readable manifest at \(Self.stored.path); the drawn model's is in \(Self.output.path)")
            return
        }
        #expect(differences.isEmpty, """
            \(differences.count) differences from the approved design manifest (new one in build/design-manifest.txt):
            \(differences.prefix(40).joined(separator: "\n"))
            """)
        // The stored file reads back as written, so a later failure is about the model, not
        // the format.
        #expect(DesignManifest.tables(from: text).map { DesignManifest.differences(stored: $0, drawn: drawn) } == [])
    }
}
