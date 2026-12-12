import Foundation
import Testing
@testable import Mechanism

/// The Circular Plate's gearing fits: the true Sun's 56 on its spoke, the front layer and the
/// sub-plate between the plate and the Front Plate, five layers between the Strap and the plate,
/// the pin in its follower's slot, and no part touching another it isn't meant to, at any date.
@Suite struct CircularPlateLayoutTests {
    typealias Part = FrontGearLayoutTests.Part
    static let origin = PlanePoint(x: 0, y: 0)

    /// The true Sun's 56 stands 41.2 mm out, measured on F2021 Fig. 6a, on Spoke D's line, as the
    /// 2021 model lines its outputs up with the spokes [F2021-SI p.51]; the 52 between it and the
    /// fixed 56, clockwise of it as Fig. 6a draws it.
    @Test func trueSunGearStandsOnSpokeD() {
        let p = FrontGearLayout.center(of: "true Sun 56")
        #expect(abs(p.distance(to: Self.origin) - 41.2) < 1e-9)
        #expect(abs(FrontGearAngles.direction(of: p) - FrontGearLayout.spokeDirection(3).truncatingRemainder(dividingBy: 360)) < 1e-9)
        let ahead = FrontGearAngles.direction(of: FrontGearLayout.center(of: "gear 52")) - FrontGearAngles.direction(of: p)
        #expect(ahead > 0 && ahead < 90, "52 is \(ahead)° from the true Sun's 56")
    }

    /// The 64 where it meshes the fixed 56, 136° anticlockwise of the true Sun's 56 as measured on
    /// F2021 Fig. 6a; each slot gear on its spoke, Mars C, Jupiter B, Saturn A, anticlockwise from
    /// the true Sun seen from the front [F2021-SI p.51]; each pin gear the offset o from it
    /// [F2021-SI Table S9].
    @Test func superiorGearsStandOnTheirSpokes() {
        let p64 = FrontGearLayout.center(of: "gear 64")
        #expect(abs(p64.distance(to: Self.origin) - 30.25) < 1e-9)
        let behind = FrontGearAngles.direction(of: FrontGearLayout.center(of: "true Sun 56")) - FrontGearAngles.direction(of: p64)
        #expect(abs(behind - 136) < 1e-9)
        for (planet, spoke) in [(Planet.Name.mars, 2), (.jupiter, 1), (.saturn, 0)] {
            let t = FrontGearing.superiorTrain(planet)
            let slot = FrontGearLayout.center(of: t.slotGear), pinGear = FrontGearLayout.center(of: t.pinGear)
            #expect(abs(FrontGearAngles.direction(of: slot) - FrontGearLayout.spokeDirection(spoke).truncatingRemainder(dividingBy: 360)) < 1e-9)
            #expect(abs(slot.distance(to: pinGear) - Planet.Train.of(planet).baseDistance) < 1e-9, "\(planet)")  // [F2021-SI Table S9]
            // Straight out along the spoke, Jupiter's too [F2021-SI Fig. S23a] (owner, 2026-12-11).
            #expect(abs(FrontGearAngles.direction(of: PlanePoint(x: pinGear.x - slot.x, y: pinGear.y - slot.y))
                        - FrontGearLayout.spokeDirection(spoke).truncatingRemainder(dividingBy: 360)) < 1e-9, "\(planet)")
            #expect(FrontGearLayout.center(of: t.third) == FrontGearLayout.center(of: t.second))
        }
    }

    /// The layers follow the 2021 model as far as it is known (step 39): from the true Sun's
    /// follower the outputs run Mars, Jupiter, Saturn [F2021-SI §6.2.3], and each slot gear is on
    /// the Strap's side of its pin gear [F2021 Fig. 6b; Supplementary Video S1]. Every module is
    /// inside the surviving gears' range, 0.42 to 0.58 [F2021-SI Table S8].
    @Test func superiorLayersFollowThe2021OrderAtSurvivingSizes() {
        let layout = CircularPlateLayout.self
        #expect(layout.followerLayer < layout.slotLayer(.mars))
        #expect(layout.slotLayer(.mars) < layout.slotLayer(.jupiter) && layout.slotLayer(.jupiter) < layout.slotLayer(.saturn))
        for planet in FrontGearing.superiorPlanets {
            #expect(layout.slotLayer(planet) < layout.pinLayer(planet), "\(planet)")
            #expect(layout.pinGearIsOnHub(planet), "\(planet)")
            let t = FrontGearing.superiorTrain(planet)
            for label in [t.third, t.idler, t.pinGear, t.slotGear, t.output] {
                let module = FrontGearing.gear(label).spec.module
                #expect((0.42...0.58).contains(module), "\(label) at module \(module)")  // [F2021-SI Table S8]
            }
        }
    }

    /// The plate's central hole is Freeth & Jones's, 40.0 mm across [FJ2012 §4.2.2], and every
    /// arbor and stud planted in the plate stands on its metal, outside the hole: the hole was 18
    /// mm across until step 50, so a part planted inside 20 mm would now float.
    @Test func everythingPlantedInThePlateStandsOutsideItsHole() {
        #expect(FrontLayout.circularPlateHole * 2 == 40.0)
        var planted: [(name: String, axis: PlanePoint, radius: Double)] = [
            ("gear 52", CircularPlateLayout.axis52, FrontGearLayout.arborRadius),
            ("true Sun 56", CircularPlateLayout.trueSunAxis, FrontGearLayout.arborRadius),
            ("gear 64", CircularPlateLayout.axis64, FrontGearLayout.arborRadius),
        ]
        for planet in FrontGearing.superiorPlanets {
            planted.append(("\(planet)'s idler", CircularPlateLayout.idlerAxis(planet), FrontGearLayout.arborRadius))
            let hub = CircularPlateLayout.pinGearIsOnHub(planet) ? CircularPlateLayout.pinGearAxis(planet) : CircularPlateLayout.slotAxis(planet)
            planted.append(("\(planet)'s stud hub", hub, CircularPlateLayout.studHubRadius(planet)))
        }
        for part in planted {
            let inner = part.axis.distance(to: Self.origin) - part.radius
            #expect(inner > FrontLayout.circularPlateHole + 0.5, "\(part.name) reaches \(inner) mm from the axis")
        }
    }

    /// Each superior planet's pin stays in its slot gear's slot, at least 0.1 mm short of either
    /// end: Freeth & Jones's slots are their pin's travel and 0.2 mm [FJ2012 §4.2.4].
    @Test func superiorPinsStayInTheirSlots() {
        for planet in FrontGearing.superiorPlanets {
            let t = FrontGearing.superiorTrain(planet), slot = CircularPlateLayout.slot(planet)
            for moment in FrontGearLayoutTests.moments {
                let pin = FrontGearAngles.superiorPin(planet, at: moment)
                let axis = FrontGearAngles.center(of: t.slotGear, at: moment)
                let r = pin.distance(to: axis)
                let spare = FrontGearLayout.slotEndClearance - 1e-9
                #expect(r - FrontGearLayout.pinRadius >= slot.lowerBound + spare && r + FrontGearLayout.pinRadius <= slot.upperBound - spare,
                        "\(planet)'s pin at \(r) mm, outside the slot")
                // The slot points at the pin.
                let slotAngle = FrontGearAngles.angle(of: t.slotGear, at: moment)
                let toPin = atan2(pin.x - axis.x, pin.y - axis.y)
                let off = abs(remainder(slotAngle - toPin, 2 * .pi))
                #expect(off < 1e-9)
            }
            // The pin stands inside its gear's root circle.
            #expect(Planet.Train.of(planet).pinDistance <= FrontGearing.gear(t.pinGear).spec.rootRadius, "\(planet)")
            // The slot stays inside the slot gear's teeth, clear of its stud or hub.
            let spec = FrontGearing.gear(t.slotGear).spec
            #expect(slot.upperBound < spec.rootRadius, "\(planet)")
            let center = CircularPlateLayout.pinGearIsOnHub(planet) ? FrontGearLayout.arborRadius : CircularPlateLayout.studHubRadius(planet)
            #expect(slot.lowerBound > center, "\(planet)")
        }
    }

    /// In front of the plate: a gap, the gear layer, then the sub-plate against the Front Plate's
    /// back face. Behind it: five layers in the 9.7 mm from the Strap [F2021-SI §6.2.2], at least
    /// 0.15 mm apart.
    @Test func layersFitAroundThePlate() {
        let gearBottom = CircularPlateLayout.frontLayerMiddle - FrontGearing.fixed56.thickness / 2
        #expect(gearBottom > CircularPlateLayout.plateFront + 0.15)
        #expect(CircularPlateLayout.subPlateSpan.lowerBound >= CircularPlateLayout.frontLayerMiddle + FrontGearing.fixed56.thickness / 2)
        #expect(CircularPlateLayout.subPlateSpan.upperBound - CircularPlateLayout.subPlateSpan.lowerBound >= 1.0)
        #expect(abs(CircularPlateLayout.plateBack - CircularPlateLayout.strapFront - 9.7) < 1e-9)  // [F2021-SI §6.2.2]
        #expect(CircularPlateLayout.layerGap >= 0.15, "gap \(CircularPlateLayout.layerGap)")
        #expect(CircularPlateLayout.layerMiddle(5) + 0.65 < CircularPlateLayout.plateBack)
    }

    /// The sub-plate is held (step 8e): its bar overlaps it and lies against the Front Plate's
    /// back face, reaching past the Dial Plate's cutout to rivets on solid plate, beyond b1's
    /// teeth and the Circular Plate; it passes a gap over the long pillars' tops, the only parts
    /// turning below it that far out. The fixed 56's rivet heads stay a gap clear of the plate.
    @Test func subPlateIsHeldByItsBar() {
        let layout = CircularPlateLayout.self
        #expect(layout.subPlateBarReach.lowerBound < layout.subPlateRadius)
        #expect(layout.subPlateBarSpan.upperBound == layout.subPlateSpan.upperBound)
        #expect(abs(layout.subPlateBarSpan.upperBound - (FrontLayout.plateMiddle - FrontLayout.plateThickness / 2)) < 1e-9)
        #expect(layout.subPlateBarSpan.upperBound - layout.subPlateBarSpan.lowerBound >= 0.5)
        for pillar in FrontLayout.longPillars {
            #expect(layout.subPlateBarSpan.lowerBound - (FrontGearLayout.b1Front + pillar.height) >= CircularPlateLayout.gap - 1e-9)
        }
        for rivet in layout.subPlateBarRivets {
            let r = rivet.distance(to: Self.origin), head = layout.rivetHeadDiameter / 2
            #expect(r - head > FrontLayout.dialPlateHole, "the rivet is on the plate, past the cutout")
            #expect(r - head > GearSpec.b1.tipRadius && r - head > FrontLayout.circularPlateRadius)
            #expect(r + head < layout.subPlateBarReach.upperBound)
            let across = abs(FrontGearAngles.direction(of: rivet) - layout.subPlateBarDirection) * .pi / 180 * r
            #expect(across + head < layout.subPlateBarWidth / 2, "the rivet is on the bar")
        }
        let fixed56Back = layout.fixed56Back
        #expect(fixed56Back - layout.rivetHeadHeight - layout.plateFront >= 0.1)
        for rivet in layout.fixed56Rivets {
            let r = rivet.distance(to: Self.origin), head = layout.rivetHeadDiameter / 2
            #expect(r - head > layout.boreRadius && r + head < FrontGearing.fixed56.rootRadius)
        }
    }

    /// The pin stays inside the follower's slot, and the follower within asin(1/24), 2.39°, of its
    /// gear's direction, on Spoke D's line.
    @Test func pinStaysInItsSlot() {
        let follower = CircularPlateLayout.follower
        for moment in FrontGearLayoutTests.moments {
            let r = FrontGearAngles.trueSunPin(at: moment).distance(to: Self.origin)
            #expect(follower.slot.contains(r), "the true Sun's pin at \(r) mm, outside the slot")
            let gear = FrontGearAngles.direction(of: FrontGearAngles.center(of: "true Sun 56", at: moment))
            let off = abs(FrontGearAngles.trueSunFollower(at: moment) - gear).truncatingRemainder(dividingBy: 360)
            #expect(min(off, 360 - off) <= asin(1.0 / 24) * 180 / .pi + 1e-9)
        }
        #expect(abs(CircularPlateLayout.trueSunPinDistance - 41.2 / 24) < 1e-9)  // [Almagest III.4]
    }

    static func layerSpan(_ middle: Double, _ thickness: Double) -> ClosedRange<Double> {
        (middle - thickness / 2)...(middle + thickness / 2)
    }

    /// Every part in front of the Strap at `moment`, on b1 unturned (the plate itself is crossed
    /// on purpose by the arbors and tubes, so it is left out).
    static func parts(at moment: Moment) -> [Part] {
        let b1 = MainDrive.angle(at: moment) * 180 / .pi
        let layout = CircularPlateLayout.self
        var parts: [Part] = FrontGearing.gears.filter(\.group.isOnCircularPlate).map { gear in
            let c = FrontGearLayout.center(of: gear.spec.label)
            return Part(name: gear.spec.label, footprint: .circle(c, gear.spec.tipRadius),
                        depth: layerSpan(FrontGearLayout.middle(ofGear: gear.spec.label), gear.spec.thickness), isCentral: c == origin)
        }
        parts += layout.arbors.map {
            Part(name: "arbor \($0.name)", footprint: .circle($0.position, layout.radius(of: $0)), depth: $0.span)
        }
        // Mercury's arbors come through the Strap (step 38): their ends stand among these parts.
        parts += FrontGearLayout.arbors.filter { $0.span.upperBound > layout.strapFront }.map {
            Part(name: "arbor \($0.name)'s end", footprint: .circle($0.position, FrontGearLayout.radius(ofArbor: $0.name)),
                 depth: layout.strapFront...$0.span.upperBound)
        }
        for planet in FrontGearing.superiorPlanets {
            let pin = FrontGearAngles.superiorPin(planet, at: moment).turned(-b1)
            parts.append(Part(name: "pin \(planet)", footprint: .circle(pin, FrontGearLayout.pinRadius), depth: layout.pinSpan(planet)))
        }
        // The pin across each stud's end, in the gap past the stud's gear (step 46).
        for planet in FrontGearing.superiorPlanets {
            let axis = layout.studAxis(planet), direction = layout.studPinDirection(planet), z = layout.studPinMiddle(planet)
            parts.append(Part(name: "stud pin \(planet)",
                              footprint: .bar(axis.moved(-layout.studPinLength / 2, clockwiseFromTwelve: direction),
                                              axis.moved(layout.studPinLength / 2, clockwiseFromTwelve: direction), layout.studPinRadius),
                              depth: (z - layout.studPinRadius)...(z + layout.studPinRadius)))
        }
        parts.append(Part(name: "Sub-Plate", footprint: .circle(origin, layout.subPlateRadius), depth: layout.subPlateSpan, isCentral: true))
        // The sub-plate's bar and the rivets stand still while b1 turns: in b1's frame they go round backwards.
        let bar = layout.subPlateBarDirection - b1
        parts.append(Part(name: "Sub-Plate bar", footprint: .bar(origin.moved(layout.subPlateBarReach.lowerBound, clockwiseFromTwelve: bar),
                                                                 origin.moved(layout.subPlateBarReach.upperBound, clockwiseFromTwelve: bar),
                                                                 layout.subPlateBarWidth / 2),
                          depth: layout.subPlateBarSpan))
        for (k, rivet) in layout.subPlateBarRivets.enumerated() {
            parts.append(Part(name: "bar rivet \(k)", footprint: .circle(rivet.turned(-b1), layout.rivetHeadDiameter / 2),
                              depth: (layout.subPlateBarSpan.lowerBound - layout.rivetHeadHeight)...layout.subPlateBarSpan.lowerBound))
        }
        let fixed56Back = layout.fixed56Back
        for (k, rivet) in layout.fixed56Rivets.enumerated() {
            parts.append(Part(name: "56 rivet \(k)", footprint: .circle(rivet.turned(-b1), layout.rivetHeadDiameter / 2),
                              depth: (fixed56Back - layout.rivetHeadHeight)...fixed56Back))
        }
        let crank = layerSpan(layout.layerMiddle(layout.crankLayer), layout.crankThickness)
        let followerDepth = layerSpan(layout.layerMiddle(layout.followerLayer), layout.followerThickness)
        parts.append(Part(name: "crank", footprint: .circle(FrontGearLayout.center(of: "true Sun 56"), layout.crankRadius), depth: crank))
        parts.append(Part(name: "pin", footprint: .circle(FrontGearAngles.trueSunPin(at: moment).turned(-b1), FrontGearLayout.pinRadius),
                          depth: followerDepth.lowerBound...crank.lowerBound))
        let follower = layout.follower, direction = FrontGearAngles.trueSunFollower(at: moment) - b1
        parts.append(Part(name: "follower", footprint: .bar(origin.moved(follower.hubRadius, clockwiseFromTwelve: direction),
                                                            origin.moved(follower.length, clockwiseFromTwelve: direction), follower.width / 2),
                          depth: followerDepth))
        parts.append(Part(name: "follower hub", footprint: .circle(origin, follower.hubRadius), depth: followerDepth, isCentral: true))
        let top = FrontLayout.plateMiddle
        for tube in CircularPlateLayout.Tube.allCases {
            parts.append(Part(name: "tube \(tube)", footprint: .circle(origin, layout.tubeRadius(tube)),
                              depth: layout.tubeStart(tube)...top, isCentral: true))
        }
        for tube in [FrontGearLayout.Tube.mercury, .venus] {
            parts.append(Part(name: "tube \(tube)", footprint: .circle(origin, FrontGearLayout.tubeRadius(tube)),
                              depth: layout.strapFront...top, isCentral: true))
        }
        // The short pillars' tenons stand above the Strap, into the first layers behind the plate.
        for pillar in FrontLayout.shortPillars {
            let body = (pillar.width * pillar.width + pillar.depth * pillar.depth).squareRoot() / 2
            parts.append(Part(name: "tenon \(pillar.name)", footprint: .circle(pillar.position, body / 2),
                              depth: layout.strapFront...(FrontGearLayout.b1Front + pillar.height)))
        }
        for pillar in FrontLayout.longPillars {
            let body = (pillar.width * pillar.width + pillar.depth * pillar.depth).squareRoot() / 2
            parts.append(Part(name: "pillar \(pillar.name)", footprint: .circle(pillar.position, body),
                              depth: FrontGearLayout.b1Front...(FrontGearLayout.b1Front + pillar.shoulderHeight)))
            parts.append(Part(name: "tenon \(pillar.name)", footprint: .circle(pillar.position, body / 2),
                              depth: (FrontGearLayout.b1Front + pillar.shoulderHeight)...(FrontGearLayout.b1Front + pillar.height)))
        }
        // Each pillar's retaining pin lies across its tenon, just in front of its plate, and
        // reaches past the tenon either side (step 36).
        for pillar in FrontLayout.shortPillars + FrontLayout.longPillars {
            let across = FrontGearAngles.direction(of: pillar.position) + 90
            let radius = FrontLayout.pillarPinDiameter / 2, reach = pillar.pinLength / 2 - radius
            let middle = FrontGearLayout.b1Front + pillar.pinHoleHeight
            parts.append(Part(name: "pin \(pillar.name)",
                              footprint: .bar(pillar.position.moved(-reach, clockwiseFromTwelve: across),
                                              pillar.position.moved(reach, clockwiseFromTwelve: across), radius),
                              depth: (middle - radius)...(middle + radius)))
        }
        return parts
    }

    /// Meshing gears; a gear on its arbor; a pillar's retaining pin through its tenon; the crank on
    /// the 56's arbor and the pin on the crank;
    /// the pin in the follower's slot; the follower on its tube; the fixed 56 riveted to the
    /// sub-plate; nested tubes; a tube through a central part's bore.
    static func touchOnPurpose(_ a: Part, _ b: Part) -> Bool {
        let names = Set([a.name, b.name])
        if FrontGearing.meshes.contains(where: { names == [$0.driver, $0.driven] }) { return true }
        let pairs: [Set<String>] = [["gear 52", "arbor gear 52"], ["gear 64", "arbor gear 64"], ["true Sun 56", "arbor true Sun 56"], ["crank", "arbor true Sun 56"],
                                    ["crank", "pin"], ["pin", "follower"], ["follower", "follower hub"], ["follower", "tube trueSun"],
                                    ["follower hub", "tube trueSun"], ["fixed gear 56", "Sub-Plate"], ["pillar long 1", "tenon long 1"],
                                    ["pillar long 2", "tenon long 2"], ["pillar long 3", "tenon long 3"], ["pillar long 4", "tenon long 4"]]
        if pairs.contains(names) { return true }
        if let pin = names.first(where: { $0.hasPrefix("pin ") && $0 != "pin" }), names.contains("tenon " + pin.dropFirst(4)) { return true }
        if names == ["Sub-Plate", "Sub-Plate bar"] { return true }
        if names.contains(where: { $0.hasPrefix("bar rivet") }) && names.contains("Sub-Plate bar") { return true }
        if names.contains(where: { $0.hasPrefix("56 rivet") }) && names.contains("fixed gear 56") { return true }
        if superiorTouchOnPurpose(names) { return true }
        if a.name.hasPrefix("tube") && b.name.hasPrefix("tube") { return true }
        for (part, other) in [(a, b), (b, a)] where part.isCentral && other.name.hasPrefix("tube") {
            if case .circle(_, let r) = other.footprint {
                let bore = part.name == "fixed gear 56" || part.name == "Sub-Plate" ? CircularPlateLayout.boreRadius : FrontGearLayout.tubeRadius(.venus)
                // An output gear sits on its own tube; the tubes inside it pass through its bore.
                let outputTube: [String: CircularPlateLayout.Tube] = [FrontGearing.superiorTrain(.mars).output: .mars,
                                                                      FrontGearing.superiorTrain(.jupiter).output: .jupiter,
                                                                      FrontGearing.superiorTrain(.saturn).output: .saturn]
                if let own = outputTube[part.name] {
                    if r <= CircularPlateLayout.tubeRadius(own) { return true }
                } else if part.name == "follower hub" ? r <= CircularPlateLayout.tubeRadius(.trueSun) : r < bore { return true }
            }
        }
        return false
    }

    /// A superior planet's gears on their arbors, studs and hub; the pin on its gear and in the
    /// slot; the output gear on its tube.
    static func superiorTouchOnPurpose(_ names: Set<String>) -> Bool {
        for planet in FrontGearing.superiorPlanets {
            let t = FrontGearing.superiorTrain(planet)
            let (onHub, onStud) = CircularPlateLayout.pinGearIsOnHub(planet) ? (t.pinGear, t.slotGear) : (t.slotGear, t.pinGear)
            let pairs: [Set<String>] = [[t.third, "arbor \(t.second)"], [t.idler, "arbor \(t.idler)"],
                                        [onHub, "arbor \(planet.title) hub"], [onStud, "arbor \(planet.title) stud"],
                                        ["arbor \(planet.title) hub", "arbor \(planet.title) stud"],
                                        ["stud pin \(planet)", "arbor \(planet.title) stud"],
                                        ["pin \(planet)", t.pinGear], ["pin \(planet)", t.slotGear],
                                        [t.output, "tube \(planet)"]]
            if pairs.contains(names) { return true }
        }
        return false
    }

    @Test func nothingCollides() {
        var collisions: [String: Double] = [:]
        for moment in FrontGearLayoutTests.moments {
            let parts = Self.parts(at: moment)
            for (i, a) in parts.enumerated() {
                for b in parts[(i + 1)...] where a.depth.upperBound > b.depth.lowerBound + 1e-9 && b.depth.upperBound > a.depth.lowerBound + 1e-9 {
                    guard !Self.touchOnPurpose(a, b) else { continue }
                    let g = FrontGearLayoutTests.gap(a.footprint, b.footprint)
                    if g <= 0 { collisions["\(a.name) / \(b.name)"] = min(collisions["\(a.name) / \(b.name)"] ?? 0, g) }
                }
            }
        }
        #expect(collisions.isEmpty, "\(collisions.sorted { $0.key < $1.key }.map { "\($0.key) \(String(format: "%.2f", $0.value)) mm" })")
    }

    /// Everything on the plate stays inside its edge, and the follower's arm short of it. (The
    /// sub-plate's bar and its rivets reach past it on purpose, to the Front Plate.)
    @Test func everythingIsOnThePlate() {
        for part in Self.parts(at: Epoch.moment)
        where !part.name.hasPrefix("pillar") && !part.name.hasPrefix("tenon") && !part.name.hasPrefix("bar rivet") {
            if case .circle(let c, let r) = part.footprint {
                #expect(c.distance(to: Self.origin) + r <= FrontLayout.circularPlateRadius, "\(part.name)")
            }
        }
        #expect(CircularPlateLayout.follower.length < FrontLayout.circularPlateRadius)
    }
}
