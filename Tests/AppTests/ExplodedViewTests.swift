import Foundation
import Testing
@testable import AntikytheraApp
import Mechanism
@testable import Scene
import Renderer
import simd

/// The exploded view (step 19a): assembled at 0; fully apart, every layer clear of the next by
/// the gap, no part passing another, and every shaft and tube still reaching the parts it
/// reached; halfway, halfway; one train explodes on its own layers.
@MainActor @Suite struct ExplodedViewTests {
    static let optionSets: [ReconstructionOptions] = [
        .standard,
        ReconstructionOptions(calendarRing: .lunar354),
        ReconstructionOptions(moonPhase: .carmanDiCocco(sunDistanceInMoonDistances: ReconstructionOptions.aristarchusDistanceRatio)),
        ReconstructionOptions(moonPhase: .carmanDiCocco(sunDistanceInMoonDistances: ReconstructionOptions.aristarchusDistanceRatio),
                              moonCylinder: .arborBehind),  // with the bridge on the cheeks (step 43)
        ReconstructionOptions(moonCylinder: .arborBehind),
    ]
    static let later = CalendarDate(year: -100, month: 3, day: 1)!.moment

    /// Each part's shape, span and box seen along the axis, before and after exploding the same parts.
    static func shapes(_ scene: MechanismScene, at moment: Moment, options: ReconstructionOptions,
                       train: Trains.Output?, amount: Double) -> [(name: String, before: ExplodedView.Solid, after: ExplodedView.Solid, stretch: Float)] {
        // With the tint, so the inscriptions' restored letters come apart too (step 27e).
        let parts = scene.shownParts(at: moment, plates: Set(Plate.allCases), options: options, evidence: EvidenceView(colors: .evidence),
                                     train: train, exploded: .assembled)
        let exploded = ExplodedView(amount: amount).parts(parts, bounds: scene.meshes.bounds)
        return zip(parts, exploded).map {
            ($0.name, ExplodedView.solid(of: $0.item, named: $0.name, bounds: scene.meshes.bounds(of: $0.item.mesh)),
             ExplodedView.solid(of: $1.item, named: $1.name, bounds: scene.meshes.bounds(of: $1.item.mesh)),
             $1.item.matrix.columns.2.z / $0.item.matrix.columns.2.z)
        }
    }

    static func span(_ shape: ExplodedView.Shape) -> ClosedRange<Double>? {
        switch shape {
        case .layer(let span), .joining(let span): span
        case .crosswise: nil
        }
    }

    static func isLayer(_ solid: ExplodedView.Solid) -> Bool {
        if case .layer = solid.shape { true } else { false }
    }

    /// The whole machine fully apart, every plate and cover shown: each part as assembled and as
    /// moved, by name (the first of a name).
    static func apart(_ scene: MechanismScene, options: ReconstructionOptions = .standard,
                      amount: Double = 1) -> (assembled: [ScenePart], apart: [ScenePart]) {
        let assembled = scene.shownParts(at: later, plates: Set(Plate.allCases), options: options, exploded: .assembled)
        return (assembled, ExplodedView(amount: amount).parts(assembled, bounds: scene.meshes.bounds))
    }

    /// Every part drawn at 0 is exactly where it is assembled.
    @Test func assembledLeavesEveryPartWhereItIs() throws {
        let scene = try SharedScene.get().scene
        let parts = scene.parts(at: Self.later, plates: Set(Plate.allCases), options: .standard, train: nil)
        let shown = scene.shownParts(at: Self.later, plates: Set(Plate.allCases), train: nil, exploded: .assembled)
        #expect(parts.map(\.item.matrix) == shown.map(\.item.matrix))
    }

    /// Fully apart, with the whole machine and with each train: the layers (spans of layer parts
    /// that overlap) are each at least the gap from the next; no two parts change their order
    /// front to back; b1 stays where it is; a joining part still overlaps in depth every part it
    /// overlapped assembled, so a gear stays on its shaft.
    @Test func fullyApartEveryLayerIsClearAndEveryShaftStillReaches() throws {
        let (renderer, scene) = try SharedScene.get()
        for options in Self.optionSets {
            for moment in [Epoch.moment, Self.later] {
                for train in [nil] + Trains.Output.allCases.filter({ $0.isFitted(options) }) {
                    let label = "\(train?.rawValue ?? "all"), \(options.moonPhase), \(options.calendarRing)"
                    let shapes = Self.shapes(scene, at: moment, options: options, train: train, amount: 1)

                    let after = ExplodedView.Depths(layers: shapes.map(\.after).filter(Self.isLayer), amount: 0)
                    let before = ExplodedView.Depths(layers: shapes.map(\.before).filter(Self.isLayer), amount: 0)
                    #expect(after.layers.count == before.layers.count, "\(label): layers merged or split")
                    for (a, b) in zip(after.layers, after.layers.dropFirst()) {
                        #expect(b.span.lowerBound - a.span.upperBound >= ExplodedView.gap - 1e-3, "\(label): layers \(a.span), \(b.span)")
                    }

                    let spans = shapes.compactMap { s in Self.span(s.before.shape).map { (s.name, $0, Self.span(s.after.shape)!, s.before) } }
                    for (i, p) in spans.enumerated() {
                        for q in spans[(i + 1)...] {
                            if p.1.upperBound <= q.1.lowerBound { #expect(p.2.upperBound <= q.2.lowerBound + 1e-3, "\(label): \(p.0) passed \(q.0)") }
                            if q.1.upperBound <= p.1.lowerBound { #expect(q.2.upperBound <= p.2.lowerBound + 1e-3, "\(label): \(q.0) passed \(p.0)") }
                        }
                    }
                    for joining in shapes {
                        guard case .joining(let was) = joining.before.shape, case .joining(let now) = joining.after.shape else { continue }
                        #expect(joining.stretch > 0, "\(label): \(joining.name) is turned round or flattened, stretched by \(joining.stretch)")
                        // Ends that touch count, within a rounding error: a post ends on its gear's face.
                        func reaches(_ a: ClosedRange<Double>, _ b: ClosedRange<Double>) -> Bool {
                            a.lowerBound <= b.upperBound + 1e-3 && b.lowerBound <= a.upperBound + 1e-3
                        }
                        // Only what it crosses seen along the axis: a gear turning beside an
                        // arbor's end, at the same depth, isn't on it (step 44).
                        for other in spans where other.0 != joining.name && reaches(was, other.1) && joining.before.crosses(other.3) {
                            #expect(reaches(now, other.2), "\(label): \(joining.name) no longer reaches \(other.0)")
                        }
                    }
                    for s in shapes where s.name == "b1" {
                        #expect(s.before == s.after, "\(label): b1 moved")
                    }
                }
            }
        }
    }

    /// Apart, no part jumps as the date runs: each keeps the same move and stretch along the axis
    /// at every moment, for the whole machine and two trains with each set of options; and the
    /// parts drawn are the epoch's one for one, so the layout kept from the epoch fits them
    /// rather than being worked out afresh each frame. Until the fix (2026-12-12) the layout was
    /// worked out every frame from boxes that grow and shrink as the parts turn, so b1's
    /// brackets, a long pillar, the fixed gear's rivets and the lunar table block's peg popped
    /// 1.5 to 3 mm back and forth.
    @Test func noPartJumpsAsTheDateRuns() throws {
        let (renderer, scene) = try SharedScene.get()
        func span(_ part: ScenePart) -> ClosedRange<Double> {
            switch ExplodedView.shape(of: part.item, named: part.name, bounds: scene.meshes.bounds(of: part.item.mesh)) {
            case .layer(let r), .joining(let r): r
            case .crosswise(let z): z...z
            }
        }
        for options in Self.optionSets {
            for train in [nil, Trains.Output.moon, .saros] {
                let label = "\(train?.rawValue ?? "all"), \(options.moonPhase), \(options.calendarRing), \(options.moonCylinder)"
                func shown(_ moment: Moment, _ exploded: ExplodedView) -> [ScenePart] {
                    scene.shownParts(at: moment, plates: Set(Plate.allCases), options: options, train: train, exploded: exploded)
                }
                let atEpoch = shown(Epoch.moment, .assembled).map(\.name)
                var first: [(low: Double, high: Double)] = []
                // 0.37 days apart: no gear comes back to the same angle in step.
                for step in 0..<(options == .standard && train == nil ? 200 : 40) {
                    let moment = Self.later.adding(days: Fraction(Int128(step) * 37, 100))
                    let assembled = shown(moment, .assembled)
                    try #require(assembled.map(\.name) == atEpoch, "\(label): not the epoch's parts at step \(step)")
                    let moves = zip(assembled, shown(moment, ExplodedView(amount: 1))).map { a, b in
                        let (was, now) = (span(a), span(b))
                        return (low: now.lowerBound - was.lowerBound, high: now.upperBound - was.upperBound)
                    }
                    if first.isEmpty { first = moves; continue }
                    for (i, (m, f)) in zip(moves, first).enumerated() where abs(m.low - f.low) > 1e-3 || abs(m.high - f.high) > 1e-3 {
                        Issue.record("\(label): \(assembled[i].name) moves \(m.low)…\(m.high) mm at step \(step), \(f.low)…\(f.high) mm at the first")
                    }
                }
            }
        }
    }

    /// Halfway, every part's depth lies between its assembled and fully apart depths, halfway.
    @Test func halfwayIsHalfway() throws {
        let (renderer, scene) = try SharedScene.get()
        let parts = scene.parts(at: Self.later, plates: Set(Plate.allCases), options: .standard, train: nil)
        let half = ExplodedView(amount: 0.5).parts(parts, bounds: scene.meshes.bounds)
        let full = ExplodedView(amount: 1).parts(parts, bounds: scene.meshes.bounds)
        for (p, (h, f)) in zip(parts, zip(half, full)) {
            let (z0, zh, z1) = (p.item.matrix.columns.3.z, h.item.matrix.columns.3.z, f.item.matrix.columns.3.z)
            #expect(abs(zh - (z0 + z1) / 2) < 1e-3, "\(p.name)")
        }
    }

    /// One train explodes on its own layers, not the whole machine's: fully apart, it is shorter
    /// front to back than the same parts placed as the whole machine explodes them.
    @Test func aTrainExplodesOnItsOwnLayers() throws {
        let (renderer, scene) = try SharedScene.get()
        let apart = ExplodedView(amount: 1)
        let whole = scene.shownParts(at: Self.later, plates: Set(Plate.allCases), train: nil, exploded: apart)
        let saros = scene.shownParts(at: Self.later, plates: Set(Plate.allCases), train: .saros, exploded: apart)
        let names = Set(saros.map(\.name))
        func depth(_ parts: [ScenePart]) -> Double {
            let spans = parts.compactMap { Self.span(ExplodedView.shape(of: $0.item, named: $0.name, bounds: scene.meshes.bounds(of: $0.item.mesh))) }
            return spans.map(\.upperBound).max()! - spans.map(\.lowerBound).min()!
        }
        #expect(depth(saros) < depth(whole.filter { names.contains($0.name) }))
    }

    /// Every part turning about an axis across b1's (the crank, the phase device) names the
    /// part it moves with, and that part is a layer part drawn with it; with the Moon's train
    /// shown, the crank keeps its depth beside b1 and the phase sphere its height on the cylinder.
    @Test func everyCrosswisePartHasAnAnchor() throws {
        let (renderer, scene) = try SharedScene.get()
        for options in Self.optionSets {
            let parts = scene.parts(at: Self.later, plates: Set(Plate.allCases), options: options, train: nil)
            let shapes = Dictionary(parts.map { ($0.name, ExplodedView.shape(of: $0.item, named: $0.name, bounds: scene.meshes.bounds(of: $0.item.mesh))) },
                                    uniquingKeysWith: { first, _ in first })
            for part in parts {
                guard case .crosswise = ExplodedView.shape(of: part.item, named: part.name, bounds: scene.meshes.bounds(of: part.item.mesh)) else { continue }
                let anchor = ExplodedView.anchors[part.name]
                #expect(anchor != nil, "\(part.name) has no anchor")
                if let anchor, case .layer = shapes[anchor] {} else { #expect(Bool(false), "\(part.name)'s anchor \(anchor ?? "") isn't a layer part") }
            }
        }
        let moon = scene.shownParts(at: Self.later, plates: Set(Plate.allCases), train: .moon, exploded: .assembled)
        let apart = ExplodedView(amount: 1).parts(moon, bounds: scene.meshes.bounds)
        func lift(_ name: String, from anchor: String, in parts: [ScenePart]) -> Float {
            parts.first { $0.name == name }!.item.matrix.columns.3.z - parts.first { $0.name == anchor }!.item.matrix.columns.3.z
        }
        for (name, anchor) in [("a1", "b1"), ("crank knob", "b1"), ("Moon phase sphere", "Moon phase cylinder"), ("q1", "Moon phase cylinder"),
                               ("Moon pointer", "Moon phase cylinder")] {
            #expect(abs(lift(name, from: anchor, in: apart) - lift(name, from: anchor, in: moon)) < 1e-3, "\(name)")
        }
    }

    /// `anchors` names parts by their strings: a renamed part would drop out of it, and the
    /// exploded view change, with nothing failing (batch-end review, step 54).
    @Test func everyAnchorNamesADrawnPart() throws {
        let drawn = try ConnectionAuditTests.drawn().reduce(into: Set<String>()) { $0.formUnion($1.names) }
        for (part, anchor) in ExplodedView.anchors {
            #expect(drawn.contains(part), "\(part) is not drawn")
            #expect(drawn.contains(anchor), "\(part)'s anchor \(anchor) is not drawn")
        }
    }

    /// A spiral pointer's bracket stands past the bar towards the Back Cover (step 35). As a
    /// joining part it would stretch into the space that opens before the cover, and its holes
    /// would leave the bar: it moves whole with its pointer instead.
    @Test func spiralPointerBracketsMoveWholeWithTheirPointers() throws {
        let (renderer, scene) = try SharedScene.get()
        let assembled = scene.shownParts(at: Self.later, plates: Set(Plate.allCases), exploded: .assembled)
        let apart = ExplodedView(amount: 1).parts(assembled, bounds: scene.meshes.bounds)
        func z(_ name: String, in parts: [ScenePart]) -> Float { parts.first { $0.name == name }!.item.matrix.columns.3.z }
        for spiral in [BackDialLayout.metonic, BackDialLayout.saros] {
            let bracket = Connections.pointerBracket(spiral.name), pointer = Connections.pointer(spiral.name)
            let moved = apart.first { $0.name == bracket }!.item.matrix
            #expect(abs(moved.columns.2.z - 1) < 1e-6, "the \(spiral.name) bracket is stretched")
            #expect(abs((z(bracket, in: apart) - z(pointer, in: apart)) - (z(bracket, in: assembled) - z(pointer, in: assembled))) < 1e-3)
        }
    }

    /// The case's walls stay where they are when the parts come apart, a sleeve round b1 and the
    /// crank (steps 23a, 44), and the plates slide out of it front and back, each with the wood
    /// and the fixings that hold it: the battens with the Main Plate, the ledge with the back
    /// plate, the rails, rivets and bearings with the Parapegma Plates, the catches with the
    /// Dial Plate and the Back Cover, the molding with the Front Cover.
    @Test func wallsStayAndEveryPlateTakesWhatHoldsIt() throws {
        let (renderer, scene) = try SharedScene.get()
        let (assembled, apart) = Self.apart(scene)
        func z(_ name: String, _ parts: [ScenePart]) -> Float { parts.first { $0.name == name }!.item.matrix.columns.3.z }
        for name in ["case", "a1", "crank axle"] {
            #expect(z(name, apart) == z(name, assembled), "\(name) stays")
        }
        #expect(z("Parapegma Plate", apart) > z("Parapegma Plate", assembled) + 1, "the front plates come out of the box")
        #expect(z("Back Plate", apart) < z("Back Plate", assembled) - 1, "the back plate comes out of the box")
        #expect(z("Main Plate", apart) < z("Main Plate", assembled) - 1, "the Main Plate goes back")
        // The covers come off first, beyond the plates (step 23b).
        #expect(z("Front Cover", apart) - z("Front Cover", assembled) > z("Parapegma Plate", apart) - z("Parapegma Plate", assembled))
        #expect(z("Back Cover", apart) - z("Back Cover", assembled) < z("Back Plate", apart) - z("Back Plate", assembled))
        for (name, plate) in [("Main Plate batten", "Main Plate"), ("Back Plate ledge", "Back Plate"), ("Parapegma rail", "Parapegma Plate"),
                              ("Dial Plate catch", "Dial Plate"), ("Dial Plate catch, lower left", "Dial Plate"),
                              ("Parapegma catch bearing", "Parapegma Plate"), ("Parapegma catch bearing, upper right", "Parapegma Plate"),
                              ("Parapegma rivet", "Parapegma Plate"), ("Parapegma rivet, lower plate", "Parapegma Plate"),
                              ("Back Cover catch", "Back Cover"), ("Back Cover catch, bottom right", "Back Cover"), ("Front Cover molding", "Front Cover")] {
            #expect(abs((z(name, apart) - z(plate, apart)) - (z(name, assembled) - z(plate, assembled))) < 1e-3, "\(name)")
        }
    }

    /// Coming apart, nothing goes through the wood (step 44; until then the Main Plate went back
    /// through its battens into the ledge, and the Back Cover's bolts through the walls behind
    /// their slots). At each amount, no part stands inside a wall, the ledge, a batten or a rail
    /// that it didn't stand in assembled (the crank's axle stays in its hole), and the Back
    /// Cover's bolts, drawn back, are out of the walls. A part on an axis along b1's by its box
    /// cut to the circle it sweeps: by its box alone a big turned gear's corners stand in the
    /// wood assembled, and it would never be compared.
    @Test func nothingPassesThroughTheWoodComingApart() throws {
        let (renderer, scene) = try SharedScene.get()
        let wood: Set = ["case", "Back Plate ledge", "Main Plate batten", "Parapegma rail"]
        for amount in [ExplodedView.boltsBackBy, 0.3, 1] {
            let (assembled, apart) = Self.apart(scene, amount: amount)
            func moved(_ name: String) -> Double {
                Double(apart.first { $0.name == name }!.item.matrix.columns.3.z - assembled.first { $0.name == name }!.item.matrix.columns.3.z)
            }
            let before = CoverClearanceTests.wood(), after = CoverClearanceTests.wood(moved: moved)
            var compared = 0
            for (was, now) in zip(assembled, apart) where !wood.contains(was.name) {
                let a = CoverClearanceTests.sweptBox(was, scene.meshes), b = CoverClearanceTests.sweptBox(now, scene.meshes)
                for (old, new) in zip(before, after) {
                    let wasIn = old.depth(in: a), isIn = new.depth(in: b)
                    compared += 1
                    if now.drawnBack != nil {
                        #expect(isIn < 0.01, "\(now.name)'s bolt is \(isIn) mm into the \(new.name) at \(amount)")
                    } else if wasIn < 0.01 {
                        #expect(isIn < 0.01, "\(now.name) is \(isIn) mm into the \(new.name) at \(amount)")
                    }
                }
            }
            #expect(compared > 1000)
        }
    }

    /// Fragment A's gears lie packed face to face and staggered, each sharing some depth with
    /// its neighbors (step 33). Apart, the back gearing stands in as many layers as the 2008
    /// diagram has rows [F2008-SI Fig. 14], in the rows' order: of two back gears, the one in
    /// the higher row is never in front, two that mesh are at one depth, and two on one arbor
    /// never are. (Not every gear is in its own row's layer: n3 and o1, row 7 but off Fragment
    /// A's CT, are drawn at e4's and f1's depth, in row 6's layer.) A plate's engraving, 0.01 mm
    /// into it, still goes with the plate, and the spiral pointers, whose pins ride in the back
    /// plate's slots, with the back plate.
    @Test func backGearsComeApartInTheDiagramsRows() throws {
        let (renderer, scene) = try SharedScene.get()
        let (assembled, apart) = Self.apart(scene)
        func moved(_ name: String) throws -> Double {
            let i = try #require(assembled.firstIndex { $0.name == name }, "\(name) isn't drawn")
            return Double(apart[i].item.matrix.columns.3.z - assembled[i].item.matrix.columns.3.z)
        }
        func together(_ a: Double, _ b: Double) -> Bool { abs(a - b) < 1e-3 }
        let gears = try BackLayout.layers.map { (label: $0.key, row: $0.value, moved: try moved($0.key)) }
        #expect(gears.count > 30)
        for (i, g) in gears.enumerated() {
            for h in gears[(i + 1)...] where g.row != h.row {
                // A higher row is further back.
                #expect((g.moved - h.moved) * Double(g.row - h.row) < 1e-3, "\(g.label) and \(h.label) changed places")
                if g.label.first == h.label.first, g.label.count == 2, h.label.count == 2 {
                    #expect(!together(g.moved, h.moved), "\(g.label) and \(h.label), on one arbor, stayed together")
                }
            }
        }
        var depths: [Double] = []
        for depth in gears.map(\.moved).sorted() where depths.last.map({ !together($0, depth) }) ?? true { depths.append(depth) }
        #expect(depths.count == Set(gears.map(\.row)).count, "\(depths.count) layers of back gears")
        for (a, b) in zip(depths, depths.dropFirst()) { #expect(b - a >= ExplodedView.gap - 1e-3) }
        var meshing = 0
        for connection in Connections.all() {
            guard case .meshesWith(let other) = connection.drive, let a = gears.first(where: { $0.label == connection.part }),
                  let b = gears.first(where: { $0.label == other }) else { continue }
            meshing += 1
            #expect(together(a.moved, b.moved), "\(a.label) meshes with \(b.label)")
        }
        #expect(meshing > 10)
        for name in ["back dial scales", "Back Plate Inscription", "Metonic pointer", "Saros pointer"] {
            #expect(try together(moved(name), moved("Back Plate")), "\(name)")
        }
        #expect(try together(moved("Front Cover Inscription"), moved("Front Cover")))
        #expect(try together(moved("Back Cover Inscription"), moved("Back Cover")))
    }

    /// An arbor's end that stands past the last part it meets keeps its length: Mercury's two
    /// arbors end 1.0 mm in front of the Strap apart as assembled, though the true Sun's
    /// follower turns beside them at that depth (step 38's bug). And Spoke D's block, 5 mm tall,
    /// stays on b1 with its pin while the three layers of gears beside it come apart, the bar's
    /// fork going with the bar (the other).
    @Test func stubsKeepTheirLengthAndSpokeDsBlockHoldsNoLayerTogether() throws {
        let (renderer, scene) = try SharedScene.get()
        let (assembled, apart) = Self.apart(scene)
        func box(_ name: String, _ parts: [ScenePart]) throws -> (min: SIMD3<Double>, max: SIMD3<Double>) {
            CoverClearanceTests.box(try #require(parts.first { $0.name == name }, "\(name) isn't drawn"), scene.meshes)
        }
        for arbor in [Connections.arbor("Mercury 40"), Connections.arbor("Mercury 20")] {
            let was = try box(arbor, assembled).max.z - box("Strap", assembled).max.z
            let now = try box(arbor, apart).max.z - box("Strap", apart).max.z
            #expect(was > 0.5 && abs(now - was) < 1e-3, "\(arbor) ends \(now) mm past the Strap, \(was) assembled")
        }
        func moved(_ name: String) throws -> Double { try box(name, apart).min.z - box(name, assembled).min.z }
        #expect(try moved("pierced block") == 0 && moved(Connections.barPin) == 0)
        #expect(try abs(moved(Connections.barFork) - moved("mean Sun bar")) < 1e-3)
        let layers = try ["b1", "Mercury 72", "Nodes 62", "mean Sun bar"].map(moved)
        for (behind, front) in zip(layers, layers.dropFirst()) {
            #expect(front - behind >= ExplodedView.gap - 1e-3, "b1, the 72, the 62 and the bar each a gap or more apart: \(layers)")
        }
    }

    /// `explode 1` eases the window apart over a second, timed by the window's clock: at once it
    /// still shows the parts assembled, halfway through it shows them on the way, after a second
    /// fully apart; `explode 0` brings them back frame for frame, and `defaults` assembles them.
    @Test func explodeCommandEasesTheWindowApart() throws {
        let (renderer, scene) = try SharedScene.get()
        let viewer = Viewer(renderer: renderer, scene: scene, moment: Self.later, view: .side)
        var now = ContinuousClock.now
        viewer.clock = { now }
        func frame() throws -> [UInt8] { try renderer.renderOffscreen(viewer.currentScene(), width: 160, height: 100).bgraBytes }
        func run(_ line: String) throws -> String { try viewer.perform(ControlCommand.parse(line).get()) }

        let assembled = try frame()
        #expect(try run("explode 1") == "explode 1")
        #expect(viewer.shownExploded.amount == 0)
        now += .milliseconds(500)
        #expect(viewer.shownExploded.amount > 0 && viewer.shownExploded.amount < 1)
        now += .milliseconds(600)
        #expect(viewer.shownExploded.amount == 1)
        let apart = try frame()
        #expect(apart != assembled)
        _ = try run("explode 0")
        now += .seconds(2)
        #expect(try frame() == assembled)
        _ = try run("explode 0.5")
        now += .seconds(2)
        _ = try run("defaults")
        #expect(viewer.exploded == .assembled && viewer.shownExploded == .assembled)
        for refused in ["explode", "explode 2", "explode -0.5", "explode 0:1", "explode apart", "explode nan"] {
            #expect(throws: CommandError.self, "\(refused)") { try ControlCommand.parse(refused).get() }
        }
    }

    /// `--render --explode 1` draws the parts apart; `--video --explode 0:1` comes apart over the
    /// movie, its first frame assembled and its last fully apart, as does `video … explode 0:1`;
    /// a ramp for a picture, an amount past 1 and `--explode` with anything else are refused.
    @Test func renderAndVideoTakeTheAmount() throws {
        func parse(_ text: String) -> Result<LaunchOptions, CommandError> { LaunchOptions.parse(text.split(separator: " ").map(String.init)) }
        let (renderer, scene) = try SharedScene.get()
        func frame(_ arguments: String) throws -> [UInt8] {
            try AntikytheraMain.frame(parse("--render a.png --date -100-03-01 --view side " + arguments).get(), width: 160, height: 100,
                                      renderer: renderer, scene: scene).bgraBytes
        }
        #expect(try frame("--explode 1") != frame(""))
        // Two 8-pass renders may differ by the GPU's rounding noise (`GPUNoise`).
        #expect(GPUNoise.sameUpToNoise(try frame("--explode 0"), try frame("")))

        guard case .video(let movie) = try parse("--video a.mp4 --from -204-05-12 --to -204-06-12 --explode 0:1").get().action else {
            Issue.record("not a video"); return
        }
        #expect(movie.exploded(ofFrame: 0) == ExplodedView(amount: 0))
        #expect(movie.exploded(ofFrame: movie.frameCount - 1) == ExplodedView(amount: 1))
        guard case .video(let still) = try parse("--video a.mp4 --from -204-05-12 --to -204-06-12").get().action else { return }
        #expect(still.exploded(ofFrame: still.frameCount - 1) == .assembled)
        guard case .video(let commanded, _) = try ControlCommand.parse("video /tmp/a.mp4 from -204-05-12 to -204-06-12 explode 1:0").get() else {
            Issue.record("not a video"); return
        }
        #expect(commanded.explode == Ramp(from: 1, to: 0))

        for refused in ["--render a.png --explode 0:1", "--render a.png --explode 1.5", "--readout --explode 1", "--explode 1",
                        "--render a.png --explode"] {
            guard case .failure = parse(refused) else { Issue.record("accepted: \(refused)"); continue }
        }
    }

    /// The window opens assembled however it was left (owner, 2026-12-08): `explode` saves nothing.
    @Test func explodedIsNotKeptBetweenLaunches() throws {
        let store = SavedSettingsTests.Store()
        let viewer = try SavedSettingsTests.viewer(saving: store)
        _ = try viewer.perform(.explode(ExplodedView(amount: 1)))
        #expect(store.defaults.persistentDomain(forName: store.name)?.isEmpty ?? true)
    }

    /// The phase sphere moves with the Moon pointer at an exact new moon too, when its own axis
    /// lies along b1's, as at any other moment.
    @Test func phaseSphereStaysCrosswiseAtNewMoon() throws {
        let (renderer, scene) = try SharedScene.get()
        for part in scene.parts(at: Self.later, plates: Set(Plate.allCases), options: .standard, train: .moon)
        where part.name == "Moon phase sphere" {
            var item = part.item
            item.matrix = matrix_identity_float4x4
            item.matrix.columns.3.z = 50
            #expect(ExplodedView.shape(of: item, named: part.name, bounds: scene.meshes.bounds(of: item.mesh)) == .crosswise(at: 50))
        }
    }
}
