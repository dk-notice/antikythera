import Foundation
import Testing

// Enforces CLAUDE.md's "Architecture (fixed)" table by reading the source files as text.
// Package.swift already stops a module importing a module it doesn't depend on; this also checks
// which Apple frameworks each module uses, that Mechanism never reads the clock, that the shaders
// use only what WebGPU also has, and that every folder under Sources/ is one the table knows.
@Suite struct ArchitectureTests {
    /// What each module may import: `allowed` lists everything (nil: anything). Keep in step with
    /// CLAUDE.md's table.
    struct Rule {
        let allowed: Set<String>?
        /// Apple-only frameworks a portable module still uses, by file. Each is to go (step 69,
        /// Portable Geometry), and an entry the file no longer needs fails, so the list only shrinks.
        var exceptions: [String: Set<String>] = [:]
    }

    static let rules: [String: Rule] = [
        // Plain Swift: the numbers and the date arithmetic. No graphics, no interface, and no
        // Foundation, only the C library's math (sin, cos, atan2) under its three platform names:
        // Foundation's international-text data made the WebAssembly build 20 MB (step 68).
        "Mechanism": Rule(allowed: cMath),
        // The modern sky's formulas, used only to re-anchor the dials. Mechanism may not import it,
        // so the sky tests still catch a modern ephemeris slipped into the model.
        "ModernSky": Rule(allowed: cMath),
        // Shapes from numbers. Portable, so the web version builds it: Foundation only, but for
        // today's letter outlines (Core Text, Core Graphics) and Apple's vector functions (simd).
        "Geometry": Rule(allowed: ["Foundation", "Mechanism"], exceptions: geometryExceptions),
        // Drawing: knows meshes and materials, not gears, and has no window of its own. Ported by
        // hand to WebGPU (step 71), so no Apple framework past Metal and writing images.
        "Renderer": Rule(allowed: ["Foundation", "Metal", "simd", "CoreGraphics", "ImageIO",
                                   "UniformTypeIdentifiers", "Geometry"]),
        // Connects the others.
        "AntikytheraApp": Rule(allowed: nil),
    ]

    /// The C library, where the math functions live: Darwin on the Mac, Glibc on Linux, WASILibc
    /// in WebAssembly.
    static let cMath: Set<String> = ["Darwin", "Glibc", "WASILibc"]

    /// Keyed by file name alone: Geometry has no subfolders. One added would need the path here.
    static let geometryExceptions: [String: Set<String>] = {
        var list: [String: Set<String>] = [
            "LetteringShape.swift": ["CoreGraphics", "CoreText"],
            "DrawnLetter.swift": ["CoreGraphics", "CoreText"],
        ]
        for file in ["CaseShape", "CrownGearShape", "Extrusion", "FragmentDShape", "GearLabelShape",
                     "GearShape", "Mesh", "PartLabelShape", "PointerShape", "SphereShape",
                     "Triangulation", "TurnedShape"] {
            list["\(file).swift"] = ["simd"]
        }
        return list
    }()

    /// Ways to read the current time. Mechanism takes the date as an input, so a dial can't
    /// depend on when the code happens to run.
    static let clockReads = ["Date()", "Date.init()", "Date.now", ".now", "timeIntervalSinceNow", "NSDate",
                             "CFAbsoluteTimeGetCurrent", "DispatchTime.now", "ContinuousClock",
                             "SuspendingClock", "systemUptime", "mach_absolute_time", "gettimeofday",
                             "clock_gettime", "timespec_get", "time(nil)", "time(&", "Calendar.current",
                             "TimeZone.current", "autoupdatingCurrent"]

    /// Shader features Metal has and WebGPU lacks (CLAUDE.md, "Architecture"), as they appear in
    /// the code with spaces removed. MetalFX and MPS are kept out by the Renderer's import list;
    /// memoryless targets are allowed where an ordinary texture gives the same picture, which no
    /// text check can tell, so nothing tests them.
    static let webGPULacks = [
        "imageblock": "imageblocks", "threads_per_tile": "tile shaders",
        "[[mesh]]": "mesh shaders", "[[object]]": "mesh shaders", "mesh_grid_properties": "mesh shaders",
        "object_data": "mesh shaders", "metal::mesh<": "mesh shaders", "raster_order_group": "raster order groups",
    ]

    /// The same features set up from Swift: a tile or mesh pipeline can run a plain `kernel` or
    /// vertex function, with no tell-tale attribute in the shader.
    static let webGPULacksInSwift = [
        "TileRenderPipeline": "tile shaders", "dispatchThreadsPerTile": "tile shaders",
        "imageblockSample": "imageblocks", "MeshRenderPipeline": "mesh shaders",
        "drawMeshThreadgroups": "mesh shaders", "drawMeshThreads": "mesh shaders",
        "rasterOrderGroup": "raster order groups",
    ]

    static let sources = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        .appendingPathComponent("Sources")

    static func files(in module: String, extensions: Set<String> = ["swift"]) throws -> [URL] {
        let folder = sources.appendingPathComponent(module)
        guard let walker = FileManager.default.enumerator(at: folder, includingPropertiesForKeys: nil) else {
            return []
        }
        return walker.compactMap { $0 as? URL }.filter { extensions.contains($0.pathExtension) }
    }

    /// The code without its comments and one-line string literals, each replaced by a space, so a
    /// commented-out import or clock read doesn't count, one after a comment (`/* … */ import
    /// AppKit`) does, and a `"/*"` or `"http://"` in a string doesn't hide the code after it.
    /// Strings go first, so a quote inside a comment can pair with one in the code; that only
    /// shows more code, never hides it. A nested block comment ends at its first `*/`, likewise.
    static func withoutComments(_ text: String) -> String {
        text.replacing(#/"(?:[^"\\\n]|\\.)*"/#, with: " ")
            .replacing(#/\/\*[\s\S]*?\*\/|\/\/[^\n]*/#, with: " ")
    }

    /// The modules a file imports: `import X`, `@preconcurrency import X`, `import struct X.Y`,
    /// `public import X`, one after a `;` or a comment.
    static func imports(of text: String) -> [String] {
        let pattern = /^\s*(?:@\w+\s+)*(?:public\s+|internal\s+|package\s+|private\s+|fileprivate\s+)?import\s+(?:(?:struct|class|enum|protocol|typealias|func|var|let)\s+)?(\w+)/
        return withoutComments(text).split(whereSeparator: { $0 == "\n" || $0 == ";" }).compactMap { line in
            (try? pattern.firstMatch(in: String(line))).flatMap { $0 }.map { String($0.1) }
        }
    }

    /// The clock reads in a file's code, comments left out.
    static func clockReads(in text: String) -> [String] {
        let code = withoutComments(text)
        return clockReads.filter { code.contains($0) }
    }

    /// The WebGPU-lacking features a shader file uses. Programmable blending (reading the color
    /// already drawn) is a `[[color(n)]]` among a fragment function's parameters; in an output
    /// struct it is only where the color goes.
    static func webGPUGaps(inSwift code: String) -> [String] {
        let code = withoutComments(code)
        return Set(webGPULacksInSwift.filter { code.contains($0.key) }.map(\.value)).sorted()
    }

    static func webGPUGaps(in shader: String) -> [String] {
        let code = withoutComments(shader).filter { !$0.isWhitespace }
        var gaps = webGPULacks.filter { code.contains($0.key) }.map(\.value)
        if code.contains(/fragment[^{;]*\(\s*[^{;]*\[\[color\(/) { gaps.append("programmable blending") }
        return Set(gaps).sorted()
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
            let files = try Self.files(in: module)
            for file in files {
                found += 1
                let place = "\(module)/\(file.lastPathComponent)"
                let imported = Self.imports(of: try String(contentsOf: file, encoding: .utf8))
                let excepted = rule.exceptions[file.lastPathComponent] ?? []
                if let allowed = rule.allowed {
                    for name in imported where !allowed.contains(name) && !excepted.contains(name) {
                        Issue.record("\(place) imports \(name), which \(module) may not use")
                    }
                }
                for name in excepted where !imported.contains(name) {
                    Issue.record("\(place) no longer imports \(name): delete its exception in ArchitectureTests")
                }
            }
            let names = Set(files.map(\.lastPathComponent))
            for file in rule.exceptions.keys where !names.contains(file) {
                Issue.record("\(module) has an exception for \(file), which doesn't exist")
            }
        }
        #expect(found >= Self.rules.count, "Expected at least one Swift file per module under \(Self.sources.path)")
    }

    @Test func mechanismNeverReadsTheClock() throws {
        for file in try Self.files(in: "Mechanism") {
            let reads = Self.clockReads(in: try String(contentsOf: file, encoding: .utf8))
            #expect(reads.isEmpty, "Mechanism/\(file.lastPathComponent) reads the clock (\(reads))")
        }
    }

    @Test func shadersUseOnlyWhatWebGPUHas() throws {
        var found = 0
        for module in Self.rules.keys {
            for file in try Self.files(in: module, extensions: ["metal", "h"]) {
                found += 1
                let gaps = Self.webGPUGaps(in: try String(contentsOf: file, encoding: .utf8))
                #expect(gaps.isEmpty, "\(module)/\(file.lastPathComponent) uses \(gaps), which WebGPU lacks")
            }
        }
        for file in try Self.files(in: "Renderer") {
            let gaps = Self.webGPUGaps(inSwift: try String(contentsOf: file, encoding: .utf8))
            #expect(gaps.isEmpty, "Renderer/\(file.lastPathComponent) sets up \(gaps), which WebGPU lacks")
        }
        #expect(found > 0, "Expected the Renderer's shaders under \(Self.sources.path)")
    }

    @Test func importParserReadsEveryForm() {
        let text = """
            import Foundation
            @preconcurrency import Metal
            import struct CoreGraphics.CGPoint
            public import simd
            // import AppKit
            /* import SwiftUI
               import AVFoundation */
            let x = 1 // not an import
            import Geometry; import CoreText
            /* a note */ import ImageIO
            """
        #expect(Self.imports(of: text) == ["Foundation", "Metal", "CoreGraphics", "simd", "Geometry",
                                           "CoreText", "ImageIO"])
    }

    @Test func clockCheckReadsEveryForm() {
        let text = """
            let a = Date.init()
            let b = NSDate.distantPast
            let c = Calendar.autoupdatingCurrent
            timespec_get(&t, TIME_UTC)
            // Date() in a comment is fine
            /* so is Date.now */
            let glob = "Data/*.csv", site = "https://example.org", quote = "say \\"/*\\""
            let d = Date()
            """
        #expect(Self.clockReads(in: text) == ["Date()", "Date.init()", "NSDate", "timespec_get", "autoupdatingCurrent"])
    }

    @Test func shaderCheckFindsWhatWebGPULacks() {
        let fine = """
            struct Out { float4 color [[ color(0) ]]; };
            fragment Out shade(VertexOut in [[stage_in]], constant Uniforms &u [[buffer(0)]]) { return Out(); }
            // imageblock<Pixel> in a comment is fine
            """
        #expect(Self.webGPUGaps(in: fine).isEmpty)
        let tile = "kernel void resolve(imageblock<Pixel> block, ushort2 t [[ thread_position_in_threadgroup ]]) {}"
        #expect(Self.webGPUGaps(in: tile) == ["imageblocks"])
        let mesh = "[[ mesh ]] void draw(metal::mesh<V, P, 64, 126, metal::topology::triangle> out) {}"
        #expect(Self.webGPUGaps(in: mesh) == ["mesh shaders"])
        let blend = "fragment float4 over(VertexOut in [[stage_in]], float4 under [[ color(0) ]]) { return under; }"
        #expect(Self.webGPUGaps(in: blend) == ["programmable blending"])
        let order = "fragment void f(texture2d<float, access::read_write> t [[texture(0), raster_order_group(0)]]) {}"
        #expect(Self.webGPUGaps(in: order) == ["raster order groups"])
        #expect(Self.webGPUGaps(inSwift: "encoder.dispatchThreadsPerTile(size)") == ["tile shaders"])
        #expect(Self.webGPUGaps(inSwift: "let d = MTLMeshRenderPipelineDescriptor()") == ["mesh shaders"])
        #expect(Self.webGPUGaps(inSwift: "// dispatchThreadsPerTile in a comment\nlet s = \"drawMeshThreadgroups\"").isEmpty)
    }
}
