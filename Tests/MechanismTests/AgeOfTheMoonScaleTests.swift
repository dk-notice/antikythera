import Foundation
import Testing
@testable import Mechanism

/// The Age of the Moon scale on the true Sun's ring (`AgeOfTheMoonScale`).
@Suite struct AgeOfTheMoonScaleTests {
    /// Thirty strokes a day apart from under the Sun pointer, a day being the mechanism's month
    /// over 360° (12.19°), and the numbers Α to ΚΘ (1 to 29) each halfway between its day's strokes.
    @Test func daysAreTheMechanismsMonthShared() {
        #expect(abs(AgeOfTheMoonScale.dayDegrees - 12.1907) < 1e-4)
        let lines = AgeOfTheMoonScale.lines()
        #expect(lines.count == 30)
        for (day, line) in lines.enumerated() {
            for point in line {
                let direction = Moon.degrees(atan2(point.x, point.y) * 180 / .pi)
                #expect(abs(direction - Moon.degrees(Double(day) * AgeOfTheMoonScale.dayDegrees)) < 1e-9, "day \(day)")
            }
        }
        let numbers = AgeOfTheMoonScale.lettering()
        #expect(numbers.map(\.text).first == "Α" && numbers.map(\.text).last == "ΚΘ" && numbers.count == 29)
        for (k, number) in numbers.enumerated() {
            #expect(abs(number.upDegrees - (Double(k) + 0.5) * AgeOfTheMoonScale.dayDegrees) < 1e-9)
        }
    }

    /// The strokes and numbers stay inside the true Sun's ring, clear of the eclipse limits'
    /// triangles at its outer edge and of the golden sphere's post, which stands under the sphere
    /// on the ring's middle line.
    @Test func scaleStaysInItsPlaceOnTheRing() {
        let ring = FrontLayout.ring("sun")
        let triangles = FrontDialLayout.eclipseLimitTriangles().flatMap { $0 }.map { $0.distance(to: .origin) }.min()!
        let post = FrontDialLayout.sunSphereRadiusOut - FrontDialLayout.sunPointer.width / 2
        let span = AgeOfTheMoonScale.strokeSpan
        #expect(span.lowerBound > ring.innerRadius && span.upperBound < post && span.upperBound < triangles)
        let numbers = AgeOfTheMoonScale.lettering()
        for number in numbers {
            let r = number.radius!
            #expect(r - number.height / 2 > ring.innerRadius && r + number.height / 2 < min(post, triangles), "\(number.text)")
        }
        // Nothing engraved on the ring lies under the Sun's rays, the star round the golden
        // sphere on the ring's middle line (step 42): the strokes' ends but day 0's, which is
        // under the pointer; each numeral's box, a letter's height square for each letter; the
        // eclipse limits' triangles.
        let star = FrontDialLayout.sunRaysOutline()
        func underTheRays(_ point: PlanePoint) -> Bool {
            let p = PlanePoint(x: point.x, y: point.y - FrontDialLayout.sunSphereRadiusOut)
            var inside = false
            for (a, b) in zip(star, star.dropFirst() + [star[0]]) where (a.y > p.y) != (b.y > p.y) {
                if p.x < a.x + (p.y - a.y) / (b.y - a.y) * (b.x - a.x) { inside.toggle() }
            }
            return inside
        }
        #expect(underTheRays(PlanePoint(x: 0, y: FrontDialLayout.sunSphereRadiusOut + FrontDialLayout.sunRaysTip - 0.01)))
        #expect(!underTheRays(PlanePoint(x: 0, y: FrontDialLayout.sunSphereRadiusOut + FrontDialLayout.sunRaysTip + 0.01)))
        for point in AgeOfTheMoonScale.lines().dropFirst().flatMap({ $0 }) + FrontDialLayout.eclipseLimitTriangles().flatMap({ $0 }) {
            #expect(!underTheRays(point), "(\(point.x), \(point.y))")
        }
        for number in numbers {
            let across = number.height / 2 * Double(number.text.count) / number.radius! * 180 / .pi
            for (dr, da) in [(-1.0, -1.0), (-1, 1), (1, -1), (1, 1), (0, 0)] {
                let corner = PlanePoint(x: 0, y: 0).moved(number.radius! + dr * number.height / 2,
                                                        clockwiseFromTwelve: number.upDegrees + da * across)
                #expect(!underTheRays(corner), "\(number.text)")
            }
        }
    }

    /// Run through 124 months, a day at a time from each mean new moon: the Moon pointer reads the
    /// days since it, give or take the true Moon's and the true Sun's swings from their mean places,
    /// arcsin of the pin-and-slot's offset, 6.58°, and Hipparchos's eccentre, 2.39°
    /// ([moon.md](../../docs/features/moon.md), [sun-and-calendar.md](../../docs/features/sun-and-calendar.md)):
    /// at most 8.97° of the ring, 0.74 of a day. Two-sided: those swings must show, at least half a
    /// day at some point, or the pointers have lost the true Moon's or the true Sun's motion.
    @Test func moonPointerReadsTheDaysSinceNewMoon() {
        var worst = 0.0
        let month = LunarRing.monthDays
        for lunation in 0..<124 {
            let newMoon = LunarRing.referenceNewMoon.adding(days: month * Fraction(Int128(lunation)))
            for day in 0..<30 {
                let dials = FrontDials(at: newMoon.adding(days: Fraction(Int128(day))))
                let reading = AgeOfTheMoonScale.reading(dials)
                var off = reading - Double(day)
                if off > month.doubleValue / 2 { off -= month.doubleValue }
                if off < -month.doubleValue / 2 { off += month.doubleValue }
                worst = max(worst, abs(off))
            }
        }
        #expect(worst <= (6.58 + 2.39) / AgeOfTheMoonScale.dayDegrees, "worst \(worst) days")
        #expect(worst >= 0.5, "worst \(worst) days: the true Moon's and Sun's swings don't show")
    }
}
