import Foundation
import Mechanism

/// What `--layout <file.svg> --train <output>` writes: one output's train drawn flat, on the face
/// or faces its gears are on, at a moment (step 18, docs/features/layout.md). Each gear of the
/// train is its pitch circle about its axis, labelled with its name and teeth; below, the same
/// table `--train` prints (`TrainListing.rows`). Every number is Mechanism's: the train from
/// `Trains`, the places from the layouts (`BackLayout`, `LunarTable`, `FrontGearLayout`,
/// `FrontDialLayout`, `Crank`), so the drawing is a check on paper that a train's gears do meet.
///
/// The back dials' trains are on the back, seen from the back; the front outputs' on the front,
/// seen from the front; the Moon's on both, side by side, as its gears are behind b1 and its
/// phase device in front. b1 and a1 start every train, so they are drawn on each face shown.
enum TrainDrawing {
    enum Face: String, CaseIterable { case back, front }

    /// A gear of the train as drawn: its pitch circle on one face at the moment, in millimeters
    /// seen from the front (`PlanePoint`).
    struct GearCircle: Equatable {
        let label: String
        let teeth: Int
        let face: Face
        let center: PlanePoint
        let radius: Double
        let isHypothetical: Bool
        /// a1 and q1 turn on axles lying across the face (the crank's, the Moon pointer's), so
        /// face on they are seen edge on: the axle's direction, degrees clockwise from 12 seen
        /// from the front. Nil for a gear seen face on.
        let axle: Double?
    }

    static let bronze = "#8a4b14", red = "#c0261d", pale = "#cfc6b4", ink = FrontLayoutDrawing.ink

    /// The back dials, whose trains end on the back.
    static let backOutputs: Set<Trains.Output> = [.metonic, .saros, .exeligmos, .games, .callippic]

    /// The faces the train is drawn on, back first: the back if it ends there or has a gear
    /// behind b1 besides b1; the front if it ends there or has a gear in front of b1.
    static func faces(_ output: Trains.Output, _ chain: [Trains.Link]) -> [Face] {
        let gears = chain.compactMap { $0.teeth == nil ? nil : $0.part }.filter { !["a1", "b1"].contains($0) }
        let back = backOutputs.contains(output) || gears.contains { GearSpec.back($0) != nil }
        let front = !backOutputs.contains(output) || gears.contains { GearSpec.back($0) == nil }
        return [back ? Face.back : nil, front ? Face.front : nil].compactMap { $0 }
    }

    /// A gear's size and whether it is hypothetical, from whichever table holds it.
    static func spec(of label: String) -> GearSpec? {
        switch label {
        case "a1": Crank.a1
        case "b1": GearSpec.b1
        case "q1": FrontGearing.q1
        default: GearSpec.back(label) ?? MoonPhaseAnomaly.spec(of: label) ?? FrontGearing.gears.first { $0.spec.label == label }?.spec
        }
    }

    /// Every gear of the train where it stands at the moment, on each face shown.
    static func gearCircles(_ output: Trains.Output, at moment: Moment, options: ReconstructionOptions) -> [GearCircle] {
        guard let chain = Trains.chain(output, options: options) else { return [] }
        let faces = faces(output, chain)
        let b1Degrees = MainDrive.angle(at: moment) * 180 / .pi
        let moonPointer = FrontDials(at: moment, options: options).moonPointer
        let anomaly = MoonPhaseAnomaly.position(at: moment, options: options)
        var circles: [GearCircle] = []
        for link in chain where link.teeth != nil {
            guard let spec = spec(of: link.part) else { preconditionFailure("TrainDrawing: no gear spec for \(link.part)") }
            func circle(_ face: Face, _ center: PlanePoint, axle: Double? = nil) -> GearCircle {
                GearCircle(label: spec.label, teeth: spec.teeth, face: face, center: center, radius: spec.pitchRadius,
                           isHypothetical: Evidence.gear(spec.label) == .hypothetical, axle: axle)
            }
            switch link.part {
            case "b1":
                circles += faces.map { circle($0, PlanePoint(x: 0, y: 0)) }
            case "a1":
                // Straight out from b1's center to 3 o'clock seen from the front, its axle out the same way (`Crank`).
                circles += faces.map { circle($0, PlanePoint(x: Crank.a1Center.out, y: 0), axle: 90) }
            case "q1":
                let out = anomaly == nil ? FrontDialLayout.q1Out : MoonPhaseAnomaly.q1Out
                circles.append(circle(.front, PlanePoint(x: 0, y: 0).moved(out, clockwiseFromTwelve: moonPointer), axle: moonPointer))
            // Carman & Di Cocco's gears, carried round in the Moon phase cylinder.
            case MoonPhaseAnomaly.inputGear:
                circles.append(circle(.front, PlanePoint(x: 0, y: 0)))
            case MoonPhaseAnomaly.pinGear, MoonPhaseAnomaly.slotGear:
                let axis = link.part == MoonPhaseAnomaly.pinGear ? anomaly!.pinGearAxis : PlanePoint(x: 0, y: MoonPhaseAnomaly.axisOut)
                circles.append(circle(.front, PlanePoint(x: 0, y: 0).moved(axis.y, clockwiseFromTwelve: moonPointer)
                                          .moved(axis.x, clockwiseFromTwelve: moonPointer + 90)))
            default:
                if GearSpec.back(link.part) != nil {
                    circles.append(circle(.back, LunarTable.center(of: link.part, at: moment)))
                } else {
                    circles.append(circle(.front, FrontGearLayout.center(of: link.part).turned(b1Degrees)))
                }
            }
        }
        return circles
    }

    /// The train's drawing, with the credit and record (step 56) unless `credit` is false.
    static func svg(_ output: Trains.Output, at moment: Moment, options: ReconstructionOptions, credit: Bool = true) -> String? {
        guard let chain = Trains.chain(output, options: options) else { return nil }
        let circles = gearCircles(output, at: moment, options: options)
        let gap = 10.0, border = LayoutDrawing.border

        // Each face in its own frame, side by side: (face, its box in page millimeters before moving).
        var panels: [(face: Face, minX: Double, minY: Double, width: Double, height: Double)] = []
        for face in faces(output, chain) {
            switch face {
            case .back:
                let plate = BackLayout.plate
                panels.append((face, -plate.maxX, -plate.maxY, plate.maxX - plate.minX, plate.maxY - plate.minY))
            case .front:
                let r = FrontLayout.dialRadius + 4
                panels.append((face, -r, -r, 2 * r, 2 * r))
            }
        }
        let rows = TrainListing.rows(chain)
        let tableSize = 2.4, charWidth = tableSize * 0.6, rowHeight = tableSize * 1.45
        let columnWidths = (0..<7).map { column in Double(rows.map { $0[column].count }.max()! + 2) * charWidth }
        let tableWidth = columnWidths.reduce(0, +)
        let panelsWidth = panels.map(\.width).reduce(0, +) + gap * Double(panels.count - 1)
        let panelsHeight = panels.map(\.height).max()! + 6
        let width = max(panelsWidth, tableWidth) + 2 * border
        let captions = 5
        let height = panelsHeight + Double(captions + 3) * 4 + Double(rows.count) * rowHeight + 2 * border

        var body: [String] = []
        var x = border
        for panel in panels {
            body.append(##"<g class="face-\##(panel.face.rawValue)" transform="translate(\##(f(x - panel.minX)) \##(f(border + 6 - panel.minY)))">"##)
            body.append(text("\(panel.face == .back ? "Back face, seen from the back" : "Front face, seen from the front")",
                             at: (panel.minX, panel.minY - 2.5), size: 3, color: "#222"))
            body += panel.face == .back ? backFace(output, circles, at: moment, options: options) : frontFace(output, circles, at: moment, options: options)
            body += trainGears(circles.filter { $0.face == panel.face }, chain: chain)
            body.append("</g>")
            x += panel.width + gap
        }

        var y = border + panelsHeight + 4
        let date = CalendarDate(moment)
        let caption = ["\(TrainListing.label(output, options: options)): its train from the crank, at \(date) UT.",
                       "Bronze: the train's gears' pitch circles (dashed: hypothetical), each with its name and teeth;",
                       "a1 and q1, on axles across the face, edge on. Pale: the face's other gears.",
                       "Red: the output's pointer or ring. Dashed red: a pin in a slot.",
                       TrainListing.turnsExplained]
        for line in caption {
            body.append(text(line, at: (border, y), size: 2.6, color: "#222"))
            y += 4
        }
        y += 3
        // A text per cell, placed by its column: simpler viewers ignore positions within one text.
        for (index, row) in rows.enumerated() {
            let weight = index == 0 ? ##" font-weight="bold""## : ""
            for (column, cell) in row.enumerated() where !cell.isEmpty {
                let columnX = border + columnWidths[..<column].reduce(0, +)
                body.append(##"<text class="\##(column == 0 ? "train-row" : "train-cell")" x="\##(f(columnX))" y="\##(f(y))" font-family="Menlo, Courier, monospace" font-size="\##(f(tableSize))" fill="#222"\##(weight)>\##(LayoutDrawing.escaped(cell))</text>"##)
            }
            y += rowHeight
        }

        // The credit names what the drawing shows: the train, and the other gears drawn pale on
        // its faces, so a back train's drawing names the Callippic gears it shows pale.
        var names = Trains.drawn(output, options: options)
        if panels.contains(where: { $0.face == .back }) { names.formUnion(LayoutDrawing.backNames.filter { GearSpec.back($0) != nil }) }
        if panels.contains(where: { $0.face == .front }) { names.formUnion(fittedFrontGears(options).map(\.spec.label)) }
        // Only the options `--layout --train` takes.
        let settings = ["--train", output.rawValue]
            + ExportRecord.arguments(options, only: ["--moon-phase", "--sun-distance", "--calendar-ring", "--dragon-hand"])
        return LayoutDrawing.document(origin: ("0", "0"), width: width, height: height, body: body,
                                      record: credit ? LayoutDrawing.record(of: names, at: moment, options: options, settings: settings) : nil)
    }

    // MARK: The faces

    /// The gears on b1 and the Circular Plate fitted with these options: the nodes' only with the
    /// Dragon Hand, b0 only with the 2021 phase device.
    static func fittedFrontGears(_ options: ReconstructionOptions) -> [FrontGearing.Gear] {
        FrontGearing.gears.filter { ($0.group != .nodes || options.dragonHand) && ($0.spec.label != "b0" || options.moonPhase == .differential) }
    }

    /// The back plate, the other back gears pale, and for a back dial its scale and pointer.
    static func backFace(_ output: Trains.Output, _ circles: [GearCircle], at moment: Moment, options: ReconstructionOptions) -> [String] {
        let plate = BackLayout.plate
        var lines = [##"<rect x="\##(f(-plate.maxX))" y="\##(f(-plate.maxY))" width="\##(f(plate.maxX - plate.minX))" height="\##(f(plate.maxY - plate.minY))" fill="#f4ecd8" stroke="\##(ink)" stroke-width="0.4"/>"##]
        let inTrain = Set(circles.map(\.label))
        // k1 and k2 ride on the e3/e4 table, so they stand where it has carried them.
        for label in BackLayout.layers.keys.sorted() + ["k1", "k2"] where !inTrain.contains(label) {
            guard let gear = GearSpec.back(label) else { continue }
            lines.append(paleCircle(page(LunarTable.center(of: label, at: moment), .back), gear.pitchRadius))
        }
        if backOutputs.contains(output) {
            switch output {
            case .metonic: lines += LayoutDrawing.drawing(of: BackDialLayout.metonic)
            case .saros: lines += LayoutDrawing.drawing(of: BackDialLayout.saros)
            case .games: lines += LayoutDrawing.drawing(of: BackDialLayout.games)
            case .callippic: lines += LayoutDrawing.drawing(of: BackDialLayout.callippic)
            default: lines += LayoutDrawing.drawing(of: BackDialLayout.exeligmos)
            }
            lines.append(LayoutDrawing.pointer(output, BackDials(at: moment, options: options)))
        }
        return lines
    }

    /// The dial's rings, the other gears on b1 and the Circular Plate pale, and the output's
    /// pointer or ring in red.
    static func frontFace(_ output: Trains.Output, _ circles: [GearCircle], at moment: Moment, options: ReconstructionOptions) -> [String] {
        var lines = [##"<circle cx="0" cy="0" r="\##(f(FrontLayout.dialRadius))" fill="#f4ecd8" stroke="\##(ink)" stroke-width="0.4"/>"##]
        for ring in FrontLayout.rings where ring.innerRadius > 0 {
            lines.append(##"<circle cx="0" cy="0" r="\##(f(ring.innerRadius))" fill="none" stroke="\##(ink)" stroke-width="0.15" stroke-opacity="0.5"/>"##)
        }
        let b1Degrees = MainDrive.angle(at: moment) * 180 / .pi
        let inTrain = Set(circles.map(\.label))
        // Only the gears fitted with these options, as the 3D scene draws them: the nodes' with the
        // Dragon Hand, b0 with the 2021 phase gearing (`FrontGearTrains`, `FrontDial`).
        let fitted = fittedFrontGears(options)
        for gear in fitted.map(\.spec) where !inTrain.contains(gear.label) {
            lines.append(paleCircle(page(FrontGearLayout.center(of: gear.label).turned(b1Degrees), .front), gear.pitchRadius))
        }
        let dials = FrontDials(at: moment, options: options)
        func pointer(_ shape: FrontDialLayout.Pointer, _ direction: Double, both: Bool = false) -> String {
            let o = PlanePoint(x: 0, y: 0)
            return line(page(both ? o.moved(shape.to, clockwiseFromTwelve: direction + 180) : o.moved(shape.from, clockwiseFromTwelve: direction), .front),
                        page(o.moved(shape.to, clockwiseFromTwelve: direction), .front), color: red, width: 0.7, kind: "pointer")
        }
        switch output {
        case .date: lines.append(pointer(FrontDialLayout.datePointer, dials.datePointer))
        case .sun: lines.append(pointer(FrontDialLayout.sunPointer, dials.sunPointer))
        case .moon: lines.append(pointer(FrontDialLayout.moonPointer, dials.moonPointer))
        case .nodes: if let hand = dials.dragonHand { lines.append(pointer(FrontDialLayout.dragonHand, hand, both: true)) }
        default:
            // A planet's ring, outlined, and its stone where it stands.
            guard let planet = Planet.Name(rawValue: output.rawValue), let direction = dials.planets[planet] else { break }
            let ring = FrontLayout.ring(output.rawValue)
            for r in [ring.innerRadius, ring.outerRadius] {
                lines.append(##"<circle class="pointer" cx="0" cy="0" r="\##(f(r))" fill="none" stroke="\##(red)" stroke-width="0.3"/>"##)
            }
            let stone = page(PlanePoint(x: 0, y: 0).moved((ring.innerRadius + ring.outerRadius) / 2, clockwiseFromTwelve: direction), .front)
            lines.append(##"<circle class="pointer" cx="\##(f(stone.x))" cy="\##(f(stone.y))" r="1.2" fill="\##(red)"/>"##)
        }
        return lines
    }

    // MARK: The train's gears

    /// The train's gears on one face: pitch circles and axes, a dashed red line from each pin's
    /// gear to its slot's, and the labels. Labels of gears on one axis go round it in turn (top,
    /// bottom, right, left, then the diagonals), so they don't sit on each other.
    static func trainGears(_ circles: [GearCircle], chain: [Trains.Link]) -> [String] {
        var lines: [String] = []
        for gear in circles {
            let c = page(gear.center, gear.face)
            let dash = gear.isHypothetical ? ##" stroke-dasharray="1.2 0.8""## : ""
            if let axle = gear.axle {
                // Edge on: a bar across the axle, as wide as the gear.
                let a = page(gear.center.moved(gear.radius, clockwiseFromTwelve: axle + 90), gear.face)
                let b = page(gear.center.moved(gear.radius, clockwiseFromTwelve: axle - 90), gear.face)
                lines.append(##"<line class="train-gear" x1="\##(f(a.x))" y1="\##(f(a.y))" x2="\##(f(b.x))" y2="\##(f(b.y))" stroke="\##(bronze)" stroke-width="1.0"\##(dash)/>"##)
            } else {
                lines.append(##"<circle class="train-gear" cx="\##(f(c.x))" cy="\##(f(c.y))" r="\##(f(gear.radius))" fill="none" stroke="\##(bronze)" stroke-width="0.45"\##(dash)/>"##)
            }
            lines.append(##"<circle cx="\##(f(c.x))" cy="\##(f(c.y))" r="0.6" fill="\##(bronze)"/>"##)
        }

        // Pins in slots: from the gear the pin turns with to the slot's gear, or to b1's axis
        // for a follower on the central tubes.
        let table = Dictionary(chain.map { ($0.part, $0) }, uniquingKeysWith: { a, _ in a })
        func gear(of part: String) -> GearCircle? {
            if let circle = circles.first(where: { $0.label == part }) { return circle }
            if case .turnsWith(let source)? = table[part]?.drive { return gear(of: source) }
            return nil
        }
        for link in chain {
            guard case .pinAndSlot(let pin)? = link.drive, let from = gear(of: pin) else { continue }
            let to = circles.first { $0.label == link.part }?.center ?? PlanePoint(x: 0, y: 0)
            let a = page(from.center, from.face), b = page(to, from.face)
            lines.append(##"<line class="pin-and-slot" x1="\##(f(a.x))" y1="\##(f(a.y))" x2="\##(f(b.x))" y2="\##(f(b.y))" stroke="\##(red)" stroke-width="0.3" stroke-dasharray="1 0.7"/>"##)
        }

        // Each label tries the places round its gear in turn (top, bottom, right, left, then the
        // diagonals; page directions, clockwise from the page's 12 o'clock, just outside the
        // circle) and takes the first clear of the labels already placed, biggest gears first.
        let directions = [0.0, 180, 90, 270, 45, 225, 135, 315]
        let size = 2.2
        var placed: [(x: ClosedRange<Double>, y: ClosedRange<Double>)] = []
        for gear in circles.sorted(by: { $0.radius > $1.radius }) {
            let c = page(gear.center, gear.face)
            let reach = gear.radius + 1.6
            // A front gear's name already ends with its teeth ("Mercury 72"): not repeated.
            let text = gear.label.hasSuffix(" \(gear.teeth)") ? gear.label : "\(gear.label) · \(gear.teeth)"
            let halfWidth = Double(text.count) * size * 0.28
            func box(_ degrees: Double) -> (at: (Double, Double), x: ClosedRange<Double>, y: ClosedRange<Double>) {
                let d = degrees * .pi / 180
                let at = (c.x + reach * sin(d), c.y - reach * cos(d) + 0.8)
                return (at, (at.0 - halfWidth)...(at.0 + halfWidth), (at.1 - size * 0.8)...(at.1 + size * 0.2))
            }
            let boxes = directions.map(box)
            let chosen = boxes.first { b in !placed.contains { $0.x.overlaps(b.x) && $0.y.overlaps(b.y) } } ?? boxes[0]
            placed.append((chosen.x, chosen.y))
            let at = chosen.at
            // A white outline drawn first, then the label over it, so lines under it don't hide it.
            let words = LayoutDrawing.escaped(text)
            let place = ##"x="\##(f(at.0))" y="\##(f(at.1))" text-anchor="middle" font-family="Helvetica, Arial, sans-serif" font-size="2.2""##
            lines.append(##"<text \##(place) fill="#ffffff" stroke="#ffffff" stroke-width="0.7">\##(words)</text>"##)
            lines.append(##"<text class="train-label" \##(place) fill="\##(bronze)">\##(words)</text>"##)
        }
        return lines
    }

    // MARK: Drawing primitives, in page millimeters (SVG's y runs down)

    /// A point seen from the face: from the back, left and right swap.
    static func page(_ p: PlanePoint, _ face: Face) -> (x: Double, y: Double) {
        (face == .back ? -p.x : p.x, -p.y)
    }

    static func paleCircle(_ c: (x: Double, y: Double), _ r: Double) -> String {
        ##"<circle class="other-gear" cx="\##(f(c.x))" cy="\##(f(c.y))" r="\##(f(r))" fill="none" stroke="\##(pale)" stroke-width="0.25"/>"##
    }

    static func line(_ a: (x: Double, y: Double), _ b: (x: Double, y: Double), color: String, width: Double, kind: String) -> String {
        ##"<line class="\##(kind)" x1="\##(f(a.x))" y1="\##(f(a.y))" x2="\##(f(b.x))" y2="\##(f(b.y))" stroke="\##(color)" stroke-width="\##(f(width))" stroke-linecap="round"/>"##
    }

    static func text(_ string: String, at p: (Double, Double), size: Double, color: String) -> String {
        ##"<text x="\##(f(p.0))" y="\##(f(p.1))" font-family="Helvetica, Arial, sans-serif" font-size="\##(f(size))" fill="\##(color)">\##(LayoutDrawing.escaped(string))</text>"##
    }

    static func f(_ value: Double) -> String { LayoutDrawing.f(value) }
}
