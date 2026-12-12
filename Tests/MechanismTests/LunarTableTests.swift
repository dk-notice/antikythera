import Foundation
import Testing
@testable import Mechanism

/// The Moon's uneven train on the e3/e4 table works as a machine: the pin stays in k2's slot, the
/// meshes stand loose, e6 runs fast and slow by the pin-and-slot's swing, and b3 carries exactly
/// the Moon's longitude.
@Suite struct LunarTableTests {
    /// The epoch, then moments from 500 BC to about AD 2100 at an uneven step, so the anomaly and
    /// the table are caught at many different angles.
    static let moments: [Moment] = [Epoch.moment] + (0..<240).map { k in
        let start = CalendarDate("-499-01-01")!.moment.julianDay
        return Moment(julianDay: start + Fraction(Int128(k) * 3_967_919, 1000))  // about 3,968 days apart
    }

    /// The angle between two directions, radians, in −π ..< π.
    static func apart(_ a: Double, _ b: Double) -> Double {
        let d = (a - b).truncatingRemainder(dividingBy: 2 * .pi)
        return d >= .pi ? d - 2 * .pi : (d < -.pi ? d + 2 * .pi : d)
    }

    /// The pin's center lies on the slot's center line, between its ends, at every moment: the
    /// angles worked out from `PinAndSlot.correction` agree with where the parts actually are.
    @Test func pinStaysInItsSlot() {
        for moment in Self.moments {
            let pin = LunarTable.pin(at: moment), k2 = LunarTable.center(of: "k2", at: moment)
            let direction = LunarTable.slotDirection(at: moment)
            // The slot's unit vector, clockwise from 12 seen from the front.
            let (ux, uy) = (sin(direction), cos(direction))
            let (dx, dy) = (pin.x - k2.x, pin.y - k2.y)
            let along = dx * ux + dy * uy, across = dx * uy - dy * ux
            #expect(abs(across) < 1e-9, "pin \(across) mm off the slot's line at JD \(moment.julianDay.doubleValue)")
            #expect(along - LunarTable.pinRadius > LunarTable.slot.lowerBound
                    && along + LunarTable.pinRadius < LunarTable.slot.upperBound,
                    "pin \(along) mm along the slot at JD \(moment.julianDay.doubleValue)")
        }
    }

    /// k1 and k2 turn on one stepped stud [W2005b p.61]: the step for k2, 1.1 mm off the base's
    /// axis, stands wholly on the base's end, and the base stays inside the circle the pin goes
    /// round on k1.
    @Test func theStudsStepStandsOnItsBase() {
        let offset = LunarTable.k2Distance - LunarTable.k1Distance
        #expect(offset + LunarTable.studStepRadius <= LunarTable.studBaseRadius)
        #expect(LunarTable.studBaseRadius < PinAndSlot.pinDistance.doubleValue - LunarTable.pinRadius)
        // The two steps meet at k1's back face, the base planted in e3.
        #expect(LunarTable.studBaseSpan.lowerBound == LunarTable.studStepSpan.upperBound)
        #expect(BackLayout.span(of: "e3").contains(LunarTable.studBaseSpan.upperBound))
    }

    /// At the epoch the Moon is at apogee: the pin points away from k2's axis, 9.6 + 1.1 mm from it.
    @Test func atTheEpochThePinPointsAwayFromK2() {
        let distance = LunarTable.pin(at: Epoch.moment).distance(to: LunarTable.center(of: "k2", at: Epoch.moment))
        #expect(abs(distance - 10.7) < 1e-9)
    }

    /// k2 stands 1.1 mm from k1 [F2006 Fig. 6]; e5 ~ k1 and k2 ~ e6 stand a little more than
    /// their pitch radii apart, loose as triangular teeth need, at every moment.
    @Test func tableMeshesStandLoose() throws {
        let e = BackLayout.axis("e").position
        for moment in Self.moments.prefix(20) {
            let k1 = LunarTable.center(of: "k1", at: moment), k2 = LunarTable.center(of: "k2", at: moment)
            #expect(abs(k1.distance(to: k2) - 1.1) < 1e-9)
            for (driver, driven) in LunarTable.meshes {
                let a = try #require(GearSpec.back(driver)), b = try #require(GearSpec.back(driven))
                let k = driver == "e5" ? k1 : k2
                let slack = k.distance(to: e) - a.pitchRadius - b.pitchRadius
                #expect(slack > 0.15 && slack < 0.45, "\(driver) ~ \(driven): \(slack) mm beyond the pitch radii")
            }
        }
    }

    /// e6 turns unevenly: against e2, which turns evenly, it runs ahead and falls behind by the
    /// pin-and-slot's whole swing, arcsin(1.1/9.6) ≈ 6.58° either way, within one anomalistic
    /// month (about 27.55 days), and is back where it started after a full anomaly turn.
    @Test func e6RunsFastAndSlowWithinAMonth() {
        // e6 = e2 − correction (on the table): its lead on e2, less the lead at the epoch.
        func lead(_ moment: Moment) -> Double {
            Self.apart(BackGearAngles.angle(of: "e6", at: moment), BackGearAngles.angle(of: "e2", at: moment))
        }
        let start = lead(Epoch.moment)
        let leads = (0...551).map { k in
            lead(Moment(julianDay: Epoch.moment.julianDay + Fraction(Int128(k), 20))) - start
        }
        // One anomalistic month later (e3 − e2 makes 1 turn): back where it started.
        let month = (Fraction(1) / (BackGearing.e3.rate - BackGearing.e2.rate)) * MainDrive.daysPerTurn
        #expect(abs(lead(Moment(julianDay: Epoch.moment.julianDay + month)) - start) < 1e-9)
        let swing = PinAndSlot.largestCorrection
        #expect(abs(leads.max()! - swing) < 0.001 && abs(leads.min()! + swing) < 0.001,
                "e6 leads e2 by \(leads.min()! * 180 / .pi)° to \(leads.max()! * 180 / .pi)°")
    }

    /// b3 carries the Moon to the front: its turn since the epoch is the Moon pointer's, degree for
    /// degree, at every moment. With the pin-and-slot's correction reversed this fails by up to 13°.
    @Test func b3FollowsTheMoonsLongitude() {
        let b3AtEpoch = BackGearAngles.angle(of: "b3", at: Epoch.moment)
        let moonAtEpoch = Moon(at: Epoch.moment).longitude
        for moment in Self.moments {
            let b3 = Self.apart(BackGearAngles.angle(of: "b3", at: moment), b3AtEpoch) * 180 / .pi
            let moon = Self.apart((Moon(at: moment).longitude - moonAtEpoch) * .pi / 180, 0) * 180 / .pi
            #expect(abs(b3 - moon) < 1e-7, "b3 \(b3)°, Moon \(moon)° at JD \(moment.julianDay.doubleValue)")
        }
    }

    /// e1 is fixed to e6's arbor, and b3 has equal teeth to e1, so b3 turns as far as e1 the
    /// other way.
    @Test func e1TurnsWithE6AndB3AgainstIt() {
        let e1Start = BackGearAngles.angle(of: "e1", at: Epoch.moment)
        let e6Start = BackGearAngles.angle(of: "e6", at: Epoch.moment)
        let b3Start = BackGearAngles.angle(of: "b3", at: Epoch.moment)
        for moment in Self.moments.prefix(40) {
            let e1 = Self.apart(BackGearAngles.angle(of: "e1", at: moment), e1Start)
            let e6 = Self.apart(BackGearAngles.angle(of: "e6", at: moment), e6Start)
            let b3 = Self.apart(BackGearAngles.angle(of: "b3", at: moment), b3Start)
            #expect(abs(Self.apart(e1, e6)) < 1e-9 && abs(Self.apart(b3, -e1)) < 1e-9)
        }
    }
}
