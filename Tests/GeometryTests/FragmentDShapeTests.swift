import Foundation
import simd
import Mechanism
import Testing
@testable import Geometry

/// Fragment D's parts as solids (step 36): each faces outwards and holds what its numbers say,
/// and the disk and r1 have the square hole. That each is closed is
/// `CutawayTests/everyDrawnMeshIsClosed`'s to check, as for every drawn mesh.
@Suite struct FragmentDShapeTests {
    static func length(_ span: ClosedRange<Double>) -> Double { span.upperBound - span.lowerBound }

    /// The arbor: its square, neck and round sections and the dome over the end, each a little
    /// under a true circle's volume, since a circle is drawn with flat sides.
    @Test func theArborIsSquareThenRoundThenDomed() {
        let side = FragmentD.squareSide, a = FragmentD.roundDiameter / 2, h = FragmentD.domeHeight
        let round = Double.pi * (side * side / 4 * Self.length(FragmentD.neckSpan) + a * a * Self.length(FragmentD.roundSpan))
            + Double.pi * h * (3 * a * a + h * h) / 6
        let whole = side * side * Self.length(FragmentD.squareSpan) + round
        let volume = MeshChecks.volume(FragmentDShape.arbor())
        #expect(volume < whole && volume > whole - 0.02 * round, "the arbor holds \(volume) mm³ of \(whole)")
        let top = FragmentDShape.arbor().positions.map { Double($0.z) }.max()!
        #expect(abs(top - FragmentD.tipEnd) < 1e-4)
    }

    @Test func thePinAndRivetsFaceOutwards() {
        let pin = MeshChecks.volume(FragmentDShape.pin())
        let pinRound = Double.pi * FragmentD.pinDiameter * FragmentD.pinDiameter / 4 * FragmentD.pinLength
        #expect(pin < pinRound && pin > 0.95 * pinRound)
        let rivets = MeshChecks.volume(FragmentDShape.rivets())
        let rivetsRound = 3 * Double.pi * FragmentD.rivetDiameter * FragmentD.rivetDiameter / 4 * Self.length(FragmentD.rivetSpan)
        #expect(rivets < rivetsRound && rivets > 0.95 * rivetsRound)
    }

    /// The disk and the gear "have square holes at their centre" [F2021-SI §5.4]: each face is a
    /// solid one's less the square.
    @Test func theDiskAndTheGearHaveTheSquareHole() {
        let square = FragmentD.squareSide * FragmentD.squareSide
        let r1 = FrontGearing.gear("r1").spec
        #expect(abs(GearShape.outline(for: r1, spokes: nil).area - FragmentDShape.gearOutline(r1).area - square) < 1e-9)
        let radius = FrontGearLayout.diskRadius(.venus), thickness = FrontGearLayout.Layer.venusDisk.thickness
        let disk = MeshChecks.volume(FragmentDShape.disk(radius: radius, thickness: thickness))
        let solid = Double.pi * radius * radius * thickness
        #expect(disk < solid - square * thickness && disk > 0.999 * solid - square * thickness)
    }

    /// "ME" on the D-plate's face against the Strap [F2021-SI §5.5.1], "45" in English: the
    /// letters lie on the plate's metal, clear of its edges and of the two arbors that turn in it.
    @Test func theLettersLieOnTheDPlateClearOfItsArbors() {
        #expect(FragmentD.letters().text == "ΜΕ" && FragmentD.letters(.english).text == "45")
        let span = FrontGearLayout.dPlateSpan, half = FrontLayout.strapWidth / 2
        for language in LetteringLanguage.allCases {
            let ink = LetteringShape.outlines(of: FragmentD.letters(language)).flatMap(\.outer)
            #expect(!ink.isEmpty)
            for arbor in ["Venus 26", "r1"] {
                let axis = FrontLayout.strapCoordinates(of: FrontGearLayout.center(of: arbor))
                let nearest = ink.map { simd_length($0 - SIMD2(axis.across, axis.along)) }.min()!
                #expect(nearest > FrontGearLayout.dPlateBearing + 1, "\(language): \(nearest) mm from \(arbor)'s axis")
            }
            #expect(ink.allSatisfy { abs($0.x) < half - 1 && $0.y > span.lowerBound + 1 && $0.y < span.upperBound - 1 })
        }
    }
}
