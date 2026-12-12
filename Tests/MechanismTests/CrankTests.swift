import Foundation
import Testing
@testable import Mechanism

/// The crank: a1 turns 223/48 times per turn of b1, exactly; a turn of the crank is 48/223 of
/// b1's 365¼ days; a1's teeth stay meshed with b1's; and a1 clears everything turning on b1.
@Suite struct CrankTests {
    static let origin = PlanePoint(x: 0, y: 0)

    @Test func turnsAsTheTeethSay() {
        // One year of b1, 1461/4 days, is exactly 223/48 turns of a1.
        let later = Epoch.moment.adding(days: Fraction(1461, 4))
        #expect(Crank.turns(at: later) - Crank.turns(at: Epoch.moment) == Fraction(223, 48))
        #expect(Crank.turnsSinceEpoch(at: Epoch.moment) == Fraction(0))
        #expect(Crank.turnsSinceEpoch(at: later) == Fraction(223, 48))
    }

    /// One turn is 17532/223 days, about 78.62 [J2017 p.54: "about 78 days"].
    @Test func oneTurnIsAbout78Days() {
        #expect(Crank.daysPerTurn == Fraction(17532, 223))
        #expect(abs(Crank.daysPerTurn.doubleValue - 78.62) < 0.01)
        let moment = CalendarDate("-204-05-12T13:21")!.moment
        let turned = Crank.moment(moment, turnedBy: Fraction(1))
        #expect(Crank.turnsSinceEpoch(at: turned) - Crank.turnsSinceEpoch(at: moment) == Fraction(1))
        #expect(Crank.moment(turned, turnedBy: Fraction(-1)) == moment)
    }

    /// The angle stays in 0 ..< 2π before the epoch and 2,300 years after it.
    @Test func angleStaysInOneTurn() {
        for days in [-100_000, -1, 0, 1, 840_000] {
            let angle = Crank.angle(at: Epoch.moment.adding(days: Fraction(days)))
            #expect(angle >= 0 && angle < 2 * .pi)
        }
    }

    /// Where the teeth meet, at 3 o'clock, a tip of a1 sits in a gap of b1 at every moment: b1's
    /// teeth there stand at 223 × (¼ − b1's turns) teeth from a tip, a1's at 48 × its turns. The
    /// two move by the same number of teeth, so their sum is fixed; a1's tip is in b1's gap when
    /// that sum is a half from a whole number.
    @Test func teethStayMeshed() {
        for days: Int128 in [-91_250, -3, 0, 17, 365, 812_345] {
            let moment = Epoch.moment.adding(days: Fraction(days, 7))
            let b1 = MainDrive.turnsAtEpoch + MainDrive.turns(at: moment)
            let sum = Fraction(223) * (Fraction(1, 4) - b1) + Fraction(48) * Crank.turns(at: moment)
            #expect(sum.fractionalPart == Fraction(1, 2), "at \(days)/7 days: \(sum)")
        }
    }

    /// a1's teeth reach b1's teeth but not its root: they sit between b1's root and tip circles,
    /// and a1's disc stands outside b1's tips.
    @Test func a1MeetsB1sTeeth() {
        let b1 = GearSpec.b1
        #expect(Crank.tipsOut > b1.rootRadius && Crank.tipsOut < b1.tipRadius)
        #expect(Crank.a1Center.out - Crank.a1.thickness / 2 > b1.tipRadius)
        // The band's middle meets b1's middle plane.
        #expect(Crank.a1Center.front - Crank.a1.pitchRadius == 0)
        // b1's thickness covers the band where the teeth meet.
        #expect(Crank.a1.tipRadius - Crank.a1.pitchRadius < b1.thickness / 2)
        // The block stands outside b1's tips by the band's height (step 46), and its socket,
        // corner to corner, is inside the toothed band and no wider than the axle it is filed from.
        #expect(Crank.socketSpan.lowerBound == Crank.tipsOut + Crank.bandHeight)
        let corner = (Crank.socket.short * Crank.socket.short + Crank.socket.long * Crank.socket.long).squareRoot() / 2
        #expect(corner < Crank.a1.rootRadius && corner <= Crank.axleRadius)
    }

    /// Everything on b1's front reaches less far from its axis than a1's tips stand, so it passes
    /// a1 as b1 turns: the long pillars' outer corners, and every gear, disk, arbor, bar and plate
    /// between b1 and the top of a1. a1 also stays below the Circular Plate.
    @Test func a1ClearsWhatTurnsOnB1() {
        let top = Crank.a1Center.front + Crank.a1.tipRadius
        #expect(top < CircularPlateLayout.plateBack, "a1's top \(top) against the plate at \(CircularPlateLayout.plateBack)")
        for pillar in FrontLayout.longPillars + FrontLayout.shortPillars {
            let middle = pillar.position.distance(to: Self.origin)
            let corner = ((middle + pillar.depth / 2) * (middle + pillar.depth / 2) + pillar.width * pillar.width / 4).squareRoot()
            #expect(corner < Crank.tipsOut, "pillar \(pillar.name) reaches \(corner)")
        }
        let parts = FrontGearLayoutTests.parts(at: Epoch.moment) + CircularPlateLayoutTests.parts(at: Epoch.moment)
        for part in parts where !part.name.hasPrefix("pillar") && !part.name.hasPrefix("tenon") && part.depth.lowerBound < top {
            #expect(Self.reach(part.footprint) < Crank.tipsOut, "\(part.name) reaches \(Self.reach(part.footprint))")
        }
    }

    /// How far a footprint reaches from b1's axis.
    static func reach(_ footprint: FrontGearLayoutTests.Footprint) -> Double {
        switch footprint {
        case .circle(let c, let r): c.distance(to: origin) + r
        case .bar(let a, let b, let half): max(a.distance(to: origin), b.distance(to: origin)) + half
        case .taper(let a, let s, let b, let t): max(a.distance(to: origin) + s, b.distance(to: origin) + t)
        }
    }
}
