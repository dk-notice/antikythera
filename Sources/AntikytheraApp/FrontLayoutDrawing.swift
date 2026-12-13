import Foundation
import Mechanism

/// What `--layout <file> --face front` writes: a flat drawing of the front face as an SVG file,
/// seen from the front, made from the same numbers the code uses (`FrontLayout`, `MainDrive`,
/// `GearSpec.b1`), with b1 and the Date pointer where they stand at the moment. The drawing in
/// docs/features/layout.md is this file. The back face is `LayoutDrawing`.
///
/// On the plates: the dial's rings, the zodiac with its signs, degrees and index letters, the
/// calendar ring with its circle of holes, the Parapegma's surviving letters, and the Date pointer
/// in red. Gray, under the dial: b1's tip circle, the
/// Circular Plate, the Strap and the pillars, turned with b1. Hypothetical rings are dashed.
enum FrontLayoutDrawing {
    static let border = 6.0
    static let ink = "#6b5a3a", gray = "#9a9a9a", red = "#c0261d"

    /// The zodiac's signs from 0°, as the mechanism names them [F2021 Fig. 7].
    static let signs = ["Krios", "Tauros", "Didymoi", "Karkinos", "Leon", "Parthenos",
                        "Chelai", "Skorpios", "Toxotes", "Aigokeros", "Hydrochoos", "Ichthyes"]

    /// The front face's drawing, with the credit and record (step 56) unless `credit` is false.
    static func svg(at moment: Moment, credit: Bool = true) -> String {
        let minX = -FrontLayout.plateWidth / 2, maxX = FrontLayout.plateWidth / 2
        let minY = FrontLayout.lowerParapegmaPlate.minY, maxY = FrontLayout.upperParapegmaPlate.maxY
        let width = maxX - minX + 2 * border, height = maxY - minY + 2 * border + 14
        var body: [String] = []

        for (plate, name) in [(FrontLayout.upperParapegmaPlate, "upper parapegma plate"), (FrontLayout.dialPlate, "Dial Plate"),
                              (FrontLayout.lowerParapegmaPlate, "lower parapegma plate")] {
            body.append(##"<rect x="\##(f(plate.minX))" y="\##(f(-plate.maxY))" width="\##(f(plate.maxX - plate.minX))" height="\##(f(plate.maxY - plate.minY))" fill="#f4ecd8" stroke="\##(ink)" stroke-width="0.4"/>"##)
            if name != "Dial Plate" {
                body.append(text(name, at: PlanePoint(x: plate.minX + 3, y: (plate.minY + plate.maxY) / 2), size: 3, color: ink))
            }
        }

        // The bands first, then what lies under the dial (all inside the zodiac), then the lines over both.
        body.append(contentsOf: bands())
        body.append(contentsOf: underTheDial(b1Degrees: MainDrive.angle(at: moment) * 180 / .pi))
        body.append(contentsOf: rings())
        body.append(contentsOf: zodiac())
        // The Parapegma (`ParapegmaInscription`): its surviving letters on the plates, and its
        // index letters on the zodiac, letter by letter.
        body += ParapegmaInscription.lettering().map { letter($0, kind: "parapegma") }
        body += ParapegmaInscription.indexLettering(strokeWidth: BackDialLayout.engravingWidth).map { letter($0, kind: "index-letter") }

        // The circle of holes under the calendar ring: 365 holes (or 354, `--calendar-ring`, not drawn here), too small to draw one by one at this scale.
        body.append(circle(FrontLayout.holeCircleRadius, color: ink, width: 0.25, dash: "0.4 0.6"))

        let pointer = MainDrive.datePointerDirection(at: moment).doubleValue
        let tip = PlanePoint(x: 0, y: 0).moved(FrontLayout.holeCircleRadius, clockwiseFromTwelve: pointer)
        body.append(line(PlanePoint(x: 0, y: 0), tip, color: red, width: 0.7, kind: "pointer"))
        body.append(##"<circle cx="0" cy="0" r="0.9" fill="#222"/>"##)

        let date = CalendarDate(moment)
        let shown = String(format: "%.2f", pointer) == "360.00" ? "0.00" : String(format: "%.2f", pointer)
        let caption = ["Front face seen from the front, \(date) UT. Red: the Date pointer (mean Sun), \(shown)°.",
                       "Gray: b1's teeth circle, the Circular Plate, the Strap, the pillars and the gears' pitch circles, turned with b1. Dashed: hypothetical (the 2021 planets' and true Sun's rings, and every gear but r1)."]
        for (row, line) in caption.enumerated() {
            body.append(##"<text x="\##(f(minX))" y="\##(f(-minY + 5 + 4 * Double(row)))" font-family="Helvetica, Arial, sans-serif" font-size="2.6" fill="#222">\##(LayoutDrawing.escaped(line))</text>"##)
        }

        // What it shows that may be hypothetical: the gears on b1 and the Circular Plate (the
        // planets' rings, dashed, are the same group as their gears).
        let names = FrontGearing.gears.map(\.spec.label)
        return LayoutDrawing.document(origin: (f(minX - border), f(-maxY - border)), width: width, height: height, body: body,
                                      record: credit ? LayoutDrawing.record(of: names, at: moment, settings: ["--face", "front"]) : nil)
    }

    /// What lies behind the dial and turns with b1: its tip circle, the Circular Plate and its
    /// hole, the Strap, and the pillars, each turned by b1's angle.
    static func underTheDial(b1Degrees: Double) -> [String] {
        var lines = [circle(GearSpec.b1.tipRadius, color: gray, width: 0.25, dash: nil),
                     circle(FrontLayout.circularPlateRadius, color: gray, width: 0.25, dash: nil),
                     circle(FrontLayout.circularPlateHole, color: gray, width: 0.25, dash: nil)]
        lines.append(polygon(FrontLayout.strapCorners.map { $0.turned(b1Degrees) }, color: gray, kind: "strap"))
        for pillar in FrontLayout.longPillars + FrontLayout.shortPillars {
            let c = pillar.position
            let outward = atan2(c.x, c.y) * 180 / .pi
            let corners = [(1.0, 1.0), (1.0, -1.0), (-1.0, -1.0), (-1.0, 1.0)].map {
                c.moved($0.0 * pillar.depth / 2, clockwiseFromTwelve: outward)
                    .moved($0.1 * pillar.width / 2, clockwiseFromTwelve: outward + 90).turned(b1Degrees)
            }
            lines.append(polygon(corners, color: pillar.isLong ? "#555" : "#888", kind: "pillar"))
        }
        lines += frontGears(b1Degrees: b1Degrees)
        return lines
    }

    /// The gearing that turns with b1 (`FrontGearing.gears`): the gears on b1's front and those
    /// on the Circular Plate, each as its pitch circle about its axis (`FrontGearLayout`), dashed
    /// when hypothetical, labelled small. Gears sharing an axis share a label; the eight on b1's
    /// own axis go unlabelled, as their names would run across the drawing (`--train` names them).
    static func frontGears(b1Degrees: Double) -> [String] {
        var lines: [String] = [], labels: [String: (at: PlanePoint, names: [String])] = [:]
        for gear in FrontGearing.gears.map(\.spec) {
            let c = FrontGearLayout.center(of: gear.label).turned(b1Degrees)
            let dash = Evidence.gear(gear.label) == .hypothetical ? ##" stroke-dasharray="1.2 0.8""## : ""
            lines.append(##"<circle class="front-gear" cx="\##(f(c.x))" cy="\##(f(-c.y))" r="\##(f(gear.pitchRadius))" fill="none" stroke="\##(gray)" stroke-width="0.2"\##(dash)/>"##)
            guard c.distance(to: PlanePoint(x: 0, y: 0)) > 0.01 else { continue }
            labels["\(f(c.x)),\(f(c.y))", default: (c, [])].names.append(gear.label)
        }
        for (_, label) in labels.sorted(by: { $0.key < $1.key }) {
            lines.append(text(label.names.joined(separator: ", "), at: PlanePoint(x: label.at.x + 0.6, y: label.at.y - 0.6), size: 1.3, color: "#777"))
        }
        return lines
    }

    /// The zodiac and calendar bands shaded: discs, largest first, the last in the plate's color.
    static func bands() -> [String] {
        [circle(FrontLayout.dialRadius, color: ink, width: 0.3, dash: nil, fill: "#efe3c6"),
         circle(FrontLayout.calendarInner, color: ink, width: 0.3, dash: nil, fill: "#e9dcb8"),
         circle(FrontLayout.zodiacInner, color: ink, width: 0.3, dash: nil, fill: "#f4ecd8")]
    }

    /// Each ring's inner edge, and its name at the top just right of 12 o'clock.
    static func rings() -> [String] {
        var lines: [String] = []
        for ring in FrontLayout.rings where ring.innerRadius > 0 {
            lines.append(circle(ring.innerRadius, color: ink, width: 0.25, dash: ring.isHypothetical ? "1.2 0.8" : nil))
        }
        for ring in FrontLayout.rings {
            let middle = ring.innerRadius == 0 ? ring.outerRadius - 4 : (ring.innerRadius + ring.outerRadius) / 2
            let size = min(2.2, (ring.outerRadius - ring.innerRadius) * 0.55)
            let at = PlanePoint(x: 0, y: 0).moved(middle - size * 0.35, clockwiseFromTwelve: 4)
            lines.append(text(ring.name + (ring.isHypothetical ? "*" : ""), at: at, size: size, color: ink, halo: true))
        }
        return lines
    }

    /// The zodiac's degree marks (every 1°, longer every 10°), a divider at the start of each sign,
    /// and the signs' names, all placed by `FrontLayout.direction(ofLongitude:)`.
    static func zodiac() -> [String] {
        let ring = FrontLayout.ring("zodiac")
        var lines: [String] = []
        for degree in 0..<360 {
            let direction = FrontLayout.direction(ofLongitude: Fraction(degree)).doubleValue
            let isSign = degree % 30 == 0
            let inner = isSign ? ring.innerRadius : ring.outerRadius - (degree % 10 == 0 ? 2.2 : 1.2)
            let o = PlanePoint(x: 0, y: 0)
            lines.append(line(o.moved(inner, clockwiseFromTwelve: direction), o.moved(ring.outerRadius, clockwiseFromTwelve: direction),
                              color: ink, width: isSign ? 0.35 : 0.12, kind: isSign ? "sign-divider" : "degree"))
            if isSign {
                let name = signs[degree / 30]
                let middle = FrontLayout.direction(ofLongitude: Fraction(degree + 15)).doubleValue
                // Names on the lower half are turned half round, so none reads upside down;
                // their baseline then sits on the ring's outer side, so they go further in.
                let flipped = middle > 90 && middle < 270
                let at = o.moved(flipped ? ring.innerRadius + 3.2 : ring.innerRadius + 1.6, clockwiseFromTwelve: middle)
                let rotation = flipped ? middle - 180 : middle
                lines.append(##"<text x="\##(f(at.x))" y="\##(f(-at.y))" font-family="Helvetica, Arial, sans-serif" font-size="2.2" fill="\##(ink)" text-anchor="middle" transform="rotate(\##(f(rotation)) \##(f(at.x)) \##(f(-at.y)))">\##(name)</text>"##)
            }
        }
        return lines
    }

    // MARK: Drawing primitives, seen from the front (SVG's y runs down)

    static func circle(_ r: Double, color: String, width: Double, dash: String?, fill: String = "none") -> String {
        let dashing = dash.map { ##" stroke-dasharray="\##($0)""## } ?? ""
        return ##"<circle cx="0" cy="0" r="\##(f(r))" fill="\##(fill)" stroke="\##(color)" stroke-width="\##(f(width))"\##(dashing)/>"##
    }

    static func polygon(_ points: [PlanePoint], color: String, kind: String) -> String {
        ##"<polygon class="\##(kind)" points="\##(points.map { "\(f($0.x)),\(f(-$0.y))" }.joined(separator: " "))" fill="none" stroke="\##(color)" stroke-width="0.3"/>"##
    }

    static func line(_ a: PlanePoint, _ b: PlanePoint, color: String, width: Double, kind: String) -> String {
        ##"<line class="\##(kind)" x1="\##(f(a.x))" y1="\##(f(-a.y))" x2="\##(f(b.x))" y2="\##(f(-b.y))" stroke="\##(color)" stroke-width="\##(f(width))" stroke-linecap="round"/>"##
    }

    /// A label; with `halo`, outlined in the plate's color so the turning pillars under it don't hide it.
    static func text(_ string: String, at p: PlanePoint, size: Double, color: String, halo: Bool = false) -> String {
        let outline = halo ? ##" stroke="#f4ecd8" stroke-width="0.7" paint-order="stroke""## : ""
        return ##"<text x="\##(f(p.x))" y="\##(f(-p.y))" font-family="Helvetica, Arial, sans-serif" font-size="\##(f(size))" fill="\##(color)"\##(outline)>\##(LayoutDrawing.escaped(string))</text>"##
    }

    /// A line of letters read from the front, centered on its middle and turned so its tops face
    /// `upDegrees`.
    static func letter(_ lettering: Lettering, kind: String) -> String {
        let p = lettering.center
        return ##"<text class="\##(kind)" x="\##(f(p.x))" y="\##(f(-p.y))" transform="rotate(\##(f(lettering.upDegrees)) \##(f(p.x)) \##(f(-p.y)))" text-anchor="middle" dominant-baseline="central" font-family="Helvetica, Arial, sans-serif" font-size="\##(f(lettering.height / 0.72))" fill="\##(ink)">\##(LayoutDrawing.escaped(lettering.text))</text>"##
    }

    static func f(_ value: Double) -> String { LayoutDrawing.f(value) }
}
