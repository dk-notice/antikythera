import Foundation
import Testing
@testable import Mechanism

/// The case (step 23a): its size against the published estimates, each plate held where the
/// evidence says, and nothing that turns touching the wood.
@Suite struct CaseTests {
    /// The clearance kept between a turning part and the case: as between the frame's parts and the
    /// gears (`FrameTests`).
    static let clearance = 0.3

    /// The box's outside against the estimates: about 180 mm wide and 330 mm tall [IAM2016 §1.1],
    /// or 184 mm wide [FJ2012 §2.3.1]. Its inside is the plates' face, 171 mm wide [IAM2016 §1.5 (9)].
    @Test func outsideIsWithinThePublishedEstimates() {
        let o = Case.outside
        let width = o.maxX - o.minX, height = o.maxY - o.minY
        #expect(width > BackLayout.plateWidth && width <= 184)       // [FJ2012 §2.3.1]
        #expect(abs(width - 180) <= 5, "width \(width)")              // [IAM2016 §1.1]: "about 180"
        #expect(abs(height - 330) <= 10, "height \(height)")          // [IAM2016 §1.1]: "about 330"
        #expect(o.minX == -o.maxX, "centered on the line b–n–g, as the plates are")
    }

    /// The back plate sits in the walls against the ledge in front of it, the walls running on
    /// behind it to the Back Cover's back face (step 23b); the front plates' faces are flush with
    /// the walls' front edges.
    @Test func backPlateSitsInItsRebate() {
        #expect(Case.inside == BackLayout.plate)
        #expect(Case.depth.lowerBound == Case.backCoverSpan.lowerBound && Case.depth.lowerBound < BackLayout.backPlateBack)
        #expect(Case.ledgeSpan.lowerBound == BackLayout.backPlateFront)
        #expect(Case.ledgeWidth > 0 && Case.ledgeWidth < BackLayout.plateMargin)
        #expect(Case.depth.upperBound == FrontLayout.plateFront)
        let front = [FrontLayout.dialPlate, FrontLayout.upperParapegmaPlate, FrontLayout.lowerParapegmaPlate]
        #expect(front.allSatisfy { $0.minX >= Case.inside.minX && $0.maxX <= Case.inside.maxX })
        #expect(front.map(\.maxY).max() == Case.inside.maxY && front.map(\.minY).min() == Case.inside.minY)
    }

    /// The Main Plate stands inside the case on its battens alone, its ends short of the top and
    /// bottom walls (owner, 2026-12-12: no wood drawn against its lower end), and each batten runs
    /// the plate's length, on its back under each side edge, out to the side wall it is fixed to
    /// [W2006 p.324–325]. Beside each side edge the batten fills the gap to the wall through the
    /// plate's whole thickness, so wood lies against the edge as Wright found it [W2006 p.324].
    @Test func mainPlateRestsOnBattensFixedToTheSides() {
        #expect(Frame.mainPlate.maxY < Case.inside.maxY && Frame.mainPlate.minY > Case.inside.minY, "ends short of the walls")
        #expect(Case.battenY == Frame.mainPlate.minY...Frame.mainPlate.maxY, "the battens run the plate's length")
        #expect(Case.battenSpan.upperBound == BackLayout.mainPlateBack)
        #expect(Case.battenX.lowerBound < Frame.mainPlate.maxX, "under the plate")
        #expect(Case.battenX.upperBound == Case.inside.maxX, "against the wall")
        #expect(Case.battenEdgeX == Frame.mainPlate.maxX...Case.inside.maxX, "from the plate's edge to the wall")
        #expect(Case.battenEdgeSpan.lowerBound == BackLayout.mainPlateBack && Case.battenEdgeSpan.upperBound == BackLayout.mainPlateFront)
        #expect(Frame.mainPlate.minX == -Frame.mainPlate.maxX && Case.inside.minX == -Case.inside.maxX, "the left side mirrors it")
    }

    /// Each Parapegma Plate is riveted to a rail behind its dial-side edge, as Fragment 20's rivet
    /// at the middle of the lower plate's edge shows [IAM2016 §3.9]: the rail lies behind that
    /// plate and not the Dial Plate, runs from wall to wall, and the rivet passes through the plate
    /// into it.
    @Test func parapegmaPlatesAreRivetedToTheirRails() {
        let upper = FrontLayout.upperParapegmaPlate, lower = FrontLayout.lowerParapegmaPlate
        #expect(Case.railY.lowerBound >= upper.minY && Case.railY.upperBound <= upper.maxY)
        #expect(-Case.railY.upperBound >= lower.minY && -Case.railY.lowerBound <= lower.maxY)
        #expect(Case.railSpan.upperBound == FrontLayout.plateBack)
        #expect(Case.rivet.x == 0, "at the middle of the edge")
        #expect(Case.railY.contains(Case.rivet.y - Case.rivetRadius) && Case.railY.contains(Case.rivet.y + Case.rivetRadius))
        #expect(Case.rivetSpan.upperBound > FrontLayout.plateFront, "its head stands proud of the plate")
        #expect(Case.rivetSpan.lowerBound < FrontLayout.plateBack && Case.railSpan.contains(Case.rivetSpan.lowerBound))
    }

    /// Each catch's bolt, engaged, runs from the Dial Plate's back past its edge into the bearing
    /// on the Parapegma Plate beside it, and that bearing juts past the Parapegma Plate's edge, so
    /// the Dial Plate can't fall into the gearing when the bolt is drawn back [IAM2016 §3.2,
    /// §3.9]. The catches stand on the Dial Plate's corners, outside the dial's hole, and the
    /// bearings fit between the edge and the rail.
    @Test func dialPlateIsHeldByItsCatches() {
        #expect(Case.catches.count == 4)
        let edge = Case.dialEdge
        #expect(edge == FrontLayout.upperParapegmaPlate.minY && -edge == FrontLayout.lowerParapegmaPlate.maxY)
        let bearing = (edge - Case.bearingPast)...(edge + Case.bearingOnPlate)
        let boltEnd = edge + Case.boltPast
        #expect(boltEnd > edge && bearing.contains(boltEnd), "the bolt's end is in the bearing")
        #expect(bearing.lowerBound < edge, "the bearing juts past the Parapegma Plate's edge")
        #expect(bearing.upperBound <= Case.railY.lowerBound, "between the edge and the rail")
        for c in Case.catches {
            let w = Case.boltWidth / 2 + Case.bearingCheek
            #expect(c.x - w > FrontLayout.dialPlate.minX && c.x + w < FrontLayout.dialPlate.maxX)
            for y in [edge - Case.boltFromEdge, edge - Case.buttonFromEdge - Case.buttonRadius] {
                let inner = PlanePoint(x: abs(c.x) - Case.boltWidth / 2, y: y)
                #expect(inner.distance(to: .origin) > FrontLayout.dialPlateHole + 1, "clear of the dial's hole")
            }
        }
        #expect(Case.boltFromEdge > Case.dialBearing.upperBound && Case.dialBearing.lowerBound > Case.boltPast)
    }

    /// The crank's axle turns in a hole in the right wall: the hole is on a1's axis, wider than
    /// the axle, the axle runs right through the wall, and the knob turns outside it.
    @Test func crankTurnsInAHoleInTheRightWall() {
        let wall = Case.inside.maxX...Case.outside.maxX
        #expect(Crank.axleSpan.lowerBound < wall.lowerBound && Crank.axleSpan.upperBound > wall.upperBound)
        #expect(Case.crankHoleRadius > Crank.axleRadius)
        #expect(Case.crankHole.y == 0 && Case.crankHole.z == Crank.a1Center.front)
        #expect(Case.depth.contains(Case.crankHole.z - Case.crankHoleRadius) && Case.depth.contains(Case.crankHole.z + Case.crankHoleRadius))
        #expect(Crank.knobInnerFace >= wall.upperBound + Self.clearance, "the knob clears the wall")
        #expect(Crank.axleSpan.upperBound > Crank.knobInnerFace + Crank.knobPinFromFace + Crank.knobPinRadius, "the pin passes through the axle")
        #expect(Crank.axleSpan.upperBound < Crank.knobInnerFace + Crank.knobNeckLength, "the axle ends inside the neck")
        // The knob, 40 mm across, stays within the box's depth, so it stands nowhere past its faces.
        #expect(Case.depth.contains(Case.crankHole.z - Crank.knobRadius) && Case.depth.contains(Case.crankHole.z + Crank.knobRadius),
                "the knob within the box's depth \(Case.depth), its axis at \(Case.crankHole.z)")
        #expect(Crank.a1Center.out + Crank.a1.thickness / 2 <= wall.lowerBound - Self.clearance, "a1 clears the wall")
    }

    /// Every gear behind b1, the table's k1 and k2 swept round e, stays clear of the walls, the
    /// back plate's ledge and the Main Plate's battens, wherever their depths meet.
    @Test func nothingThatTurnsTouchesTheWood() {
        var circles: [(name: String, center: PlanePoint, radius: Double, span: ClosedRange<Double>)] = []
        for (label, _) in BackLayout.layers {
            guard let spec = GearSpec.back(label) else { continue }
            let middle = BackLayout.middle(of: label)
            circles.append((label, BackLayout.center(of: label), spec.tipRadius,
                            (middle - spec.thickness / 2)...(middle + spec.thickness / 2)))
        }
        let e = BackLayout.axis("e").position
        for label in LunarTable.tableGears {
            let spec = GearSpec.back(label)!, middle = BackLayout.middle(of: label)
            let out = LunarTable.center(of: label, at: Epoch.moment).distance(to: e)
            circles.append(("\(label) swept round e", e, out + spec.tipRadius, (middle - spec.thickness / 2)...(middle + spec.thickness / 2)))
        }
        #expect(circles.count > 30)
        let i = Case.inside, c = Self.clearance
        for g in circles {
            let box = (g.center.x - g.radius)...(g.center.x + g.radius)
            let boxY = (g.center.y - g.radius)...(g.center.y + g.radius)
            #expect(box.lowerBound >= i.minX + c && box.upperBound <= i.maxX - c && boxY.lowerBound >= i.minY + c
                    && boxY.upperBound <= i.maxY - c, "\(g.name) reaches a wall")
            if g.span.overlaps(Case.ledgeSpan) {
                let w = Case.ledgeWidth + c
                #expect(box.lowerBound >= i.minX + w && box.upperBound <= i.maxX - w && boxY.lowerBound >= i.minY + w
                        && boxY.upperBound <= i.maxY - w, "\(g.name) reaches the ledge")
            }
            if g.span.overlaps(Case.battenSpan) {
                #expect(box.upperBound <= Case.battenX.lowerBound - c && box.lowerBound >= -Case.battenX.lowerBound + c,
                        "\(g.name) reaches a batten")
            }
        }
    }

    /// Everything on b1's front turns inside the Circular Plate's and b1's circles, and b1's
    /// brackets stand just outside b1: the rails behind the Parapegma Plates lie beyond all of
    /// them.
    @Test func railsLieBeyondEverythingOnB1() {
        let reach = max(GearSpec.b1.tipRadius, FrontLayout.circularPlateRadius, Frame.brackets.map(\.footOuter).max()!)
        #expect(Case.railY.lowerBound - Case.bearingPast >= reach + Self.clearance)
    }
}
