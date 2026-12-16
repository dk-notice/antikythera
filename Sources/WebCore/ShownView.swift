import Mechanism
import Scene

/// The Views drawer's choices as JavaScript passes them (step 78): the look (`EvidenceView`), one
/// train, and the part stamps (the Mac's labels), each a whole number range-checked as the
/// control channel checks its commands. The page holds them, as it holds the plates and the
/// lettering: they move nothing, so the core has nothing to keep for them between calls.
///
///     colors        the look, by its place in `EvidenceView.Colors.allCases` (0 Bronze)
///     hypothetical  0 shown, 1 hidden
///     train         -1 every part, else one output by its place in `Trains.Output.allCases`
///     stamps        0 off, 1 on
///     guide         -1 no card, else one by its place in `GuideCard.allCases` (`ShownGuide.card`)
struct ShownView: Equatable {
    var evidence: EvidenceView
    var train: Trains.Output?
    var stamps: Bool
    var guide: GuideCard?

    /// The choices the codes stand for, or why not. A train the options don't fit (the nodes'
    /// without the Dragon Hand) is refused, as the Mac's `train` command refuses it.
    init(colors: Int32, hypothetical: Int32, train: Int32, stamps: Int32, guide: Int32 = -1,
         options: ReconstructionOptions) throws(Refusal) {
        let looks = EvidenceView.Colors.allCases
        guard colors >= 0, Int(colors) < looks.count else { throw Refusal("the look needs 0 to \(looks.count - 1), not \(colors)") }
        guard hypothetical == 0 || hypothetical == 1 else { throw Refusal("hypothetical needs 0 (shown) or 1 (hidden), not \(hypothetical)") }
        guard stamps == 0 || stamps == 1 else { throw Refusal("the part stamps need 0 or 1, not \(stamps)") }
        let outputs = Trains.Output.allCases
        guard train >= -1, Int(train) < outputs.count else { throw Refusal("the train needs -1 (every part) or 0 to \(outputs.count - 1), not \(train)") }
        let output = train < 0 ? nil : outputs[Int(train)]
        if let output, !output.isFitted(options) {
            throw Refusal("the \(output.rawValue) train needs the Dragon Hand fitted: dragon-hand on")
        }
        evidence = EvidenceView(colors: looks[Int(colors)], hidesHypothetical: hypothetical == 1)
        self.train = output
        self.stamps = stamps == 1
        self.guide = try ShownGuide.card(guide)
    }

    /// The drawer's words, worded once for both apps (`Plate.label`, `EvidenceView`,
    /// `Trains.Output.label`), one tab-separated line each:
    ///
    ///     plate   <name> <label>                       every plate, in its bits' order
    ///     look    <name> <label>                       every look, in its codes' order
    ///     legend  <look> <0 shown | 1 hidden> <text>   the key under the title, for each
    ///     train   <name> <label>                       each output the options fit, in its codes' order
    ///     order   <names>                              the plates from the outside in, seen from the front (`Plate.fromFront`)
    ///     layers  <name> <front plates> <back plates>  each Layers preset, seen from each face (`Plate.Layers`)
    static func words(options: ReconstructionOptions) -> String {
        var lines = Plate.allCases.map { "plate\t\($0.rawValue)\t\($0.label)" }
        lines += EvidenceView.Colors.allCases.map { "look\t\($0.rawValue)\t\($0.label)" }
        for colors in EvidenceView.Colors.allCases {
            for hidden in [false, true] {
                lines.append("legend\t\(colors.rawValue)\t\(hidden ? 1 : 0)\t\(EvidenceView(colors: colors, hidesHypothetical: hidden).legend)")
            }
        }
        lines += Trains.Output.allCases.filter { $0.isFitted(options) }.map { "train\t\($0.rawValue)\t\($0.label(options: options))" }
        lines.append("order\t" + Plate.fromFront.map(\.rawValue).joined(separator: ","))
        lines += Plate.Layers.allCases.map {
            "layers\t\($0.rawValue)\t\(Plate.text($0.plates(seenFromBack: false)))\t\(Plate.text($0.plates(seenFromBack: true)))"
        }
        return lines.joined(separator: "\n")
    }
}
