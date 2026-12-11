import Foundation
import Testing
@testable import Mechanism

/// Fragment D's arbor and rivets fit the parts they join (step 36): the arbor as the 2021
/// supplement describes it [F2021-SI §5.4], its end and pin inside the Strap, and the rivets in
/// the metal of both the disk and r1.
@Suite struct FragmentDTests {
    /// "This end of the arbor is smaller than the round central section": the square's corners
    /// lie inside the round section, and the arbor changes from square to round inside the gear.
    @Test func theSquaredEndIsCutFromTheRoundArbor() {
        #expect(FragmentD.squareSide * 2.squareRoot() <= FragmentD.roundDiameter)
        let gear = FrontGearLayoutTests.layerSpan(.venusGears), disk = FrontGearLayoutTests.layerSpan(.venusDisk)
        #expect(FragmentD.squareSpan.lowerBound == disk.lowerBound, "flush with the disk's back face")
        #expect(FragmentD.squareSpan.upperBound > gear.lowerBound && FragmentD.squareSpan.upperBound < gear.upperBound)
        #expect(FragmentD.neckSpan.upperBound == gear.upperBound, "purely round where it leaves the gear")
        #expect(FragmentD.roundSpan.contains(FrontGearLayout.middle(of: .dPlate)), "round in the D-plate's hole")
        #expect(FrontGearLayout.dPlateBearing > FragmentD.roundDiameter / 2)
    }

    /// After the plate comes the cross pin, then the domed tip, all inside the Strap's thickness:
    /// Venus's arbors are "recessed below the level of the Strap" [F2021-SI §6.2.8]. The Strap's
    /// hole lets the pin turn, and lies in the Strap's metal, clear of its edges, its central
    /// hole and the short pillars under its corners.
    @Test func thePinAndTheTipEndInsideTheStrap() {
        let plateFront = FrontGearLayoutTests.layerSpan(.dPlate).upperBound
        #expect(FragmentD.pinMiddle - FragmentD.pinDiameter / 2 > plateFront)
        #expect(FragmentD.pinMiddle + FragmentD.pinDiameter / 2 < FragmentD.roundSpan.upperBound, "metal beyond the cross hole")
        #expect(FragmentD.pinDiameter < FragmentD.roundDiameter / 2 && FragmentD.pinLength > FragmentD.roundDiameter)
        #expect(FragmentD.tipEnd > FrontGearLayout.strapBack && FragmentD.tipEnd < FrontGearLayout.strapBack + FrontLayout.strapThickness)

        let hole = FragmentD.strapHoleRadius
        #expect(hole > FragmentD.pinLength / 2)
        let r1 = FrontLayout.strapCoordinates(of: FrontGearLayout.center(of: "r1"))
        #expect(abs(r1.across) + hole < FrontLayout.strapWidth / 2 - 2, "metal either side of the hole")
        #expect(abs(r1.along) - hole > FrontGearLayout.strapHole + 2, "clear of the Strap's central hole")
        for pillar in FrontLayout.shortPillars {
            let p = FrontLayout.strapCoordinates(of: pillar.position)
            let apart = ((p.along - r1.along) * (p.along - r1.along) + (p.across - r1.across) * (p.across - r1.across)).squareRoot()
            #expect(apart - hole > pillar.width, "\(pillar.name) clear of the hole")
        }
    }

    /// Three rivets, evenly round the axis, through the disk and r1: between the arbor and r1's
    /// teeth, their heads standing off the faces by less than the gap to the next layer.
    @Test func theRivetsJoinTheDiskAndTheGear() {
        #expect(FragmentD.rivets.count == 3)  // [FJ2012 §3.6.2]
        let half = FragmentD.rivetDiameter / 2
        for rivet in FragmentD.rivets {
            let out = rivet.distance(to: .origin)
            #expect(out - half > FragmentD.roundDiameter / 2 && out + half < FrontGearing.r1.rootRadius)
        }
        let apart = FragmentD.rivets[0].distance(to: FragmentD.rivets[1])
        #expect(abs(apart - FragmentD.rivets[1].distance(to: FragmentD.rivets[2])) < 1e-9)
        #expect(FragmentD.rivetHead > 0 && FragmentD.rivetHead < FrontGearLayout.layerGap)
    }
}
