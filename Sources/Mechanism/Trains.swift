/// One output's train: every part that turns it, from the crank's knob to its pointer or ring
/// (step 17, docs/features/one-train.md). Worked out from `Connections`, never typed in a second
/// time, so a train can't disagree with the connection audit.
///
/// A part's train is its chain of drives (what turns it, what turns that, back to the knob or a
/// fixed gear) together with what carries it round: the front trains are epicyclic, so the 72 on
/// Mercury's arbor turns because b1 carries it round the fixed 51, and b1 belongs to Mercury's
/// train though nothing meshes with it. So both links are followed: the drive, and the holder
/// when the holder moves. Fixed holders (the plates, the fixed tube) are left out: they hold the
/// train but don't move it. So are bearings, which hold a part on its own axis without carrying
/// it round: the nested tubes on the central axis (Venus's tube turns on Mercury's) and the back
/// shafts (e3 turns on e2's).
///
/// Each part's turns come from the teeth, as exact fractions, in turns for one turn of b1 (one
/// year, 365¼ days), positive clockwise seen from the front (`CLAUDE.md`, "Sign convention").
public enum Trains {
    /// What a train ends in: a pointer, a ring or a sphere.
    public enum Output: String, CaseIterable, Sendable {
        case sun, date, moon, nodes, mercury, venus, mars, jupiter, saturn, metonic, saros, exeligmos, games, callippic

        /// How it reads in the window: "Mars", "Saros dial".
        public var title: String {
            switch self {
            case .sun: "Sun"
            case .date: "Date"
            case .moon: "Moon"
            case .nodes: "Nodes (Dragon Hand)"
            case .mercury, .venus, .mars, .jupiter, .saturn: planet!.title
            case .metonic, .saros, .exeligmos, .games, .callippic: rawValue.prefix(1).uppercased() + rawValue.dropFirst() + " dial"
            }
        }

        /// The parts it ends in; the train is everything they need to move. The Moon's ends in the
        /// Moon pointer and the phase sphere, which bring in the Moon phase cylinder that carries both.
        var ends: [String] {
            switch self {
            case .sun: ["little golden sphere", Connections.sunRays]
            case .date: ["Date pointer"]
            case .moon: ["Moon pointer", "Moon phase sphere"]
            case .nodes: ["Dragon Hand"]
            case .mercury, .venus, .mars, .jupiter, .saturn:
                [Connections.planetPart(planet!, "stone")]
                    + (FrontDialLayout.hasOppositionStone(planet!) ? [Connections.planetPart(planet!, "opposition stone")] : [])
            case .metonic, .saros, .exeligmos, .games, .callippic: [Connections.pointer(rawValue)]
            }
        }

        var planet: Planet.Name? { Planet.Name(rawValue: rawValue) }

        /// Its name, marked when a gear in its train is hypothetical: "Mars (hypothetical)". The
        /// Mac's train picker and the web's One train both show it (step 78).
        public func label(options: ReconstructionOptions) -> String {
            title + (Trains.isHypothetical(self, options: options) ? " (hypothetical)" : "")
        }

        /// Whether it is fitted with these options: the nodes only with the Dragon Hand.
        public func isFitted(_ options: ReconstructionOptions) -> Bool {
            self != .nodes || options.dragonHand
        }
    }

    /// One part of a train, with how fast it turns.
    public struct Link: Sendable, Equatable {
        public let part: String
        /// Its teeth, if it is a gear.
        public let teeth: Int?
        public let drive: Connections.Drive?
        public let heldBy: String?
        /// Turns for one turn of b1 (a year), exactly; nil where nothing drawn drives it.
        public let turnsPerYear: Fraction?
        /// What the turns are measured against, when it isn't the fixed frame: "its own axle"
        /// (the crank's parts, whose axis is across b1's) or "the Moon pointer" (q1 and the phase
        /// sphere, which turn on an axle along the pointer).
        public let relativeTo: String?
        /// Whether the turns are an average: a pin in a slot passes on the turns unevenly, so
        /// every part after one turns at its mean rate, faster and slower by turns.
        public let isMean: Bool
    }

    /// The output's train, crank first, each part after what drives it and what carries it; nil
    /// when the output isn't fitted with these options.
    public static func chain(_ output: Output, options: ReconstructionOptions = .standard) -> [Link]? {
        guard output.isFitted(options) else { return nil }
        let table = connections(options)
        let order = ordered(from: output.ends, table: table)
        var rates = Rates(table: table)
        return order.map { name in
            let entry = table[name]!
            let rate = rates.rate(of: name)
            return Link(part: name, teeth: teeth(of: name), drive: entry.drive, heldBy: entry.heldBy,
                        turnsPerYear: rate?.turns, relativeTo: rate?.relativeTo, isMean: rate?.isMean ?? false)
        }
    }

    /// Whether a gear in the output's train is hypothetical, so the train is (`CLAUDE.md`: a
    /// hypothetical part is labeled so in the app): the planets', the nodes', the true Sun's,
    /// the Callippic dial's and the Moon's, whose phase device takes its turns from b0 or, as a
    /// setting, through Carman & Di Cocco's three gears.
    public static func isHypothetical(_ output: Output, options: ReconstructionOptions = .standard) -> Bool {
        chain(output, options: options)?.contains { $0.teeth != nil && Connections.evidence(of: $0.part) == .hypothetical } ?? false
    }

    /// The names of the parts in the output's train; empty when it isn't fitted.
    public static func parts(_ output: Output, options: ReconstructionOptions = .standard) -> Set<String> {
        guard output.isFitted(options) else { return [] }
        return parts(from: output.ends, table: connections(options))
    }

    /// What one-train view draws: the train's parts, and the shafts and tubes they turn on, so
    /// no gear floats (l1 and l2 joined by arbor l in the Metonic train, the 51 on the fixed
    /// tube). A nested tube turns on the one inside it, so those are followed in to the center.
    /// Only holders are followed, never drives: what else turns on a shaft isn't drawn. The
    /// plates and the case that hold a part (the back plate, the Main Plate under the arbors and the fixed
    /// tube, the sub-plate, the case round the crank's axle) aren't drawn with a train.
    public static func drawn(_ output: Output, options: ReconstructionOptions = .standard) -> Set<String> {
        guard output.isFitted(options) else { return [] }
        let table = connections(options)
        var drawn = parts(from: output.ends, table: table)
        var waiting = Array(drawn)
        while let part = waiting.popLast() {
            guard let holder = table[part]?.heldBy, bearings.contains(holder), drawn.insert(holder).inserted else { continue }
            waiting.append(holder)
        }
        // The bar's forked end is one piece with the bar, named apart only for the exploded
        // view (step 44): nothing is driven by it, so no train's chain reaches it.
        if drawn.contains("mean Sun bar") { drawn.insert(Connections.barFork) }
        // The bridge over k2 keeps it on its stud and carries nothing since the stud holds both
        // gears (step 46): it is drawn with k2, with the lug and e4's ring it stands on, and the
        // piece that closed k2's slot.
        if drawn.contains("k2") { drawn.formUnion(["k2 bridge", "k2 bridge lug", "e4", LunarTable.closingPiece]) }
        // The bridge over d1 keeps it on its arbor and carries nothing (step 47): it comes with d1.
        if drawn.contains("d1") { drawn.formUnion([BridgeOverD1.support, BridgeOverD1.top]) }
        // The block beside k1 and its peg carry nothing known (step 47): they come with e3.
        if drawn.contains("e3") { drawn.formUnion([LunarTable.block, LunarTable.blockPeg]) }
        // The pin across a superior planet's stud end holds nothing either: it comes with its stud.
        for planet in FrontGearing.superiorPlanets where drawn.contains(Connections.planetPart(planet, "stud")) {
            drawn.insert(Connections.planetPart(planet, "stud pin"))
        }
        return drawn
    }

    // MARK: Following the links

    /// Every part's connection with these options, by name.
    static func connections(_ options: ReconstructionOptions) -> [String: Connections.Connection] {
        Dictionary(Connections.all(options).map { ($0.part, $0) }, uniquingKeysWith: { first, _ in first })
    }

    /// The tubes nested on the central axis, and the central arbor at their middle: each turns on
    /// the one inside it.
    static let nestedTubes: Set<String> = Set(
        [FrontGearLayout.Tube.fixed, .meanSun, .nodes, .mercury, .venus].map(Connections.tube)
            + [CircularPlateLayout.Tube.trueSun, .mars, .jupiter, .saturn].map(Connections.tube) + ["central arbor"])

    /// Holders that bear a part on its own axis without carrying it round: the nested tubes, and
    /// the back shafts, which carry their first arbor's gears and let others turn on them (e3 on
    /// e2's shaft). Following one would bring in another train: Venus's Mercury's, the Saros
    /// dial's the Moon's input.
    static let bearings: Set<String> = nestedTubes.union(BackLayout.backShaftAxes.map { Connections.shaft($0.name) })

    /// The holder that carries the part round, if any: one that moves, and not a bearing.
    static func carrier(of entry: Connections.Connection, table: [String: Connections.Connection]) -> String? {
        guard let holder = entry.heldBy, let held = table[holder], !bearings.contains(holder) else { return nil }
        if held.drive == .fixed || held.drive == nil { return nil }
        return holder
    }

    static func parts(from ends: [String], table: [String: Connections.Connection]) -> Set<String> {
        Set(ordered(from: ends, table: table))
    }

    /// The parts the ends need, crank first, one branch at a time (a depth-first walk back from
    /// the ends): each part after what carries it and what drives it, so b1 comes before the gears
    /// it carries round and a fixed gear just before the gear that rolls round it. A holder that
    /// turns with the part it holds (Mercury's pipe with its 72, an arbor with its gear) is part of
    /// the same motion: what carries the holder is visited first, and the holder just after.
    static func ordered(from ends: [String], table: [String: Connections.Connection]) -> [String] {
        var order: [String] = [], seen = Set<String>()
        func visit(_ name: String) {
            guard seen.insert(name).inserted, let entry = table[name] else { return }
            var holder = carrier(of: entry, table: table), turningWithIt: String?
            if let held = holder.flatMap({ table[$0] }), held.drive?.source == name {
                turningWithIt = held.part
                holder = carrier(of: held, table: table)
            }
            if let holder { visit(holder) }
            if let source = entry.drive?.source { visit(source) }
            order.append(name)
            if let turningWithIt { visit(turningWithIt) }
        }
        ends.forEach(visit)
        return order
    }

    // MARK: How fast each part turns

    /// A gear's teeth, from whichever table it is in.
    static func teeth(of label: String) -> Int? {
        if label == "a1" { return Crank.a1.teeth }
        if label == "q1" { return FrontGearing.q1.teeth }
        if let spec = MoonPhaseAnomaly.spec(of: label) { return spec.teeth }
        if let spec = GearSpec.back(label) { return spec.teeth }
        return FrontGearing.gears.first { $0.spec.label == label }?.spec.teeth
    }

    /// Each part's turns, worked out link by link and remembered.
    struct Rates {
        struct Rate {
            let turns: Fraction
            let relativeTo: String?
            let isMean: Bool
        }

        let table: [String: Connections.Connection]
        var known: [String: Rate?] = [:]

        init(table: [String: Connections.Connection]) { self.table = table }

        mutating func rate(of name: String) -> Rate? {
            if let rate = known[name] { return rate }
            let rate = work(name)
            known[name] = rate
            return rate
        }

        private mutating func work(_ name: String) -> Rate? {
            // b1 is the measure: one turn a year. The crank turns 223/48 of a turn for each, about
            // its own axle, across b1's (`Crank`).
            if name == "b1" { return Rate(turns: Fraction(1), relativeTo: nil, isMean: false) }
            if name == "crank knob" { return Rate(turns: Crank.turnsPerB1Turn, relativeTo: "its own axle", isMean: false) }
            guard let entry = table[name], let drive = entry.drive else { return nil }
            switch drive {
            case .fixed: return Rate(turns: Fraction(0), relativeTo: nil, isMean: false)
            case .byHand: return nil
            case .turnsWith(let part): return rate(of: part)
            case .meshesWith(let driver):
                guard let input = rate(of: driver), let a = teeth(of: driver), let b = teeth(of: name) else { return nil }
                // q1 is a crown gear on an axle along the Moon pointer, across b0's axis: it turns
                // by b0's turns relative to the pointer, 20 teeth to 20 (`FrontDial.q1Spin`).
                // Carman & Di Cocco's slot gear meshes it from the other side, so it turns the
                // other way for the same turns (`MoonPhaseAnomaly`).
                if name == "q1", let pointer = rate(of: "Moon pointer") {
                    let side: Int128 = driver == "b0" ? 1 : -1
                    return Rate(turns: (input.turns - pointer.turns) * Fraction(side * Int128(a), Int128(b)), relativeTo: "the Moon pointer",
                                isMean: input.isMean || pointer.isMean)
                }
                // Two gears mesh on axes held still in some frame: relative to that frame the
                // driven gear turns −(a/b) times the driver [F2021-SI §4.1.3].
                let frame = frameTurns(driver: driver, driven: name)
                let turns = frame + (input.turns - frame) * Fraction(-Int128(a), Int128(b))
                return Rate(turns: turns, relativeTo: input.relativeTo, isMean: input.isMean)
            case .pinAndSlot(let pin):
                guard let pinRate = rate(of: pin) else { return nil }
                return Rate(turns: followsOnAverage(name, pin: pinRate.turns), relativeTo: nil, isMean: true)
            }
        }

        /// The frame two meshing gears' axes stand still in. The trains are epicyclic in two
        /// places: every gear on b1's front and on the Circular Plate, carried round by b1 (one
        /// turn a year); and k1 and k2 on the e3/e4 table, carried round by e3. Every other
        /// mesh is between axes fixed in the frame.
        private mutating func frameTurns(driver: String, driven: String) -> Fraction {
            if FrontGearing.gears.contains(where: { $0.spec.label == driven }) { return Fraction(1) }
            // Carman & Di Cocco's pin gear is carried round by the Moon phase cylinder.
            if driven == MoonPhaseAnomaly.pinGear, let cylinder = rate(of: "Moon phase cylinder") { return cylinder.turns }
            if ["k1", "k2"].contains(driver) || ["k1", "k2"].contains(driven) { return BackGearing.e3.rate }
            return Fraction(0)
        }

        /// A slot's mean turns. Where the slot's axis stands inside the pin's circle, close beside
        /// the pin's gear (k2 by k1 [F2006 Fig. 6], each superior planet's slot gear by its pin
        /// gear), it keeps the pin gear's turns on average. A follower on the central axis, with
        /// the pin's gear carried round it on b1 or the Circular Plate (Mercury's, Venus's, the
        /// true Sun's), only swings to and fro about the carrier, so on average it turns with b1.
        private func followsOnAverage(_ name: String, pin: Fraction) -> Fraction {
            guard let holder = table[name]?.heldBy, Trains.nestedTubes.contains(holder) else { return pin }
            return Fraction(1)
        }
    }
}
