#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(WASILibc)
import WASILibc
#endif

/// The planet rings' synodic scale and its index letters, as the 2021 model proposes them
/// [F2021 pp.10–12, Figs. 7, 8]. Hypothetical: "this indexing scheme is not provable, as the
/// beginning of the lines are lost" [F2021 p.10].
///
/// A planet's synodic events (its conjunctions with the Sun, its stations, its greatest
/// elongations, its opposition) each happen when it stands at a characteristic angle from the Sun.
/// So on the planet's ring, which turns with the planet's stone, the Sun pointer stands at the
/// same place at every repeat of the event: "by turning the Mechanism, we can note the Sun's
/// position on the planet's ring for each synodic event" [F2021 p.10]. A stroke is engraved there,
/// with an index letter beside it, A to Ω through the five planets, each pointing to the line of
/// the Front Cover Inscription that describes the event (`FrontCoverInscription`).
///
/// Each mark's place comes from the planet's own gearing, as turning the Mechanism would find it:
/// the station where the ring stops, the greatest elongation where the Sun stands farthest from
/// the stone. The conjunctions are the stone itself, the opposition the small opposition stone.
/// The Sun is the mean Sun the planet's train rides on; the true Sun pointer that reads the scale
/// [F2021 p.10] passes each mark up to its eccentre's 2.39° early or late.
public enum SynodicScale {
    /// A synodic event, in the words of [F2021 Fig. 8].
    public enum Event: String, CaseIterable, Sendable {
        /// Mercury and Venus: beyond the Sun, then evening star, then between the Earth and the Sun,
        /// then morning star.
        case superiorConjunction, greatestEveningElongation, eveningStation
        case inferiorConjunction, greatestMorningElongation, morningStation
        /// Mars, Jupiter and Saturn.
        case conjunction, opposition
    }

    /// One mark of the scale: which planet's ring, which event, its index letter, and the line of
    /// the Front Cover Inscription the letter points to, as the edition numbers it (the cover's
    /// line `line + 6`, `FrontCoverInscription`).
    public struct Mark: Sendable, Equatable {
        public let planet: Planet.Name
        public let event: Event
        public let letter: String
        public let line: Int
    }

    /// The Index Letter Scheme [F2021 Fig. 8]: one Greek alphabet, A to Ω, in the order of the
    /// inscription. Mercury's first three events fall in the lines lost before the edition's line
    /// 1 (the cover's lines 1 to 6, `FrontCoverInscription`), so their letters A, B, Γ index no
    /// surviving line: their line is 0 here. Their events are taken as Venus's section has them,
    /// in the same order (superior conjunction, greatest evening elongation, evening station),
    /// which Fig. 8 implies but doesn't print.
    public static let marks: [Mark] = [
        Mark(planet: .mercury, event: .superiorConjunction, letter: "Α", line: 0),        // inferred from [F2021 Fig. 8]
        Mark(planet: .mercury, event: .greatestEveningElongation, letter: "Β", line: 0),  // inferred from [F2021 Fig. 8]
        Mark(planet: .mercury, event: .eveningStation, letter: "Γ", line: 0),             // inferred from [F2021 Fig. 8]
        Mark(planet: .mercury, event: .inferiorConjunction, letter: "Δ", line: 1),        // [F2021 Fig. 8]
        Mark(planet: .mercury, event: .greatestMorningElongation, letter: "Ε", line: 2),  // [F2021 Fig. 8]
        Mark(planet: .mercury, event: .morningStation, letter: "Ζ", line: 3),             // [F2021 Fig. 8]
        Mark(planet: .venus, event: .superiorConjunction, letter: "Η", line: 7),          // [F2021 Fig. 8]
        Mark(planet: .venus, event: .greatestEveningElongation, letter: "Θ", line: 8),    // [F2021 Fig. 8]
        Mark(planet: .venus, event: .eveningStation, letter: "Ι", line: 9),               // [F2021 Fig. 8]
        Mark(planet: .venus, event: .inferiorConjunction, letter: "Κ", line: 10),         // [F2021 Fig. 8]
        Mark(planet: .venus, event: .greatestMorningElongation, letter: "Λ", line: 11),   // [F2021 Fig. 8]
        Mark(planet: .venus, event: .morningStation, letter: "Μ", line: 12),              // [F2021 Fig. 8]
        Mark(planet: .mars, event: .eveningStation, letter: "Ν", line: 19),               // [F2021 Fig. 8]
        Mark(planet: .mars, event: .conjunction, letter: "Ξ", line: 20),                  // [F2021 Fig. 8]
        Mark(planet: .mars, event: .morningStation, letter: "Ο", line: 21),               // [F2021 Fig. 8]
        Mark(planet: .mars, event: .opposition, letter: "Π", line: 22),                   // [F2021 Fig. 8]
        Mark(planet: .jupiter, event: .eveningStation, letter: "Ρ", line: 27),            // [F2021 Fig. 8]
        Mark(planet: .jupiter, event: .conjunction, letter: "Σ", line: 28),               // [F2021 Fig. 8]
        Mark(planet: .jupiter, event: .morningStation, letter: "Τ", line: 29),            // [F2021 Fig. 8]
        Mark(planet: .jupiter, event: .opposition, letter: "Υ", line: 30),                // [F2021 Fig. 8]
        Mark(planet: .saturn, event: .eveningStation, letter: "Φ", line: 36),             // [F2021 Fig. 8]
        Mark(planet: .saturn, event: .conjunction, letter: "Χ", line: 37),                // [F2021 Fig. 8]
        Mark(planet: .saturn, event: .morningStation, letter: "Ψ", line: 38),             // [F2021 Fig. 8]
        Mark(planet: .saturn, event: .opposition, letter: "Ω", line: 39),                 // [F2021 Fig. 8]
    ]

    /// The marks on one planet's ring, in the inscription's order.
    public static func marks(on planet: Planet.Name) -> [Mark] { marks.filter { $0.planet == planet } }

    /// The synodic angle at which the event happens, degrees, 0 ..< 360 (`Planet.synodicAngle`:
    /// 0 at opposition or inferior conjunction, 180 at conjunction beyond the Sun), from the train's
    /// pin geometry and rate alone.
    ///
    /// With the mean Sun at m and the synodic angle φ, the ring points at m + D(φ), where
    /// D(φ) = atan2(−r sin φ, 1 − r cos φ) and r is the planet's distance in the Earth's
    /// (`Planet.Train.direction`). φ turns k times for each turn of m (k the signed synodic turns a
    /// year). So the ring stands still where 1 + k·D′(φ) = 0, D′(φ) = (r² − r cos φ)/(1 − 2r cos φ + r²),
    /// which gives cos φ = (1 + r² + k r²) / (r (2 + k)). The Sun stands farthest from Mercury or
    /// Venus where D′ = 0: cos φ = r. Of each pair, the event with the planet east of the Sun
    /// (D > 0, an evening star) is at −arccos, the one west of it at +arccos.
    public static func synodicAngle(_ event: Event, of planet: Planet.Name) -> Double {
        let train = Planet.Train.of(planet)
        let r = train.distance, k = train.signedSynodicTurnsPerYear.doubleValue
        let station = acos((1 + r * r + k * r * r) / (r * (2 + k))) * 180 / .pi
        let elongation = acos(r) * 180 / .pi
        return switch event {
        case .superiorConjunction, .conjunction: 180
        case .inferiorConjunction, .opposition: 0
        case .eveningStation: 360 - station
        case .morningStation: station
        case .greatestEveningElongation: 360 - elongation
        case .greatestMorningElongation: elongation
        }
    }

    /// Where the mark stands on its ring, degrees clockwise from the planet's stone seen from the
    /// front, −180 ..< 180 (the opposition 180): where the mean Sun stands on the ring at the event.
    /// The stone stands D(φ) past the mean Sun plus the turn the calibration gave the ring on its
    /// tube (`Planet.Calibration.pointerOffset`), so the Sun stands −D(φ) less that turn from the
    /// stone. The conjunctions are where the Sun meets the stone, the opposition where it meets the
    /// opposition stone, whatever the calibration: their marks are the stones.
    public static func degrees(_ mark: Mark, options: ReconstructionOptions = .standard) -> Double {
        switch mark.event {
        case .superiorConjunction, .inferiorConjunction, .conjunction: return 0
        case .opposition: return 180
        default:
            let train = Planet.Train.of(mark.planet)
            let offset = Planet.Calibration(mark.planet, options).pointerOffset
            let ring = train.direction(meanSun: 0, synodicAngle: synodicAngle(mark.event, of: mark.planet)) + offset
            return Moon.degrees(-ring + 180) - 180
        }
    }

    /// Whether the event is marked by a stone rather than a stroke.
    public static func isAtAStone(_ event: Event) -> Bool {
        [.superiorConjunction, .inferiorConjunction, .conjunction, .opposition].contains(event)
    }

    /// Which side of its mark the letter stands, +1 clockwise, −1 anticlockwise (chosen, step 26c).
    /// A stroke's letter stands on its far side from the stone, so the letters crowd neither the
    /// stone nor each other: the evening events' strokes stand anticlockwise of the stone (the
    /// planet east of the Sun, so the Sun behind it), the morning events' clockwise. At a stone,
    /// the letter stands on the side the Sun pointer goes on to after the event: a superior
    /// conjunction's anticlockwise, as the planet becomes an evening star; the others' clockwise.
    /// So Venus's two conjunctions' letters flank its stone, Η and Κ, as on [F2021 Fig. 7].
    public static func letterSide(_ event: Event) -> Double {
        switch event {
        case .superiorConjunction, .greatestEveningElongation, .eveningStation: -1
        case .inferiorConjunction, .greatestMorningElongation, .morningStation, .conjunction, .opposition: 1
        }
    }

    // MARK: Engraved on the ring

    /// The letters' height: as the zodiac's index letters [IAM2016 §3 (2)].
    public static let letterHeight = ParapegmaInscription.indexLetterHeight  // [IAM2016 §3 (2)]
    /// How far a stroke stops short of its ring's edges, and the room between a letter and the
    /// stroke or stone beside it (chosen, step 26c).
    public static let inset = 0.3  // chosen (step 26c)

    /// A mark's stroke in the mark's own frame (the mark straight up): across its ring, `inset`
    /// short of both edges. Nil for a mark at a stone.
    public static func stroke(_ mark: Mark) -> [PlanePoint]? {
        guard !isAtAStone(mark.event) else { return nil }
        let ring = FrontLayout.ring(mark.planet.rawValue)
        return [PlanePoint.origin.moved(ring.innerRadius + inset, clockwiseFromTwelve: 0),
                PlanePoint.origin.moved(ring.outerRadius - inset, clockwiseFromTwelve: 0)]
    }

    /// A mark's letter in the mark's own frame: on the ring's middle line, where the stones are,
    /// `inset` clear of the stroke (or the stone), on its side (`letterSide`), its top facing out
    /// as the zodiac's names. A letter is taken as wide as it is tall; the scene's tests check the
    /// real outlines' room.
    public static func lettering(_ mark: Mark, strokeWidth: Double) -> Lettering {
        let radius = FrontDialLayout.stoneRadiusOut(mark.planet)
        let beside: Double = switch mark.event {
        case .opposition: FrontDialLayout.oppositionStoneDiameter / 2
        case _ where isAtAStone(mark.event): FrontDialLayout.stoneDiameter / 2
        default: strokeWidth / 2
        }
        let along = beside + inset + letterHeight / 2
        return Lettering(text: mark.letter, around: PlanePoint.origin, radius: radius,
                         clockwiseFromTwelve: letterSide(mark.event) * along / radius * 180 / .pi, height: letterHeight)
    }
}
