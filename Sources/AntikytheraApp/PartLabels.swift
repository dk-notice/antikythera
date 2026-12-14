import Geometry
import Mechanism
import Scene
import Renderer
import simd

/// The plates' and brackets' labels (step 20c, docs/features/labels.md): each part in
/// `PartLabel.parts` stamped on the faces that look onto the gearing, its text from Mechanism,
/// fitted by Geometry's `PartLabelShape` to the face clear of whatever stands on it. Built all
/// together the first time labels are shown, like the gears' (`GearLabels`), and drawn the same
/// way (`ScenePart.label`): with the part, in a darker shade of its metal.
///
/// What stands on a face is found from the drawn scene itself, not listed: every part that reaches
/// to within `reach` of the face, in the face's frame, at two moments and with each set of options
/// that changes which parts are drawn, so a part that only some settings draw is kept clear of too.
@MainActor
final class PartLabels {
    /// How near a face another part must come to count as standing on it: more than the label's
    /// inlay reaches either way (`GearLabelShape.thickness`), less than the narrowest gap between
    /// layers.
    static let reach: Float = 0.06  // millimeters; chosen (step 20c)
    /// How far in front of a face a part is taken to hide a label there, from the side the face
    /// is seen from: about the depth of the gearing on b1's front.
    static let view: Float = 20  // millimeters; chosen (step 20c)
    /// The settings that change which parts are drawn, besides the defaults.
    nonisolated static let optionSets: [ReconstructionOptions] = [
        .standard,
        ReconstructionOptions(calendarRing: .lunar354),
        ReconstructionOptions(moonPhase: .carmanDiCocco(sunDistanceInMoonDistances: ReconstructionOptions.aristarchusDistanceRatio)),
        ReconstructionOptions(moonCylinder: .arborBehind),
        // Carman & Di Cocco's gears hang from a bridge where the drum has cheeks (step 43).
        ReconstructionOptions(moonPhase: .carmanDiCocco(sunDistanceInMoonDistances: ReconstructionOptions.aristarchusDistanceRatio),
                              moonCylinder: .arborBehind),
        ReconstructionOptions(dragonHand: false),
    ]
    /// Two moments, so parts turning against a plate are seen in two places: the epoch and a date
    /// a century on, when every train has turned to somewhere else (the label tests use these and
    /// `optionSets` too).
    static let moments = [Epoch.moment, CalendarDate(year: -100, month: 3, day: 1)!.moment]

    /// A part's face as fitted: which mesh, which face, and the label's text and letters.
    struct Fitted {
        let name: String
        let mesh: MeshHandle
        let seenFromBack: Bool
        let label: GearLabelShape.Label
        /// Round its rim (a round plate), or straight.
        let round: Bool
    }

    private let renderer: FrameRenderer
    /// Every part drawn with the given settings at a moment, with the given plates shown.
    private let scene: Scene
    /// Each labeled part's label mesh, by the part's mesh; nil until built.
    private var built: [MeshHandle: MeshHandle]?
    /// What was fitted, for the tests.
    private(set) var fitted: [Fitted] = []

    typealias Scene = (Moment, ReconstructionOptions, Set<Plate>) -> [ScenePart]

    init(renderer: FrameRenderer, scene: @escaping Scene) {
        self.renderer = renderer
        self.scene = scene
    }

    /// The label mesh for the part drawn with `partMesh`; nil for a part with none.
    func mesh(for partMesh: MeshHandle) -> MeshHandle? {
        if built == nil { build() }
        return built?[partMesh]
    }

    /// Every label fitted and uploaded. A label the GPU can't take is left off, as a gear's is.
    private func build() {
        fitted = Self.fit(renderer: renderer, scene: scene)
        var meshes: [MeshHandle: MeshHandle] = [:]
        // In the order fitted, not the dictionary's, which changes from process to process: the
        // label meshes get the same handles on every launch.
        let groups = Dictionary(grouping: fitted, by: \.mesh)
        var seen: Set<MeshHandle> = []
        for mesh in fitted.map(\.mesh) where seen.insert(mesh).inserted {
            let labels = groups[mesh]!
            // Each face's labels at that face's own depth, so a mesh not centered on z = 0 still
            // carries them on its faces.
            let bounds = renderer.bounds(of: mesh)
            let inlay = GearLabelShape.mesh(labels.map { ($0.seenFromBack, $0.label) }, front: Double(bounds.max.z), back: Double(bounds.min.z))
            if let handle = try? renderer.upload(inlay) {
                meshes[mesh] = handle
            }
        }
        built = meshes
    }

    /// The labels fitted to every labeled part's faces.
    static func fit(renderer: FrameRenderer, scene: Scene) -> [Fitted] {
        // Every drawn part, at each moment and with each set of options: each snapshot is measured
        // in the labeled part's frame at that same moment, as a plate turning with b1 carries
        // what stands on it round with it.
        let snapshots = optionSets.flatMap { options in moments.map { scene($0, options, Set(Plate.allCases)) } }
        // The parts the plate switches show and hide: none hides a label, since each can be
        // hidden, and when shown hides everything behind it anyway.
        let switched = Set(snapshots[0].map(\.name)).subtracting(scene(moments[0], optionSets[0], []).map(\.name))
        var meshes: [MeshHandle: Mesh] = [:]
        func mesh(_ handle: MeshHandle) -> Mesh {
            if let mesh = meshes[handle] { return mesh }
            let mesh = renderer.uploadedMesh(handle)
            meshes[handle] = mesh
            return mesh
        }
        var result: [Fitted] = []
        for entry in PartLabel.parts {
            let sides = [(false, entry.front), (true, entry.back)].filter(\.1).map(\.0)
            // A part drawn as several pieces (the Dial Plate's frame and its ring, a bracket's arm
            // and post) is labeled on its large pieces only: each whose faces are at least half
            // the largest's.
            func area(_ handle: MeshHandle) -> Double {
                sides.flatMap { PartLabelShape.face(of: mesh(handle), back: $0) }.reduce(0) { $0 + abs(cross($1.1 - $1.0, $1.2 - $1.0)) / 2 }
            }
            // In the order the scene first draws them, so the labels are fitted in the same order
            // on every run.
            var seen: Set<MeshHandle> = []
            let pieces = snapshots.flatMap { $0 }.filter { $0.name == entry.name }.map(\.item.mesh)
                .filter { seen.insert($0).inserted }.map { ($0, area($0)) }
            guard let largest = pieces.map(\.1).max() else { continue }
            for (handle, size) in pieces where size >= largest / 2 {
                let bounds = renderer.bounds(of: handle)
                for back in sides {
                    let level = back ? bounds.min.z : bounds.max.z
                    // What touches the face, which the label must stay clear of; and what stands
                    // in front of it on its own side, which would hide the label.
                    var touching: [PartLabelShape.Triangle] = [], hiding: [PartLabelShape.Triangle] = []
                    // The same as boxes seen from the face, for a round plate's fit, which keeps
                    // clear of loops.
                    var hidingBoxes: [[SIMD2<Double>]] = []
                    // A part whose box lies round the whole face (the case's box, its rails: one
                    // mesh each, round every plate in it) would leave a round fit no room at all,
                    // so its own triangles are kept out instead (found in step 24's review).
                    var touchingRound: [[SIMD2<Double>]] = []
                    let own = renderer.bounds(of: handle)
                    let faceReach = Double(max(-own.min.x, own.max.x, -own.min.y, own.max.y))
                    // A part in the same place against the face in several snapshots is laid
                    // down once.
                    var seen: [(MeshHandle, simd_float4x4)] = []
                    for parts in snapshots {
                        guard let at = parts.first(where: { $0.item.mesh == handle })?.item.matrix else { continue }
                        // Its own mesh is left out wherever it is drawn: the same piece at another
                        // place is the same part (pieces sharing a mesh aren't labeled).
                        for other in parts where other.item.mesh != handle {
                            let toFace = at.inverse * other.item.matrix
                            let zs = corners(renderer.bounds(of: other.item.mesh)).map { (toFace * SIMD4($0, 1)).z }
                            let low = zs.min()!, high = zs.max()!
                            let touches = low <= level + reach && high >= level - reach
                            let hides = !touches && !switched.contains(other.name)
                                && (back ? high < level && high > level - view : low > level && low < level + view)
                            guard touches || hides, !seen.contains(where: { $0.0 == other.item.mesh && $0.1 == toFace }) else { continue }
                            seen.append((other.item.mesh, toFace))
                            // Its box seen from the face: enough to keep a label out from behind
                            // it, and quick.
                            let box = renderer.bounds(of: other.item.mesh)
                            let quad = [SIMD2(box.min.x, box.min.y), SIMD2(box.max.x, box.min.y), SIMD2(box.max.x, box.max.y),
                                        SIMD2(box.min.x, box.max.y)].map { p -> SIMD2<Double> in
                                let w = toFace * SIMD4(p.x, p.y, 0, 1)
                                return SIMD2(Double(w.x), Double(w.y))
                            }
                            if hides {
                                hiding += [(quad[0], quad[1], quad[2]), (quad[0], quad[2], quad[3])]
                                hidingBoxes.append(quad)
                                continue
                            }
                            var moved = mesh(other.item.mesh)
                            moved.positions = moved.positions.map { p in
                                let w = toFace * SIMD4(p, 1)
                                return SIMD3(w.x, w.y, w.z)
                            }
                            let triangles = PartLabelShape.triangles(of: moved)
                            touching += triangles
                            let xs = quad.map(\.x), ys = quad.map(\.y)
                            if xs.min()! <= -faceReach && xs.max()! >= faceReach && ys.min()! <= -faceReach && ys.max()! >= faceReach {
                                touchingRound += triangles.map { [$0.0, $0.1, $0.2] }
                            } else {
                                touchingRound.append(quad)
                            }
                        }
                    }
                    let face = PartLabelShape.face(of: mesh(handle), back: back)
                    let texts = PartLabel.texts(for: entry.name)
                    let heights = entry.isPlate ? PartLabelShape.plateHeights : PartLabelShape.bracketHeights
                    // A round plate's rim and bore, from its face.
                    let radii = face.flatMap { [$0.0, $0.1, $0.2] }.map { ($0 * $0).sum().squareRoot() }
                    let rim = radii.max() ?? 0, bore = radii.min() ?? 0
                    // Where it can be seen, with its whole text only (a shortened label isn't
                    // worth moving out of sight to keep); else anywhere clear of what touches.
                    let tries = [(touching + hiding, touchingRound + hidingBoxes, [texts[0]]), (touching, touchingRound, texts)]
                    // A round plate round its rim first; a straight label where the rim has no room
                    // (the Sub-Plate's front, crossed by its bar).
                    let ways = (entry.isRound ? tries.map { (true, $0) } : []) + tries.map { (false, $0) }
                    for (round, (keepOut, boxes, texts)) in ways {
                        let fitted = round
                            ? GearLabelShape.fit(texts, within: rim, holes: boxes, clearOf: bore, seenFromBack: back, heights: heights)
                            : PartLabelShape.fit(texts, heights: heights, face: face, keepOut: keepOut, seenFromBack: back)
                        if let label = fitted {
                            result.append(Fitted(name: entry.name, mesh: handle, seenFromBack: back, label: label, round: round))
                            break
                        }
                    }
                }
            }
        }
        return result
    }

    private static func cross(_ a: SIMD2<Double>, _ b: SIMD2<Double>) -> Double { a.x * b.y - a.y * b.x }

    private static func corners(_ box: (min: SIMD3<Float>, max: SIMD3<Float>)) -> [SIMD3<Float>] {
        (0..<8).map { i in
            SIMD3(i & 1 == 0 ? box.min.x : box.max.x, i & 2 == 0 ? box.min.y : box.max.y, i & 4 == 0 ? box.min.z : box.max.z)
        }
    }
}
