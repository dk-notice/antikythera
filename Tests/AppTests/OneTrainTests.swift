import Foundation
import Testing
@testable import AntikytheraApp
import Mechanism
import Scene
import Renderer

/// One train at a time (step 17): every part of each train is drawn, and picking a train draws
/// exactly those parts; the `train` command, `--train` with `--render`, and `--train` on its own
/// (the printout) all reach the same `Trains`; the choice isn't kept between launches.
@MainActor @Suite struct OneTrainTests {
    static let optionSets: [ReconstructionOptions] = [
        .standard,
        ReconstructionOptions(dragonHand: false),
        ReconstructionOptions(calendarRing: .lunar354),
        ReconstructionOptions(moonPhase: .carmanDiCocco(sunDistanceInMoonDistances: ReconstructionOptions.aristarchusDistanceRatio)),
        // The one setting that draws the bridge under Carman & Di Cocco's stud (step 43).
        ReconstructionOptions(moonPhase: .carmanDiCocco(sunDistanceInMoonDistances: ReconstructionOptions.aristarchusDistanceRatio),
                              moonCylinder: .arborBehind),
    ]

    /// Each train's parts are all drawn with every plate shown, and the scene with the train
    /// picked draws exactly them and the shafts and tubes they turn on, at the epoch and at a later
    /// date.
    @Test func eachTrainDrawsExactlyItsParts() throws {
        let scene = try SharedScene.get().scene
        let later = CalendarDate(year: -100, month: 3, day: 1)!.moment
        for options in Self.optionSets {
            for moment in [Epoch.moment, later] {
                let drawn = Set(scene.parts(at: moment, plates: Set(Plate.allCases), options: options).map(\.name))
                for output in Trains.Output.allCases where output.isFitted(options) {
                    let train = Trains.drawn(output, options: options)
                    #expect(train.subtracting(drawn).isEmpty, "\(output): not drawn \(train.subtracting(drawn).sorted())")
                    let shown = Set(scene.parts(at: moment, plates: Set(Plate.allCases), options: options, train: output).map(\.name))
                    #expect(shown == train, "\(output)")
                }
            }
        }
    }

    /// Nothing in a train floats: every part drawn with one train is held by a part drawn with it,
    /// by a plate or the case (not drawn with a train: the crank's axle turns in the case), or by
    /// nothing drawn yet (a gap in the audit).
    @Test func nothingInATrainFloats() throws {
        let plates: Set = ["Back Plate", "Main Plate", "Sub-Plate", "case"]
        for options in Self.optionSets {
            let table = Dictionary(Connections.all(options).map { ($0.part, $0) }, uniquingKeysWith: { first, _ in first })
            for output in Trains.Output.allCases where output.isFitted(options) {
                let drawn = Trains.drawn(output, options: options)
                #expect(drawn.contains("mean Sun bar") == drawn.contains(Connections.barFork), "\(output): the bar without its forked end")
                // The bridge that keeps k2 on its stud carries nothing (step 46): it comes with k2.
                #expect(drawn.contains("k2") == drawn.contains("k2 bridge"), "\(output): k2 without its bridge")
                #expect(drawn.contains("Mars stud") == drawn.contains("Mars stud pin"), "\(output): Mars's stud without its pin")
                for part in drawn {
                    guard let holder = table[part]?.heldBy else { continue }
                    #expect(drawn.contains(holder) || plates.contains(holder), "\(output): \(part) on \(holder), not drawn")
                }
            }
        }
    }

    /// `train mars` draws only Mars's train; `train all` draws everything again, frame for frame.
    /// The nodes' train is refused without the Dragon Hand, and taking the hand away while its
    /// train is shown shows everything; `defaults` does too.
    @Test func trainCommand() throws {
        let (renderer, scene) = try SharedScene.get()
        let viewer = Viewer(renderer: renderer, scene: scene, moment: Epoch.moment, view: .front)
        func frame() throws -> [UInt8] { try renderer.renderOffscreen(viewer.currentScene(), width: 160, height: 100).bgraBytes }
        func run(_ line: String) throws -> String { try viewer.perform(ControlCommand.parse(line).get()) }

        let everything = try frame()
        #expect(try run("train mars") == "train mars")
        #expect(viewer.train == .mars)
        #expect(try frame() != everything)
        #expect(try run("train all") == "train all")
        #expect(viewer.train == nil)
        #expect(try frame() == everything)
        #expect(throws: CommandError.self) { try ControlCommand.parse("train pluto").get() }

        _ = try run("train nodes")
        _ = try run("dragon-hand off")
        #expect(viewer.train == nil)
        #expect(throws: CommandError.self) { try run("train nodes") }
        _ = try run("dragon-hand on")
        _ = try run("train saros")
        _ = try run("defaults")
        #expect(viewer.train == nil)
    }

    /// `--render --train` draws one train; `--train all` draws everything.
    @Test func renderDrawsTheTrainAskedFor() throws {
        let (renderer, scene) = try SharedScene.get()
        func frame(_ arguments: String) throws -> [UInt8] {
            let options = try LaunchOptions.parse(("--render a.png --date -204-05-12 --view back " + arguments).split(separator: " ").map(String.init)).get()
            return try AntikytheraMain.frame(options, width: 160, height: 120, renderer: renderer, scene: scene).bgraBytes
        }
        let everything = try frame("")
        #expect(try frame("--train saros") != everything)
        // Two 8-pass renders may differ by the GPU's rounding noise (`GPUNoise`).
        #expect(GPUNoise.sameUpToNoise(try frame("--train all"), everything))
    }

    /// `--train <output>` on its own prints; it takes only the options that change the parts, and
    /// refuses `all`, an unfitted train and any other action.
    @Test func launchOptions() throws {
        func parse(_ text: String) -> Result<LaunchOptions, CommandError> { LaunchOptions.parse(text.split(separator: " ").map(String.init)) }
        #expect(try parse("--train mars").get().action == .train(.mars))
        #expect(try parse("--train moon --moon-phase carman-di-cocco --sun-distance 5").get().action == .train(.moon))
        #expect(try parse("--render a.png --train saros").get().train == .saros)
        #expect(try parse("--video a.mp4 --from -204-05-12 --to -204-06-12 --train venus").get().train == .venus)
        for refused in ["--train", "--train pluto", "--train all", "--train mars --date -204-05-12", "--train mars --control",
                        "--train mars --readout", "--train nodes --dragon-hand off", "--train mars --connections",
                        "--render a.png --train nodes --dragon-hand off"] {
            guard case .failure = parse(refused) else { Issue.record("accepted: \(refused)"); continue }
        }
    }

    /// The printout has a row for each part of the train, crank first, with its turns, and marks
    /// what turns on average or relative to something else.
    @Test func printsEachPartOfTheTrain() throws {
        let text = try #require(TrainListing.text(.moon, options: .standard))
        let chain = try #require(Trains.chain(.moon))
        let rows = text.split(separator: "\n", omittingEmptySubsequences: false).dropFirst(4)
        #expect(rows.count == chain.count)
        #expect(rows.first?.hasPrefix("crank knob") == true)
        for (row, link) in zip(rows, chain) { #expect(row.hasPrefix(link.part + " ")) }
        #expect(text.contains("254/19 (13.3684)"))
        #expect(text.contains("relative to the Moon pointer, on average"))
        #expect(text.contains("about its own axle"))
        #expect(text.hasPrefix("Moon (hypothetical): "))
        #expect(TrainListing.text(.saros, options: .standard)?.hasPrefix("Saros dial: ") == true)
        #expect(TrainListing.text(.nodes, options: ReconstructionOptions(dragonHand: false)) == nil)
    }

    /// The train picked in the window isn't kept: the next launch opens on the whole machine.
    @Test func trainIsNotKeptBetweenLaunches() throws {
        let store = SavedSettingsTests.Store()
        let viewer = try SavedSettingsTests.viewer(saving: store)
        _ = try viewer.perform(.train(.jupiter))
        #expect(try SavedSettingsTests.launch([], store).train == nil)
    }
}
