import Foundation
import Testing
@testable import Renderer

/// The uniforms the GPU reads are written by Swift and read by Metal on the Mac, written by
/// JavaScript and read by WGSL on the web (step 75a). Nothing checks a struct's layout at run
/// time: a field one side puts 4 bytes from where the other reads it draws wrong colors without
/// an error. The trap is a scalar after a vector of three: Metal gives a `float3` 16 bytes, so
/// the next field is at +16, while WGSL gives `vec3f` 12, so the next field is at +12 unless it
/// carries `@align(16)` (Gemini review, 2026-12-13). This reads the Metal and WGSL structs and
/// the web renderer's offset tables as text, lays each out by its own language's rules, and
/// compares every field's offset and the struct's size with Swift's own layout. The occlusion's
/// and shadows' structs joined in step 75b; a struct that holds another is listed after it.
@Suite struct UniformLayoutTests {
    static let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        .deletingLastPathComponent()

    static func source(_ path: String) throws -> String {
        try String(contentsOf: root.appending(path: path), encoding: .utf8)
    }

    /// Each struct: its Metal and WGSL files, renderer.js's table, and Swift's offsets (fields
    /// named as Metal and WGSL name them: Swift's `cutFill0` and `cutFill1` are Metal's
    /// `cutFills[2]`).
    /// The web renderer's files that hold offset tables and copied constants.
    static let javaScriptFiles = ["renderer.js", "occlusion.js", "shadows.js", "shadow-lights.js"].map { "Web/renderer/\($0)" }

    static let structs: [(name: String, metal: String, wgsl: String, javaScript: String, swift: [String: Int], size: Int)] = [
        ("FrameUniforms", "Sources/Renderer/MeshShading.h", "Web/renderer/mesh.wgsl", "FRAME", [
            "viewProjection": offset(\FrameUniforms.viewProjection), "cameraPosition": offset(\FrameUniforms.cameraPosition),
            "environmentTurn": offset(\FrameUniforms.environmentTurn), "prefilteredLevels": offset(\FrameUniforms.prefilteredLevels),
            "cutPoint": offset(\FrameUniforms.cutPoint), "cutAxis": offset(\FrameUniforms.cutAxis),
            "cutNormal0": offset(\FrameUniforms.cutNormal0), "cutNormal1": offset(\FrameUniforms.cutNormal1),
            "cutFills": offset(\FrameUniforms.cutFill0), "cutLine": offset(\FrameUniforms.cutLine),
            "hatchSpacing": offset(\FrameUniforms.hatchSpacing),
        ], MemoryLayout<FrameUniforms>.stride),
        ("DrawUniforms", "Sources/Renderer/MeshShading.h", "Web/renderer/mesh.wgsl", "DRAW", [
            "model": offset(\DrawUniforms.model), "baseColor": offset(\DrawUniforms.baseColor),
            "metallic": offset(\DrawUniforms.metallic), "roughness": offset(\DrawUniforms.roughness),
            "reflectance": offset(\DrawUniforms.reflectance), "cutHatch": offset(\DrawUniforms.cutHatch),
            "cutFill": offset(\DrawUniforms.cutFill), "finish": offset(\DrawUniforms.finish),
            "finishSeed": offset(\DrawUniforms.finishSeed), "boardCount": offset(\DrawUniforms.boardCount),
            "boardMin": offset(\DrawUniforms.boardMin), "boardMax": offset(\DrawUniforms.boardMax),
            "boardGrain": offset(\DrawUniforms.boardGrain), "rubbedColor": offset(\DrawUniforms.rubbedColor),
            "worn": offset(\DrawUniforms.worn),
        ], MemoryLayout<DrawUniforms>.stride),
        ("ToneUniforms", "Sources/Renderer/Shaders.metal", "Web/renderer/tone.wgsl", "TONE", [
            "exposure": offset(\ToneUniforms.exposure), "weight": offset(\ToneUniforms.weight),
            "background": offset(\ToneUniforms.background),
        ], MemoryLayout<ToneUniforms>.stride),
        ("PrefilterParameters", "Sources/Renderer/Environment.metal", "Web/renderer/environment.wgsl", "PREFILTER", [
            "roughness": offset(\PrefilterParameters.roughness), "sampleCount": offset(\PrefilterParameters.sampleCount),
            "sourceTexelSolidAngle": offset(\PrefilterParameters.sourceTexelSolidAngle),
        ], MemoryLayout<PrefilterParameters>.stride),
        ("OcclusionUniforms", "Sources/Renderer/AmbientOcclusion.h", "Web/renderer/occlusion.wgsl", "OCCLUSION", [
            "inverseViewProjection": offset(\OcclusionUniforms.inverseViewProjection),
            "cameraPosition": offset(\OcclusionUniforms.cameraPosition), "forward": offset(\OcclusionUniforms.forward),
            "right": offset(\OcclusionUniforms.right), "up": offset(\OcclusionUniforms.up),
            "tanHalfFieldOfView": offset(\OcclusionUniforms.tanHalfFieldOfView), "radius": offset(\OcclusionUniforms.radius),
            "largestPixelRadius": offset(\OcclusionUniforms.largestPixelRadius),
        ], MemoryLayout<OcclusionUniforms>.stride),
        ("ShadowLight", "Sources/Renderer/CastShadows.h", "Web/renderer/shadows.wgsl", "SHADOW_LIGHT", [
            "toMap": offset(\ShadowLight.toMap), "direction": offset(\ShadowLight.direction),
            "spread": offset(\ShadowLight.spread), "texelsPerMM": offset(\ShadowLight.texelsPerMM),
            "depthPerMM": offset(\ShadowLight.depthPerMM),
        ], MemoryLayout<ShadowLight>.stride),
        ("ShadowUniforms", "Sources/Renderer/CastShadows.h", "Web/renderer/shadows.wgsl", "SHADOWS", [
            "lights": offset(\ShadowUniforms.lights), "seed": offset(\ShadowUniforms.seed),
            "turned": offset(\ShadowUniforms.turned), "bias": offset(\ShadowUniforms.bias),
        ], MemoryLayout<ShadowUniforms>.stride),
    ]

    static func offset<T, V>(_ path: KeyPath<T, V>) -> Int { MemoryLayout<T>.offset(of: path)! }

    @Test func uniformsAreLaidOutAlikeInSwiftMetalWGSLAndJavaScript() throws {
        let tables = try javaScriptTables(Self.javaScriptFiles.map(Self.source).joined(separator: "\n"))
        // Structs laid out so far, by name, for a later struct that holds one: its size and alignment.
        var metalStructs: [String: (size: Int, align: Int)] = [:], wgslStructs: [String: (size: Int, align: Int)] = [:]
        for s in Self.structs {
            let metal = try metalLayout(of: s.name, in: Self.source(s.metal), structs: metalStructs)
            let wgsl = try wgslLayout(of: s.name, in: Self.source(s.wgsl), structs: wgslStructs)
            metalStructs[s.name] = (metal.size, metal.align)
            wgslStructs[s.name] = (wgsl.size, wgsl.align)
            let javaScript = try #require(tables[s.javaScript], "the web renderer has no \(s.javaScript)")
            #expect(metal.offsets == s.swift, "\(s.name): Metal \(metal.offsets), Swift \(s.swift)")
            #expect(wgsl.offsets == s.swift, "\(s.name): WGSL \(wgsl.offsets), Swift \(s.swift)")
            #expect(javaScript.filter { $0.key != "size" } == s.swift, "\(s.name): JavaScript \(javaScript), Swift \(s.swift)")
            #expect(metal.size == s.size && wgsl.size == s.size && javaScript["size"] == s.size,
                    "\(s.name): sizes Metal \(metal.size), WGSL \(wgsl.size), JavaScript \(javaScript["size"] ?? -1), Swift \(s.size)")
        }
        // The shadow maps read the frame only as far as the cut's planes (`FrameCut`, step 78c),
        // at the frame's own offsets.
        let frameCut = try wgslLayout(of: "FrameCut", in: Self.source("Web/renderer/shadow-maps.wgsl"))
        let frame = Self.structs[0].swift
        #expect(frameCut.offsets.count == 8 && frameCut.offsets == frame.filter { frameCut.offsets[$0.key] != nil },
                "FrameCut: WGSL \(frameCut.offsets), Swift \(frame)")
    }

    /// The web renderer copies the Mac's look: the same exposure, studio turn, background,
    /// multisampling and studio blur; the occlusion's reach, the shadow maps' size and bias, and
    /// the shadow lights' threshold and count (step 75b).
    @Test func theWebRendererCopiesTheMacsSettings() throws {
        let js = try Self.javaScriptFiles.map(Self.source).joined(separator: "\n")
        func constant(_ name: String) throws -> String {
            let match = try #require(js.firstMatch(of: try Regex<(Substring, Substring)>("export const \(name) = ([^;]+);")),
                                     "the web renderer has no \(name)")
            return String(match.1)
        }
        #expect(try Float(constant("EXPOSURE")) == FrameRenderer.exposure)
        #expect(try Float(constant("ENVIRONMENT_TURN")) == FrameRenderer.environmentTurn)
        #expect(try Int(constant("SAMPLE_COUNT")) == FrameRenderer.sampleCount)
        #expect(try Int(constant("PREFILTERED_LEVELS")) == StudioEnvironment.prefilteredLevels)
        #expect(try Int(constant("PREFILTERED_WIDTH")) == StudioEnvironment.prefilteredWidth)
        #expect(try Int(constant("DFG_SIZE")) == StudioEnvironment.dfgSize)
        let (r, g, b) = FrameRenderer.backgroundSRGB
        #expect(try constant("BACKGROUND_SRGB") == "[\(r), \(g), \(b)]")
        #expect(try Float(constant("OCCLUSION_RADIUS")) == ScreenSpaceOcclusion.radius)
        #expect(try Float(constant("LARGEST_PIXEL_RADIUS")) == ScreenSpaceOcclusion.largestPixelRadius)
        #expect(try Int(constant("SHADOW_MAP_SIZE")) == ShadowMaps.size)
        #expect(try Float(constant("SHADOW_BIAS")) == ShadowMaps.bias)
        #expect(try Float(constant("THRESHOLD")) == ShadowLights.threshold)
        #expect(try Int(constant("LIGHT_COUNT")) == ShadowLights.count)
    }

    // MARK: Each language's layout rules

    /// Metal's: a scalar 4 bytes, `float2` 8, `float3` and `float4` 16 (aligned to 16),
    /// `float4x4` 64 (aligned to 16), a struct laid out before (`structs`) its own size and
    /// alignment; an array is its element's size times its count, a count named by a `#define`
    /// in the same file read from it; the struct ends at a multiple of its largest alignment.
    func metalLayout(of name: String, in source: String,
                     structs: [String: (size: Int, align: Int)] = [:]) throws -> (offsets: [String: Int], size: Int, align: Int) {
        let body = try structBody(name, in: source, opening: "struct \(name) {", closing: "};")
        let sizes: [String: (size: Int, align: Int)] = ["float": (4, 4), "uint": (4, 4), "float2": (8, 8),
                                                         "float3": (16, 16), "float4": (16, 16), "float4x4": (64, 16)]
            .merging(structs) { own, _ in own }
        var defines: [String: Int] = [:]
        for m in source.matches(of: /#define (\w+) (\d+)/) { defines[String(m.1)] = Int(m.2)! }
        var offsets: [String: Int] = [:], end = 0, largest = 1
        for line in body {
            guard let m = line.firstMatch(of: /^(?:metal::)?(\w+)\s+(\w+)(?:\[(\w+)\])?;/) else { continue }
            let type = try #require(sizes[String(m.1)], "\(name): no size for Metal's \(m.1)")
            var count = 1
            if let c = m.3 { count = try #require(Int(c) ?? defines[String(c)], "\(name): no count \(c)") }
            end = roundUp(end, type.align)
            offsets[String(m.2)] = end
            end += type.size * count
            largest = max(largest, type.align)
        }
        return (offsets, roundUp(end, largest), largest)
    }

    /// WGSL's (W3C, "Alignment and Size"): a scalar 4, `vec2f` 8, `vec3f` 12 bytes aligned to 16,
    /// `mat4x4f` 64 aligned to 16, a struct laid out before (`structs`) its own size and
    /// alignment, `array<vec3f, N>` 16 a slot; `@align(n)` raises a field's alignment; the
    /// struct ends at a multiple of its largest alignment.
    func wgslLayout(of name: String, in source: String,
                    structs: [String: (size: Int, align: Int)] = [:]) throws -> (offsets: [String: Int], size: Int, align: Int) {
        let body = try structBody(name, in: source, opening: "struct \(name) {", closing: "}")
        let sizes: [String: (size: Int, align: Int)] = ["f32": (4, 4), "u32": (4, 4), "vec2f": (8, 8), "vec3f": (12, 16),
                                                         "vec4f": (16, 16), "mat4x4f": (64, 16)]
            .merging(structs) { own, _ in own }
        var offsets: [String: Int] = [:], end = 0, largest = 1
        for line in body {
            guard let m = line.firstMatch(of: /^(?:@align\((\d+)\)\s*)?(\w+)\s*:\s*([^,]+(?:,\s*\d+>)?),/) else { continue }
            let typeName = String(m.3)
            var type: (size: Int, align: Int)
            if let a = typeName.firstMatch(of: /^array<(\w+),\s*(\d+)>$/) {
                let element = try #require(sizes[String(a.1)], "\(name): no size for WGSL's \(a.1)")
                let stride = roundUp(element.size, element.align)
                type = (stride * Int(a.2)!, element.align)
            } else {
                type = try #require(sizes[typeName], "\(name): no size for WGSL's \(typeName)")
            }
            if let align = m.1 { type.align = max(type.align, Int(align)!) }
            end = roundUp(end, type.align)
            offsets[String(m.2)] = end
            end += type.size
            largest = max(largest, type.align)
        }
        return (offsets, roundUp(end, largest), largest)
    }

    /// The web renderer's tables: `export const NAME = { field: offset, …, size: n };`.
    func javaScriptTables(_ source: String) throws -> [String: [String: Int]] {
        var tables: [String: [String: Int]] = [:]
        for m in source.matches(of: /export const ([A-Z_]+) = \{([^}]*)\};/) {
            var table: [String: Int] = [:]
            for pair in m.2.matches(of: /(\w+):\s*(\d+)/) { table[String(pair.1)] = Int(pair.2)! }
            tables[String(m.1)] = table
        }
        return tables
    }

    /// The struct's lines, comments cut off and trimmed, between its opening and closing lines.
    func structBody(_ name: String, in source: String, opening: String, closing: String) throws -> [String] {
        let lines = source.components(separatedBy: "\n").map { line in
            (line.range(of: "//").map { String(line[..<$0.lowerBound]) } ?? line).trimmingCharacters(in: .whitespaces)
        }
        let start = try #require(lines.firstIndex(of: opening), "no \(opening)")
        let end = try #require(lines[start...].firstIndex(of: closing), "\(name) has no \(closing)")
        return Array(lines[(start + 1)..<end])
    }

    func roundUp(_ n: Int, _ to: Int) -> Int { (n + to - 1) / to * to }
}
