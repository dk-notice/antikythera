import Foundation
import Mechanism
import simd
import Testing
@testable import AntikytheraApp
import Scene

/// The parts step 52 redrew to their readings (docs/research.md, "The CT checks"), measured on
/// the meshes as drawn, in each part's own frame, so a part drawn from some other number fails
/// here. Each tolerance is the reading's own. The spokes' widths are measured on b1's outline
/// (`GearShapeTests`), the short pillars' places on their layout (`FragmentACTReadingsTests`).
@MainActor @Suite struct CTRedrawsTests {
    /// b1's brackets on Fragment A's CT (step 51), all four: each foot out to its end and with
    /// its rivets (1.8 to 3.0 mm across) where the CT has them, the foot 4.0 to 4.4 mm tall and
    /// the lip 1.2 to 1.7 mm thick. Each is built at 12 o'clock, so out from b1's center is +y.
    @Test func b1sBracketsAreTheCTs() throws {
        let onTheCT: [(foot: Double, rivets: [Double])] = [
            (76.4, [68.6, 73.6]), (72.4, [69.2]), (81.0, [73.6, 77.2]), (78.0, [68.4, 74.4]),
        ]  // [PAK2018], step 51: at 303.5°, 66.5°, 116° and 234°
        let (renderer, scene) = try SharedScene.get()
        let drawn = scene.parts(at: Epoch.moment, plates: Set(Plate.allCases), options: .standard)
            .filter { $0.name == "b1 bracket" }.map { renderer.uploadedMesh($0.item.mesh).positions }
        #expect(drawn.count == onTheCT.count)
        let plate = Float(BackLayout.mainPlateFront)
        for bracket in drawn {
            let foot = Double(bracket.map(\.y).max()!)
            let found = try #require(onTheCT.first { abs($0.foot - foot) < 1e-3 }, "a foot ending \(foot) mm out")
            let footTop = bracket.filter { $0.y > Float(Frame.upright.upperBound) + 0.01 && $0.z > plate + 0.01 }.map(\.z).min()!
            #expect(abs(Double(footTop - plate) - 4.2) <= 0.2 + 1e-3, "the foot's height")
            let lip = bracket.filter { $0.y < Float(GearSpec.b1.tipRadius) }.map(\.z)
            #expect(abs(Self.span(lip) - 1.45) <= 0.25 + 1e-3, "the lip's thickness")
            // The rivets' heads: what stands above the foot's top beyond the upright.
            let heads = bracket.filter { $0.z > footTop + 0.01 && $0.y > Float(Frame.upright.upperBound) + 0.01 }
            #expect(Self.span(heads.map(\.z)) < 1e-4, "only the rivets' heads stand above the foot")
            for center in found.rivets {
                let rivet = heads.filter { abs(Double($0.y) - center) < 1.6 }
                try #require(!rivet.isEmpty, "the rivet \(center) mm out on the \(foot) mm foot")
                #expect(abs(Self.span(rivet.map(\.y)) - 2.4) <= 0.6 + 1e-3, "its width")
                #expect(abs(Double(rivet.map(\.y).max()! + rivet.map(\.y).min()!) / 2 - center) < 1e-3, "its place")
            }
            #expect(heads.allSatisfy { p in found.rivets.contains { abs(Double(p.y) - $0) < 1.6 } }, "no other rivet")
        }
    }

    /// The spacer under d2 on the CT: edges 16.5 and 24.9 mm (± 0.2) round its own center,
    /// 1.7 ± 0.3 thick, open 141° ± 3°, so it covers 219°.
    @Test func theSpacerUnderD2IsTheCTs() throws {
        let spacer = try #require(PublishedSizesTests.vertices(of: ["d2 spacer"])["d2 spacer"])
        let radii = PublishedSizesTests.radii(spacer)
        #expect(abs(radii.min()! - 16.5) <= 0.2 && abs(radii.max()! - 24.9) <= 0.2)  // [PAK2018], step 51
        #expect(abs(Self.span(spacer.map(\.z)) - 1.7) <= 0.3)
        // The opening: the widest gap between the directions of its vertices.
        let directions = spacer.map { (atan2(Double($0.x), Double($0.y)) * 180 / .pi + 360).truncatingRemainder(dividingBy: 360) }.sorted()
        let gaps = zip(directions, directions.dropFirst()).map { $1 - $0 } + [directions.first! + 360 - directions.last!]
        #expect(abs(gaps.max()! - 141) <= 3, "open \(gaps.max()!)°")
    }

    /// Fragment D's arbor 4.6 ± 0.3 mm round, its three rivets 11.9 mm out (11.3 to 12.2) and
    /// 1.8 to 2.2 across, on [F2021-SI Fig. S13c–e]'s slices.
    @Test func fragmentDsArborAndRivetsAreTheSlices() throws {
        let names = [Connections.arbor("r1"), Connections.venusDiskRivet]
        let drawn = try PublishedSizesTests.vertices(of: names)
        // The round section, between the gear and the dome (the square end's corners reach further).
        let round = drawn[names[0]]!.filter { Double($0.z) > FragmentD.roundSpan.lowerBound - 1e-3 && Double($0.z) < FragmentD.roundSpan.upperBound + 1e-3 }
        try #require(!round.isEmpty)
        #expect(abs(PublishedSizesTests.radii(round).max()! - 2.3) <= 0.15)  // [F2021-SI Fig. S13c–e], step 51
        let rivets = PublishedSizesTests.radii(drawn[names[1]]!)
        #expect(abs((rivets.min()! + rivets.max()!) / 2 - 11.9) <= 0.3, "the rivets' circle")
        #expect(abs((rivets.max()! - rivets.min()!) - 2.0) <= 0.2, "the rivets' width")
    }

    /// The spiral pointers' guiding pin on [ASCE2014 Fig. 5]: a stem 0.75 ± 0.1 mm wide and
    /// 2.2 ± 0.15 long, centered under the tip, reaching into the slot but not through the
    /// plate. In the pointer's frame the pin stands on the origin, the plate's back face at z = 0.
    @Test func theGuidingPinIsAsce2014s() throws {
        let name = Connections.pointer(BackDialLayout.metonic.name)
        let pointer = try #require(PublishedSizesTests.vertices(of: [name])[name])
        // What reaches past the plate's back face, into the slot, is the pin's end; the pin
        // starts at the tip's foot, `standOff` behind the plate.
        let end = pointer.filter { $0.z > 1e-3 }
        try #require(!end.isEmpty, "nothing reaches into the slot")
        #expect(abs(Self.span(end.map(\.x)) - 0.75) <= 0.1)  // [ASCE2014 Fig. 5], step 51
        #expect(abs(Double(end.map(\.x).max()! + end.map(\.x).min()!)) < 1e-4, "centered under the tip")
        let intoThePlate = Double(end.map(\.z).max()!)
        #expect(abs(intoThePlate + SpiralPointerFixing.standOff - 2.2) <= 0.15)
        #expect(intoThePlate < BackLayout.plateThickness, "in the slot, \(intoThePlate) mm deep")
    }

    static func span(_ values: [Float]) -> Double { Double(values.max()! - values.min()!) }
}
