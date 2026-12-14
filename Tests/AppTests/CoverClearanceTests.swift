import Foundation
import Testing
@testable import AntikytheraApp
import Mechanism
@testable import Scene
import Renderer
import simd

/// The covers against the drawn scene (step 23b): every other part stays clear of both covers at
/// many dates and with each option that changes the front's stack; the back pointers hold the
/// Back Cover off the back plate, so it is only just clear of them [IAM2016 §5.1]; and the Back
/// Cover's catches touch nothing that turns.
@MainActor @Suite struct CoverClearanceTests {
    static let clearance = 0.3
    /// Within this of the deepest back pointer: "held apart" by them [IAM2016 §5.1].
    static let heldOff = 1.0
    static let coverParts: Set = ["case", "Front Cover", "Front Cover molding", "Back Cover", "Back Cover catch", "Back Cover catch, bottom right", "Back Cover Inscription",
                                   "Front Cover Inscription"]
    static let optionSets: [ReconstructionOptions] = [
        .standard,
        ReconstructionOptions(dragonHand: false),
        ReconstructionOptions(calendarRing: .lunar354),
        ReconstructionOptions(moonPhase: .carmanDiCocco(sunDistanceInMoonDistances: ReconstructionOptions.aristarchusDistanceRatio)),
    ]

    /// A part's box in the world: its mesh's box turned and moved by its transform.
    static func box(_ part: ScenePart, _ meshes: MeshList) -> (min: SIMD3<Double>, max: SIMD3<Double>) {
        let b = meshes.bounds(of: part.item.mesh)
        let corners = (0..<8).map { i in
            part.item.matrix * SIMD4<Float>(i & 1 == 0 ? b.min.x : b.max.x, i & 2 == 0 ? b.min.y : b.max.y, i & 4 == 0 ? b.min.z : b.max.z, 1)
        }
        let low = corners.reduce(SIMD4<Float>(repeating: .infinity)) { simd_min($0, $1) }
        let high = corners.reduce(SIMD4<Float>(repeating: -.infinity)) { simd_max($0, $1) }
        return (SIMD3(Double(low.x), Double(low.y), Double(low.z)), SIMD3(Double(high.x), Double(high.y), Double(high.z)))
    }

    /// A part's box, cut down, for a part on an axis along b1's, to the circle it sweeps about
    /// its own axis (`FrameRenderer.reach`): a box alone overstates a turned gear at its corners.
    /// Both hold the part: a spiral pointer slides through its axis as it turns, so its circle
    /// is far too big, and its box counts.
    static func sweptBox(_ part: ScenePart, _ meshes: MeshList) -> (min: SIMD3<Double>, max: SIMD3<Double>) {
        let box = Self.box(part, meshes), t = part.item.matrix
        guard abs(t.columns.2.x) < 1e-4, abs(t.columns.2.y) < 1e-4 else { return box }
        let reach = Double(meshes.reach(of: part.item.mesh) * simd_length(t.columns.0))
        let x = Double(t.columns.3.x), y = Double(t.columns.3.y)
        return (simd_max(box.min, SIMD3(x - reach, y - reach, box.min.z)), simd_min(box.max, SIMD3(x + reach, y + reach, box.max.z)))
    }

    /// Every part drawn at each of the 40 dates with each option set, built once for the tests
    /// that go through them all.
    static func partsAtEveryDate(_ scene: MechanismScene) -> [(options: ReconstructionOptions, parts: [ScenePart])] {
        if let built { return built }
        let all = optionSets.flatMap { options in
            (0..<40).map { step in
                (options, scene.parts(at: Epoch.moment.adding(days: Fraction(step * 97)), plates: Set(Plate.allCases), options: options))
            }
        }
        built = all
        return all
    }
    private static var built: [(options: ReconstructionOptions, parts: [ScenePart])]?

    /// A piece of the case's wood as a box: a wall, a side of the ledge, a batten or a rail.
    struct Wood {
        let name: String
        var x: ClosedRange<Double>, y: ClosedRange<Double>, z: ClosedRange<Double>

        /// How deep a part's box stands in this piece: the least of the three overlaps, 0 or
        /// less when they are apart or only touch.
        func depth(in box: (min: SIMD3<Double>, max: SIMD3<Double>), clearance: Double = 0) -> Double {
            min(min(x.upperBound, box.max.x) - max(x.lowerBound, box.min.x), min(y.upperBound, box.max.y) - max(y.lowerBound, box.min.y),
                min(z.upperBound, box.max.z) - max(z.lowerBound, box.min.z)) + clearance
        }
    }

    /// The case's wood, piece by piece, from `Case`'s numbers: the four walls, the ledge's four
    /// sides, the two battens and the two rails. `moved` says how far a drawn part of that name
    /// has gone along the axis (the exploded view moves the ledge, battens and rails).
    static func wood(moved: (String) -> Double = { _ in 0 }) -> [Wood] {
        let o = Case.outside, i = Case.inside, w = Case.ledgeWidth
        func piece(_ name: String, _ x: ClosedRange<Double>, _ y: ClosedRange<Double>, _ z: ClosedRange<Double>, part: String) -> Wood {
            let by = moved(part)
            return Wood(name: name, x: x, y: y, z: (z.lowerBound + by)...(z.upperBound + by))
        }
        let wide = o.minX...o.maxX, tall = i.minY...i.maxY, across = i.minX...i.maxX
        let battens = Case.battenX, battenY = Case.battenY, rails = Case.railY
        return [piece("top wall", wide, i.maxY...o.maxY, Case.depth, part: "case"),
                piece("bottom wall", wide, o.minY...i.minY, Case.depth, part: "case"),
                piece("left wall", o.minX...i.minX, tall, Case.depth, part: "case"),
                piece("right wall", i.maxX...o.maxX, tall, Case.depth, part: "case"),
                piece("ledge's top", across, (i.maxY - w)...i.maxY, Case.ledgeSpan, part: "Back Plate ledge"),
                piece("ledge's bottom", across, i.minY...(i.minY + w), Case.ledgeSpan, part: "Back Plate ledge"),
                piece("ledge's left", i.minX...(i.minX + w), tall, Case.ledgeSpan, part: "Back Plate ledge"),
                piece("ledge's right", (i.maxX - w)...i.maxX, tall, Case.ledgeSpan, part: "Back Plate ledge"),
                piece("right batten", battens, battenY, Case.battenSpan, part: "Main Plate batten"),
                piece("left batten", -battens.upperBound...(-battens.lowerBound), battenY, Case.battenSpan, part: "Main Plate batten"),
                piece("right batten beside the plate", Case.battenEdgeX, battenY, Case.battenEdgeSpan, part: "Main Plate batten"),
                piece("left batten beside the plate", -Case.battenEdgeX.upperBound...(-Case.battenEdgeX.lowerBound), battenY,
                      Case.battenEdgeSpan, part: "Main Plate batten"),
                piece("upper rail", across, rails, Case.railSpan, part: "Parapegma rail"),
                piece("lower rail", across, -rails.upperBound...(-rails.lowerBound), Case.railSpan, part: "Parapegma rail")]
    }

    /// Everything that turns stays clear of the case's wood (step 44): each drawn part that
    /// isn't fixed, at many dates and with each option set, at least the clearance from every
    /// wall, the ledge, the battens and the rails, each part by `sweptBox`.
    /// `CaseTests/nothingThatTurnsTouchesTheWood` has only the back gears, from their numbers;
    /// this takes the pointers behind the back plate, where the walls run on, and everything on
    /// the front. The crank is left out: its axle turns in the right wall's hole
    /// (`CaseTests/crankTurnsInAHoleInTheRightWall`).
    @Test func nothingThatTurnsReachesTheWood() throws {
        let (renderer, scene) = try SharedScene.get()
        let wood = Self.wood()
        var compared = 0
        for (options, parts) in Self.partsAtEveryDate(scene) {
            let turning = Set(Connections.all(options).filter { $0.drive != .fixed }.map(\.part))
                .subtracting(["a1", "crank axle", "crank knob"])
            for part in parts where turning.contains(part.name) {
                let box = Self.sweptBox(part, scene.meshes)
                compared += 1
                for piece in wood {
                    let reach = piece.depth(in: box, clearance: Self.clearance)
                    #expect(reach <= 1e-4, "\(part.name) is within \(Self.clearance) mm of the \(piece.name), by \(reach)")
                }
            }
        }
        #expect(compared > 10_000, "the turning parts were found")
    }

    @Test func everythingStaysClearOfTheCovers() throws {
        let (renderer, scene) = try SharedScene.get()
        let catches = scene.parts(at: Epoch.moment, plates: [.backCover], options: .standard).filter { $0.name.hasPrefix("Back Cover catch") }
        #expect(catches.count == 8, "each of the four catches in two pieces: its bearing, and its button and bolt")
        let catchBoxes = catches.map { Self.box($0, scene.meshes) }
        var frontmost = -Double.infinity, backmost = Double.infinity, besideACatch = 0, besideTheSlope = 0
        for (_, parts) in Self.partsAtEveryDate(scene) {
            for part in parts where !Self.coverParts.contains(part.name) {
                let b = Self.box(part, scene.meshes)
                frontmost = max(frontmost, b.max.z)
                backmost = min(backmost, b.min.z)
                // The molding's wall slopes in under its hollow (step 40): a part on the
                // front tall enough to reach the slope stays inside where the slope ends.
                let slopeInside = Case.moldingOutside - Case.moldingHollow - Case.moldingWall
                let slopeFrom = FrontLayout.plateFront + Case.moldingSlopeFrom
                if b.min.z > FrontLayout.plateFront, b.max.z > slopeFrom - Self.clearance {
                    besideTheSlope += 1
                    let reach = max(abs(b.min.x), abs(b.max.x), abs(b.min.y), abs(b.max.y))
                    #expect(reach < slopeInside - Self.clearance, "\(part.name) reaches the molding's sloping wall")
                }
                for c in catchBoxes where b.max.z > c.min.z && b.min.z < c.max.z {
                    besideACatch += 1
                    let apart = b.max.x <= c.min.x || b.min.x >= c.max.x || b.max.y <= c.min.y || b.min.y >= c.max.y
                    #expect(apart, "\(part.name) reaches a Back Cover catch")
                }
            }
        }
        #expect(besideACatch > 0, "some part turns at the catches' depth, so the check compares something")
        #expect(besideTheSlope > 0, "some front part stands as high as the molding's slope, so the check compares something")
        #expect(frontmost <= Case.frontCoverSpan.lowerBound - Self.clearance, "the front's tallest part at \(frontmost)")
        let gap = backmost - Case.backCoverSpan.upperBound
        #expect(gap >= Self.clearance - 1e-4 && gap <= Self.heldOff, "the Back Cover \(gap) mm from the deepest back part")
        // The Back Cover Inscription's letters stand 0.05 mm proud of the cover's inside face,
        // towards the pointers (step 25c), so they are 0.05 mm nearer than the face.
        let letters = try #require(scene.parts(at: Epoch.moment, plates: [.backCover], options: .standard)
            .first { $0.name == "Back Cover Inscription" })
        let lettersGap = backmost - Self.box(letters, scene.meshes).max.z
        #expect(lettersGap >= Self.clearance - 0.05 - 1e-4, "the Back Cover Inscription \(lettersGap) mm from the deepest back part")
        // The Front Cover Inscription's letters stand 0.05 mm proud of the cover's outside face
        // (step 26b), set into it, and behind the molding's lip, so nothing in front reaches them.
        let front = try #require(scene.parts(at: Epoch.moment, plates: [.frontCover], options: .standard)
            .first { $0.name == "Front Cover Inscription" })
        let frontBox = Self.box(front, scene.meshes)
        #expect(frontBox.min.z < Case.frontCoverSpan.upperBound && frontBox.min.z > Case.frontCoverSpan.lowerBound,
                "the Front Cover Inscription's back at \(frontBox.min.z), not set into the cover")
        #expect(abs(frontBox.max.z - (Case.frontCoverSpan.upperBound + 0.05)) < 1e-3, "the letters' face at \(frontBox.max.z)")
        #expect(frontBox.max.z < Case.lipSpan.upperBound, "the letters stand past the molding's lip")
    }

    /// Each spiral pointer as drawn stands on its fixing (step 35): the cap behind the plate, the
    /// bar behind the cap, the bracket's sides past the bar, and the guiding pin forward in the
    /// slot. A piece built or placed the wrong way round front to back fails here.
    @Test func eachSpiralPointerStandsOnItsCapAndBracket() throws {
        let (renderer, scene) = try SharedScene.get()
        let parts = scene.parts(at: Epoch.moment, plates: [.back], options: .standard)
        let plateBack = BackLayout.backPlateBack
        for spiral in [BackDialLayout.metonic, BackDialLayout.saros] {
            func box(_ name: String) throws -> (min: SIMD3<Double>, max: SIMD3<Double>) {
                Self.box(try #require(parts.first { $0.name == name }, "\(name) isn't drawn"), scene.meshes)
            }
            let cap = try box(Connections.pointerHeadCap(spiral.name)), bracket = try box(Connections.pointerBracket(spiral.name))
            let pointer = try box(Connections.pointer(spiral.name)), pin = try box(Connections.pointerBracketPin(spiral.name))
            let arbor = try box(Connections.pointerArbor(spiral.name))
            #expect(arbor.max.z > plateBack && arbor.min.z > cap.min.z, "the arbor comes out of the plate into the cap")
            #expect(cap.max.z < plateBack && cap.min.z < bracket.max.z, "the cap behind the plate, through the bracket's base")
            #expect(pin.max.z < cap.max.z && pin.min.z > cap.min.z, "the pin within the cap's depth")
            #expect(pointer.max.z > plateBack, "the guiding pin in the slot")
            #expect(pointer.min.z < cap.min.z && bracket.min.z < pointer.min.z, "the bar behind the cap, the sides past the bar")
            // The bracket stands on the pointer's axis, and the bar passes over it.
            let center = spiral.center
            #expect(abs((bracket.min.x + bracket.max.x) / 2 - center.x) < 1e-3 && abs((bracket.min.y + bracket.max.y) / 2 - center.y) < 1e-3)
            #expect(pointer.min.x < center.x && pointer.max.x > center.x && pointer.min.y < center.y && pointer.max.y > center.y)
        }
    }
}
