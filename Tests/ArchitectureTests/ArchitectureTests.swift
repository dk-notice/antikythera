import Foundation
import Testing

// Enforces CLAUDE.md's "Architecture (fixed)" table by reading the source files as text.
// Package.swift already stops a module importing a module it doesn't depend on; this also checks
// which Apple frameworks each module uses, that Mechanism never reads the clock, and that every
// folder under Sources/ is one the table knows.
@Suite struct ArchitectureTests {
    /// What each module may import. `allowed` lists everything it may import (nil: anything not
    /// in `forbidden`). Keep in step with CLAUDE.md's table.
    struct Rule {
        let allowed: Set<String>?
        let forbidden: Set<String>
    }

    static let rules: [String: Rule] = [
        // Plain Swift: the numbers and the date arithmetic. No graphics, no interface.
        "Mechanism": Rule(allowed: ["Foundation"], forbidden: []),
        // The modern sky's formulas, used only to re-anchor the dials. Mechanism may not import it,
        // so the sky tests still catch a modern ephemeris slipped into the model.
        "ModernSky": Rule(allowed: ["Foundation"], forbidden: []),
        // Shapes from numbers. Core Text only for letter outlines.
        "Geometry": Rule(allowed: ["Foundation", "simd", "CoreGraphics", "CoreText", "Mechanism"],
                         forbidden: []),
        // Drawing: knows meshes and materials, not gears, and has no window of its own.
        "Renderer": Rule(allowed: nil,
                         forbidden: ["Mechanism", "ModernSky", "AntikytheraApp", "AppKit", "SwiftUI", "AVFoundation"]),
        // Connects the others.
        "AntikytheraApp": Rule(allowed: nil, forbidden: []),
    ]

    /// Ways to read the current time. Mechanism takes the date as an input, so a dial can't
    /// depend on when the code happens to run.
    static let clockReads = ["Date()", "Date.now", ".now", "timeIntervalSinceNow", "CFAbsoluteTimeGetCurrent",
                             "DispatchTime.now", "ContinuousClock", "SuspendingClock", "systemUptime",
                             "mach_absolute_time", "gettimeofday", "clock_gettime", "time(nil)", "time(&",
                             "Calendar.current", "TimeZone.current"]

    static let sources = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        .appendingPathComponent("Sources")

    static func swiftFiles(in module: String) throws -> [URL] {
        let folder = sources.appendingPathComponent(module)
        guard let walker = FileManager.default.enumerator(at: folder, includingPropertiesForKeys: nil) else {
            return []
        }
        return walker.compactMap { $0 as? URL }.filter { $0.pathExtension == "swift" }
    }

    /// The modules a file imports: `import X`, `@preconcurrency import X`, `import struct X.Y`,
    /// `public import X`.
    static func imports(of text: String) -> [String] {
        let pattern = /^\s*(?:@\w+\s+)*(?:public\s+|internal\s+|package\s+|private\s+|fileprivate\s+)?import\s+(?:(?:struct|class|enum|protocol|typealias|func|var|let)\s+)?(\w+)/
        return text.split(separator: "\n", omittingEmptySubsequences: false).compactMap { line in
            (try? pattern.firstMatch(in: String(line))).flatMap { $0 }.map { String($0.1) }
        }
    }

    @Test func everySourceFolderIsInTheArchitectureTable() throws {
        let folders = try FileManager.default.contentsOfDirectory(atPath: Self.sources.path)
            .filter { !$0.hasPrefix(".") }
        #expect(Set(folders) == Set(Self.rules.keys),
                "A new folder under Sources/ goes in CLAUDE.md's table and in ArchitectureTests.rules")
    }

    @Test func eachModuleImportsOnlyWhatTheTableAllows() throws {
        var found = 0
        for (module, rule) in Self.rules {
            for file in try Self.swiftFiles(in: module) {
                found += 1
                for name in Self.imports(of: try String(contentsOf: file, encoding: .utf8)) {
                    let place = "\(module)/\(file.lastPathComponent)"
                    if let allowed = rule.allowed {
                        #expect(allowed.contains(name), "\(place) imports \(name), which \(module) may not use")
                    }
                    #expect(!rule.forbidden.contains(name), "\(place) imports \(name), which \(module) may not use")
                }
            }
        }
        #expect(found >= Self.rules.count, "Expected at least one Swift file per module under \(Self.sources.path)")
    }

    @Test func mechanismNeverReadsTheClock() throws {
        for file in try Self.swiftFiles(in: "Mechanism") {
            let code = try String(contentsOf: file, encoding: .utf8)
                .split(separator: "\n").filter { !$0.trimmingCharacters(in: .whitespaces).hasPrefix("//") }
                .joined(separator: "\n")
            for read in Self.clockReads {
                #expect(!code.contains(read), "Mechanism/\(file.lastPathComponent) reads the clock (\(read))")
            }
        }
    }

    @Test func importParserReadsEveryForm() {
        let text = """
            import Foundation
            @preconcurrency import Metal
            import struct CoreGraphics.CGPoint
            public import simd
            // import AppKit
            let x = 1 // not an import
            """
        #expect(Self.imports(of: text) == ["Foundation", "Metal", "CoreGraphics", "simd"])
    }
}
