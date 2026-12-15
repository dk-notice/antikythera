import Foundation
import Testing
@testable import AntikytheraApp
import Mechanism
@testable import Scene
import Renderer
import simd

/// Single parts shown or hidden (step 38a): `parts only` draws exactly the parts named and
/// `parts hide` everything else; every drawn part can be named; the `parts` command and
/// `--parts` with `--render` or `--video` reach the same `PartFilter`; the choice isn't kept between launches.
@MainActor @Suite struct PartFilterTests {
    /// With `only`, exactly the named parts are drawn; with `hide`, every other part; together
    /// they are the whole scene. On top of a train, only what the train draws is left.
    @Test func onlyAndHideSplitTheScene() throws {
        let scene = try SharedScene.get().scene
        let named: Set = ["D-plate", "D-plate letters", "Strap"]
        func names(_ filter: PartFilter, train: Trains.Output? = nil) -> [String] {
            scene.shownParts(at: Epoch.moment, train: train, exploded: .assembled, only: filter).map(\.name).sorted()
        }
        let everything = names(.all)
        let only = names(.only(named))
        let rest = names(.hidden(named))
        #expect(Set(only) == named)
        #expect(Set(rest).isDisjoint(with: named))
        #expect((only + rest).sorted() == everything)
        // The Saros train has no Strap: `only` leaves nothing, `hide` takes nothing away.
        #expect(names(.only(named), train: .saros).isEmpty)
        #expect(names(.hidden(named), train: .saros) == names(.all, train: .saros))
        // Pulled apart, hiding a part moves none of the others: each stays where the whole
        // exploded view puts it.
        func places(_ filter: PartFilter) -> [simd_float4x4] {
            scene.shownParts(at: Epoch.moment, exploded: ExplodedView(amount: 1), only: filter).map(\.item.matrix)
        }
        let apart = scene.shownParts(at: Epoch.moment, exploded: ExplodedView(amount: 1))
        #expect(places(.hidden(named)) == apart.filter { !named.contains($0.name) }.map(\.item.matrix))
        #expect(places(.only(named)) == apart.filter { named.contains($0.name) }.map(\.item.matrix))
        #expect(places(.all) != scene.shownParts(at: Epoch.moment, exploded: .assembled).map(\.item.matrix))
    }

    /// Every part the scene draws, with any options and every plate, the restored letters too,
    /// can be named in a list: its name reads back as itself, also beside another name, in small
    /// letters, and when it holds a comma.
    @Test func everyDrawnPartCanBeNamed() throws {
        let scene = try SharedScene.get().scene
        var drawn: Set<String> = []
        for options in PartLabels.optionSets {
            drawn.formUnion(scene.parts(at: Epoch.moment, plates: Set(Plate.allCases), options: options, restored: true).map(\.name))
        }
        #expect(drawn.count > 200)
        #expect(drawn.contains { $0.contains(",") })
        for name in drawn.sorted() {
            #expect(PartFilter.parse("only \(name)") == .success(.only([name])), "\(name)")
            #expect(PartFilter.parse("hide b1,\(name.lowercased()) , Strap") == .success(.hidden(["b1", name, "Strap"])), "\(name)")
        }
    }

    /// What `parts` takes and refuses, and what a refusal says.
    @Test func parsing() throws {
        #expect(ControlCommand.parse("parts all") == .success(.parts(.all)))
        #expect(ControlCommand.parse("parts only D-plate, D-plate letters") == .success(.parts(.only(["D-plate", "D-plate letters"]))))
        #expect(PartFilter.only(["Strap", "D-plate"]).text == "only D-plate, Strap")
        #expect(PartFilter.hidden(["r1"]).text == "hide r1")
        for refused in ["parts", "parts only", "parts hide ", "parts show Strap", "parts hide Strap,", "parts hide Strap,,r1",
                        "parts only Strap and r1", "parts all Strap"] {
            guard case .failure = ControlCommand.parse(refused) else { Issue.record("accepted: \(refused)"); continue }
        }
        guard case .failure(let error) = ControlCommand.parse("parts hide strap, d-plat") else { Issue.record("accepted"); return }
        #expect(error.description.contains("\"d-plat\""))
        #expect(error.description.contains("D-plate letters"))
    }

    /// `parts hide Strap` changes the frame and says how many pieces are left; `parts all` gives
    /// back the same frame; a name the other settings don't draw is pointed out; `defaults`
    /// draws every part again.
    @Test func partsCommand() throws {
        let (renderer, scene) = try SharedScene.get()
        let viewer = Viewer(renderer: renderer, scene: scene, moment: Epoch.moment, view: .side)
        func frame() throws -> [UInt8] { try renderer.renderOffscreen(viewer.currentScene(), width: 160, height: 100).bgraBytes }
        func run(_ line: String) throws -> String { try viewer.perform(ControlCommand.parse(line).get()) }

        _ = try run("plates none")
        let everything = try frame()
        let total = scene.shownParts(at: Epoch.moment, plates: [], exploded: .assembled).count
        let strap = scene.shownParts(at: Epoch.moment, plates: [], exploded: .assembled).filter { $0.name == "Strap" }.count
        #expect(strap > 0)
        #expect(try run("parts hide Strap") == "parts hide Strap: \(total - strap) of \(total) pieces drawn")
        #expect(viewer.parts == .hidden(["Strap"]))
        #expect(try frame() != everything)
        #expect(try run("parts all") == "parts all: \(total) of \(total) pieces drawn")
        #expect(try frame() == everything)
        // The Main Plate isn't drawn with the plates hidden.
        #expect(try run("parts only Strap, Main Plate") == "parts only Main Plate, Strap: \(strap) of \(total) pieces drawn; not drawn now, whatever this says: Main Plate")
        _ = try run("defaults")
        #expect(viewer.parts == .all)
    }

    /// `--render --parts` draws what the command does; `--parts` is refused without `--render` or `--video`
    /// and with a name no part has.
    @Test func renderDrawsThePartsAskedFor() throws {
        let (renderer, scene) = try SharedScene.get()
        func parse(_ arguments: [String]) -> Result<LaunchOptions, CommandError> {
            LaunchOptions.parse(["--render", "a.png", "--date", "-204-05-12", "--view", "side", "--plates", "none"] + arguments)
        }
        func frame(_ arguments: [String]) throws -> [UInt8] {
            try AntikytheraMain.frame(try parse(arguments).get(), width: 160, height: 100, renderer: renderer, scene: scene).bgraBytes
        }
        let viewer = Viewer(renderer: renderer, scene: scene, moment: CalendarDate("-204-05-12")!.moment, view: .side, plates: [])
        _ = try viewer.perform(.parts(.hidden(["Strap"])))
        let hidden = try frame(["--parts", "hide Strap"])
        // Two 8-pass renders may differ by the GPU's rounding noise (`GPUNoise`).
        #expect(GPUNoise.sameUpToNoise(hidden, try renderer.renderOffscreen(viewer.currentScene(), width: 160, height: 100,
                                                                            passes: Supersampling.stillPasses).bgraBytes))
        #expect(!GPUNoise.sameUpToNoise(hidden, try frame([])))
        #expect(GPUNoise.sameUpToNoise(try frame(["--parts", "all"]), try frame([])))
        for refused in [["--parts"], ["--parts", "hide Strapp"], ["--parts", "Strap"]] {
            guard case .failure = parse(refused) else { Issue.record("accepted: \(refused)"); continue }
        }
        #expect(parse(["--parts", "Strap"]) == .failure(CommandError(PartFilter.optionNeeds)))
        for other in [["--parts", "hide Strap"], ["--readout", "--parts", "hide Strap"]] {
            guard case .failure = LaunchOptions.parse(other) else { Issue.record("accepted: \(other)"); continue }
        }
        // A movie takes it too, so a window movie's record reads back (`MovieTests/windowMovieKeepsThePartsFilter`).
        let video = LaunchOptions.parse(["--video", "a.mp4", "--from", "-204-05-12", "--to", "-204-06-12", "--parts", "hide Strap"])
        #expect(try video.get().parts == .hidden(["Strap"]))
    }

    /// The parts shown or hidden aren't kept: the next window opens on every part.
    @Test func partsAreNotKeptBetweenLaunches() throws {
        let store = SavedSettingsTests.Store()
        let viewer = try SavedSettingsTests.viewer(saving: store)
        _ = try viewer.perform(.parts(.hidden(["Strap"])))
        #expect(try SavedSettingsTests.launch([], store).parts == .all)
    }
}
