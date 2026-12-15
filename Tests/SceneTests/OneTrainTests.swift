import Foundation
import Testing
import Mechanism
import Scene

/// One train at a time (step 17): every part of each train is drawn, picking a train draws
/// exactly those parts, and nothing in a train floats. The commands: AppTests' `OneTrainTests`.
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
        let scene = try SharedScene.get()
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
}
