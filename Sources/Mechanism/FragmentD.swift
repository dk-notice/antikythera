import Foundation

/// Fragment D's arbor and rivets as the 2021 supplement describes them [F2021-SI §5.4, Fig. S14]
/// (step 36): r1 and Venus's disk are "riveted together and have square holes at their centre
/// matching squared sections on one end of the arbor"; the arbor "ends smoothly and flush with
/// the disk"; "inside the thickness of the gear, the arbor changes shape from square to round";
/// it turns in the D-plate's round hole, "and after that there is a cross hole through the arbor
/// where a pin would have held the plate in place", and the tip "is nicely finished in a shallow
/// dome". The disk, the gear and the plate are in `FrontGearLayout` and `FrontGearing`.
///
/// The text gives no size for the arbor, the pin or the rivets. The arbor's two widths and the
/// rivets' place and width are measured roughly on the 2021 reconstruction [F2021-SI Fig. S14], scaled by
/// the disk's 43.0 mm; the rest is chosen. Depths are millimeters along +Z from b1's middle.
public enum FragmentD {
    // MARK: The arbor

    /// The round section, in the D-plate's bearing and beyond: about 5.0 to 5.6 mm across in
    /// Fig. S14's left view.
    public static let roundDiameter = 5.2  // measured on [F2021-SI Fig. S14] (step 36)
    /// The squared end, in the disk and the gear: "smaller than the round central section", so
    /// the disk and gear went on from this end. The disk's hole is about 3.9 mm a side in
    /// Fig. S14's right view; taken a little under, so the square's corners lie inside the round
    /// section it was cut from.
    public static let squareSide = 3.6     // measured on [F2021-SI Fig. S14], eased (step 36)

    /// Square from the disk's back face, where it ends flush, to the middle of the gear.
    public static var squareSpan: ClosedRange<Double> {
        FrontGearLayout.bottom(.venusDisk)...FrontGearLayout.middle(of: .venusGears)
    }
    /// Round for the rest of the gear, no wider than the square hole it sits in: "purely round
    /// where it emerges on the other side of the gear".
    public static var neckSpan: ClosedRange<Double> {
        FrontGearLayout.middle(of: .venusGears)...FrontGearLayout.top(.venusGears)
    }
    /// The full round section, from the gear's front face through the D-plate to the dome.
    public static var roundSpan: ClosedRange<Double> {
        FrontGearLayout.top(.venusGears)...(tipEnd - domeHeight)
    }

    /// The cross pin lies just clear of the D-plate's front face, holding the plate on the arbor.
    public static let pinDiameter = 0.8    // chosen: about a seventh of the arbor, as Fig. S14 draws it (step 36)
    public static let pinLength = 7.4      // chosen: as Fig. S14 draws it, about 1.1 mm proud either side (step 36)
    public static let pinClearance = 0.15  // chosen (step 36)
    public static var pinMiddle: Double { FrontGearLayout.top(.dPlate) + pinClearance + pinDiameter / 2 }
    /// The "shallow dome" that finishes the tip.
    public static let domeHeight = 0.4     // chosen (step 36)
    /// The tip's end: past the pin by as much metal as the pin stands off the plate, then the
    /// dome. 1.5 mm beyond the D-plate, so it ends inside the Strap's 1.6 mm: Venus's arbors are
    /// "recessed below the level of the Strap" [F2021-SI §6.2.8].
    public static var tipEnd: Double { pinMiddle + pinDiameter / 2 + pinClearance + domeHeight }

    /// The hole in the Strap over the arbor's end: the pin turns with r1 inside it, the D-plate
    /// being soldered to the Strap (step 38), so the hole is round and a little wider than the pin is long (chosen; no source draws it).
    public static let strapHoleRadius = pinLength / 2 + 0.3  // chosen (step 36)

    // MARK: The rivets

    /// "Three rivets" pass "through both disk and gear" [FJ2012 §3.6.2], drawn in a triangle in
    /// [F2021-SI Fig. S14]: about 10.5 to 11.8 mm from the axis there, and about 1.1 mm across.
    public static let rivetCount = 3       // [FJ2012 §3.6.2; F2021-SI Fig. S14]
    public static let rivetCircle = 11.0   // measured on [F2021-SI Fig. S14] (step 36)
    public static let rivetDiameter = 1.1  // measured on [F2021-SI Fig. S14] (step 36)
    /// Each head stands this far off the disk's back and the gear's front: less than the gap to
    /// the follower, which runs "smoothly over the face of the disk" [F2021-SI §5.4].
    public static let rivetHead = 0.1      // chosen (step 36)
    public static var rivetSpan: ClosedRange<Double> {
        (FrontGearLayout.bottom(.venusDisk) - rivetHead)...(FrontGearLayout.top(.venusGears) + rivetHead)
    }
    /// The rivets on r1 unturned, from its axis: the first towards 12 o'clock (chosen).
    public static var rivets: [PlanePoint] {
        (0..<rivetCount).map { PlanePoint.origin.moved(rivetCircle, clockwiseFromTwelve: 360 * Double($0) / Double(rivetCount)) }
    }

    // MARK: The letters

    /// The D-plate's clean side, the one soldered to the Strap, "is inscribed with the characters
    /// 'ME'" [F2021-SI §5.5.1]: 45 as a Greek numeral, perhaps a part's number [FJ2012 §3.6.2].
    /// Neither paper says where on the plate or how big: here halfway between r1's bearing and
    /// the idler's, on the line between them, tops towards the idler (chosen). In English
    /// the number is written in digits. In the plate's own frame: x across the Strap, y along it.
    /// Against the Strap, which hides it in the assembled machine.
    public static let letterHeight = 2.0  // chosen: not published (step 36)
    public static func letters(_ language: LetteringLanguage = .greek) -> Lettering {
        let r1 = FrontLayout.strapCoordinates(of: FrontGearLayout.center(of: "r1"))
        let idler = FrontLayout.strapCoordinates(of: FrontGearLayout.center(of: "Venus 26"))
        let (across, along) = (idler.across - r1.across, idler.along - r1.along)
        let length = (across * across + along * along).squareRoot()
        // Halfway between the two holes' edges, measured from r1's axis.
        let out = (FrontGearLayout.dPlateBearing + length - FrontGearLayout.dPlateIdlerBearing) / 2
        let center = PlanePoint(x: r1.across + across / length * out, y: r1.along + along / length * out)
        let greek = Lettering(text: "ΜΕ", barred: false, center: center, upDegrees: atan2(across, along) * 180 / .pi, height: letterHeight,
                              readFromBack: false)
        return language == .greek ? greek : greek.saying("45")
    }
}
