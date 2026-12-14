import Mechanism
import Scene

/// Parts placed for a moment, as 32-bit words for JavaScript (step 73): the part count, then
/// `stride` words a part, in the order Scene drew them:
///
///      0  mesh            its place in the scene's `MeshList` (`wc_mesh`)
///      1  label mesh      the gear's or plate's label, or -1 (none until labels are shown, step 78)
///      2  evidence        0 survives, 1 reconstructed, 2 hypothetical (`Evidence`)
///      3  transform       16 Floats, column by column: part frame to world (`Transform`)
///     19  material        base color r g b (linear), metallic, roughness, reflectance: 6 Floats
///     25  finish          kind (`Finish.Kind`'s code), seed, board count
///     28  boards          `Finish.maxBoards` boxes, min x y z and max x y z, 6 Floats each; unused ones 0
enum PartWords {
    static let stride = 28 + 6 * Finish.maxBoards

    static func words(of parts: [ScenePart]) -> [UInt32] {
        var words: [UInt32] = [UInt32(parts.count)]
        words.reserveCapacity(1 + stride * parts.count)
        for part in parts {
            let item = part.item
            words.append(UInt32(item.mesh.index))
            words.append(UInt32(bitPattern: Int32(part.label?.index ?? -1)))
            words.append(UInt32(Evidence.allCases.firstIndex(of: part.evidence)!))
            let c = item.transform.columns
            for column in [c.0, c.1, c.2, c.3] {
                words += [column.x.bitPattern, column.y.bitPattern, column.z.bitPattern, column.w.bitPattern]
            }
            let m = item.material
            words += [m.baseColor.x, m.baseColor.y, m.baseColor.z, m.metallic, m.roughness, m.reflectance].map(\.bitPattern)
            words += [item.finish.kind.rawValue, item.finish.seed, UInt32(item.finish.boards.count)]
            for i in 0..<Finish.maxBoards {
                if i < item.finish.boards.count {
                    let b = item.finish.boards[i]
                    words += [b.min.x, b.min.y, b.min.z, b.max.x, b.max.y, b.max.z].map(\.bitPattern)
                } else {
                    words += [UInt32](repeating: 0, count: 6)
                }
            }
        }
        return words
    }
}
