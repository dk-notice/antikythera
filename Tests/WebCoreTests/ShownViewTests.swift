import Mechanism
import Scene
import Testing
@testable import WebCore

/// The Views drawer's choices as the page passes them (`ShownView`, step 78): each code to the
/// look, train and stamps the Mac's commands pick, and refusals as the control channel refuses.
@Suite struct ShownViewTests {
    @Test func codesPickWhatTheMacsCommandsPick() throws {
        let view = try ShownView(colors: 2, hypothetical: 1, train: 10, stamps: 1, options: .standard)
        #expect(view.evidence == EvidenceView(colors: .evidence, hidesHypothetical: true))
        #expect(view.train == .saros && view.stamps)
        let plain = try ShownView(colors: 0, hypothetical: 0, train: -1, stamps: 0, options: .standard)
        #expect(plain.evidence == .standard && plain.train == nil && !plain.stamps)
    }

    /// The nodes' train is refused without the Dragon Hand, as the Mac's `train nodes` is; every
    /// code out of range is refused, never read as the nearest.
    @Test func refusesWhatTheMacRefuses() {
        var noHand = ReconstructionOptions.standard
        noHand.dragonHand = false
        let nodes = Int32(Trains.Output.allCases.firstIndex(of: .nodes)!)
        #expect(throws: Refusal.self) { try ShownView(colors: 0, hypothetical: 0, train: nodes, stamps: 0, options: noHand) }
        #expect((try? ShownView(colors: 0, hypothetical: 0, train: nodes, stamps: 0, options: .standard)) != nil)
        for (colors, hypothetical, train, stamps): (Int32, Int32, Int32, Int32) in
            [(3, 0, -1, 0), (-1, 0, -1, 0), (0, 2, -1, 0), (0, 0, -2, 0), (0, 0, 14, 0), (0, 0, -1, 2)] {
            #expect(throws: Refusal.self) {
                try ShownView(colors: colors, hypothetical: hypothetical, train: train, stamps: stamps, options: .standard)
            }
        }
    }

    /// The drawer's words name every plate and look, a key for each look shown and hidden, and
    /// the trains the options fit, in the codes' order.
    @Test func wordsCoverEveryChoice() {
        var noHand = ReconstructionOptions.standard
        noHand.dragonHand = false
        func lines(_ kind: String, _ options: ReconstructionOptions) -> [[Substring]] {
            ShownView.words(options: options).split(separator: "\n").map { $0.split(separator: "\t") }.filter { $0[0] == kind }
        }
        #expect(lines("plate", .standard).map { String($0[1]) } == Plate.allCases.map(\.rawValue))
        #expect(lines("look", .standard).map { String($0[2]) } == EvidenceView.Colors.allCases.map(\.label))
        #expect(lines("legend", .standard).count == 2 * EvidenceView.Colors.allCases.count)
        #expect(lines("train", .standard).map { String($0[1]) } == Trains.Output.allCases.map(\.rawValue))
        #expect(!lines("train", noHand).contains { $0[1] == "nodes" })
        #expect(lines("train", .standard).contains { $0[2] == "Mars (hypothetical)" })
    }
}
