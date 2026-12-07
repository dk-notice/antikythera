import Foundation
import Testing
@testable import AntikytheraApp
import Mechanism

/// What `--layout` writes: a well-formed SVG of the back face with every axis, both spirals'
/// cells and every pointer.
@Suite struct LayoutDrawingTests {
    let svg = LayoutDrawing.svg(at: CalendarDate(year: -204, month: 8, day: 25, hour: 12)!.moment)

    @Test func drawingIsWellFormedSVG() {
        let parser = XMLParser(data: Data(svg.utf8))
        #expect(parser.parse(), "\(parser.parserError.map { "\($0)" } ?? "")")
    }

    /// Every axis is labelled, each spiral has a divider at every cell boundary, and the five
    /// back pointers are drawn in red.
    @Test func drawingShowsEveryAxisCellAndPointer() {
        for axis in BackLayout.axes {
            #expect(svg.contains(">\(axis.name)</text>"), "axis \(axis.name)")
        }
        let dividers = svg.components(separatedBy: ##"stroke="#6b5a3a" stroke-width="0.15""##).count - 1
            + svg.components(separatedBy: ##"stroke="#6b5a3a" stroke-width="0.35" stroke-linecap"##).count - 1
        #expect(dividers == (235 + 1) + (223 + 1))
        #expect(svg.components(separatedBy: ##"stroke="#c0261d""##).count - 1 == 5)
    }
}
