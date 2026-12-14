import Testing
import simd
@testable import AntikytheraApp
import Geometry
import Mechanism
import Scene
@testable import Renderer

/// The finishes (step 62, `Finish`, `Finishes.h`, `PartFinish`): each part drawn with the marks
/// of how it was made, laid out in its own frame, seeded from its name. Drawn without occlusion
/// and shadows, so only the finishes differ.
@MainActor @Suite struct FinishTests {
    static let size = (width: 640, height: 400)

    /// Every part drawn at the epoch, with every plate shown, the covers too.
    static func parts() throws -> [ScenePart] {
        try SharedScene.get().scene.shownParts(at: Epoch.moment, plates: Set(Plate.allCases), exploded: .assembled)
    }

    static func picture(_ view: OrbitCamera.View, finishes: Bool, moved offset: SIMD3<Float> = .zero) throws -> OffscreenImage {
        let (renderer, scene) = try SharedScene.get()
        var drawn = scene.scene(at: Epoch.moment, camera: OrbitCamera(view).camera)
        drawn.occlusion = false
        drawn.shadows = false
        drawn.finishes = finishes
        drawn.camera.position += offset
        drawn.camera.target += offset
        for i in drawn.items.indices { drawn.items[i].matrix.columns.3 += SIMD4(offset, 0) }
        return try renderer.renderOffscreen(drawn, width: size.width, height: size.height)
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
                    let overlap = simd_min(first.max, second.max) - simd_max(first.min, second.min)
                    #expect(overlap.min() <= tolerance, "\(part.name): boards overlap")
                }
                // The grain along the board's longest side.
                let size = first.max - first.min, grain = Finish.grain(of: first)
                #expect(simd_dot(size, grain) == size.max(), "\(part.name): board \(a) grain \(grain), size \(size)")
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

    /// The marks are laid out in each part's own frame, so they turn and move with it: the whole
    /// scene moved, camera and all, draws the same picture, finishes and all. Laid out in the
    /// world instead, each part would slide under its marks as it turned.
    @Test func finishesMoveWithTheirParts() throws {
        func changed(finishes: Bool) throws -> (count: Int, of: Int) {
            let here = try Self.picture(.back, finishes: finishes)
            let moved = try Self.picture(.back, finishes: finishes, moved: [37, -21, 5])
            let changes = AmbientOcclusionTests.changes(from: here, to: moved)
            return (changes.filter { abs($0) > 2 }.count, changes.count)
        }
        // Moving the scene shifts its edges by a fraction of a pixel, finished or not: 220 of
        // 151,000 pixels with finishes, 189 without (measured, step 62). Marks laid out in the world
        // changed tens of thousands.
        let finished = try changed(finishes: true), plain = try changed(finishes: false)
        #expect(finished.count <= plain.count + finished.of / 1000, "\(finished.count) changed, \(plain.count) plain")
    }

    /// Faint, as agreed (owner, 2026-12-13: clear close up, barely there in a whole view): on
    /// both faces the finishes change many pixels a little and few by much. Off, the switch
    /// overrides every part's own finish: the same picture as every part given none.
    @Test func finishesAreFaintInAWholeView() throws {
        for view in [OrbitCamera.View.front, .back] {
            let plain = try Self.picture(view, finishes: false)
            let finished = try Self.picture(view, finishes: true)
            let changes = AmbientOcclusionTests.changes(from: plain, to: finished).map(abs)
            let changed = changes.filter { $0 > 2 }.count, strong = changes.filter { $0 > 20 }.count
            #expect(Double(changed) / Double(changes.count) > 0.2, "\(view): \(changed) of \(changes.count) changed")
            // Measured at 640 × 400 (step 62): 43% (front) and 58% (back) changed by over 2
            // levels, 0.5% and 1.7% by over 20; the limits are about half and twice that. Hammer
            // dents four times as deep changed 5.6% of the back by over 20.
            #expect(Double(strong) / Double(changes.count) < 0.035, "\(view): \(strong) of \(changes.count) changed by over 20")
        }
        let (renderer, scene) = try SharedScene.get()
        var drawn = scene.scene(at: Epoch.moment, camera: OrbitCamera(.back).camera)
        drawn.occlusion = false
        drawn.shadows = false
        for i in drawn.items.indices { drawn.items[i].finish = .plain }
        let allPlain = try renderer.renderOffscreen(drawn, width: Self.size.width, height: Self.size.height)
        #expect(allPlain.bgraBytes == (try Self.picture(.back, finishes: false)).bgraBytes)
    }
}
