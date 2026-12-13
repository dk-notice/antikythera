import Foundation
import Testing
@testable import Mechanism

/// The front face's layout (docs/features/layout.md): the rings in the published order, b1 and
/// the Date pointer reading the mean Sun on the zodiac, the pillars on b1's rim, and the plates
/// they carry inside the front plate.
@Suite struct FrontLayoutTests {
    /// Inside out as the 2021 display has them: the Moon, then Mercury, Venus, the true Sun, Mars,
    /// Jupiter, Saturn and the Date [F2021 Fig. 7], then the zodiac and the calendar ring; each
    /// ring starts where the last ends, so none overlaps another.
    @Test func ringsAreInThePublishedOrderWithoutOverlap() {
        #expect(FrontLayout.rings.map(\.name) == ["moon", "mercury", "venus", "sun", "mars", "jupiter", "saturn",
                                                  "date", "zodiac", "calendar"])
        #expect(FrontLayout.rings[0].innerRadius == 0)
        for (inner, outer) in zip(FrontLayout.rings, FrontLayout.rings.dropFirst()) {
            #expect(outer.innerRadius == inner.outerRadius, "\(inner.name) to \(outer.name)")
            #expect(outer.outerRadius > outer.innerRadius + 1.5, "\(outer.name) at least 1.5 mm wide")
        }
        #expect(FrontLayout.rings.last?.outerRadius == 81.0)  // [IAM2016 §1.5 (7)]
    }

    /// The rings with no physical evidence are marked so: the five planets' and the true Sun's,
    /// the whole 2021 display between the Moon and the Date [F2021-SI p.2]. The true Sun's ring
    /// is as hypothetical as its gearing (`Sun`).
    @Test func planetAndTrueSunRingsAreHypothetical() {
        #expect(FrontLayout.rings.filter(\.isHypothetical).map(\.name)
                == ["mercury", "venus", "sun", "mars", "jupiter", "saturn"])
    }

    /// The zodiac and calendar rings keep CE2019's proportions (its zodiac is 1/9.36 of its inner
    /// radius wide [CE2019 n.9]), the holes lie under the calendar ring within IAM2016's 74.0 ± 3 mm,
    /// and the zodiac starts outside the 2021 display's planet rings.
    @Test func zodiacAndCalendarAreFragmentCsProportions() {
        let zodiac = FrontLayout.ring("zodiac"), calendar = FrontLayout.ring("calendar")
        #expect(abs((zodiac.outerRadius - zodiac.innerRadius) / zodiac.innerRadius - 1 / 9.36) < 0.0005)
        #expect(abs(zodiac.innerRadius - 66.54) < 0.01 && abs(calendar.innerRadius - 73.65) < 0.01)
        #expect(FrontLayout.holeCircleRadius > calendar.innerRadius && FrontLayout.holeCircleRadius < calendar.outerRadius)
        #expect(abs(FrontLayout.holeCircleRadius - 74.0) <= 3)  // [IAM2016 §1.5 (7)]
    }

    /// The vernal point stands straight up, so the autumn signs Chelai and Skorpios (180° to 240°)
    /// fall between 6 and 8 o'clock, in the lower left corner Fragment C preserves.
    @Test func chelaiAndSkorpiosFallAtTheLowerLeft() {
        for longitude in stride(from: 180, through: 240, by: 10) {
            let direction = FrontLayout.direction(ofLongitude: Fraction(longitude)).doubleValue
            #expect(direction >= 180 && direction <= 270, "\(longitude)°")
        }
    }

    /// At the epoch b1's Date pointer points at the mean Sun, 46.53° on the zodiac [F2014-SI
    /// Table S5], and it keeps reading the mean Sun, which the back gearing computes on its own
    /// from b1's turns: a quarter year later, 500 BC and AD 2100.
    @Test func datePointerReadsTheMeanSunOnTheZodiac() throws {
        #expect(MainDrive.datePointerDirection(at: Epoch.moment) == Fraction(4653, 100))
        let dates = [Epoch.moment, Epoch.moment.adding(days: Fraction(1461, 16)),
                     try #require(CalendarDate(year: -499, month: 3, day: 1)).moment,
                     try #require(CalendarDate(year: 2100, month: 12, day: 31, hour: 23)).moment]
        for moment in dates {
            let meanSun = BackDials(at: moment).meanSunLongitude
            #expect(MainDrive.datePointerDirection(at: moment) == FrontLayout.direction(ofLongitude: meanSun))
        }
    }

    /// The Date pointer is b1's angle plus the pointer's place on b1: at the epoch b1 has turned
    /// 16.53° from where Fragment A shows it.
    @Test func b1StandsWhereTheDatePointerNeedsIt() {
        let b1Degrees = MainDrive.angle(at: Epoch.moment) * 180 / .pi
        #expect(abs(b1Degrees - 16.53) < 1e-9)
        let quarter = Epoch.moment.adding(days: Fraction(1461, 16))
        let pointer = (MainDrive.angle(at: quarter) * 180 / .pi + FrontLayout.datePointerOnB1.doubleValue)
            .truncatingRemainder(dividingBy: 360)
        #expect(abs(pointer - MainDrive.datePointerDirection(at: quarter).doubleValue) < 1e-9)
    }

    /// The long pillars stand 45° from the spokes and 90° apart [FJ2012 §2.7.2]; every pillar's
    /// outer face is on or inside b1's root circle and its corners inside the tip circle, and its
    /// inner face is on the rim [FJ2012 §2.6], not over the openings between the spokes.
    @Test func pillarsStandOnB1sRim() {
        let spokes = (0..<4).map { GearSpec.b1.firstSpoke * 180 / .pi + 90 * Double($0) }
        for pillar in FrontLayout.longPillars {
            let bearing = atan2(pillar.position.x, pillar.position.y) * 180 / .pi
            let nearest = spokes.map { Self.degreesApart(bearing, $0) }.min() ?? 0
            #expect(abs(nearest - 45) < 1e-9, "\(pillar.name) is \(nearest)° from the nearest spoke")
        }
        for pillar in FrontLayout.longPillars + FrontLayout.shortPillars {
            let r = pillar.position.distance(to: PlanePoint(x: 0, y: 0))
            let outerCorner = ((r + pillar.depth / 2) * (r + pillar.depth / 2) + pillar.width * pillar.width / 4).squareRoot()
            #expect(outerCorner <= GearSpec.b1.tipRadius, "\(pillar.name) on b1")
            #expect(r + pillar.depth / 2 <= GearSpec.b1.rootRadius + 1e-9, "\(pillar.name) inside the root circle")
            #expect(r - pillar.depth / 2 >= GearSpec.b1.rimInnerRadius!, "\(pillar.name) on the rim, not over the openings")
        }
        #expect(FrontLayout.longPillars.allSatisfy { $0.height == 32.0 && $0.isLong })
        #expect(FrontLayout.shortPillars.allSatisfy { $0.height == 20.4 && !$0.isLong })
    }

    /// Each pillar's end is pierced for a retaining pin [F2021-SI §5.2]: the hole lies in the
    /// tenon with its bottom on the front of the plate it holds down [FJ2012 §4.2], with metal
    /// round it; the pin fills the hole and is no wider than the pillar, so it is clear of
    /// whatever the pillar is clear of.
    @Test func retainingPinsLieOnThePlatesInThePillarsEnds() {
        #expect(FrontLayout.pillarPinDiameter == FrontLayout.pillarPinHole, "the pin fills its hole [FJ2012 §4.2]")
        for pillar in FrontLayout.longPillars + FrontLayout.shortPillars {
            let hole = FrontLayout.pillarPinHole
            let plateFront = pillar.shoulderHeight + (pillar.isLong ? FrontLayout.circularPlateThickness : FrontLayout.strapThickness)
            #expect(abs(pillar.pinHoleHeight - hole / 2 - plateFront) < 1e-9, "\(pillar.name): the pin rests on its plate")
            #expect(pillar.pinHoleHeight + hole / 2 < pillar.height - 0.5, "\(pillar.name): metal over the hole")
            #expect(hole < pillar.tenonDepth - 1, "\(pillar.name): metal either side of the hole")
            #expect(pillar.pinLength > pillar.tenonWidth && pillar.pinLength <= pillar.width, "\(pillar.name): the pin shows, inside the pillar's width")
        }
    }

    /// The short pillars come in two pairs on opposite sides, near Spokes B and D, each under the
    /// Strap; the Strap is inclined 11° to those spokes [F2021-SI p.37], its B end turned
    /// anticlockwise towards Spoke A [F2021-SI Fig. S21].
    @Test func shortPillarsCarryTheStrap() {
        let pillars = FrontLayout.shortPillars
        #expect(pillars.count == 4)
        for pillar in pillars {
            let opposite = PlanePoint(x: -pillar.position.x, y: -pillar.position.y)
            #expect(pillars.contains { $0.position.distance(to: opposite) < 1e-9 }, "\(pillar.name) has a twin opposite")
            // Inside the Strap's outline: within half its length along it and half its width across.
            let direction = FrontLayout.strapDirection * .pi / 180
            let along = pillar.position.x * sin(direction) + pillar.position.y * cos(direction)
            let across = pillar.position.x * cos(direction) - pillar.position.y * sin(direction)
            #expect(abs(along) + pillar.depth / 2 <= FrontLayout.strapLength / 2 + 1e-9)
            #expect(abs(across) + pillar.width / 2 <= FrontLayout.strapWidth / 2 + 1e-9)
            // Near a spoke (B at 120° or D at 300°).
            let bearing = atan2(pillar.position.x, pillar.position.y) * 180 / .pi
            let fromSpoke = min(Self.degreesApart(bearing, 120), Self.degreesApart(bearing, 300))
            #expect(fromSpoke < 25, "\(pillar.name) \(fromSpoke)° from its spoke")
        }
        // Each pair's middle is off its spoke, so the pair isn't symmetrical about it [FJ2012 §2.7.3]
        // (how far off, on the CT: `FragmentACTReadingsTests`).
        for pair in [Array(pillars[0..<2]), Array(pillars[2..<4])] {
            let middle = PlanePoint(x: (pair[0].position.x + pair[1].position.x) / 2, y: (pair[0].position.y + pair[1].position.y) / 2)
            let bearing = atan2(middle.x, middle.y) * 180 / .pi
            #expect(min(Self.degreesApart(bearing, 120), Self.degreesApart(bearing, 300)) > 2)
        }
        let spokeB = GearSpec.b1.firstSpoke * 180 / .pi + 90
        #expect(FrontLayout.strapDirection == spokeB - 11)
    }

    /// The Circular Plate covers the long pillars that carry it, and its hole clears the output
    /// tubes; the Strap, the Circular Plate and the dial lie on the Dial Plate at any angle of b1.
    @Test func platesFitTheFrontPlate() {
        for pillar in FrontLayout.longPillars {
            #expect(pillar.position.distance(to: PlanePoint(x: 0, y: 0)) + pillar.depth / 2 <= FrontLayout.circularPlateRadius)
        }
        #expect(FrontLayout.circularPlateHole > 8.8 && FrontLayout.circularPlateHole < FrontLayout.ring("moon").outerRadius)
        let plate = FrontLayout.dialPlate
        let halfSide = min(plate.maxX, plate.maxY)
        #expect(FrontLayout.dialRadius <= halfSide && FrontLayout.circularPlateRadius <= halfSide)
        let strapReach = FrontLayout.strapCorners.map { $0.distance(to: PlanePoint(x: 0, y: 0)) }.max() ?? .infinity
        #expect(strapReach <= halfSide)
        #expect(FrontLayout.upperParapegmaPlate.minY == plate.maxY && FrontLayout.lowerParapegmaPlate.maxY == plate.minY)
    }

    /// The angle between two directions in degrees, 0 ... 180.
    static func degreesApart(_ a: Double, _ b: Double) -> Double {
        let d = abs(a - b).truncatingRemainder(dividingBy: 360)
        return d > 180 ? 360 - d : d
    }
}
