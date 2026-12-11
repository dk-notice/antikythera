import Testing
@testable import Mechanism

/// What each gear's label says (step 20b): its name, its teeth and where it comes from, all from
/// the model's own data.
@Suite struct GearLabelTextTests {
    /// Every gear's full label names it, gives its teeth, and gives the same source as the
    /// evidence view's class for it; the shorter ones drop the source, then the teeth.
    @Test func everyLabelComesFromTheGearsData() {
        #expect(Set(GearLabel.gears.map(\.label)).count == GearLabel.gears.count, "a gear listed twice")
        for gear in GearLabel.gears {
            let texts = GearLabel.texts(for: gear)
            let words = texts[0].split(separator: " ").map(String.init)
            #expect(texts[0].hasPrefix(gear.label) && words.contains("\(gear.teeth)"), "\(gear.label): \(texts[0])")
            let evidence = Connections.evidence(of: gear.label)
            #expect(evidence != nil, "\(gear.label) has no entry in Connections")
            let source = switch evidence {
            case .survives: "Frag. \(Evidence.fragment(ofGear: gear.label) ?? "?")"
            case .reconstructed: "recon."
            default: "hyp."
            }
            #expect(texts[0].hasSuffix(" · \(source)"), "\(gear.label): \(texts[0]), expected \(source)")
            #expect(texts.last == gear.label)
            #expect(zip(texts, texts.dropFirst()).allSatisfy { $0.count > $1.count })
        }
    }

    /// A plate's or bracket's label (step 20c): its name and its class, from `Connections`, then
    /// the name alone; every listed part is a drawn part with an entry there.
    @Test func eachPartLabelSaysNameAndSource() {
        #expect(PartLabel.texts(for: "Strap") == ["Strap · recon.", "Strap"])
        #expect(PartLabel.texts(for: "D-plate") == ["D-plate · survives", "D-plate"])
        #expect(PartLabel.texts(for: "Sub-Plate") == ["Sub-Plate · hyp.", "Sub-Plate"])
        #expect(Set(PartLabel.parts.map(\.name)).count == PartLabel.parts.count, "a part listed twice")
        for entry in PartLabel.parts {
            #expect(Connections.evidence(of: entry.name) != nil, "\(entry.name) has no entry in Connections")
            #expect(entry.front || entry.back, "\(entry.name) has no face to label")
        }
    }
}
