import Testing
@testable import AntikytheraApp
import Geometry
import Mechanism
import Renderer

/// The plates' and brackets' labels (step 20c): each part in `PartLabel.parts` labelled on each
/// face it lists, with its whole text, the plates in larger letters. That each label is on its own
/// metal and inside no other part, and goes with its part, is checked with the gears'
/// (`GearLabelTests/everyLabelIsOnItsGearAndClearOfOthers`, `labelsGoWithTheirGears`).
@MainActor @Suite struct PartLabelTests {
    /// The faces with no room for even the part's name, with the reason, so a change that loses a
    /// label shows here.
    static let unlabelled: Set<String> = ["Sub-Plate back"]  // the fixed 56, gear 52, gear 64 and the true Sun's 56 lie against it
    /// The faces with room only for the part's name.
    static let shortened: Set<String> = ["true Sun pin arm front", "true Sun pin arm back"]  // a short crank round the pin

    @Test func everyListedFaceIsLabelled() throws {
        let renderer = try FrameRenderer()
        let scene = try MechanismScene(renderer: renderer)
        _ = scene.labelled(scene.parts(at: Epoch.moment, plates: Set(Plate.allCases)))
        let fitted = scene.partLabels.fitted
        for entry in PartLabel.parts {
            for back in [false, true] where back ? entry.back : entry.front {
                let face = "\(entry.name) \(back ? "back" : "front")"
                let labels = fitted.filter { $0.name == entry.name && $0.seenFromBack == back }
                if Self.unlabelled.contains(face) {
                    #expect(labels.isEmpty, "\(face) now fits a label: take it off the list")
                    continue
                }
                #expect(!labels.isEmpty, "\(face) has no label")
                for label in labels {
                    #expect(label.label.text == PartLabel.texts(for: entry.name)[Self.shortened.contains(face) ? 1 : 0],
                            "\(face): \(label.label.text)")
                }
            }
            // Faces not listed carry none: the dial faces are kept for the dials and inscriptions.
            #expect(fitted.filter { $0.name == entry.name && !($0.seenFromBack ? entry.back : entry.front) }.isEmpty, "\(entry.name)")
        }
    }

    /// The large plates take large letters, 2 or 3 mm, so their names read without zooming close
    /// (the Circular Plate's back has room for 2 mm round its rim).
    @Test func largePlatesCarryLargeLetters() throws {
        let renderer = try FrameRenderer()
        let scene = try MechanismScene(renderer: renderer)
        _ = scene.labelled(scene.parts(at: Epoch.moment, plates: Set(Plate.allCases)))
        for name in ["Back Plate", "Dial Plate", "Circular Plate"] {
            let labels = scene.partLabels.fitted.filter { $0.name == name }
            #expect(!labels.isEmpty && labels.allSatisfy { $0.label.height >= 2 },
                    "\(name): \(labels.map(\.label.height))")
        }
    }

    /// The Circular Plate's labels run round its rim, with every plate and the case drawn: the
    /// case's box and rails, each one mesh round the whole plate, once left the round fit no room
    /// and it fell back to a straight label (found in step 24's review).
    @Test func circularPlateIsLabelledRoundItsRim() throws {
        let renderer = try FrameRenderer()
        let scene = try MechanismScene(renderer: renderer)
        _ = scene.labelled(scene.parts(at: Epoch.moment, plates: Set(Plate.allCases)))
        let labels = scene.partLabels.fitted.filter { $0.name == "Circular Plate" }
        #expect(!labels.isEmpty && labels.allSatisfy(\.round), "\(labels.map { ($0.seenFromBack, $0.round) })")
    }
}
