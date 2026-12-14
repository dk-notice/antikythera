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

    /// The comparison itself, on a made-up manifest: a part moved by more than the slack, one
    /// re-cut, one whose volume changed, one gone and one new are each listed, under the setting
    /// they changed in; a move within the slack, and a change the default shows too, repeated in
    /// a later setting, are not. Without it, a `differences` that found nothing would pass the
    /// test above whatever the model did.
    @Test func differencesListEachKindOfChange() {
        let gear = DesignManifest.Entry(pieces: 1, min: [-10, -10, 0], max: [10, 10, 2], triangles: 400, volume: 600)
        let plate = DesignManifest.Entry(pieces: 1, min: [-50, -50, -1], max: [50, 50, 0], triangles: 12, volume: 10_000)
        let stored = Array(repeating: ["gear": gear, "plate": plate, "pin": gear], count: DesignManifest.settings.count)
        var drawn = stored
        let last = drawn.count - 1
        let lastTitle = DesignManifest.settings[last].title

        var moved = gear
        moved.min.x += 0.02
        var nudged = plate
        nudged.max.y += 0.005  // within the slack: the file's rounding, not a change
        for i in drawn.indices { drawn[i]["gear"] = moved; drawn[i]["plate"] = nudged }
        var recut = gear
        recut.triangles += 2
        drawn[last]["pin"] = recut
        #expect(DesignManifest.differences(stored: stored, drawn: drawn)
                == ["default, Greek: gear\n  was \(gear.text)\n  now \(moved.text)",
                    "\(lastTitle): pin\n  was \(gear.text)\n  now \(recut.text)"])

        var hollowed = plate
        hollowed.volume -= 1
        drawn = stored
        drawn[0]["plate"] = hollowed
        drawn[0]["pin"] = nil
        drawn[0]["arm"] = gear
        let listed = DesignManifest.differences(stored: stored, drawn: drawn)
        #expect(listed.contains("default, Greek: plate\n  was \(plate.text)\n  now \(hollowed.text)"))
        #expect(listed.contains("default, Greek: pin no longer drawn"))
        #expect(listed.contains("default, Greek: arm new: \(gear.text)"))
        // Changed in the default only: the other settings draw what they always did, so nothing more.
        #expect(listed.count == 3, "\(listed)")
        #expect(DesignManifest.differences(stored: stored, drawn: stored).isEmpty)
    }
}
