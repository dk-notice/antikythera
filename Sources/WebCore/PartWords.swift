import Mechanism
import Scene

/// Parts placed for a moment, as 32-bit words for JavaScript (step 73; aged materials and
/// names since step 75a): the part count, then `stride` words a part, in the order Scene drew
/// them, then their names as UTF-8 text, one a line, to the answer's end. A part's stamp (its
/// label, step 78) follows it as a part of its own, named "<part> stamp", as the Mac's draw list
/// has it (`EvidenceView.items`), so a renderer draws it like any other part:
///
///      0  mesh            its place in the scene's `MeshList` (`wc_mesh`)
///      1  stamp mesh      the stamp drawn as the next part, or -1
///      2  evidence        0 survives, 1 reconstructed, 2 hypothetical (`Evidence`)
///      3  transform       16 Floats, column by column: part frame to world (`Transform`)
///     19  material        aged (`Age.aged`): base color r g b (linear), metallic, roughness,
///                         reflectance: 6 Floats
///     25  finish          kind (`Finish.Kind`'s code), seed, board count
///     28  worn            1 if the age shows wear on this part (`Finishes.h`, `wearSurface`), else 0
///     29  rubbed color    r g b (linear): the metal rubbed edges show, 0 unless worn
///     32  cut pattern     its cut face's hatching angle and fill (`Cut.pattern(ofItem:)`, by its
///                         place in this list, as the Mac's renderer numbers its items): 2 Floats
///     34  boards          `Finish.maxBoards` boxes, min x y z, max x y z and grain x y z
///                         (`Finish.grain(of:)`), 9 Floats each; unused ones 0
///
/// The names come in the same answer, so they can't belong to another call's parts.
enum PartWords {
    static let stride = 34 + 9 * Finish.maxBoards

    /// What is drawn, in order: each part, then its stamp if it has one, with the stamp's mesh
    /// (or none), the class and the name each entry is written with.
    static func entries(of parts: [ScenePart]) -> [(item: DrawItem, stamp: MeshHandle?, evidence: Evidence, name: String)] {
        parts.flatMap { part in
            [(part.item, part.label, part.evidence, part.name)]
                + (part.labelItem.map { [($0, nil, part.evidence, part.name + " stamp")] } ?? [])
        }
    }

    static func words(of parts: [ScenePart], age: Age) -> [UInt32] {
        let entries = entries(of: parts)
        var words: [UInt32] = [UInt32(entries.count)]
        words.reserveCapacity(1 + stride * entries.count)
        for (index, entry) in entries.enumerated() {
            let item = entry.item
            words.append(UInt32(item.mesh.index))
            words.append(UInt32(bitPattern: Int32(entry.stamp?.index ?? -1)))
            words.append(UInt32(Evidence.allCases.firstIndex(of: entry.evidence)!))
            let c = item.transform.columns
            for column in [c.0, c.1, c.2, c.3] {
                words += [column.x.bitPattern, column.y.bitPattern, column.z.bitPattern, column.w.bitPattern]
            }
            // As the Mac's renderer draws it (`FrameRenderer.drawItems`, `DrawUniforms`).
            let (m, worn) = age.aged(item.material)
            words += [m.baseColor.x, m.baseColor.y, m.baseColor.z, m.metallic, m.roughness, m.reflectance].map(\.bitPattern)
            words += [item.finish.kind.rawValue, item.finish.seed, UInt32(item.finish.boards.count)]
            let rubbed = worn ? Material.bronze.baseColor : .zero
            words += [worn ? 1 : 0, rubbed.x.bitPattern, rubbed.y.bitPattern, rubbed.z.bitPattern]
            let pattern = Cut.pattern(ofItem: index)
            words += [pattern.hatch.bitPattern, pattern.fill.bitPattern]
            for i in 0..<Finish.maxBoards {
                if i < item.finish.boards.count {
                    let b = item.finish.boards[i]
                    let g = Finish.grain(of: b)
                    words += [b.min.x, b.min.y, b.min.z, b.max.x, b.max.y, b.max.z, g.x, g.y, g.z].map(\.bitPattern)
                } else {
                    words += [UInt32](repeating: 0, count: 9)
                }
            }
        }
        return words
    }

    /// The answer's bytes: the words, little-endian, then the names.
    static func answer(of parts: [ScenePart], age: Age) -> [UInt8] {
        Handoff.littleEndian(words(of: parts, age: age)) + Array(entries(of: parts).map(\.name).joined(separator: "\n").utf8)
    }
}
