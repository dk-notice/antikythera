import Foundation
import Testing
@testable import AntikytheraApp
import Mechanism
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
    static let coverParts: Set = ["case", "Front Cover", "Front Cover moulding", "Back Cover", "Back Cover catch", "Back Cover catch, bottom right", "Back Cover Inscription",
                                   "Front Cover Inscription"]
    static let optionSets: [ReconstructionOptions] = [
        .standard,
        ReconstructionOptions(dragonHand: false),
        ReconstructionOptions(calendarRing: .lunar354),
        ReconstructionOptions(moonPhase: .carmanDiCocco(sunDistanceInMoonDistances: ReconstructionOptions.aristarchusDistanceRatio)),
    ]

    /// A part's box in the world: its mesh's box turned and moved by its transform.
    static func box(_ part: ScenePart, _ renderer: FrameRenderer) -> (min: SIMD3<Double>, max: SIMD3<Double>) {
        let b = renderer.bounds(of: part.item.mesh)
        let corners = (0..<8).map { i in
            part.item.transform * SIMD4<Float>(i & 1 == 0 ? b.min.x : b.max.x, i & 2 == 0 ? b.min.y : b.max.y, i & 4 == 0 ? b.min.z : b.max.z, 1)
        }
        let low = corners.reduce(SIMD4<Float>(repeating: .infinity)) { simd_min($0, $1) }
        let high = corners.reduce(SIMD4<Float>(repeating: -.infinity)) { simd_max($0, $1) }
        return (SIMD3(Double(low.x), Double(low.y), Double(low.z)), SIMD3(Double(high.x), Double(high.y), Double(high.z)))
    }

    @Test func everythingStaysClearOfTheCovers() throws {
        let (renderer, scene) = try SharedScene.get()
        let catches = scene.parts(at: Epoch.moment, plates: [.backCover], options: .standard).filter { $0.name.hasPrefix("Back Cover catch") }
        #expect(catches.count == 4)
        let catchBoxes = catches.map { Self.box($0, renderer) }
        var frontmost = -Double.infinity, backmost = Double.infinity, besideACatch = 0, besideTheSlope = 0
        for options in Self.optionSets {
            for step in 0..<40 {
                let moment = Epoch.moment.adding(days: Fraction(step * 97))
                for part in scene.parts(at: moment, plates: Set(Plate.allCases), options: options) where !Self.coverParts.contains(part.name) {
                    let b = Self.box(part, renderer)
                    frontmost = max(frontmost, b.max.z)
                    backmost = min(backmost, b.min.z)
                    // The moulding's wall slopes in under its hollow (step 40): a part on the
                    // front tall enough to reach the slope stays inside where the slope ends.
                    let slopeInside = Case.mouldingOutside - Case.mouldingHollow - Case.mouldingWall
                    let slopeFrom = FrontLayout.plateFront + Case.mouldingSlopeFrom
                    if b.min.z > FrontLayout.plateFront, b.max.z > slopeFrom - Self.clearance {
                        besideTheSlope += 1
                        let reach = max(abs(b.min.x), abs(b.max.x), abs(b.min.y), abs(b.max.y))
                        #expect(reach < slopeInside - Self.clearance, "\(part.name) reaches the moulding's sloping wall")
                    }
                    for c in catchBoxes where b.max.z > c.min.z && b.min.z < c.max.z {
                        besideACatch += 1
                        let apart = b.max.x <= c.min.x || b.min.x >= c.max.x || b.max.y <= c.min.y || b.min.y >= c.max.y
                        #expect(apart, "\(part.name) reaches a Back Cover catch")
                    }
                }
            }
        }
        #expect(besideACatch > 0, "some part turns at the catches' depth, so the check compares something")
        #expect(besideTheSlope > 0, "some front part stands as high as the moulding's slope, so the check compares something")
        #expect(frontmost <= Case.frontCoverSpan.lowerBound - Self.clearance, "the front's tallest part at \(frontmost)")
        let gap = backmost - Case.backCoverSpan.upperBound
        #expect(gap >= Self.clearance - 1e-4 && gap <= Self.heldOff, "the Back Cover \(gap) mm from the deepest back part")
        // The Back Cover Inscription's letters stand 0.05 mm proud of the cover's inside face,
        // towards the pointers (step 25c), so they are 0.05 mm nearer than the face.
        let letters = try #require(scene.parts(at: Epoch.moment, plates: [.backCover], options: .standard)
            .first { $0.name == "Back Cover Inscription" })
        let lettersGap = backmost - Self.box(letters, renderer).max.z
        #expect(lettersGap >= Self.clearance - 0.05 - 1e-4, "the Back Cover Inscription \(lettersGap) mm from the deepest back part")
        // The Front Cover Inscription's letters stand 0.05 mm proud of the cover's outside face
        // (step 26b), set into it, and behind the moulding's lip, so nothing in front reaches them.
        let front = try #require(scene.parts(at: Epoch.moment, plates: [.frontCover], options: .standard)
            .first { $0.name == "Front Cover Inscription" })
        let frontBox = Self.box(front, renderer)
        #expect(frontBox.min.z < Case.frontCoverSpan.upperBound && frontBox.min.z > Case.frontCoverSpan.lowerBound,
                "the Front Cover Inscription's back at \(frontBox.min.z), not set into the cover")
        #expect(abs(frontBox.max.z - (Case.frontCoverSpan.upperBound + 0.05)) < 1e-3, "the letters' face at \(frontBox.max.z)")
        #expect(frontBox.max.z < Case.lipSpan.upperBound, "the letters stand past the moulding's lip")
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
                Self.box(try #require(parts.first { $0.name == name }, "\(name) isn't drawn"), renderer)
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
