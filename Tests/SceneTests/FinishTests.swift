import Testing
import Geometry
import Mechanism
import Scene

/// The finishes (step 62, `Finish`, `PartFinish`): each part takes the marks of how it was
/// made, from its material and name. In pictures: AppTests' `FinishTests`.
@MainActor @Suite struct FinishTests {
    /// Every part drawn at the epoch, with every plate shown, the covers too.
    static func parts() throws -> [ScenePart] {
        try SharedScene.get().shownParts(at: Epoch.moment, plates: Set(Plate.allCases), exploded: .assembled)
    }

    /// Each part takes the finish of how it was made, read from its material and name, so a new
    /// part gets one unlisted: a plate scraped, a gear only planished, an arbor turned, a pin
    /// filed, the case's grain, the stones' veins, the engraving and the golden sphere plain.
    /// A follower's hub, named for its follower, is turned, its arm sheet.
    @Test func everyPartTakesTheFinishOfHowItWasMade() throws {
        let parts = try Self.parts()
        func kinds(_ name: String) -> Set<Finish.Kind> { Set(parts.filter { $0.name == name }.map(\.item.finish.kind)) }
        for name in ["Back Plate", "Dial Plate", "Main Plate", "Front Cover", "Strap", "Egyptian calendar ring"] {
            #expect(kinds(name) == [.scrapedSheet], "\(name)")
        }
        for name in ["b1", "e3", "Metonic pointer"] { #expect(kinds(name) == [.sheet], "\(name)") }
        #expect(kinds("case") == [.wood])
        // The knob's pin is drawn as part of the knob, under its name: turned bronze.
        #expect(kinds("crank knob") == [.turnedWood, .turned])
        #expect(kinds("Venus stone") == [.lapis] && kinds("Mercury stone") == [.turquoise])
        #expect(kinds("little golden sphere") == [.plain])
        // By Evidence tints the reconstructed wood blue steel: no grain on a metal.
        let tinted = EvidenceView(colors: .evidence).items(parts)
        #expect(!tinted.contains { $0.material.metallic > 0.5 && [.wood, .turnedWood].contains($0.finish.kind) })
        #expect(kinds("Venus follower") == [.sheet, .turned])
        #expect(kinds("Mars hub") == [.turned])
        let arbors = parts.filter { $0.name.hasSuffix(" arbor") }, pins = parts.filter { ScenePart.isPin($0.name) }
        #expect(!arbors.isEmpty && arbors.allSatisfy { $0.item.finish.kind == .turned })
        #expect(!pins.isEmpty && pins.allSatisfy { $0.item.finish.kind == .filed })
        #expect(parts.filter { $0.item.material == .engraving }.allSatisfy { $0.item.finish.kind == .plain })
        // A part's marks come from its name the same way on every launch and Mac (Swift's own
        // hashValue changes with each launch): FNV-1a of "b1", worked out by hand.
        #expect(parts.first { $0.name == "b1" }?.item.finish.seed == 2_351_703_228)
        #expect(Finish.seed(for: "b1") != Finish.seed(for: "b2"))
    }

    /// Each board of the case's wood has one grain, along its longest side, on all its faces,
    /// as sawn wood does: the shader takes it from the board a point lies in (`Finish.boards`).
    /// Each wooden part is one mesh, so its boards must cover all of it and not overlap, or a face
    /// would fall back to a grain of its own, the fault the owner saw: a side wall's grain running
    /// up its face but across its front and top edges (2026-12-13).
    @Test func everyBoardHasOneGrainAlongItsLongestSide() throws {
        let wooden = try Self.parts().filter { $0.item.finish.kind == .wood }
        let meshes = ["case": CaseShape.box(), "Back Plate ledge": CaseShape.ledge(),
                      "Main Plate batten": CaseShape.battens(), "Parapegma rail": CaseShape.rails()]
        #expect(Set(wooden.map(\.name)) == Set(meshes.keys), "every wooden part drawn has its boards here")
        for part in wooden {
            let boards = part.item.finish.boards, mesh = try #require(meshes[part.name])
            #expect(!boards.isEmpty, "\(part.name) has boards")
            // Every face lies in a board (to 0.01 mm), so none falls back to the per-face grain.
            let tolerance: Float = 0.01
            for t in 0..<mesh.triangleCount {
                let corners = (0..<3).map { mesh.positions[Int(mesh.indices[3 * t + $0])] }
                let center = corners.reduce(.zero, +) / 3
                let inBoard = boards.contains { all(center .>= $0.min - tolerance) && all(center .<= $0.max + tolerance) }
                #expect(inBoard, "\(part.name): triangle \(t) at \(center) lies in no board")
                if !inBoard { break }
            }
            // Boards touch but don't overlap, so a point never lies deep in two.
            for (a, first) in boards.enumerated() {
                for second in boards[(a + 1)...] {
                    let overlap = pointwiseMin(first.max, second.max) - pointwiseMax(first.min, second.min)
                    #expect(overlap.min() <= tolerance, "\(part.name): boards overlap")
                }
                // The grain along the board's longest side.
                let size = first.max - first.min, grain = Finish.grain(of: first)
                #expect(dot(size, grain) == size.max(), "\(part.name): board \(a) grain \(grain), size \(size)")
            }
        }
        // The box's side walls run up, its top and bottom across: one grain for each whole wall,
        // its front and top edges included.
        let walls = try #require(wooden.first { $0.name == "case" }).item.finish.boards
        #expect(walls.map { Finish.grain(of: $0) } == [SIMD3(1, 0, 0), SIMD3(1, 0, 0), SIMD3(0, 1, 0), SIMD3(0, 1, 0)])
    }

    /// The Parapegma Plate lies flush beside the Dial Plate, scraped with it: one seed for both,
    /// so their strokes, color and polish don't jump at the joint (owner, 2026-12-13).
    @Test func plateFlushBesideTheDialPlateSharesItsScraping() throws {
        let parts = try Self.parts()
        func finishes(_ name: String) -> Set<UInt32> { Set(parts.filter { $0.name == name }.map(\.item.finish.seed)) }
        #expect(!finishes("Parapegma Plate").isEmpty)
        #expect(finishes("Parapegma Plate") == finishes("Dial Plate"))
        #expect(finishes("Back Plate") != finishes("Dial Plate"))
    }
}
