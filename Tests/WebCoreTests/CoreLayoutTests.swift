import Foundation
import Geometry
import Mechanism
@testable import Scene
import Testing
@testable import WebCore

/// What `Web/core/core.js` copies from Swift by hand (step 76c, from step 74's fresh-eyes
/// review): the lists it keeps, read from the file as text, and the word layouts it reads, read
/// back here at the offsets it uses. A change on the Swift side alone fails here, not in the
/// browser.
@MainActor @Suite struct CoreLayoutTests {
    static let coreJS = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        .appendingPathComponent("Web/core/core.js")

    /// The items of the array written after `name = ` (and, for a call, after its `(`), each
    /// string's quotes taken off: `export const AGES = ['polished', 'toned', 'used'];`.
    static func list(_ name: String, in js: String) throws -> [String] {
        let start = try #require(js.range(of: "const \(name) = "), "core.js has no \(name)").upperBound
        let open = try #require(js[start...].firstIndex(of: "["))
        let close = try #require(js[open...].firstIndex(of: "]"))
        return js[js.index(after: open)..<close].split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines).trimmingCharacters(in: CharacterSet(charactersIn: "'\"")) }
            .filter { !$0.isEmpty }  // a trailing comma
    }

    /// One scene for both word tests: building one costs about 0.4 s.
    static func scene() throws -> MechanismScene {
        if let built { return built }
        let made = try MechanismScene()
        built = made
        return made
    }
    private static var built: MechanismScene?

    @Test func coreJSsListsAreSwifts() throws {
        let js = try String(contentsOf: Self.coreJS, encoding: .utf8)
        #expect(try Self.list("PLATES", in: js) == Plate.allCases.map(\.rawValue), "the plates' bits follow Plate.allCases")
        #expect(Set(try Self.list("DEFAULT_PLATES", in: js)) == Set(Plate.shownByDefault.map(\.rawValue)))
        #expect(try Self.list("EVIDENCE", in: js) == Evidence.allCases.map { "\($0)" }, "PartWords writes Evidence.allCases' index")
        #expect(try Self.list("AGES", in: js) == Age.allCases.map(\.rawValue), "OptionCodes.age reads Age.allCases' index")
        let standard = try Self.list("STANDARD_OPTIONS", in: js).map { try #require(Int32($0)) }
        #expect(try OptionCodes.options(standard, at: Epoch.moment).get() == .standard)
        let stride = try #require(js.firstMatch(of: /const PART_STRIDE = (\d+);/)).1
        #expect(Int(stride) == PartWords.stride)
    }

    /// Every part's words read back at the offsets `core.js`'s `#readParts` uses give the part:
    /// its mesh, label, class, place, aged material, finish with its boards, and wear. With the
    /// labels shown and every plate, so labels, boards and worn bronze all appear; `check.mjs`
    /// compares only the places, so a material or finish moved in the words would go unseen.
    @Test func partWordsReadBackAtCoreJSsOffsets() throws {
        let scene = try Self.scene()
        let parts = scene.shownParts(at: Epoch.moment, plates: Set(Plate.allCases), exploded: .assembled, labels: true)
        let words = PartWords.words(of: parts, age: .used)
        #expect(words[0] == UInt32(parts.count) && words.count == 1 + PartWords.stride * parts.count)
        func float(_ i: Int) -> Float { Float(bitPattern: words[i]) }
        func floats(_ i: Int, _ n: Int) -> [Float] { (i..<i + n).map(float) }
        var labeled = 0, boarded = 0, worn = 0
        for (index, part) in parts.enumerated() {
            let at = 1 + index * PartWords.stride, item = part.item
            #expect(words[at] == UInt32(item.mesh.index))
            #expect(Int32(bitPattern: words[at + 1]) == Int32(part.label?.index ?? -1))
            #expect(Evidence.allCases[Int(words[at + 2])] == part.evidence)
            let c = item.transform.columns
            #expect(floats(at + 3, 16) == [c.0, c.1, c.2, c.3].flatMap { [$0.x, $0.y, $0.z, $0.w] })
            let (m, isWorn) = Age.used.aged(item.material)
            #expect(floats(at + 19, 6) == [m.baseColor.x, m.baseColor.y, m.baseColor.z, m.metallic, m.roughness, m.reflectance])
            #expect(words[at + 25] == item.finish.kind.rawValue && words[at + 26] == item.finish.seed)
            #expect(Int(words[at + 27]) == item.finish.boards.count)
            #expect(words[at + 28] == (isWorn ? 1 : 0))
            let rubbed = isWorn ? Material.bronze.baseColor : .zero
            #expect(floats(at + 29, 3) == [rubbed.x, rubbed.y, rubbed.z])
            for (b, board) in item.finish.boards.enumerated() {
                let g = Finish.grain(of: board), s = at + 32 + 9 * b
                #expect(floats(s, 9) == [board.min.x, board.min.y, board.min.z, board.max.x, board.max.y, board.max.z, g.x, g.y, g.z])
            }
            labeled += part.label == nil ? 0 : 1
            boarded += item.finish.boards.isEmpty ? 0 : 1
            worn += isWorn ? 1 : 0
        }
        #expect(labeled > 0 && boarded > 0 && worn > 0, "labels, boards and wear were all read")
        let names = String(decoding: PartWords.answer(of: parts, age: .used).dropFirst(4 * words.count), as: UTF8.self)
        #expect(names.split(separator: "\n", omittingEmptySubsequences: false).map(String.init) == parts.map(\.name))
    }

    /// A mesh's words read back as `core.js`'s `mesh` reads them: the two counts, the positions,
    /// the normals, the indices.
    @Test func meshWordsReadBackAsCoreJSReadsThem() throws {
        let mesh = try Self.scene().meshes[MeshHandle(index: 0)]
        let words = MeshWords.words(of: mesh)
        let vertices = Int(words[0]), indices = Int(words[1])
        #expect(vertices == mesh.positions.count && indices == mesh.indices.count && vertices > 0)
        #expect(words.count == 2 + 6 * vertices + indices)
        let floats = words.map { Float(bitPattern: $0) }
        #expect(Array(floats[2..<2 + 3 * vertices]) == mesh.positions.flatMap { [$0.x, $0.y, $0.z] })
        #expect(Array(floats[2 + 3 * vertices..<2 + 6 * vertices]) == mesh.normals.flatMap { [$0.x, $0.y, $0.z] })
        #expect(Array(words[(2 + 6 * vertices)...]) == mesh.indices)
    }
}
