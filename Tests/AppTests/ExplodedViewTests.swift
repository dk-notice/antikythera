import Foundation
import Testing
@testable import AntikytheraApp
import Mechanism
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

    /// Each part's shape and span, before and after exploding the same parts.
    static func shapes(_ scene: MechanismScene, _ renderer: FrameRenderer, at moment: Moment, options: ReconstructionOptions,
                       train: Trains.Output?, amount: Double) -> [(name: String, before: ExplodedView.Shape, after: ExplodedView.Shape)] {
        // With the tint, so the inscriptions' restored letters come apart too (step 27e).
        let parts = scene.shownParts(at: moment, plates: Set(Plate.allCases), options: options, evidence: EvidenceView(tint: true),
                                     train: train, exploded: .assembled)
        let exploded = ExplodedView(amount: amount).parts(parts, bounds: renderer.bounds)
        return zip(parts, exploded).map {
            ($0.name, ExplodedView.shape(of: $0.item, named: $0.name, bounds: renderer.bounds(of: $0.item.mesh)),
             ExplodedView.shape(of: $1.item, named: $1.name, bounds: renderer.bounds(of: $1.item.mesh)))
        }
    }

    static func span(_ shape: ExplodedView.Shape) -> ClosedRange<Double>? {
        switch shape {
        case .layer(let span), .joining(let span): span
        case .crosswise: nil
        }
    }

    /// Every part drawn at 0 is exactly where it is assembled.
    @Test func assembledLeavesEveryPartWhereItIs() throws {
        let scene = try SharedScene.get().scene
        let parts = scene.parts(at: Self.later, plates: Set(Plate.allCases), options: .standard, train: nil)
        let shown = scene.shownParts(at: Self.later, plates: Set(Plate.allCases), train: nil, exploded: .assembled)
        #expect(parts.map(\.item.transform) == shown.map(\.item.transform))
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
                    let shapes = Self.shapes(scene, renderer, at: moment, options: options, train: train, amount: 1)

                    let after = ExplodedView.Depths(layers: shapes.compactMap { if case .layer(let s) = $0.after { s } else { nil } }, shift: 0)
                    let before = ExplodedView.Depths(layers: shapes.compactMap { if case .layer(let s) = $0.before { s } else { nil } }, shift: 0)
                    #expect(after.layers.count == before.layers.count, "\(label): layers merged or split")
                    for (a, b) in zip(after.layers, after.layers.dropFirst()) {
                        #expect(b.span.lowerBound - a.span.upperBound >= ExplodedView.gap - 1e-3, "\(label): layers \(a.span), \(b.span)")
                    }

                    let spans = shapes.compactMap { s in Self.span(s.before).map { (s.name, $0, Self.span(s.after)!) } }
                    for (i, p) in spans.enumerated() {
                        for q in spans[(i + 1)...] {
                            if p.1.upperBound <= q.1.lowerBound { #expect(p.2.upperBound <= q.2.lowerBound + 1e-3, "\(label): \(p.0) passed \(q.0)") }
                            if q.1.upperBound <= p.1.lowerBound { #expect(q.2.upperBound <= p.2.lowerBound + 1e-3, "\(label): \(q.0) passed \(p.0)") }
                        }
                    }
                    for joining in shapes {
                        guard case .joining(let was) = joining.before, case .joining(let now) = joining.after else { continue }
                        // Ends that touch count, within a rounding error: a post ends on its gear's face.
                        func reaches(_ a: ClosedRange<Double>, _ b: ClosedRange<Double>) -> Bool {
                            a.lowerBound <= b.upperBound + 1e-3 && b.lowerBound <= a.upperBound + 1e-3
                        }
                        for other in spans where other.0 != joining.name && reaches(was, other.1) {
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

    /// Halfway, every part's depth lies between its assembled and fully apart depths, halfway.
    @Test func halfwayIsHalfway() throws {
        let (renderer, scene) = try SharedScene.get()
        let parts = scene.parts(at: Self.later, plates: Set(Plate.allCases), options: .standard, train: nil)
        let half = ExplodedView(amount: 0.5).parts(parts, bounds: renderer.bounds)
        let full = ExplodedView(amount: 1).parts(parts, bounds: renderer.bounds)
        for (p, (h, f)) in zip(parts, zip(half, full)) {
            let (z0, zh, z1) = (p.item.transform.columns.3.z, h.item.transform.columns.3.z, f.item.transform.columns.3.z)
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
            let spans = parts.compactMap { Self.span(ExplodedView.shape(of: $0.item, named: $0.name, bounds: renderer.bounds(of: $0.item.mesh))) }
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
            let shapes = Dictionary(parts.map { ($0.name, ExplodedView.shape(of: $0.item, named: $0.name, bounds: renderer.bounds(of: $0.item.mesh))) },
                                    uniquingKeysWith: { first, _ in first })
            for part in parts {
                guard case .crosswise = ExplodedView.shape(of: part.item, named: part.name, bounds: renderer.bounds(of: part.item.mesh)) else { continue }
                let anchor = ExplodedView.anchors[part.name]
                #expect(anchor != nil, "\(part.name) has no anchor")
                if let anchor, case .layer = shapes[anchor] {} else { #expect(Bool(false), "\(part.name)'s anchor \(anchor ?? "") isn't a layer part") }
            }
        }
        let moon = scene.shownParts(at: Self.later, plates: Set(Plate.allCases), train: .moon, exploded: .assembled)
        let apart = ExplodedView(amount: 1).parts(moon, bounds: renderer.bounds)
        func lift(_ name: String, from anchor: String, in parts: [ScenePart]) -> Float {
            parts.first { $0.name == name }!.item.transform.columns.3.z - parts.first { $0.name == anchor }!.item.transform.columns.3.z
        }
        for (name, anchor) in [("a1", "b1"), ("crank knob", "b1"), ("Moon phase sphere", "Moon phase cylinder"), ("q1", "Moon phase cylinder"),
                               ("Moon pointer", "Moon phase cylinder")] {
            #expect(abs(lift(name, from: anchor, in: apart) - lift(name, from: anchor, in: moon)) < 1e-3, "\(name)")
        }
    }

    /// A spiral pointer's bracket stands past the bar towards the Back Cover (step 35). As a
    /// joining part it would stretch into the space that opens before the cover, and its holes
    /// would leave the bar: it moves whole with its pointer instead.
    @Test func spiralPointerBracketsMoveWholeWithTheirPointers() throws {
        let (renderer, scene) = try SharedScene.get()
        let assembled = scene.shownParts(at: Self.later, plates: Set(Plate.allCases), exploded: .assembled)
        let apart = ExplodedView(amount: 1).parts(assembled, bounds: renderer.bounds)
        func z(_ name: String, in parts: [ScenePart]) -> Float { parts.first { $0.name == name }!.item.transform.columns.3.z }
        for spiral in [BackDialLayout.metonic, BackDialLayout.saros] {
            let bracket = Connections.pointerBracket(spiral.name), pointer = Connections.pointer(spiral.name)
            let moved = apart.first { $0.name == bracket }!.item.transform
            #expect(abs(moved.columns.2.z - 1) < 1e-6, "the \(spiral.name) bracket is stretched")
            #expect(abs((z(bracket, in: apart) - z(pointer, in: apart)) - (z(bracket, in: assembled) - z(pointer, in: assembled))) < 1e-3)
        }
    }

    /// The case stays where it is when the parts come apart (step 23a), with its battens and
    /// rails: the crank's hole stays on the axle, and the plates and gearing come out of it front
    /// and back. The catches and rivets go with their plates, and the plates do come out.
    @Test func caseStaysAndItsFixingsGoWithTheirPlates() throws {
        let (renderer, scene) = try SharedScene.get()
        let assembled = scene.shownParts(at: Self.later, plates: Set(Plate.allCases), exploded: .assembled)
        let apart = ExplodedView(amount: 1).parts(assembled, bounds: renderer.bounds)
        func z(_ name: String, _ parts: [ScenePart]) -> Float { parts.first { $0.name == name }!.item.transform.columns.3.z }
        for name in ["case", "Main Plate batten", "Parapegma rail", "a1", "crank axle"] {
            #expect(z(name, apart) == z(name, assembled), "\(name) stays")
        }
        #expect(z("Parapegma Plate", apart) > z("Parapegma Plate", assembled) + 1, "the front plates come out of the box")
        #expect(z("Back Plate", apart) < z("Back Plate", assembled) - 1, "the back plate comes out of the box")
        // The covers come off first, beyond the plates (step 23b).
        #expect(z("Front Cover", apart) - z("Front Cover", assembled) > z("Parapegma Plate", apart) - z("Parapegma Plate", assembled))
        #expect(z("Back Cover", apart) - z("Back Cover", assembled) < z("Back Plate", apart) - z("Back Plate", assembled))
        for (name, plate) in [("Dial Plate catch", "Dial Plate"), ("Dial Plate catch, lower left", "Dial Plate"),
                              ("Parapegma catch bearing", "Parapegma Plate"), ("Parapegma catch bearing, upper right", "Parapegma Plate"),
                              ("Parapegma rivet", "Parapegma Plate"),
                              ("Back Cover catch", "Back Cover"), ("Back Cover catch, bottom right", "Back Cover"), ("Front Cover moulding", "Front Cover")] {
            #expect(abs((z(name, apart) - z(plate, apart)) - (z(name, assembled) - z(plate, assembled))) < 1e-3, "\(name)")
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
        #expect(try frame("--explode 0") == frame(""))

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
            item.transform = matrix_identity_float4x4
            item.transform.columns.3.z = 50
            #expect(ExplodedView.shape(of: item, named: part.name, bounds: renderer.bounds(of: item.mesh)) == .crosswise(at: 50))
        }
    }
}
