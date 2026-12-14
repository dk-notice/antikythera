import Foundation
import Testing
@testable import AntikytheraApp
import Scene
import Mechanism

/// What `--layout` writes: a well-formed SVG of the back face with every axis, both spirals'
/// cells and every pointer.
@Suite struct LayoutDrawingTests {
    let svg = LayoutDrawing.svg(at: CalendarDate(year: -204, month: 8, day: 25, hour: 12)!.moment)

    @Test func drawingIsWellFormedSVG() {
        let parser = XMLParser(data: Data(svg.utf8))
        #expect(parser.parse(), "\(parser.parserError.map { "\($0)" } ?? "")")
    }

    /// Every axis is labeled, each spiral has a divider at every cell boundary but its last, and the five
    /// back pointers are drawn in red.
    @Test func drawingShowsEveryAxisCellAndPointer() {
        for axis in BackLayout.axes {
            #expect(svg.contains(">\(axis.name)</text>"), "axis \(axis.name)")
        }
        func count(_ kind: String) -> Int { svg.components(separatedBy: "class=\"\(kind)\"").count - 1 }
        // Every cell boundary but each spiral's last, at the junction, where the slot runs on into
        // the other spiral and the strip beside it is the other's (`BackDialLayout.isInOwnScale`).
        #expect(count("divider") == 235 + 223)
        #expect(count("pointer") == 5)
        // A line of text for every line of every glyph mark, as the plate engraves them.
        #expect(count("glyph") == EclipseGlyphs.all.flatMap { BackDialLayout.glyphMark($0) }.count)
        #expect(svg.contains(#"text-decoration="overline">Α</text>"#))
        // The skipped-day runs inside the Metonic spiral, and a line for every other inscription.
        #expect(count("skipped-day-divider") == 47)
        #expect(count("inscription") == BackDialLayout.dialInscriptions().count)
        #expect(svg.contains(">ΟΛΥΜΠΙΑ</text>") && svg.contains(">ΙϚ</text>"))
        // The Back Plate Inscription, a text for each surviving letter, the bars as on the plate.
        #expect(count("plate-inscription") == BackPlateInscription.lettering().count)
        #expect(svg.contains(#"class="plate-inscription""#) && svg.contains(#"text-decoration="overline">Π</text>"#))
    }

    /// A gear is starred and dashed as hypothetical by its evidence class, not by being lost:
    /// m3, n1 and n3 are lost but reconstructed (`Evidence.gear`), n2 is hypothetical.
    @Test func hypotheticalMeansTheEvidenceClass() {
        for label in ["m3", "n1", "n3"] { #expect(!svg.contains(">\(label)*</text>"), "\(label)") }
        #expect(svg.contains(">n2*</text>"))
        let saros = TrainDrawing.svg(.saros, at: Epoch.moment, options: .standard) ?? ""
        #expect(!saros.isEmpty && !saros.contains("stroke-dasharray=\"1.2 0.8\""), "the Saros train has no hypothetical gear")
    }
}

/// What `--layout --face front` writes: a well-formed SVG of the front face with every ring, the
/// zodiac's signs, degrees and index letters, the Parapegma, the eight pillars, the Strap and the
/// Date pointer.
@Suite struct FrontLayoutDrawingTests {
    let svg = FrontLayoutDrawing.svg(at: Epoch.moment)

    @Test func drawingIsWellFormedSVG() {
        let parser = XMLParser(data: Data(svg.utf8))
        #expect(parser.parse(), "\(parser.parserError.map { "\($0)" } ?? "")")
    }

    @Test func drawingShowsEveryRingSignPillarAndThePointer() {
        for ring in FrontLayout.rings {
            #expect(svg.contains(">\(ring.name + (ring.isHypothetical ? "*" : ""))</text>"), "ring \(ring.name)")
        }
        for sign in FrontLayoutDrawing.signs {
            #expect(svg.contains(">\(sign)</text>"), "sign \(sign)")
        }
        func count(_ kind: String) -> Int { svg.components(separatedBy: "class=\"\(kind)\"").count - 1 }
        #expect(count("sign-divider") == 12)
        #expect(count("degree") == 360 - 12)
        #expect(count("pillar") == 8)
        #expect(count("strap") == 1)
        #expect(count("pointer") == 1)
        // The gearing on b1's front and on the Circular Plate (step 18).
        #expect(count("front-gear") == FrontGearing.gears.count)
        // The Parapegma, letter by letter (step 26a).
        #expect(count("parapegma") == ParapegmaInscription.lettering().count)
        #expect(count("index-letter") == ParapegmaInscription.indexLetters.count)
    }
}
