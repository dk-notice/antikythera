import Foundation
import Testing
@testable import Mechanism

/// The covers (step 23b): the Back Cover in the case's back, held by its catches, and the 2021
/// model's Front Cover in its moulding on the Dial Plate. That nothing drawn reaches either cover
/// is checked against the drawn scene (`CoverClearanceTests`).
@Suite struct CoverTests {
    /// The Back Cover is "about two millimeters thick" [IAM2016 §5.1], fills the case's back
    /// inside the walls, and its back face is flush with the walls' back edges.
    @Test func backCoverFillsTheCasesBack() {
        #expect(Case.coverThickness == 2)
        let r = Case.backCover, i = Case.inside
        #expect(r.minX > i.minX && r.maxX < i.maxX && r.minY > i.minY && r.maxY < i.maxY, "inside the walls")
        #expect(r.maxX - r.minX >= FrontLayout.plateWidth, "as wide as the faces [IAM2016 §5.1]")
        #expect(Case.backCoverSpan.lowerBound == Case.depth.lowerBound)
        #expect(Case.backCoverSpan.upperBound < BackLayout.backPlateBack, "behind the back plate, not flush with it")
    }

    /// Four catches, one in each corner, each bolt running past the cover's edge into a slot in
    /// the wall, its end in the slot and the slot in the wall; the buttons on the cover's back
    /// face and the bolts on its inside face [FJ2012 §1.4.1, §3.9].
    @Test func backCoverIsHeldByItsCatches() {
        let catches = Case.backCoverCatches
        #expect(catches.count == 4 && Set(catches.map { $0.side }) == [1, -1] && Set(catches.map { $0.x > 0 }) == [true, false])
        for side in [1.0, -1.0] {
            // How far the bolt's end is out past the wall's inside face, top or bottom.
            let past = side * (Case.backCoverEdge(side: side) + side * Case.boltPast - Case.wallFace(side: side))
            #expect(past > 0 && past < Case.slotDepth, "the bolt's end is in the slot (side \(side))")
        }
        #expect(Case.slotDepth < Case.wallThickness, "the slot is in the wall, not through it")
        #expect(Case.slotSpan.lowerBound > Case.depth.lowerBound && Case.slotSpan.contains(Case.backCoverBoltSpan.lowerBound)
                && Case.slotSpan.contains(Case.backCoverBoltSpan.upperBound), "the bolt runs in the slot front to back")
        #expect(Case.backCoverButtonSpan.upperBound == Case.backCoverSpan.lowerBound, "the button on the back face")
        #expect(Case.backCoverBoltSpan.lowerBound == Case.backCoverSpan.upperBound, "the bolt on the inside face")
        #expect(Case.backCoverBoltSpan.upperBound < BackLayout.backPlateBack, "the bolt clear of the back plate")
        for c in catches {
            let w = Case.boltWidth / 2 + Case.bearingCheek
            #expect(c.x - w > Case.backCover.minX && c.x + w < Case.backCover.maxX)
        }
    }

    /// The Front Cover is the 2021 model's 128.8 mm square plate over the dial, framed by a
    /// moulding [F2021-SI §2.4.2]. The moulding's opening is the plate; its outside is the Dial
    /// Plate's height, within its width; its wall stands outside the calendar ring and the Dial
    /// Plate's thumb buttons, so it touches neither, and outside every front pointer's reach.
    @Test func frontCoverIsThe2021PlateInItsMoulding() {
        #expect(Case.frontCoverSide == 128.8)
        let o = Case.mouldingOutside, inner = o - Case.mouldingWall
        #expect(o == FrontLayout.dialPlate.maxY && o < FrontLayout.dialPlate.maxX)
        #expect(inner > FrontLayout.dialRadius, "the wall outside the calendar ring's sink")
        for c in Case.catches {
            let button = (x: abs(c.x), y: Case.dialEdge - Case.buttonFromEdge)
            #expect(max(button.x, button.y) + Case.buttonRadius < inner, "inside the wall, clear of the button")
        }
        let reaches = [FrontDialLayout.datePointer, FrontDialLayout.sunPointer, FrontDialLayout.lunarDayPointer,
                       FrontDialLayout.moonPointer, FrontDialLayout.dragonHand].map(\.to)
        #expect(reaches.allSatisfy { $0 < inner }, "every pointer turns inside the wall")
        #expect(Case.mouldingWallSpan.lowerBound == FrontLayout.plateFront, "standing on the Dial Plate")
        #expect(Case.frontCoverSpan.upperBound < Case.lipSpan.upperBound && Case.frontCoverSpan.upperBound > Case.lipSpan.lowerBound,
                "the plate sits in the lip's opening")
    }
}
