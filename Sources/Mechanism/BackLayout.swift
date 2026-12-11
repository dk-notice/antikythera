import Foundation

/// A point on the plane of the plates, millimeters from b1's center, seen from the front: +x to
/// the right, +y up (CLAUDE.md, "Units"). Seen from the back, x flips.
public struct PlanePoint: Sendable, Equatable {
    public let x: Double
    public let y: Double

    public init(x: Double, y: Double) {
        self.x = x
        self.y = y
    }

    /// b1's center: the axis the front dial's rings, the Strap and the Circular Plate turn about.
    static let origin = PlanePoint(x: 0, y: 0)

    public func distance(to other: PlanePoint) -> Double {
        ((x - other.x) * (x - other.x) + (y - other.y) * (y - other.y)).squareRoot()
    }

    /// The point `distance` away in a direction given as degrees clockwise from 12 o'clock seen
    /// from the front.
    public func moved(_ distance: Double, clockwiseFromTwelve degrees: Double) -> PlanePoint {
        let radians = degrees * .pi / 180
        return PlanePoint(x: x + distance * sin(radians), y: y + distance * cos(radians))
    }
}

/// Where a number in the layout came from: measured in a source, or chosen, and why.
public enum Provenance: Sendable, Equatable {
    case measured(String)
    case chosen(String)
}

/// Where every arbor behind b1 stands, which layer each gear turns in, which gears mesh, and the
/// back plate's outline, and how deep each layer is. Built in step 3a (docs/features/layout.md);
/// depths and shafts added in step 4a (docs/features/back-gearing-3d.md).
///
/// No paper gives the back arbors' positions as numbers. Six axes are measured: b (b1's
/// center), n (the Metonic dial's) 65 mm above it and g (the Saros dial's) 79.5 mm below it, all
/// on one vertical line, and m on it 47 mm from b [IAM2016 §1.5]; o beside n [J2020 §2; F2008-SI
/// p.22]; and i beside g [F2008 Fig. 2]. Every other axis follows from the gears that join it to
/// these: two meshing gears stand their two pitch radii apart, plus a small allowance, since
/// triangular teeth bind when meshed tight [F2021-SI pp.24–25]. Where two positions would fit,
/// the choice is the one Fragment A's CT shows [PAK2018] (docs/research.md, "The back axes on the
/// CT": e, l, c, d, f and h, each within about 3 mm of its place there, step 31), or else the one
/// that keeps gears in the same layer apart; each says which.
public enum BackLayout {
    /// Added to the two pitch radii of every mesh: triangular teeth need a loose mesh or they
    /// bind. The 2021 authors size their node train's modules so its pitch radii sum to 0.25 mm
    /// less than the 27.0 mm the axes must be apart (m = 0.482 against 0.486) [F2021-SI p.25].
    public static let meshAllowance = 0.25  // chosen from [F2021-SI p.25]'s example (step 3a)

    /// An axis: one or more arbors turning about the same point (e carries e2 and e3, coaxial).
    public struct Axis: Sendable, Equatable {
        public let name: String
        public let position: PlanePoint
        public let provenance: Provenance
        /// Whether a pointer on this axis comes out through the back plate onto a dial.
        public let carriesDial: Bool
    }

    /// Two gears that mesh: the first drives the second. Every mesh of `BackGearing`'s trains,
    /// plus b3 ~ e1, which returns the Moon's motion to b's axis.
    public static let meshes: [(driver: String, driven: String)] = [
        ("b2", "c1"), ("c2", "d1"), ("d2", "e2"), ("b3", "e1"),          // the Moon's input and return
        ("b2", "l1"), ("l2", "m1"), ("m2", "n1"),                        // Metonic
        ("n3", "o1"), ("n2", "p1"), ("p2", "Callippic 60"),                 // Olympiad, Callippic
        ("m3", "e3"), ("e4", "f1"), ("f2", "g1"),                        // Saros
        ("g2", "h1"), ("h2", "i1"),                                      // Exeligmos
    ]  // [F2021-SI Table S8; F2008-SI Fig. 14]

    /// Each gear's layer, counted from b1 (0) towards the back plate (10): the order of the rows
    /// of the 2008 gearing diagram [F2008-SI Fig. 14]. Gears in the same layer turn in one plane,
    /// so they must not overlap unless they mesh; how deep each layer is: `layerMiddles`.
    /// k1 and k2 ride on the e3/e4 table and turn with it, so they have no fixed place (step 4b).
    public static let layers: [String: Int] = [
        "b1": 0,
        "b2": 1, "c1": 1, "l1": 1,
        "c2": 2, "d1": 2, "l2": 2, "m1": 2,
        "b3": 3, "e1": 3, "m2": 3, "n1": 3,
        "d2": 4, "e2": 4, "n2": 4, "p1": 4,
        "e3": 5, "m3": 5, "p2": 5, "Callippic 60": 5,
        "e4": 6, "e5": 6, "f1": 6,
        "e6": 7, "f2": 7, "g1": 7, "n3": 7, "o1": 7,
        "g2": 8, "h1": 8,
        "h2": 9, "i1": 9,
    ]  // [F2008-SI Fig. 14]

    /// The back plate's layer: pointers on dial axes pass through it.
    public static let plateLayer = 10

    // MARK: Depth: the layers front to back

    /// The gap between one layer's back face and the next layer's front face, so gears in
    /// neighboring layers turn without rubbing. No paper gives the spacing behind b1; Fragment A
    /// has gears packed nearly face to face, five layers in about 8 mm [F2021-SI §5.5.2; FJ2012].
    public static let layerGap = 0.4  // chosen: not published (step 4a)

    /// How thick a layer is: its thickest gear.
    public static func layerThickness(_ layer: Int) -> Double {
        layers.filter { $0.value == layer }.compactMap { GearSpec.back($0.key)?.thickness }.max() ?? 0
    }

    /// The Main Plate stands behind this layer: b1 and the gears of layers 1 and 2 (b2, c1, l1; c2,
    /// d1, l2, m1) turn in front of it, every other back gear behind it. The 2008 gearing diagram
    /// draws the plate there [F2008-SI Fig. 14], and the CT section of Fragment A shows b2 in front
    /// of it and e3's gears behind [F2021-SI Fig. S16f]. Its outline and fittings: `Frame`.
    public static let lastLayerBeforeMainPlate = 2  // [F2008-SI Fig. 14; F2021-SI Fig. S16f]

    /// The Main Plate's thickness: not published; taken as the back plate's (step 22).
    public static let mainPlateThickness = 2.0  // chosen: not published (step 22)

    /// Each layer's middle plane, in millimeters along +Z (from the back face towards the front),
    /// indexed by layer: b1's middle is 0 (CLAUDE.md, "Units"), and each layer after it starts a
    /// `layerGap` behind the one before, the Main Plate taking its place, a gap either side, after
    /// `lastLayerBeforeMainPlate`. Gears in one layer share its middle plane, so meshing gears of
    /// different thickness overlap round their middles. Index `plateLayer` is the back plate's
    /// middle.
    public static let layerMiddles: [Double] = depths.layers

    /// The Main Plate's middle plane.
    public static let mainPlateMiddle: Double = depths.mainPlate

    /// The Main Plate's front and back faces.
    public static var mainPlateFront: Double { mainPlateMiddle + mainPlateThickness / 2 }
    public static var mainPlateBack: Double { mainPlateMiddle - mainPlateThickness / 2 }

    private static let depths: (layers: [Double], mainPlate: Double) = {
        var middles = [0.0], mainPlate = 0.0
        var back = -layerThickness(0) / 2
        for layer in 1...plateLayer {
            let thickness = layer == plateLayer ? plateThickness : layerThickness(layer)
            middles.append(back - layerGap - thickness / 2)
            back -= layerGap + thickness
            if layer == lastLayerBeforeMainPlate {
                mainPlate = back - layerGap - mainPlateThickness / 2
                back -= layerGap + mainPlateThickness
            }
        }
        return (middles, mainPlate)
    }()

    /// The back plate's thickness, taken as the inscribed back cover plate's, "about two
    /// millimeters" [IAM2016 §5.1].
    public static let plateThickness = 2.0  // chosen from [IAM2016 §5.1] (step 4a)

    /// The back plate's front and back faces.
    public static var backPlateFront: Double { layerMiddles[plateLayer] + plateThickness / 2 }
    public static var backPlateBack: Double { layerMiddles[plateLayer] - plateThickness / 2 }

    /// The middle plane of a gear (its layer's).
    public static func middle(of gear: String) -> Double {
        guard let layer = layers[gear] else { preconditionFailure("BackLayout: no layer for \(gear)") }
        return layerMiddles[layer]
    }

    /// A shaft's radius: no shaft behind b1 is measured but b's.
    public static let shaftRadius = 1.0  // chosen: not published (step 3a)
    /// The central arbor, on axis b: it carries the Moon's motion from b3 forward through the Main
    /// Plate, b2, b1 and every output tube to the Moon pointer. About 4.0 mm across in Fragment A
    /// [W2006 p.328]; FJ2012's model gives the lunar output shaft a radius of 2.1 mm (step 30,
    /// docs/research.md, "Dimensions").
    public static let centralArborRadius = 2.1  // [FJ2012 §3.8; W2006 p.328]
    /// The radius of the shaft on an axis.
    public static func shaftRadius(of axis: String) -> Double { axis == "b" ? centralArborRadius : shaftRadius }
    /// The axes with a back shaft of their own ("arbor c"): all but b, whose shaft is the central
    /// arbor, a part of the front's that runs on to the Moon pointer (step 32).
    public static var backShaftAxes: [Axis] { axes.filter { $0.name != "b" } }

    /// The shaft on an axis, Z values, back first. It runs from its frontmost gear's middle to its
    /// backmost one's, and always into or through the Main Plate, which holds it (step 22): an
    /// arbor whose gears are all behind the plate starts at the plate's middle, in a bearing not
    /// drilled through; one whose gears are all in front of it ends at its back face (as l and c
    /// in [F2008-SI Fig. 14]), through a hole. A dial's arbor runs on to the back plate's middle,
    /// carrying its pointer through.
    /// But for f (`heldByBackPlate`): it runs from its front gear to the back plate's middle.
    public static func shaft(of axis: Axis) -> ClosedRange<Double> {
        let own = layers.filter { axisName(of: $0.key) == axis.name }.map(\.value)
        let front = own.min()!, back = own.max()!
        if heldByBackPlate.contains(axis.name) { return layerMiddles[plateLayer]...layerMiddles[front] }
        let frontZ = front > lastLayerBeforeMainPlate ? mainPlateMiddle : layerMiddles[front]
        let backZ = axis.carriesDial ? layerMiddles[plateLayer]
            : back <= lastLayerBeforeMainPlate ? mainPlateBack : layerMiddles[back]
        return backZ...frontZ
    }

    /// The arbors held by the back plate rather than the Main Plate: f's runs back to a bearing in
    /// the back plate, as the 2008 diagram draws one for each arbor on the Saros side [F2008-SI
    /// Fig. 14]. Chosen in step 22, when d2 turned in front of f; kept in step 31, when the axes
    /// moved to the CT's places and d2 no longer stood in f's way (owner, 2026-12-10).
    public static let heldByBackPlate: Set<String> = ["f"]  // chosen (step 22; owner, 2026-12-10)

    /// The axis a gear turns about: its label's letter, or the Callippic gear's own axis.
    public static func axisName(of gear: String) -> String {
        gear == "Callippic 60" ? "callippic" : String(gear.prefix(1))
    }

    /// How far apart the axes of two meshing gears stand.
    public static func centerDistance(_ a: String, _ b: String) -> Double {
        guard let a = GearSpec.back(a), let b = GearSpec.back(b) else {
            preconditionFailure("BackLayout: no gear spec for \(a) or \(b)")
        }
        return a.pitchRadius + b.pitchRadius + meshAllowance
    }

    /// The point `toA` from `a` and `toB` from `b`; of the two such points, the one on the left
    /// of the line from a to b seen from the front (`left: true`) or on its right.
    static func meeting(_ name: String, _ a: PlanePoint, _ toA: Double, _ b: PlanePoint, _ toB: Double,
                        left: Bool) -> PlanePoint {
        let d = a.distance(to: b)
        precondition(d <= toA + toB && d >= abs(toA - toB), "BackLayout: no place for axis \(name): its gears can't reach both neighbors")
        let along = (toA * toA - toB * toB + d * d) / (2 * d)
        let across = (toA * toA - along * along).squareRoot() * (left ? 1 : -1)
        let ux = (b.x - a.x) / d, uy = (b.y - a.y) / d
        return PlanePoint(x: a.x + along * ux - across * uy, y: a.y + along * uy + across * ux)
    }

    // MARK: The axes, each from the ones before it

    static let b = PlanePoint(x: 0, y: 0)
    static let n = PlanePoint(x: 0, y: 65)       // [IAM2016 §1.5 (2)]
    static let g = PlanePoint(x: 0, y: -79.5)    // [IAM2016 §1.5 (1)]
    /// m on the line b–n, 47 mm from b: IAM2016 measures b to m and adds m2 and n1 to reach n.
    static let m = PlanePoint(x: 0, y: 47)       // [IAM2016 §1.5 (2)]
    /// The Games dial sits at the Metonic dial's 3 o'clock seen from the back, its center level
    /// with n [J2020 §2], 24.4 mm away [F2008-SI p.22]: to the left seen from the front.
    static let o = PlanePoint(x: -24.4, y: 65)   // [J2020 §2; F2008-SI p.22]
    /// The Callippic dial, wholly hypothetical, mirrors the Games dial [J2020 §2: "perhaps
    /// symmetrically situated"].
    static let callippic = PlanePoint(x: 24.4, y: 65)  // chosen: mirrors o [J2020 §2] (step 3a)
    /// e (the e3 table, carrying e2) meets b3 ~ e1 and m3 ~ e3; it lies down and to the right seen
    /// from the front, on l's side of the line b–m and across it from i, as Fragment A's CT has
    /// it [PAK2018]. The photograph [FJ2012 Fig. 1] is easy to read the other way round (steps
    /// 3a to 30 did): the CT settles the side, not the photograph.
    static let e = meeting("e", b, centerDistance("b3", "e1"), m, centerDistance("m3", "e3"), left: false)
    /// l meets b2 ~ l1 and l2 ~ m1; on the right seen from the front, as on the CT [PAK2018].
    static let l = meeting("l", b, centerDistance("b2", "l1"), m, centerDistance("l2", "m1"), left: false)
    /// c is the one axis with a free direction: 193° clockwise from 12 o'clock seen from the
    /// front, just left of straight down, measured on the CT [PAK2018] (good to about 2 mm, so
    /// to about 5° at c's distance from b).
    static let cDirection = 193.0  // measured on the CT [PAK2018] (step 30)
    static let c = b.moved(centerDistance("b2", "c1"), clockwiseFromTwelve: cDirection)
    /// d meets c2 ~ d1 and d2 ~ e2: the point beyond c, away from b, as on the CT [PAK2018].
    static let d = meeting("d", c, centerDistance("c2", "d1"), e, centerDistance("d2", "e2"), left: false)
    /// f meets e4 ~ f1 and f2 ~ g1: the point to the right seen from the front, clear of i and h,
    /// as on the CT [PAK2018].
    static let f = meeting("f", e, centerDistance("e4", "f1"), g, centerDistance("f2", "g1"), left: true)
    /// The Exeligmos dial's center, 26.4 mm from g, up and right seen from the back: measured on
    /// [F2008 Fig. 2] by its scale bar, and "just inside the right side of the Saros spiral,
    /// practically tangent to the slot, but slightly above the Saros Dial's 3-o'clock" [J2020 §2].
    static let i = PlanePoint(x: g.x - 25.3, y: g.y + 7.6)  // measured [F2008 Fig. 2]
    /// h meets g2 ~ h1 and h2 ~ i1: the point below the line g–i, away from f, as on the CT
    /// [PAK2018].
    static let h = meeting("h", g, centerDistance("g2", "h1"), i, centerDistance("h2", "i1"), left: true)
    /// p meets n2 ~ p1 and p2 ~ callippic: the point above the line n–callippic, away from m3,
    /// which shares p2's layer.
    static let p = meeting("p", n, centerDistance("n2", "p1"), callippic, centerDistance("p2", "Callippic 60"), left: true)

    /// Every axis behind b1, in the order they're built.
    public static let axes: [Axis] = [
        Axis(name: "b", position: b, provenance: .measured("b1's center: the origin"), carriesDial: false),
        Axis(name: "n", position: n, provenance: .measured("65 mm above b [IAM2016 §1.5]"), carriesDial: true),
        Axis(name: "g", position: g, provenance: .measured("79.5 mm below b [IAM2016 §1.5]"), carriesDial: true),
        Axis(name: "m", position: m, provenance: .measured("47 mm from b, on the line b–n [IAM2016 §1.5]"), carriesDial: false),
        Axis(name: "o", position: o, provenance: .measured("level with n, 24.4 mm to its side [J2020 §2; F2008-SI p.22]"), carriesDial: true),
        Axis(name: "callippic", position: callippic, provenance: .chosen("mirrors o [J2020 §2]; hypothetical"), carriesDial: true),
        Axis(name: "e", position: e, provenance: .chosen("meshes b3 ~ e1 and m3 ~ e3, on the side Fragment A's CT shows [PAK2018]"), carriesDial: false),
        Axis(name: "l", position: l, provenance: .chosen("meshes b2 ~ l1 and l2 ~ m1, on the side Fragment A's CT shows [PAK2018]"), carriesDial: false),
        Axis(name: "c", position: c, provenance: .chosen("meshes b2 ~ c1, 193° clockwise from 12 o'clock seen from the front, as measured on Fragment A's CT [PAK2018]"), carriesDial: false),
        Axis(name: "d", position: d, provenance: .chosen("meshes c2 ~ d1 and d2 ~ e2, away from b, as on Fragment A's CT [PAK2018]"), carriesDial: false),
        Axis(name: "f", position: f, provenance: .chosen("meshes e4 ~ f1 and f2 ~ g1, clear of h and i, as on Fragment A's CT [PAK2018]"), carriesDial: false),
        Axis(name: "i", position: i, provenance: .measured("26.4 mm from g, up and right seen from the back [F2008 Fig. 2; J2020 §2]"), carriesDial: true),
        Axis(name: "h", position: h, provenance: .chosen("meshes g2 ~ h1 and h2 ~ i1, away from f, as on Fragment A's CT [PAK2018]"), carriesDial: false),
        Axis(name: "p", position: p, provenance: .chosen("meshes n2 ~ p1 and p2 ~ callippic, away from m3"), carriesDial: false),
    ]

    /// The axis with this name.
    public static func axis(_ name: String) -> Axis {
        guard let axis = axes.first(where: { $0.name == name }) else {
            preconditionFailure("BackLayout: no axis \(name)")
        }
        return axis
    }

    /// Where a gear's center is.
    public static func center(of gear: String) -> PlanePoint {
        axis(axisName(of: gear)).position
    }

    // MARK: The back plate

    /// The back plate: a rectangle 171 mm wide, centered on the line b–n–g [IAM2016 §1.5 (8–9)];
    /// 12 mm of plate beyond each spiral's outer slot edge, top and bottom (measured at the
    /// bottom on the CT, taken the same at the top [IAM2016 §1.5 (8)]).
    public static let plateWidth = 171.0  // [IAM2016 §1.5 (9)]
    public static let plateMargin = 12.0  // [IAM2016 §1.5 (8)]: E4 measured, E1 taken equal

    public static let plate: (minX: Double, maxX: Double, minY: Double, maxY: Double) = (
        -plateWidth / 2, plateWidth / 2,
        g.y - BackDialLayout.saros.outerRadius - BackDialLayout.slotWidth / 2 - plateMargin,
        n.y + BackDialLayout.metonic.outerRadius + BackDialLayout.slotWidth / 2 + plateMargin)
}
