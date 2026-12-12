import Foundation
import Renderer
import simd

/// The exploded view (step 19a, docs/features/exploded-view.md): the parts pulled apart along
/// b1's axis, so each layer stands at its own depth with clear space round it. An amount from 0
/// (assembled) to 1 (fully apart) says how far, so it can be animated.
///
/// The layers are worked out from where the parts shown stand, never from fixed depths, so a
/// moved layer (step 22's frame) or a single train (step 17) explodes without change:
///
/// - **Layer parts** (gears, plates, pointers, spheres) each take up a span of depth. Spans that
///   overlap make one layer.
/// - **Joining parts** (shafts, tubes, pillars, posts, pins: longer along their axis than wide,
///   or named as one of `joiningKinds`) run between layers. They don't make layers; they stretch
///   so they still reach every layer they reached assembled.
/// - **Crosswise parts** (the crank, q1 and the phase device, turning about axes across b1's)
///   move, unstretched, with the layer part they sit on (`anchors`).
/// - **The case and its fixings** (step 23a) move with what they belong to, also by `anchors`:
///   the box, its battens and rails stay with b1, so the plates and gearing come out of it; the
///   catches and rivets go with their plates.
///
/// The layer holding b1's center (the origin) stays put; each layer in front of it moves forward
/// by `gap` × amount for every layer between, each behind it backward. Between two layers the
/// depths are stretched evenly, so the map from assembled depth to exploded depth only ever
/// rises, and no part passes another.
struct ExplodedView: Equatable {
    /// How far apart: 0 assembled, 1 fully apart.
    var amount: Double

    static let assembled = ExplodedView(amount: 0)

    /// The clear space added between neighboring layers when fully apart, in millimeters.
    static let gap = 4.0  // chosen: not published (step 19a); the whole machine apart fits the side view

    /// The window eases to a new amount over this many seconds per whole amount (0 to 1).
    static let secondsPerAmount = 1.0

    /// The amounts there are.
    static let amounts = Ramp.amounts

    /// The parts, each moved (and a joining part stretched) to its exploded depth. `bounds` gives
    /// each mesh's box in its own frame.
    func parts(_ parts: [ScenePart], bounds: (MeshHandle) -> (min: SIMD3<Float>, max: SIMD3<Float>)) -> [ScenePart] {
        guard amount != 0 else { return parts }
        let shapes = parts.map { Self.shape(of: $0.item, named: $0.name, bounds: bounds($0.item.mesh)) }
        let depths = Depths(layers: shapes.compactMap { if case .layer(let span) = $0 { span } else { nil } },
                            shift: amount * Self.gap)
        // A crosswise part moves as the layer part it sits on does (the first of that name drawn),
        // or, without it, with the depth of its own origin.
        var anchors: [String: Shape] = [:]
        for (part, shape) in zip(parts, shapes) where anchors[part.name] == nil { anchors[part.name] = shape }
        return zip(parts, shapes).map { part, shape in
            var part = part
            var moved = shape
            if case .crosswise = shape, let anchor = Self.anchors[part.name].flatMap({ anchors[$0] }),
               case .layer = anchor {
                moved = anchor
            }
            part.item.transform = depths.stretch(moved) * part.item.transform
            return part
        }
    }

    /// What each crosswise part sits on, and so moves with: the crank meshes with b1's rim, and
    /// the phase device, the Moon pointer and the spacer ride on the Moon phase cylinder. A new crosswise part needs an entry
    /// (`ExplodedViewTests/everyCrosswisePartHasAnAnchor`).
    ///
    /// The case's parts aren't crosswise, but move whole with a part too (step 23a). The box stays
    /// with b1: the crank turns in its wall, and stretched, the wall's hole would slide off the
    /// axle; so the plates and the gearing come out of it, front and back. Its battens and rails
    /// stay in it; the Dial Plate's catches and the Parapegma Plates' rivets and catch bearings
    /// go with their plates, rather than make thin layers of their own. The covers' catches and
    /// moulding go with their covers (step 23b): the moulding reaches back past the front's
    /// pointers to the Dial Plate, and as a layer would hold them all together.
    ///
    /// A spiral pointer's bracket goes with its pointer (step 35): its sides stand past the bar
    /// towards the Back Cover, so as a joining part it would stretch into the space that opens
    /// there, and the bar would no longer pass through its holes.
    static let anchors = ["a1": "b1", "crank axle": "b1", "crank knob": "b1",
                          "case": "b1", "Main Plate batten": "b1", "Parapegma rail": "b1",
                          "Dial Plate catch": "Dial Plate", "Dial Plate catch, lower left": "Dial Plate",
                          "Parapegma catch bearing": "Parapegma Plate", "Parapegma catch bearing, upper right": "Parapegma Plate",
                          "Parapegma rivet": "Parapegma Plate",
                          "Metonic pointer bracket": "Metonic pointer", "Saros pointer bracket": "Saros pointer",
                          "Back Cover catch": "Back Cover", "Back Cover catch, bottom right": "Back Cover", "Front Cover moulding": "Front Cover",
                                   "q1": "Moon phase cylinder", "Moon phase sphere arbor": "Moon phase cylinder", "Moon phase sphere rod": "Moon phase cylinder", "Moon phase sphere": "Moon phase cylinder",
                          "Moon pointer": "Moon phase cylinder", "Moon phase cylinder spacer": "Moon phase cylinder"]

    /// How a part takes part in the explosion, with its span of depth (world z, millimeters).
    enum Shape: Equatable {
        case layer(ClosedRange<Double>)
        case joining(ClosedRange<Double>)
        case crosswise(at: Double)
    }

    static func shape(of item: DrawItem, named name: String, bounds: (min: SIMD3<Float>, max: SIMD3<Float>)) -> Shape {
        let t = item.transform
        let origin = Double(t.columns.3.z)
        // By name first: the phase sphere's own axis lies along b1's at every new and full moon.
        if anchors[name] != nil { return .crosswise(at: origin) }
        // A part turned only about b1's axis (or flipped to face the back, or stretched along
        // it) keeps its own z along the world's; anything else turns about an axis across it.
        guard abs(t.columns.2.x) < 1e-4, abs(t.columns.2.y) < 1e-4, t.columns.2.z != 0 else { return .crosswise(at: origin) }
        let ends = [Double(bounds.min.z), Double(bounds.max.z)].map { origin + Double(t.columns.2.z) * $0 }
        let span = ends.min()!...ends.max()!
        // Sizes as drawn: some meshes are a unit length stretched by their transform (the tubes).
        let size = bounds.max - bounds.min
        let width = Double(max(size.x * simd_length(t.columns.0), size.y * simd_length(t.columns.1)))
        // A margin, so a sphere, as long as it is wide, isn't tipped either way by rounding.
        let long = span.upperBound - span.lowerBound > width + Depths.touching
        return long || isJoining(name) ? .joining(span) : .layer(span)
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

    /// The map from assembled depth to exploded depth, from the layers' spans.
    struct Depths {
        /// Each layer's span and how far it moves, from the back (lowest z) to the front.
        let layers: [(span: ClosedRange<Double>, shift: Double)]

        /// Depths closer than this (millimeters) touch: rounding to single precision moves a face
        /// by about a millionth of a millimeter.
        static let touching = 1e-3

        init(layers spans: [ClosedRange<Double>], shift: Double) {
            // Spans that overlap (by more than a rounding error) are one layer; spans that only
            // touch stay two, so stacked gears come apart.
            var merged: [ClosedRange<Double>] = []
            for span in spans.sorted(by: { $0.lowerBound < $1.lowerBound }) {
                if let last = merged.last, span.lowerBound < last.upperBound - Self.touching {
                    merged[merged.count - 1] = last.lowerBound...max(last.upperBound, span.upperBound)
                } else {
                    merged.append(span)
                }
            }
            // The layer holding the origin stays; failing that, the one nearest it.
            let still = merged.indices.min(by: { Self.distance(merged[$0], 0) < Self.distance(merged[$1], 0) }) ?? 0
            layers = merged.enumerated().map { ($1, Double($0 - still) * shift) }
        }

        private static func distance(_ span: ClosedRange<Double>, _ z: Double) -> Double {
            span.contains(z) ? 0 : min(abs(span.lowerBound - z), abs(span.upperBound - z))
        }

        /// Where depth `z` goes: moved with its layer, or between two layers stretched evenly.
        func depth(_ z: Double) -> Double {
            guard let first = layers.first, let last = layers.last else { return z }
            if z <= first.span.upperBound { return z + first.shift }
            if z >= last.span.lowerBound { return z + last.shift }
            for (below, above) in zip(layers, layers.dropFirst()) {
                if z <= below.span.upperBound { return z + below.shift }
                if z < above.span.lowerBound {
                    let from = below.span.upperBound, to = above.span.lowerBound
                    let fraction = (z - from) / (to - from)
                    return z + below.shift + fraction * (above.shift - below.shift)
                }
            }
            return z + last.shift
        }

        /// The world-space change that takes a part of this shape to its exploded depth: a move
        /// along z, and for a joining part a stretch along z too.
        func stretch(_ shape: Shape) -> simd_float4x4 {
            var change = matrix_identity_float4x4
            switch shape {
            case .layer(let span):
                // By its middle: its ends may touch the next layer.
                let middle = (span.lowerBound + span.upperBound) / 2
                change.columns.3.z = Float(depth(middle) - middle)
            case .crosswise(let z):
                change.columns.3.z = Float(depth(z) - z)
            case .joining(let span):
                // An end on a layer's face stays on it: a pillar standing on b1 still stands on it
                // though the layer beside b1 begins at the same depth.
                let below = layers.last { abs($0.span.upperBound - span.lowerBound) < Self.touching }
                let above = layers.first { abs($0.span.lowerBound - span.upperBound) < Self.touching }
                let low = below.map { $0.span.upperBound + $0.shift } ?? depth(span.lowerBound)
                let high = above.map { $0.span.lowerBound + $0.shift } ?? depth(span.upperBound)
                let length = span.upperBound - span.lowerBound
                let scale = length > 0 ? (high - low) / length : 1
                change.columns.2.z = Float(scale)
                change.columns.3.z = Float(low - scale * span.lowerBound)
            }
            return change
        }
    }
}
