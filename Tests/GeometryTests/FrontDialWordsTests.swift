import Foundation
@testable import Mechanism
import Testing
@testable import Geometry

/// The front dial's names as engraved, in Greek and in English (step 27h): each sign's name
/// within its sign and each month's within its month, clear of the dividers either side, and
/// within its band of the scale, measured on the letters' real outlines in the font. English
/// names are longer (WATER-POURER for ΥΔΡΟΧΟΟΣ) and have no width limit, so this is what keeps
/// them in their sectors.
@Suite struct FrontDialWordsTests {
    /// The least room between a letter and a divider: half the App's engraving width
    /// (`BackDialPointers.engravingWidth`, 0.25 mm) and a margin.
    static let room = 0.125 + 0.15

    static func points(_ line: Lettering) -> [PlanePoint] {
        LetteringShape.outlines(of: line).flatMap { [$0.outer] + $0.holes }.flatMap { $0 }.map { PlanePoint(x: $0.x, y: $0.y) }
    }

    /// Degrees from `middle` to the point's direction, clockwise from 12 seen from the front.
    static func off(_ p: PlanePoint, from middle: Double) -> Double {
        var off = (atan2(p.x, p.y) * 180 / .pi - middle).truncatingRemainder(dividingBy: 360)
        if off > 180 { off -= 360 } else if off < -180 { off += 360 }
        return off
    }

    /// Every point of `line` within `halfWidth` degrees of its middle, at least `room` from the
    /// sector's edges, and between the radii `band`.
    static func check(_ line: Lettering, halfWidth: Double, band: ClosedRange<Double>) {
        let ps = points(line)
        #expect(!ps.isEmpty)
        for p in ps {
            let r = p.distance(to: .origin)
            let clear = (halfWidth - abs(off(p, from: line.upDegrees))) * .pi / 180 * r
            #expect(clear >= room, "\(line.text): \(clear) mm from its sector's edge")
            #expect(band.contains(r), "\(line.text): at radius \(r), outside \(band)")
        }
    }

    @Test(arguments: LetteringLanguage.allCases)
    func eachSignStaysInItsSign(_ language: LetteringLanguage) {
        let band = FrontLayout.zodiacInner ... FrontDialLayout.boundary - FrontDialLayout.strokeLength
        for sign in FrontDialLayout.signLettering(language) { Self.check(sign, halfWidth: 15, band: band) }
    }

    @Test(arguments: LetteringLanguage.allCases)
    func eachMonthStaysInItsMonth(_ language: LetteringLanguage) {
        let band = FrontDialLayout.boundary + FrontDialLayout.strokeLength ... FrontLayout.dialRadius - FrontDialLayout.ringClearance
        for kind: ReconstructionOptions.CalendarRingKind in [.egyptian365, .lunar354] {
            let starts = FrontDialLayout.monthStarts(kind)
            for (k, month) in FrontDialLayout.monthLettering(kind, language).enumerated() {
                let end = k + 1 < starts.count ? Double(starts[k + 1]) : Double(starts[k] + 30)
                let half = (FrontDialLayout.dayMarkDegrees(end, kind) - FrontDialLayout.dayMarkDegrees(Double(starts[k]), kind)) / 2
                Self.check(month, halfWidth: half, band: band)
            }
        }
    }
}
