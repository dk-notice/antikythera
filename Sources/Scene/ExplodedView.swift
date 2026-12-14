import Geometry
import Mechanism

/// The exploded view (step 19a, docs/features/exploded-view.md): the parts pulled apart along
/// b1's axis, so each layer stands at its own depth with clear space round it. An amount from 0
/// (assembled) to 1 (fully apart) says how far, so it can be animated.
///
/// The layers are worked out from where the parts shown stand, never from fixed depths, so a
/// moved layer (step 22's frame) or a single train (step 17) explodes without change:
///
/// - **Layer parts** (gears, plates, pointers, spheres) each take up a span of depth. Parts that
///   share most of their depth make one layer (`sharing`, step 44): gears that mesh stay
///   together, and gears packed face to face and staggered, as Fragment A's are, come apart.
/// - **Joining parts** (shafts, tubes, pillars, posts, pins: longer along their axis than wide,
///   or named as one of `joiningKinds`) run between layers. They don't make layers; they stretch
///   so they still reach every layer they met assembled, and an end that stands past the last
///   of those keeps its length.
/// - **Crosswise parts** (the crank, q1 and the phase device, turning about axes across b1's)
///   move, unstretched, with the layer part they sit on (`anchors`).
/// - **The case and its fixings** (steps 23a, 44) move with what they belong to, also by
///   `anchors`: the walls stay round b1 as a sleeve, and the plates and gearing slide out of it
///   front and back, each with the wood that holds it.
///
/// The layer holding b1's center (the origin) stays put; each layer in front of it moves forward
/// by the amount × (`gap` and whatever depth it shared with the one behind), so that fully apart
/// the gap is clear between them, each behind it backward. Layers
/// are in the order of their back faces, so no layer passes another.
public struct ExplodedView: Equatable, Sendable {
    /// How far apart: 0 assembled, 1 fully apart.
    public var amount: Double

    public init(amount: Double) {
        self.amount = amount
    }

    public static let assembled = ExplodedView(amount: 0)

    /// The clear space added between neighboring layers when fully apart, in millimeters.
    static let gap = 3.0  // chosen: not published (step 44; 4 until then): the whole machine apart fits the side view

    /// Two layer parts share depth, and make one layer, when the depth they have in common is at
    /// least this much of the thinner one's. Gears that mesh share all of it; of Fragment A's
    /// staggered gears the nearest pair share 0.41 (g2 and h1 with h2 and i1), and the Back Plate
    /// shares 0.50 of its depth with the spiral pointers, whose pins ride in its slots
    /// (`ExplodedViewTests/backGearsComeApartInTheDiagramsRows` holds both).
    static let sharing = 0.45  // chosen: not published (step 44)

    /// A part thinner than this (millimeters) is a marking: engraved lines and letters, 0.06 mm
    /// deep, 0.01 mm of it in the plate. It goes with what it is cut into, however little
    /// depth the two share.
    static let marking = 0.1  // chosen: not published (step 44)

    /// The Back Cover's bolts are drawn back out of their slots over this much of the amount,
    /// from 0, before the cover has left: within it they still stand in the wood.
    static let boltsBackBy = 0.05  // chosen: not published (step 44)

    /// The window eases to a new amount over this many seconds per whole amount (0 to 1).
    public static let secondsPerAmount = 1.0

    /// The amounts there are, as for the App's `Ramp`.
    public static let amounts = 0.0...1.0

    /// The parts, each moved (and a joining part stretched) to its exploded depth, laid out from
    /// these same parts. `bounds` gives each mesh's box in its own frame.
    func parts(_ parts: [ScenePart], bounds: (MeshHandle) -> (min: SIMD3<Float>, max: SIMD3<Float>)) -> [ScenePart] {
        guard amount != 0 else { return parts }
        return self.parts(parts, laidOut: Layout(parts, bounds: bounds))
    }

    /// The parts moved by a layout worked out once, from the same parts at another moment
    /// (`MechanismScene` uses the epoch). When the parts don't match it one for one, they are
    /// laid out afresh.
    func parts(_ parts: [ScenePart], laidOut layout: Layout,
               bounds: (MeshHandle) -> (min: SIMD3<Float>, max: SIMD3<Float>)) -> [ScenePart] {
        guard amount != 0 else { return parts }
        return self.parts(parts, laidOut: layout.fits(parts) ? layout : Layout(parts, bounds: bounds))
    }

    private func parts(_ parts: [ScenePart], laidOut layout: Layout) -> [ScenePart] {
        let a = Float(amount)
        return zip(parts, layout.changes).map { part, full in
            var part = part
            // Every move and stretch grows in step with the amount (`Layout`).
            var change = Transform.identity
            change.columns.2.z = 1 + a * (full.columns.2.z - 1)
            change.columns.3.z = a * full.columns.3.z
            if let slide = part.drawnBack {
                let done = Float(min(1, amount / Self.boltsBackBy))
                change.columns.3 += SIMD4(slide * done, 0)
            }
            part.item.transform = change * part.item.transform
            return part
        }
    }

    /// Where each part goes fully apart: a move along b1's axis, and for a joining part a stretch
    /// along it, in the parts' order. Partly apart, each move and stretch is that much of it: every
    /// layer's shift is the amount × a sum of gaps and shared depths, and every other depth
    /// follows the layers' shifts in step.
    ///
    /// Worked out from where the parts stand at one moment and kept while the date runs
    /// (2026-12-12): which layers a shaft or pillar meets is judged by boxes that grow and shrink
    /// as the parts turn (a disc's box is widest at 45°) or ride round on b1 and the lunar
    /// table, so laid out afresh each frame, b1's brackets, a long pillar, the fixed gear's
    /// rivets and the lunar table block's peg popped 1.5 to 3 mm back and forth
    /// (`ExplodedViewTests/noPartJumpsAsTheDateRuns`). Every move is along the axis, so a part
    /// turning about it keeps its depth, and the same change fits it at any angle.
    struct Layout {
        let names: [String]
        let changes: [Transform]

        init(_ parts: [ScenePart], bounds: (MeshHandle) -> (min: SIMD3<Float>, max: SIMD3<Float>)) {
            let solids = parts.map { ExplodedView.solid(of: $0.item, named: $0.name, bounds: bounds($0.item.mesh)) }
            let depths = Depths(layers: solids.filter { if case .layer = $0.shape { true } else { false } },
                                joining: solids.filter { if case .joining = $0.shape { true } else { false } }, amount: 1)
            // A crosswise part moves as the layer part it sits on does (the first of that name
            // drawn), or, without it, with its own depth.
            var anchors: [String: Solid] = [:]
            for (part, solid) in zip(parts, solids) where anchors[part.name] == nil { anchors[part.name] = solid }
            names = parts.map(\.name)
            changes = zip(parts, solids).map { part, solid in
                if case .crosswise = solid.shape, let anchor = ExplodedView.anchors[part.name].flatMap({ anchors[$0] }),
                   case .layer = anchor.shape {
                    return depths.stretch(anchor)
                }
                return depths.stretch(solid)
            }
        }

        /// Whether these are the parts it was laid out from, one for one.
        func fits(_ parts: [ScenePart]) -> Bool {
            parts.count == names.count && zip(parts, names).allSatisfy { $0.name == $1 }
        }
    }

    /// What each crosswise part sits on, and so moves with: the crank meshes with b1's rim, and
    /// the phase device, the Moon pointer and the spacer ride on the Moon phase cylinder. A new crosswise part needs an entry
    /// (`ExplodedViewTests/everyCrosswisePartHasAnAnchor`).
    ///
    /// The case's parts aren't crosswise, but move whole with a part too (steps 23a, 44). The
    /// walls stay with b1, a sleeve: the crank turns in the right wall, and stretched, the wall's
    /// hole would slide off the axle. Everything else slides out of the sleeve, front or back,
    /// with the wood that holds it: the battens with the Main Plate, the back plate's ledge with
    /// the back plate, the rails with the Parapegma Plates riveted to them. (Until step 44 the
    /// battens and rails stayed, and the Main Plate went back through its battens into the
    /// ledge.) The Dial Plate's catches and the Parapegma Plates' rivets and catch bearings go
    /// with their plates, rather than make thin layers of their own. The covers' catches and
    /// molding go with their covers (step 23b): the molding reaches back past the front's
    /// pointers to the Dial Plate, and as a layer would hold them all together.
    ///
    /// A spiral pointer's bracket goes with its pointer (step 35): its sides stand past the bar
    /// towards the Back Cover, so as a joining part it would stretch into the space that opens
    /// there, and the bar would no longer pass through its holes.
    ///
    /// Spoke D's block stands 5 mm tall on b1, and the mean Sun's bar ends in a fork astride it,
    /// as deep (step 38): as layers they held every gear between b1 and the bar together. The
    /// block and its pin stay on b1, and the fork goes with its bar (step 44).
    static let anchors = ["a1": "b1", "crank axle": "b1", "crank knob": "b1",
                          "case": "b1", "Main Plate batten": "Main Plate", "Back Plate ledge": "Back Plate",
                          "Parapegma rail": "Parapegma Plate",
                          "pierced block": "b1", Connections.barPin: "b1", Connections.barFork: "mean Sun bar",
                          "Dial Plate catch": "Dial Plate", "Dial Plate catch, lower left": "Dial Plate",
                          "Parapegma catch bearing": "Parapegma Plate", "Parapegma catch bearing, upper right": "Parapegma Plate",
                          "Parapegma rivet": "Parapegma Plate", "Parapegma rivet, lower plate": "Parapegma Plate",
                          "Metonic pointer bracket": "Metonic pointer", "Saros pointer bracket": "Saros pointer",
                          "Back Cover catch": "Back Cover", "Back Cover catch, bottom right": "Back Cover", "Front Cover molding": "Front Cover",
                                   "q1": "Moon phase cylinder", "Moon phase sphere arbor": "Moon phase cylinder", "Moon phase sphere rod": "Moon phase cylinder", "Moon phase sphere": "Moon phase cylinder",
                          "Moon pointer": "Moon phase cylinder", "Moon phase cylinder spacer": "Moon phase cylinder"]
        .merging(studPinAnchors) { first, _ in first }

    /// The pin across a superior planet's stud end lies flat just past the gear it keeps on
    /// (step 46): it goes with that gear, or as a joining part it would stretch along the axis.
    static var studPinAnchors: [String: String] {
        Dictionary(uniqueKeysWithValues: FrontGearing.superiorPlanets.map { planet in
            let train = FrontGearing.superiorTrain(planet)
            return (Connections.planetPart(planet, "stud pin"),
                    CircularPlateLayout.pinGearIsOnHub(planet) ? train.slotGear : train.pinGear)
        })
    }

    /// How a part takes part in the explosion, with its span of depth (world z, millimeters).
    enum Shape: Equatable {
        case layer(ClosedRange<Double>)
        case joining(ClosedRange<Double>)
        case crosswise(at: Double)
    }

    /// A part's shape with the box it fills seen along b1's axis (world x and y, millimeters):
    /// a joining part meets only the layer parts whose boxes it crosses there.
    struct Solid: Equatable {
        var shape: Shape
        var x: ClosedRange<Double>, y: ClosedRange<Double>

        /// Whether the two boxes cross, seen along the axis: more than touch side by side.
        func crosses(_ other: Solid) -> Bool {
            min(x.upperBound, other.x.upperBound) - max(x.lowerBound, other.x.lowerBound) > Depths.touching
                && min(y.upperBound, other.y.upperBound) - max(y.lowerBound, other.y.lowerBound) > Depths.touching
        }
    }

    static func shape(of item: DrawItem, named name: String, bounds: (min: SIMD3<Float>, max: SIMD3<Float>)) -> Shape {
        solid(of: item, named: name, bounds: bounds).shape
    }

    static func solid(of item: DrawItem, named name: String, bounds b: (min: SIMD3<Float>, max: SIMD3<Float>)) -> Solid {
        let t = item.transform
        let origin = Double(t.columns.3.z)
        // The mesh's box, turned and moved to where the part is drawn.
        let corners = (0..<8).map { i in
            t * SIMD4<Float>(i & 1 == 0 ? b.min.x : b.max.x, i & 2 == 0 ? b.min.y : b.max.y, i & 4 == 0 ? b.min.z : b.max.z, 1)
        }
        let low = corners.reduce(SIMD4<Float>(repeating: .infinity)) { pointwiseMin($0, $1) }
        let high = corners.reduce(SIMD4<Float>(repeating: -.infinity)) { pointwiseMax($0, $1) }
        func solid(_ shape: Shape) -> Solid {
            Solid(shape: shape, x: Double(low.x)...Double(high.x), y: Double(low.y)...Double(high.y))
        }
        // A part turned only about b1's axis (or flipped to face the back, or stretched along
        // it) keeps its own z along the world's; anything else turns about an axis across it.
        let alongAxis = abs(t.columns.2.x) < 1e-4 && abs(t.columns.2.y) < 1e-4 && t.columns.2.z != 0
        let ends = [Double(b.min.z), Double(b.max.z)].map { origin + Double(t.columns.2.z) * $0 }
        let span = ends.min()!...ends.max()!
        // By name first: the phase sphere's own axis lies along b1's at every new and full moon.
        // Without the part it sits on, it moves with the depth of its own origin; the case's
        // wood, built in place with its origin at b1's, with its middle's.
        if anchors[name] != nil {
            return solid(.crosswise(at: alongAxis && !span.contains(origin) ? (span.lowerBound + span.upperBound) / 2 : origin))
        }
        guard alongAxis else { return solid(.crosswise(at: origin)) }
        // Sizes as drawn: some meshes are a unit length stretched by their transform (the tubes).
        let size = b.max - b.min
        let width = Double(max(size.x * length(SIMD3(t.columns.0.x, t.columns.0.y, t.columns.0.z)), size.y * length(SIMD3(t.columns.1.x, t.columns.1.y, t.columns.1.z))))
        // A margin, so a sphere, as long as it is wide, isn't tipped either way by rounding.
        let long = span.upperBound - span.lowerBound > width + Depths.touching
        return solid(long || isJoining(name) ? .joining(span) : .layer(span))
    }

    /// The kinds of part that join layers, by the last word of their names in `Connections`
    /// ("arbor e" by its first): some are no longer than they are wide (a pillar's tenon, a
    /// flanged tube's end), so their shape alone doesn't tell. A spacer reaches from the Main
    /// Plate to b1 or d2 past the gears between (step 22): as a layer it would merge them. k2's
    /// bridge and its lug reach from behind k2 forward to e4 (step 33), as a bracket does.
    static let joiningKinds: Set = ["shaft", "arbor", "tube", "pillar", "post", "pin", "stud", "pipe", "axle", "peg",
                                    "hub", "bracket", "rivet", "spacer", "bridge", "lug"]

    static func isJoining(_ name: String) -> Bool {
        let words = name.split(separator: " ")
        return [words.first, words.last].contains { $0.map { joiningKinds.contains(String($0)) } ?? false }
    }

    /// Where each depth goes when the parts come apart, from the layer parts drawn.
    struct Depths {
        /// Each layer's span (all its parts' together) and how far it moves, from the back
        /// (lowest z) to the front. Two neighbors' spans may overlap assembled, by less than
        /// `sharing`; apart, they are clear of each other.
        let layers: [(span: ClosedRange<Double>, shift: Double)]
        /// Each layer part with the layer it is in.
        private let members: [(solid: Solid, layer: Int)]
        private let layerOf: [ClosedRange<Double>: Int]
        /// The layers' spans cut where neighbors overlap, so every depth lies in one at most:
        /// what a part that belongs to no layer is moved by (`depth`).
        private let cores: [ClosedRange<Double>]
        private let joining: [Solid]

        /// Depths closer than this (millimeters) touch: rounding to single precision moves a face
        /// by about a millionth of a millimeter.
        static let touching = 1e-3

        /// Whether a layer part of span `part` shares depth with a layer of span `layer`.
        static func share(_ part: ClosedRange<Double>, _ layer: ClosedRange<Double>) -> Bool {
            let common = min(part.upperBound, layer.upperBound) - max(part.lowerBound, layer.lowerBound)
            guard common > touching else { return false }
            let thinner = min(part.upperBound - part.lowerBound, layer.upperBound - layer.lowerBound)
            return thinner < ExplodedView.marking || common >= ExplodedView.sharing * thinner
        }

        init(layers parts: [Solid], joining: [Solid] = [], amount: Double) {
            // From the back forward by their back faces, each part joins the layer before it if
            // it shares depth with it, or starts the next. In that order a part wholly behind
            // another is never in a layer in front of it, and a deep part (the Moon phase
            // cylinder) comes before what stands inside its depth, which then goes with it.
            func span(_ solid: Solid) -> ClosedRange<Double> {
                if case .layer(let span) = solid.shape { span } else { 0...0 }
            }
            let sorted = parts.sorted {
                let a = span($0), b = span($1)
                return (a.lowerBound, a.upperBound) < (b.lowerBound, b.upperBound)
            }
            var spans: [ClosedRange<Double>] = [], members: [(Solid, Int)] = [], layerOf: [ClosedRange<Double>: Int] = [:]
            for part in sorted {
                let s = span(part)
                if let last = spans.last, Self.share(s, last) {
                    spans[spans.count - 1] = min(last.lowerBound, s.lowerBound)...max(last.upperBound, s.upperBound)
                } else {
                    spans.append(s)
                }
                members.append((part, spans.count - 1))
                layerOf[s] = spans.count - 1
            }
            var cores = spans
            for k in cores.indices.dropFirst() where cores[k].lowerBound < cores[k - 1].upperBound {
                let middle = (cores[k].lowerBound + cores[k - 1].upperBound) / 2
                let cut = max(cores[k - 1].lowerBound, min(cores[k].upperBound, middle))
                cores[k - 1] = cores[k - 1].lowerBound...cut
                cores[k] = cut...cores[k].upperBound
            }
            // Each layer moves on from the one behind it by the gap and whatever depth the two
            // shared, so fully apart the gap is clear between them. The layer holding the origin stays;
            // failing that, the one nearest it.
            var moved = [0.0]
            for k in spans.indices.dropFirst() {
                moved.append(moved[k - 1] + amount * (ExplodedView.gap + max(0, spans[k - 1].upperBound - spans[k].lowerBound)))
            }
            let still = cores.indices.min(by: { Self.distance(cores[$0], 0) < Self.distance(cores[$1], 0) }) ?? 0
            layers = spans.indices.map { (spans[$0], moved[$0] - moved[still]) }
            self.members = members
            self.layerOf = layerOf
            self.cores = cores
            self.joining = joining
        }

        private static func distance(_ span: ClosedRange<Double>, _ z: Double) -> Double {
            span.contains(z) ? 0 : min(abs(span.lowerBound - z), abs(span.upperBound - z))
        }

        /// Where depth `z` goes, for a part in no layer: moved with the layer it lies in, or
        /// between two layers stretched evenly.
        func depth(_ z: Double) -> Double {
            guard let first = cores.first, let last = cores.last else { return z }
            if z <= first.upperBound { return z + layers[0].shift }
            if z >= last.lowerBound { return z + layers[layers.count - 1].shift }
            for k in cores.indices.dropLast() {
                if z <= cores[k].upperBound { return z + layers[k].shift }
                if z < cores[k + 1].lowerBound {
                    let from = cores[k].upperBound, to = cores[k + 1].lowerBound
                    let fraction = (z - from) / (to - from)
                    return z + layers[k].shift + fraction * (layers[k + 1].shift - layers[k].shift)
                }
            }
            return z + layers[layers.count - 1].shift
        }

        /// The layers a joining part meets, with how far the parts it meets there reach: those
        /// it reaches in depth (touching counts: a pillar stands on b1's face) and crosses seen
        /// along the axis. A gear turning beside an arbor at the depth of the arbor's end isn't met.
        private func met(by part: Solid, _ span: ClosedRange<Double>) -> (layers: ClosedRange<Int>, reach: ClosedRange<Double>)? {
            var found: (layers: ClosedRange<Int>, reach: ClosedRange<Double>)?
            for member in members {
                guard case .layer(let other) = member.solid.shape, other.lowerBound <= span.upperBound + Self.touching,
                      span.lowerBound <= other.upperBound + Self.touching, part.crosses(member.solid) else { continue }
                let (l, r) = found ?? (member.layer...member.layer, other)
                found = (min(l.lowerBound, member.layer)...max(l.upperBound, member.layer),
                         min(r.lowerBound, other.lowerBound)...max(r.upperBound, other.upperBound))
            }
            return found
        }

        /// Whether a joining part's end at depth `z` is free: no other joining part is there.
        private func isFree(_ part: Solid, endAt z: Double) -> Bool {
            !joining.contains { other in
                guard other != part, case .joining(let span) = other.shape else { return false }
                return span.lowerBound <= z + Self.touching && z - Self.touching <= span.upperBound && part.crosses(other)
            }
        }

        /// Where a joining part's two ends go. An end in or on a layer part it meets moves with
        /// that part's layer: a pillar standing on b1 still stands on it. An end that stands
        /// free past the last part it meets (an arbor's end through the Strap) moves with that
        /// part's layer too, so it keeps its length. Any other end (one that carries another
        /// joining part, a bracket's top under its arbor) goes by `depth`, as that part's does.
        private func ends(of part: Solid, _ span: ClosedRange<Double>) -> (low: Double, high: Double) {
            guard let met = met(by: part, span) else { return (depth(span.lowerBound), depth(span.upperBound)) }
            let low = span.lowerBound >= met.reach.lowerBound - Self.touching || isFree(part, endAt: span.lowerBound)
                ? span.lowerBound + layers[met.layers.lowerBound].shift : depth(span.lowerBound)
            let high = span.upperBound <= met.reach.upperBound + Self.touching || isFree(part, endAt: span.upperBound)
                ? span.upperBound + layers[met.layers.upperBound].shift : depth(span.upperBound)
            // One end with a layer and the other by `depth` can cross where two layers shared
            // depth assembled: then both go by `depth`, which never turns a part round.
            return high >= low ? (low, high) : (depth(span.lowerBound), depth(span.upperBound))
        }

        /// The world-space change that takes a part to its exploded depth: a move along z, and
        /// for a joining part a stretch along z too.
        func stretch(_ part: Solid) -> Transform {
            var change = Transform.identity
            switch part.shape {
            case .layer(let span):
                let middle = (span.lowerBound + span.upperBound) / 2
                change.columns.3.z = Float(layerOf[span].map { layers[$0].shift } ?? depth(middle) - middle)
            case .crosswise(let z):
                change.columns.3.z = Float(depth(z) - z)
            case .joining(let span):
                let (low, high) = ends(of: part, span)
                let length = span.upperBound - span.lowerBound
                let scale = length > 0 ? (high - low) / length : 1
                change.columns.2.z = Float(scale)
                change.columns.3.z = Float(low - scale * span.lowerBound)
            }
            return change
        }
    }
}
