import Foundation
import Testing
@testable import AntikytheraApp
import Mechanism

/// `Web/core/readouts.txt` holds the Mac app's `--readout` for a few dates and options, so the
/// WebAssembly core's readout can be compared with it where the Mac app can't run (the Linux CI,
/// step 76b). This keeps the file true: each case runs through the same parse and readout as
/// `--readout`. When one differs, the whole file as it should be is written to
/// `build/readouts.txt`: look at the difference, then copy it over the stored one.
@Suite struct StoredReadoutTests {
    static let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        .deletingLastPathComponent()

    @Test func theStoredReadoutsAreTheMacApps() throws {
        let stored = try String(contentsOf: Self.root.appending(path: "Web/core/readouts.txt"), encoding: .utf8)
        var fresh: [String] = []
        var cases = 0
        var inReadout = false
        for line in stored.split(separator: "\n", omittingEmptySubsequences: false).dropLast() {
            if !line.hasPrefix("## ") {
                // A readout's own lines are written afresh below; anything before the first case
                // (the file's notes) is kept as it is.
                if !inReadout { fresh.append(String(line)) }
            } else {
                inReadout = true
                let fields = line.dropFirst(3).split(separator: "|", omittingEmptySubsequences: false)
                    .map { $0.trimmingCharacters(in: .whitespaces) }
                #expect(fields.count == 3, "\(line)")
                guard fields.count == 3 else { continue }
                let flags = fields[2].split(separator: " ").map(String.init)
                let options = try LaunchOptions.parse(["--readout", "--date", fields[0]] + flags).get()
                let moment = options.moment
                fresh.append(String(line))
                fresh.append(Readout.text(at: moment, options: options.reconstruction(at: moment)))
                cases += 1
            }
        }
        #expect(cases > 0)
        let written = fresh.joined(separator: "\n") + "\n"
        if written != stored {
            let build = Self.root.appending(path: "build/readouts.txt")
            try written.write(to: build, atomically: true, encoding: .utf8)
            Issue.record("The stored readouts differ from the Mac app's: the fresh ones are in \(build.path)")
        }
    }
}
