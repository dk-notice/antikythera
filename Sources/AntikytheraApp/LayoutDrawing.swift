import Foundation
import Mechanism

/// What `--layout` writes: a flat drawing of the back face as an SVG file, seen from the back,
/// made from the same numbers the code uses (`BackLayout`, `BackDialLayout`, `GearSpec`), with
/// every pointer where it stands at the moment. The drawing in docs/features/layout.md is this
/// file, so the picture can't drift from the code.
///
/// Gears behind the plate are drawn as their pitch circles, gray, dashed when hypothetical;
/// axes as dots, filled where measured and hollow where chosen. On top: the spirals' slots with
/// their cell dividers, the small dials, and the pointers in red.
enum LayoutDrawing {
    /// Millimeters of paper around the plate.
    static let border = 6.0

    /// The back face's drawing, with the credit and record (step 56) unless `credit` is false.
    static func svg(at moment: Moment, credit: Bool = true) -> String {
        let plate = BackLayout.plate
        let width = plate.maxX - plate.minX + 2 * border
        let height = plate.maxY - plate.minY + 2 * border + 14
        var body: [String] = []

        body.append(##"<rect x="\##(f(-plate.maxX))" y="\##(f(-plate.maxY))" width="\##(f(plate.maxX - plate.minX))" height="\##(f(plate.maxY - plate.minY))" fill="#f4ecd8" stroke="#6b5a3a" stroke-width="0.4"/>"##)

        // Gears behind the plate, deepest layer first, so the front ones draw over them.
        let gears = BackLayout.layers.sorted { $0.value > $1.value || ($0.value == $1.value && $0.key < $1.key) }
        for (label, _) in gears {
            guard let gear = GearSpec.back(label) else { continue }
            let c = BackLayout.center(of: label)
            let isHypothetical = Evidence.gear(label) == .hypothetical
            let dash = isHypothetical ? ##" stroke-dasharray="1.2 0.8""## : ""
            body.append(##"<circle cx="\##(f(x(c)))" cy="\##(f(y(c)))" r="\##(f(gear.pitchRadius))" fill="none" stroke="#9a9a9a" stroke-width="0.25"\##(dash)/>"##)
            // The label sits just inside the pitch circle, up and to the right of the axis.
            let at = PlanePoint(x: c.x - gear.pitchRadius * 0.55, y: c.y + gear.pitchRadius * 0.62)
            body.append(text(label + (isHypothetical ? "*" : ""), at: at, size: 2.2, color: "#7a7a7a"))
        }

        for spiral in [BackDialLayout.metonic, BackDialLayout.saros] {
            body.append(contentsOf: drawing(of: spiral))
        }
        for dial in BackDialLayout.subsidiaryDials {
            body.append(contentsOf: drawing(of: dial))
        }
        // The dials' other inscriptions (`BackDialInscriptions.swift`), as the plate engraves them.
        body += BackDialLayout.dialInscriptions().map { glyphLine($0, kind: "inscription") }
        // The Back Plate Inscription beside the Saros dial (`BackPlateInscription`), letter by letter.
        body += BackPlateInscription.lettering().map { glyphLine($0, kind: "plate-inscription") }

        for axis in BackLayout.axes {
            let filled: Bool
            if case .measured = axis.provenance { filled = true } else { filled = false }
            body.append(##"<circle cx="\##(f(x(axis.position)))" cy="\##(f(y(axis.position)))" r="0.9" fill="\##(filled ? "#222" : "#fff")" stroke="#222" stroke-width="0.3"/>"##)
            let at = PlanePoint(x: axis.position.x - 1.3, y: axis.position.y - 2.6)
            body.append(text(axis.name, at: at, size: 2.6, color: "#222"))
        }

        body.append(contentsOf: pointers(BackDials(at: moment)))

        let date = CalendarDate(moment)
        let caption = ["Back face seen from the back, \(date) UT. Red: pointers.",
                       "Gray: pitch circles of the gears behind the plate (dashed: hypothetical). Dots: axes (filled: measured; hollow: chosen)."]
        for (row, line) in caption.enumerated() {
            body.append(##"<text x="\##(f(-plate.maxX))" y="\##(f(-plate.minY + 5 + 4 * Double(row)))" font-family="Helvetica, Arial, sans-serif" font-size="2.6" fill="#222">\##(escaped(line))</text>"##)
        }

        return document(origin: (f(-plate.maxX - border), f(-plate.maxY - border)), width: width, height: height, body: body,
                        record: credit ? record(of: backNames, at: moment, settings: ["--face", "back"]) : nil)
    }

    /// The parts the back face's drawing shows, for its credit: every gear behind the plate, the
    /// Callippic dial's among them, and the dials with their pointers.
    static var backNames: [String] {
        Array(BackLayout.layers.keys) + ["Callippic Scale"] + BackDialLayout.subsidiaryDials.map { Connections.pointer($0.name) }
    }

    /// A drawing's record (`ExportRecord`): its credit from the parts it shows, drawn with `options`,
    /// and its settings as `--layout` takes them after the date.
    static func record(of names: some Sequence<String>, at moment: Moment, options: ReconstructionOptions = .standard,
                       settings: [String]) -> ExportRecord {
        ExportRecord(settings: ["--date", CalendarDate(moment).description] + settings,
                     dates: "\(CalendarDate(moment).description) UT", credit: ExportCredit(drawn: names, options: options))
    }

    /// The SVG file round a drawing's `body` (this one's, the front's and a train's): 4 pixels a
    /// millimeter on white, its view `width` by `height` millimeters from `origin`, as written.
    /// With a `record` (step 56), its credit is added in small gray lines in the bottom left
    /// corner, the page made taller to hold them, and the whole record goes in `<metadata>`.
    static func document(origin: (x: String, y: String), width: Double, height: Double, body: [String],
                         record: ExportRecord? = nil) -> String {
        let lines = record?.credit.lines ?? []
        let lineHeight = 2.8, height = height + Double(lines.count) * lineHeight  // mm, for 2.2 mm text; chosen: not published (step 56)
        let left = Double(origin.x)! + border, bottom = Double(origin.y)! + height - border / 2
        let credit = lines.enumerated().map { row, line in
            ##"<text class="credit" x="\##(f(left))" y="\##(f(bottom - Double(lines.count - 1 - row) * lineHeight))" font-family="Helvetica, Arial, sans-serif" font-size="2.2" fill="#777">\##(escaped(line))</text>"##
        }
        return """
        <?xml version="1.0" encoding="UTF-8"?>
        <svg xmlns="http://www.w3.org/2000/svg" width="\(f(width * 4))" height="\(f(height * 4))" viewBox="\(origin.x) \(origin.y) \(f(width)) \(f(height))">
        \(record.map { $0.svgMetadata + "\n" } ?? "")<rect x="\(origin.x)" y="\(origin.y)" width="\(f(width))" height="\(f(height))" fill="#ffffff"/>
        \((body + credit).joined(separator: "\n"))
        </svg>

        """
    }

    /// A spiral: its slot as a 1.5 mm band along the half circles, its cells' dividers across the
    /// scale, and the scale's outer edge round the last turn (`BackDialLayout.cellDividers`,
    /// `scaleOuterEdge`), as the 3D plate engraves them.
    static func drawing(of spiral: BackDialLayout.Spiral) -> [String] {
        var lines: [String] = []
        let end = 360.0 * Double(spiral.turns)
        let points = stride(from: 0.0, through: end, by: 1).map { spiral.slotPoint(degreesPastStart: $0) }
        lines.append(##"<polyline points="\##(points.map { "\(f(x($0))),\(f(y($0)))" }.joined(separator: " "))" fill="none" stroke="#6b5a3a" stroke-width="\##(f(BackDialLayout.slotWidth))"/>"##)
        let dividers = BackDialLayout.cellDividers(of: spiral)
        for divider in dividers {
            lines.append(line(divider.inner, divider.outer, color: "#6b5a3a",
                              width: divider.cell == 0 || divider.cell == spiral.cells ? 0.35 : 0.15, kind: "divider"))
        }
        for run in BackDialLayout.scaleOuterEdge(of: spiral) {
            lines.append(##"<polyline class="scale-edge" points="\##(run.map { "\(f(x($0))),\(f(y($0)))" }.joined(separator: " "))" fill="none" stroke="#6b5a3a" stroke-width="0.15"/>"##)
        }
        if spiral == BackDialLayout.saros {
            lines += EclipseGlyphs.all.flatMap { BackDialLayout.glyphMark($0) }.map { glyphLine($0) }
            for mark in BackDialLayout.sarosFiducialMarks {
                lines.append(line(mark.inner, mark.outer, color: "#6b5a3a", width: 0.15, kind: "fiducial-mark"))
            }
        } else {
            for divider in BackDialLayout.skippedDayDividers() {
                lines.append(line(divider.inner, divider.outer, color: "#6b5a3a", width: 0.15, kind: "skipped-day-divider"))
            }
        }
        let label = spiral.center.movedSeenFromBack(spiral.halfCircles[0].radius * 0.55, clockwiseFromTwelve: spiral.start + 180)
        lines.append(text("\(spiral.name) (\(spiral.cells) cells)", at: PlanePoint(x: label.x + 8, y: label.y), size: 2.8, color: "#6b5a3a"))
        return lines
    }

    /// A small dial: its circle, dividers and name; hypothetical dials dashed.
    static func drawing(of dial: BackDialLayout.SubsidiaryDial) -> [String] {
        let c = dial.center
        let dash = dial.isHypothetical ? ##" stroke-dasharray="1.2 0.8""## : ""
        var lines = [##"<circle cx="\##(f(x(c)))" cy="\##(f(y(c)))" r="\##(f(dial.radius))" fill="#efe3c6" fill-opacity="0.85" stroke="#6b5a3a" stroke-width="0.35"\##(dash)/>"##]
        for divider in dial.dividers {
            lines.append(line(c, c.movedSeenFromBack(dial.radius, clockwiseFromTwelve: divider), color: "#6b5a3a", width: 0.25, kind: "dial-divider"))
        }
        // The name on the side towards b1's center, where the drawing is least crowded.
        let label = c.y < 0 ? PlanePoint(x: c.x + dial.radius * 0.6, y: c.y + dial.radius + 1.2)
            : PlanePoint(x: c.x + dial.radius * 0.6, y: c.y - dial.radius - 3.4)
        lines.append(text(dial.name + (dial.isHypothetical ? " (hypothetical)" : ""), at: label, size: 2.4, color: "#6b5a3a"))
        return lines
    }

    /// Every back pointer where it stands: the spirals' to their slot, the small dials' to their rim.
    static func pointers(_ dials: BackDials) -> [String] {
        [Trains.Output.metonic, .saros, .games, .callippic, .exeligmos].map { pointer($0, dials) }
    }

    /// One back dial's pointer: a spiral's to its slot, a small dial's to its rim.
    static func pointer(_ dial: Trains.Output, _ dials: BackDials) -> String {
        let red = "#c0261d"
        func spiralTip(_ spiral: BackDialLayout.Spiral, _ cells: Fraction) -> String {
            line(spiral.center, spiral.slotPoint(degreesPastStart: cells.doubleValue / spiral.cellsPerTurn * 360), color: red, width: 0.7, kind: "pointer")
        }
        func small(_ dial: BackDialLayout.SubsidiaryDial, _ angle: Double) -> String {
            line(dial.center, dial.center.movedSeenFromBack(dial.radius * 0.9, clockwiseFromTwelve: angle), color: red, width: 0.5, kind: "pointer")
        }
        switch dial {
        case .metonic: return spiralTip(BackDialLayout.metonic, dials.metonicCell)
        case .saros: return spiralTip(BackDialLayout.saros, dials.sarosCell)
        case .games: return small(BackDialLayout.games, dials.gamesPointerAngle)
        case .callippic: return small(BackDialLayout.callippic, dials.callippicPointerAngle)
        case .exeligmos: return small(BackDialLayout.exeligmos, dials.exeligmosPointerAngle)
        default: preconditionFailure("LayoutDrawing: \(dial) has no back pointer")
        }
    }

    // MARK: Drawing primitives, seen from the back

    /// Seen from the back x flips; SVG's y runs down.
    static func x(_ p: PlanePoint) -> Double { -p.x }
    static func y(_ p: PlanePoint) -> Double { -p.y }

    static func line(_ a: PlanePoint, _ b: PlanePoint, color: String, width: Double, kind: String) -> String {
        ##"<line class="\##(kind)" x1="\##(f(x(a)))" y1="\##(f(y(a)))" x2="\##(f(x(b)))" y2="\##(f(y(b)))" stroke="\##(color)" stroke-width="\##(f(width))" stroke-linecap="round"/>"##
    }

    static func text(_ string: String, at p: PlanePoint, size: Double, color: String) -> String {
        ##"<text x="\##(f(x(p)))" y="\##(f(y(p)))" font-family="Helvetica, Arial, sans-serif" font-size="\##(f(size))" fill="\##(color)">\##(escaped(string))</text>"##
    }

    /// One line of letters (a glyph mark's, or another inscription's as `kind`), centered on its
    /// place and turned so its tops face `upDegrees` (SVG turns clockwise on the page, which shows
    /// the face from the back); a curved line is drawn straight at its middle. Helvetica's
    /// capitals are about 0.72 of its size.
    static func glyphLine(_ lettering: Lettering, kind: String = "glyph") -> String {
        let p = lettering.center
        let bar = lettering.barred ? #" text-decoration="overline""# : ""
        return ##"<text class="\##(kind)" x="\##(f(x(p)))" y="\##(f(y(p)))" transform="rotate(\##(f(lettering.upDegrees)) \##(f(x(p))) \##(f(y(p))))" text-anchor="middle" dominant-baseline="central" font-family="Helvetica, Arial, sans-serif" font-size="\##(f(lettering.height / 0.72))" fill="#6b5a3a"\##(bar)>\##(escaped(lettering.text))</text>"##
    }

    static func escaped(_ string: String) -> String {
        string.replacingOccurrences(of: "&", with: "&amp;").replacingOccurrences(of: "<", with: "&lt;")
    }

    static func f(_ value: Double) -> String { String(format: "%.2f", value) }
}
