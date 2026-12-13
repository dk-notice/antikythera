import Foundation

/// How a spiral pointer is carried on its shaft, as found at the hub end of the Metonic pointer in
/// Fragment B [ASCE2014 §2.1, Figs. 4–5] (step 35). The shaft ends in a square tip; a head cap of
/// three stepped cylinders sits on it, the widest a disc cut to two flats; a bracket (a base and
/// two upright sides against the flats) stands round the cap; the pointer slides through the
/// sides' upper holes, resting on the disc, and a square pin through their lower holes and the
/// disc fastens bracket to cap. The Saros pointer's is lost: "a similar construction is thought
/// to have existed" there [ASCE2014 §2.1], so it is drawn the same.
///
/// Heights are millimeters out from the back plate's back face, towards the Back Cover. Three
/// sizes are published (the square tip, the pin, the pointer's thickness); the rest are measured
/// on the paper's section drawing [ASCE2014 Fig. 5, middle] by its 2.3 mm pointer, or chosen
/// where the section doesn't show them, each marked.
public enum SpiralPointerFixing {
    /// Between the plate and the cap's narrow end, as between the plate and the small pointers.
    public static let standOff = 0.3  // chosen: not published (step 35)

    // MARK: The shaft

    /// The round shaft behind the plate, up to the cap.
    public static let shaftRadius = 2.2  // measured [ASCE2014 Fig. 5]
    /// The side of the shaft's square tip, which the cap sits on.
    public static let squareTip = 3.3  // [ASCE2014 Fig. 5]

    // MARK: The head cap

    /// The cap's three cylinders, from the plate out: "a narrow end, a wider middle segment, and
    /// an even wider disc" [ASCE2014 §2.1].
    public static let narrowEnd = (radius: 3.1, height: standOff...(standOff + 1.3))  // measured [ASCE2014 Fig. 5]
    public static let middleSegment = (radius: 3.85, height: narrowEnd.height.upperBound...(narrowEnd.height.upperBound + 1.05))  // measured [ASCE2014 Fig. 5]
    /// The disc, 2.8 mm thick. The square tip "reaches the end of the wider middle section"
    /// [ASCE2014 §2.1], so the disc is solid under the pin.
    public static let disc = middleSegment.height.upperBound...(middleSegment.height.upperBound + 2.8)  // measured [ASCE2014 Fig. 5]
    /// From the cap's axis to each of the disc's two flats, which face along the pointer.
    public static let discFlat = 5.4  // measured [ASCE2014 Fig. 5]
    /// The disc's round part. The section is cut through the flats, so it doesn't show this.
    public static let discRadius = 6.3  // chosen: by eye from [ASCE2014 Fig. 5, bottom left] (step 35)
    /// The four "rather strange formed quadrant cavities" in the disc's outer face, found on the
    /// CT and unexplained [ASCE2014 §2.1, Fig. 4]: each a quarter ring between these radii, this
    /// far from the ribs' middles, sunk this deep (above the pin's hole).
    public static let cavityRadii = 1.9...4.4  // chosen: by eye from [ASCE2014 Fig. 5, bottom left] (step 35)
    public static let cavityRibHalfWidth = 0.7  // chosen (step 35)
    public static let cavityDepth = 0.45        // chosen (step 35)

    // MARK: The pin

    /// The square pin, "today lost" [ASCE2014 §2.1], through the sides' lower holes and the disc.
    public static let pinSide = 1.5  // [ASCE2014 Fig. 5]
    /// It lies along the pointer, sticking out past both sides of the bracket.
    public static let pinLength = 16.8  // measured [ASCE2014 Fig. 5]
    public static let pin = (disc.lowerBound + 0.65)...(disc.lowerBound + 0.65 + pinSide)  // measured [ASCE2014 Fig. 5]

    // MARK: The bracket

    /// "A rectangular base with two orthogonal sides" [ASCE2014 §2.1]. The base lies under the
    /// disc, round the cap's middle segment, with the narrow end standing out below it.
    public static let base = (disc.lowerBound - 1.27)...disc.lowerBound  // measured [ASCE2014 Fig. 5]
    /// Each side stands from the base to past the pointer, its inner face against a flat.
    public static let sideThickness = 2.05  // measured [ASCE2014 Fig. 5]
    public static let sideTop = pointer.upperBound + 0.94  // measured [ASCE2014 Fig. 5]
    /// From the axis to the bracket's ends, along the pointer.
    public static var halfLength: Double { discFlat + sideThickness }
    /// Across the pointer. The section doesn't show it: a little wider than the disc.
    public static let halfWidth = 6.5  // chosen: by eye from [ASCE2014 Fig. 5] (step 35)
    /// How much wider and taller than what slides through it each hole in the sides is.
    public static let holePlay = 0.1  // chosen (step 35)

    // MARK: The pointer

    /// The pointer's bar, resting just clear of the disc: "an extra support of the pointer that
    /// facilitated its movement" [ASCE2014 §2.1].
    public static let pointer = (disc.upperBound + 0.11)...(disc.upperBound + 0.11 + BackDialLayout.spiralPointer.thickness)  // measured [ASCE2014 Fig. 5]

    /// At its tip the bar turns down to the plate, as the section draws it: a block this long
    /// along the pointer, centered on the guiding pin, ending `standOff` from the plate.
    public static let tipLength = 2.4  // measured [ASCE2014 Fig. 5]
    /// The guiding pin under the tip, running in the slot: a stem 0.75 ± 0.1 mm wide and 2.2 ±
    /// 0.15 long from the tip's foot, centered under it, scaled on [ASCE2014 Fig. 5] by its own
    /// 2.300, 3.300 and 1.500 (step 51; until step 52 a 1.0 mm square, 1.3 long, chosen). With
    /// the tip `standOff` from the plate, it reaches 1.9 mm into the 2.0 mm plate's slot.
    public static let guidingPinWidth = 0.75  // measured on [ASCE2014 Fig. 5] (step 51)
    public static let guidingPinLength = 2.2  // measured on [ASCE2014 Fig. 5] (step 51)
    /// How far the guiding pin reaches into the slot, below the plate's back face.
    public static var guidingPinDepth: Double { guidingPinLength - standOff }

    /// The "horizontal arrow-shaped cylindrical pin ... for precisely pointing at the divisions",
    /// "right above the guiding pin" [ASCE2014 §2.1]: through the tip, pointing outwards, a
    /// cylinder ending in a cone.
    public static let arrowPinRadius = 0.45  // measured [ASCE2014 Fig. 5]
    /// How far its point stands out past the tip's outer face, the cone taking the last part.
    public static let arrowPinReach = 1.75   // measured [ASCE2014 Fig. 5]
    public static let arrowPinCone = 1.0     // measured [ASCE2014 Fig. 5]
    /// The arrow pin's axis, out from the plate.
    public static var arrowPinHeight: Double { standOff + 0.1 + arrowPinRadius }  // chosen: just above the tip's end (step 35)

    /// The deepest part: the tops of the bracket's sides. The Back Cover rests just clear of it
    /// (`Case.backCoverStandOff`).
    public static var reach: Double { sideTop }
}
