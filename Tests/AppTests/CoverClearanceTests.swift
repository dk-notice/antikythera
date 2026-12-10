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
        let renderer = try FrameRenderer()
        let scene = try MechanismScene(renderer: renderer)
        let catches = scene.parts(at: Epoch.moment, plates: [.backCover], options: .standard).filter { $0.name.hasPrefix("Back Cover catch") }
        #expect(catches.count == 4)
        let catchBoxes = catches.map { Self.box($0, renderer) }
        var frontmost = -Double.infinity, backmost = Double.infinity, besideACatch = 0
        for options in Self.optionSets {
            for step in 0..<40 {
                let moment = Epoch.moment.adding(days: Fraction(step * 97))
                for part in scene.parts(at: moment, plates: Set(Plate.allCases), options: options) where !Self.coverParts.contains(part.name) {
                    let b = Self.box(part, renderer)
                    frontmost = max(frontmost, b.max.z)
                    backmost = min(backmost, b.min.z)
                    for c in catchBoxes where b.max.z > c.min.z && b.min.z < c.max.z {
                        besideACatch += 1
                        let apart = b.max.x <= c.min.x || b.min.x >= c.max.x || b.max.y <= c.min.y || b.min.y >= c.max.y
                        #expect(apart, "\(part.name) reaches a Back Cover catch")
                    }
                }
            }
        }
        #expect(besideACatch > 0, "some part turns at the catches' depth, so the check compares something")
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
}
