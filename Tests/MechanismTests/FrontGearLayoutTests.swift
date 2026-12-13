import Foundation
import Testing
@testable import Mechanism

/// The gearing on b1's front fits: each gear on its published bearing, meshing gears their pitch
/// radii apart, the layers inside the 15.0 mm between b1 and the Strap, and no part touching
/// another it isn't meant to, at any date, though the pins and followers move.
@Suite struct FrontGearLayoutTests {
    /// The bearings and pin distances the 2021 model fixes: 72 + 89 on Spoke A's flat 31.6 mm out,
    /// 62 + 64 in Spoke B's bearing at 27.0, 44 + 34 in Spoke C's at 25.6 [F2021-SI Fig. S12]; the
    /// pin gears at i from the center, Mercury's 36.0 and Venus's 27.8 [F2021-SI Table S9], over
    /// Spokes B and D [F2021-SI Fig. S21a, Fig. S22 caption] (step 38; on the Strap's line before).
    @Test func gearsStandOnTheirBearings() {
        let center = PlanePoint(x: 0, y: 0)
        func at(_ gear: String) -> (r: Double, degrees: Double) {
            let p = FrontGearLayout.center(of: gear)
            return (p.distance(to: center), FrontGearAngles.direction(of: p))
        }
        let spoke = { (k: Int) in FrontGearLayout.spokeDirection(k).truncatingRemainder(dividingBy: 360) }
        #expect(abs(at("Mercury 72").r - 31.6) < 1e-9 && abs(at("Mercury 72").degrees - spoke(0)) < 1e-9)
        #expect(abs(at("Nodes 62").r - 27.0) < 1e-9 && abs(at("Nodes 62").degrees - spoke(1)) < 1e-9)
        #expect(abs(at("Venus 44").r - 25.6) < 1e-9 && abs(at("Venus 44").degrees - spoke(2)) < 1e-9)
        #expect(abs(at("Mercury 20").r - 36.0) < 1e-9 && abs(at("Mercury 20").degrees - spoke(1)) < 1e-9)
        #expect(abs(at("r1").r - 27.8) < 1e-9 && abs(at("r1").degrees - spoke(3)) < 1e-9)
    }

    /// The nodes' arbor and Venus's long arbor turn in the holes in Spokes B and C: each stands at
    /// its hole, as wide as the hole, 6.6 and 4.3 mm [FJ2012 §2.6], and runs through b1 to its
    /// back face (step 32; until then both were 1.2 mm across in 2.0 mm holes, on b1's front).
    @Test func arborsFillTheirSpokeBearings() throws {
        let center = PlanePoint(x: 0, y: 0)
        for (name, bearing) in [("Nodes", GearSpec.b1.bearings[0]), ("Venus", GearSpec.b1.bearings[1])] {
            let arbor = try #require(FrontGearLayout.arbors.first { $0.name == name })
            #expect(FrontGearLayout.radius(ofArbor: name) == bearing.diameter / 2, "\(name)")
            #expect(abs(arbor.position.distance(to: center) - bearing.radius) < 1e-9, "\(name)")
            #expect(abs(FrontGearAngles.direction(of: arbor.position)
                        - FrontGearLayout.spokeDirection(bearing.spoke).truncatingRemainder(dividingBy: 360)) < 1e-9, "\(name)")
            #expect(arbor.span.lowerBound <= -FrontGearLayout.b1Front + 1e-9, "\(name)'s arbor through b1")
            // The hole stays inside the spoke, with metal either side.
            #expect(bearing.diameter < GearSpec.b1.spokeWidth(bearing.spoke) - 2, "\(name)")
        }
    }

    /// Meshing gears stand at least their pitch radii apart and close enough that each one's teeth
    /// reach past the other's tips; the paper's bearings fix some distances, the allowance the rest.
    @Test func meshingGearsAreTheirPitchRadiiApart() {
        for (a, b) in FrontGearing.meshes {
            let ga = FrontGearing.gear(a).spec, gb = FrontGearing.gear(b).spec
            let d = FrontGearLayout.center(of: a).distance(to: FrontGearLayout.center(of: b))
            #expect(d >= ga.pitchRadius + gb.pitchRadius - 0.02, "\(a) ~ \(b) too close: \(d)")
            #expect(d < ga.tipRadius + gb.pitchRadius && d < ga.pitchRadius + gb.tipRadius, "\(a) ~ \(b) too far apart to mesh: \(d)")
        }
    }

    /// The layers fill the space between b1's central disk and the Strap [F2021-SI §6.2.2] with at
    /// least 0.15 mm between them, so gears turn without rubbing; but Venus's disk lies on r1,
    /// "riveted together", and the D-plate on the Strap, "soldered" [F2021-SI §5.4], each only a
    /// hair apart (step 38; until then every layer stood 0.175 mm from the next).
    @Test func layersFitBetweenB1AndTheStrap() {
        typealias Layer = FrontGearLayout.Layer
        #expect(FrontGearLayout.layerGap >= 0.15, "gap \(FrontGearLayout.layerGap)")
        #expect(abs(FrontGearLayout.strapBack - FrontGearLayout.stackBottom - 15.0) < 1e-9)  // [F2021-SI §6.2.2]
        #expect(abs(Self.layerSpan(.fixedGears).lowerBound - FrontGearLayout.stackBottom - FrontGearLayout.layerGap) < 1e-9)
        let joined: Set<Layer> = [.venusDisk, .dPlate]
        for layer in Layer.allCases {
            let next = Layer(rawValue: layer.rawValue + 1).map { Self.layerSpan($0).lowerBound } ?? FrontGearLayout.strapBack
            let gap = next - Self.layerSpan(layer).upperBound
            let expected = joined.contains(layer) ? FrontGearLayout.joinedGap : FrontGearLayout.layerGap
            #expect(abs(gap - expected) < 1e-9, "in front of \(layer): \(gap)")
        }
        #expect(FrontGearLayout.joinedGap > 0 && FrontGearLayout.joinedGap <= 0.02)
    }

    /// Each pin stays inside its follower's slot, and each follower swings only over its own end
    /// of b1, at most asin(d / i) from its pin gear's direction: Mercury 23°, Venus 46°.
    @Test func pinsStayInTheirSlots() {
        for planet in [Planet.Name.mercury, .venus] {
            let follower = FrontGearLayout.follower(planet)
            for moment in Self.moments {
                let pin = FrontGearAngles.pin(planet, at: moment)
                let r = pin.distance(to: PlanePoint(x: 0, y: 0))
                #expect(follower.slot.contains(r), "\(planet)'s pin at \(r) mm, outside the slot")
            }
        }
        #expect(abs(FrontGearLayout.followerSwing(.mercury) - 22.95) < 0.01)
        #expect(abs(FrontGearLayout.followerSwing(.venus) - 46.0) < 0.05)
    }

    // MARK: Nothing collides

    /// Dates from 500 BC to AD 2100 at an uneven step, so the pins are caught all round.
    static let moments: [Moment] = [Epoch.moment] + (0..<400).map { k in
        Moment(julianDay: CalendarDate("-499-01-01")!.moment.julianDay + Fraction(Int128(k) * 2_381_017, 1000))
    }

    /// A part's footprint seen from the front, on b1 unturned.
    enum Footprint {
        case circle(PlanePoint, Double)
        /// A bar from one point to another, with rounded ends, half its width either side.
        case bar(PlanePoint, PlanePoint, Double)
        /// Two circles and the straight sides that join them: the D-plate, round about r1 and
        /// about the idler (step 38).
        case taper(PlanePoint, Double, PlanePoint, Double)
    }

    struct Part {
        let name: String
        let footprint: Footprint
        let depth: ClosedRange<Double>
        /// On the central axis: a tube of smaller radius passes through it.
        var isCentral = false
    }

    static func layerSpan(_ layer: FrontGearLayout.Layer) -> ClosedRange<Double> {
        (FrontGearLayout.middle(of: layer) - layer.thickness / 2)...(FrontGearLayout.middle(of: layer) + layer.thickness / 2)
    }

    /// Every part between b1 and the Strap at `moment`, on b1 unturned.
    static func parts(at moment: Moment) -> [Part] {
        let origin = PlanePoint(x: 0, y: 0)
        let b1 = MainDrive.angle(at: moment) * 180 / .pi
        var parts: [Part] = FrontGearing.gears.filter { $0.group != .meanSun && !$0.group.isOnCircularPlate }.map { gear in
            let label = gear.spec.label
            let c = FrontGearLayout.center(of: label)
            return Part(name: label, footprint: .circle(c, gear.spec.tipRadius),
                        depth: layerSpan(FrontGearLayout.layer(of: label)), isCentral: c == origin)
        }
        parts += FrontGearLayout.arbors.map {
            Part(name: "arbor \($0.name)", footprint: .circle($0.position, FrontGearLayout.radius(ofArbor: $0.name)), depth: $0.span)
        }
        for tube in FrontGearLayout.Tube.allCases {
            let end = tube == .fixed ? FrontGearLayout.fixedTubeEnd : FrontGearLayout.strapBack
            parts.append(Part(name: "tube \(tube)", footprint: .circle(origin, FrontGearLayout.tubeRadius(tube)),
                              depth: FrontGearLayout.tubeStart(tube)...end, isCentral: true))
        }
        for planet in [Planet.Name.mercury, .venus] {
            let disk = FrontGearLayout.diskLayer(planet), followerLayer = FrontGearLayout.followerLayer(planet)
            parts.append(Part(name: "disk \(planet)", footprint: .circle(FrontGearLayout.pinGearCenter(planet), FrontGearLayout.diskRadius(planet)),
                              depth: layerSpan(disk)))
            let pin = FrontGearAngles.pin(planet, at: moment).turned(-b1)
            parts.append(Part(name: "pin \(planet)", footprint: .circle(pin, FrontGearLayout.pinRadius),
                              depth: layerSpan(followerLayer).lowerBound...layerSpan(disk).lowerBound))
            let follower = FrontGearLayout.follower(planet)
            let direction = FrontGearAngles.follower(planet, at: moment) - b1
            // The arm's inner end is flat, half a millimeter inside its hub (`FollowerShape.arm`).
            // A bar's ends are round here, so it starts half its width further out and reaches in
            // as far as the arm does; the hub, below, covers the rest. (Until step 32 it started
            // at the hub's edge and reached 1 mm further in than the arm, into the next tube in
            // once the tubes stood 0.45 mm apart.)
            let armStart = follower.hubRadius - 0.5 + follower.width / 2
            parts.append(Part(name: "follower \(planet)",
                              footprint: .bar(origin.moved(armStart, clockwiseFromTwelve: direction),
                                              origin.moved(follower.length, clockwiseFromTwelve: direction), follower.width / 2),
                              depth: layerSpan(followerLayer)))
            parts.append(Part(name: "follower \(planet) hub", footprint: .circle(origin, follower.hubRadius),
                              depth: layerSpan(followerLayer), isCentral: true))
        }
        // Fragment D's rivets turn with r1: the circle they sweep (step 36).
        parts.append(Part(name: "rivets r1", footprint: .circle(FrontGearLayout.center(of: "r1"), FragmentD.rivetCircle + FragmentD.rivetDiameter / 2),
                          depth: FragmentD.rivetSpan))
        let spokeD = FrontGearLayout.spokeDirection(3)
        parts.append(Part(name: "bar", footprint: .bar(origin, origin.moved(FrontGearLayout.barLength, clockwiseFromTwelve: spokeD),
                                                       FrontGearLayout.barWidth / 2), depth: layerSpan(.meanSunBar)))
        // The bar's forked end astride the block, and the pin through both (step 38).
        // A bar's ends are round here: run to the fork's full length, it covers the square corners.
        let fork = FrontGearLayout.barFork
        parts.append(Part(name: "bar fork",
                          footprint: .bar(origin.moved(fork.along.lowerBound, clockwiseFromTwelve: spokeD),
                                          origin.moved(fork.along.upperBound, clockwiseFromTwelve: spokeD), fork.halfWidth),
                          depth: fork.cheekSpan))
        let pinRadius = FrontGearLayout.barPinDiameter / 2, pinReach = FrontGearLayout.barPinLength / 2 - pinRadius
        parts.append(Part(name: "bar pin",
                          footprint: .bar(FrontGearLayout.meanSunBlock.moved(-pinReach, clockwiseFromTwelve: spokeD + 90),
                                          FrontGearLayout.meanSunBlock.moved(pinReach, clockwiseFromTwelve: spokeD + 90), pinRadius),
                          depth: (FrontGearLayout.barPinMiddle - pinRadius)...(FrontGearLayout.barPinMiddle + pinRadius)))
        let block = FrontGearLayout.blockSize
        parts.append(Part(name: "block", footprint: .circle(FrontGearLayout.meanSunBlock, (block.length * block.length + block.depth * block.depth).squareRoot() / 2),
                          depth: FrontGearLayout.b1Front...(FrontGearLayout.b1Front + block.height)))
        parts.append(Part(name: "D-plate", footprint: .taper(FrontGearLayout.center(of: "r1"), FrontGearLayout.dPlateRoundRadius,
                                                             FrontGearLayout.center(of: "Venus 26"), FrontGearLayout.dPlateLobeRadius),
                          depth: layerSpan(.dPlate)))
        // The fixings on b1's spokes (step 16b).
        let pipe = FrontGearLayout.mercuryPipe
        parts.append(Part(name: "Mercury pipe", footprint: .circle(pipe.position, FrontGearLayout.pipeRadius), depth: pipe.span))
        let b1Front = FrontGearLayout.b1Front
        parts.append(Part(name: "central disk", footprint: .circle(origin, FrontGearLayout.centralDiskRadius),
                          depth: b1Front...(b1Front + FrontGearLayout.centralDiskThickness), isCentral: true))
        for (k, rivet) in FrontGearLayout.spokeRivets.enumerated() {
            parts.append(Part(name: "spoke rivet \(k)", footprint: .circle(rivet, FrontGearLayout.spokeRivetRadius),
                              depth: b1Front...FrontGearLayout.stackBottom))
        }
        let flat = FrontGearLayout.flat(onSpoke: 2), bracket = FrontGearLayout.venusBracket
        let spokeC = FrontGearLayout.spokeDirection(2)
        parts.append(Part(name: "raised flat area", footprint: .circle(bracket.post, (flat.width * flat.width + flat.length * flat.length).squareRoot() / 2),
                          depth: b1Front...(b1Front + flat.height)))
        parts.append(Part(name: "bracket post", footprint: .circle(bracket.post, bracket.postSide / 2.squareRoot()), depth: bracket.postSpan))
        let half = bracket.armWidth / 2
        parts.append(Part(name: "bracket arm",
                          footprint: .bar(origin.moved(bracket.arm.lowerBound + half, clockwiseFromTwelve: spokeC),
                                          origin.moved(bracket.arm.upperBound - half, clockwiseFromTwelve: spokeC), half),
                          depth: bracket.armSpan))
        for pillar in FrontLayout.longPillars + FrontLayout.shortPillars {
            let halfDiagonal = (pillar.width * pillar.width + pillar.depth * pillar.depth).squareRoot() / 2
            parts.append(Part(name: "pillar \(pillar.name)", footprint: .circle(pillar.position, halfDiagonal),
                              depth: FrontGearLayout.b1Front...(FrontGearLayout.b1Front + pillar.height)))
        }
        return parts
    }

    /// The pairs that touch on purpose: meshing gears; a gear and its arbor; a pin gear's disk,
    /// arbor and pin; a pin in its follower's slot; a follower, the bar or a center gear on its
    /// tube; the bar on its block; Venus's arbors in the D-plate; Fragment D's rivets through its
    /// disk and gear; nested tubes.
    static func touchOnPurpose(_ a: Part, _ b: Part) -> Bool {
        let names = Set([a.name, b.name])
        if FrontGearing.meshes.contains(where: { names == [$0.driver, $0.driven] }) { return true }
        for gear in FrontGearing.gears.map(\.spec.label) {
            if let arbor = FrontGearLayout.arbor(of: gear), names == [gear, "arbor \(arbor)"] { return true }
        }
        let planetPairs: [Set<String>] = [Planet.Name.mercury, .venus].flatMap { p -> [Set<String>] in
            let gear = FrontGearing.pinGear(p)!
            return [["disk \(p)", "arbor \(gear)"], ["disk \(p)", "pin \(p)"], ["pin \(p)", "follower \(p)"],
                    ["follower \(p)", "follower \(p) hub"], ["follower \(p)", "tube \(p)"], ["follower \(p) hub", "tube \(p)"]]
        }
        let others: [Set<String>] = [["fixed gear 51", "tube fixed"], ["fixed gear 49", "tube fixed"], ["Nodes output gear 48", "tube nodes"],
                                     ["bar", "tube meanSun"], ["bar", "block"], ["bar", "bar fork"], ["bar fork", "block"],
                                     ["bar pin", "bar fork"], ["bar pin", "block"],
                                     ["D-plate", "arbor Venus 26"], ["D-plate", "arbor r1"],
                                     ["rivets r1", "r1"], ["rivets r1", "disk venus"], ["rivets r1", "arbor r1"],
                                     ["Mercury pipe", "Mercury 72"], ["Mercury pipe", "Mercury 89"], ["Mercury pipe", "arbor Mercury"],
                                     ["raised flat area", "bracket post"], ["bracket post", "bracket arm"], ["bracket arm", "arbor Venus"]]
        if (planetPairs + others).contains(names) { return true }
        if names.contains("central disk") && names.contains(where: { $0.hasPrefix("spoke rivet") }) { return true }
        if a.name.hasPrefix("tube") && b.name.hasPrefix("tube") { return true }
        // A tube passes through the bore of a part on the central axis that is wider than it.
        for (part, other) in [(a, b), (b, a)] where part.isCentral && other.name.hasPrefix("tube") {
            if case .circle(_, let r) = other.footprint, case .circle(_, let own) = part.footprint, r < own { return true }
        }
        return false
    }

    /// The gap between two footprints, negative if they overlap.
    static func gap(_ a: Footprint, _ b: Footprint) -> Double {
        switch (a, b) {
        case let (.circle(p, r), .circle(q, s)): return p.distance(to: q) - r - s
        case let (.circle(p, r), .bar(u, v, w)), let (.bar(u, v, w), .circle(p, r)): return distance(p, u, v) - r - w
        case let (.circle(p, r), .taper(u, s, v, t)), let (.taper(u, s, v, t), .circle(p, r)):
            return taperDistance(p, u, s, v, t) - r
        case let (.bar(u, v, w), .bar(x, y, z)):
            return (0...100).map { distance(lerp(u, v, Double($0) / 100), x, y) }.min()! - w - z
        case let (.bar(u, v, w), .taper(a, s, b, t)), let (.taper(a, s, b, t), .bar(u, v, w)):
            return (0...100).map { taperDistance(lerp(u, v, Double($0) / 100), a, s, b, t) }.min()! - w
        case (.taper, .taper): return -1
        }
    }

    static func lerp(_ a: PlanePoint, _ b: PlanePoint, _ t: Double) -> PlanePoint {
        PlanePoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t)
    }

    /// From `p` to the segment from `a` to `b`.
    static func distance(_ p: PlanePoint, _ a: PlanePoint, _ b: PlanePoint) -> Double {
        let dx = b.x - a.x, dy = b.y - a.y
        let t = max(0, min(1, ((p.x - a.x) * dx + (p.y - a.y) * dy) / (dx * dx + dy * dy)))
        return p.distance(to: lerp(a, b, t))
    }

    /// From `p` to the shape two circles and their joining sides enclose, negative inside it:
    /// the shape is every circle between the two, its radius running evenly from one to the other.
    static func taperDistance(_ p: PlanePoint, _ a: PlanePoint, _ s: Double, _ b: PlanePoint, _ t: Double) -> Double {
        (0...200).map { p.distance(to: lerp(a, b, Double($0) / 200)) - (s + (t - s) * Double($0) / 200) }.min()!
    }

    /// The D-plate is the 2021 reconstruction's [F2021-SI Fig. S14, §5.4]: 25.3 mm across about
    /// r1's arbor [F2021-SI p.36], narrowing to a lobe about the idler 26's, a millimeter or more
    /// of metal round each bearing; soldered to the Strap, so some of it lies under the Strap,
    /// r1's bearing with it; and clear of the tubes (step 38).
    @Test func theDPlateCarriesVenussTwoArborsUnderTheStrap() {
        let r1 = FrontGearLayout.center(of: "r1"), idler = FrontGearLayout.center(of: "Venus 26")
        #expect(FrontGearLayout.dPlateRoundRadius == 25.3 / 2)  // [F2021-SI p.36]
        #expect(FrontGearLayout.dPlateRoundRadius >= FrontGearLayout.dPlateBearing + 1)
        #expect(FrontGearLayout.dPlateLobeRadius >= FrontGearLayout.dPlateIdlerBearing + 1)
        #expect(FrontGearLayout.dPlateLobeRadius < FrontGearLayout.dPlateRoundRadius / 2, "a lobe, not a second round end")
        #expect(FrontGearLayout.dPlateBearing > FrontGearLayout.radius(ofArbor: "r1"))
        #expect(FrontGearLayout.dPlateIdlerBearing > FrontGearLayout.radius(ofArbor: "Venus 26"))
        // The two bearings are well apart, so the lobe is a part of its own.
        #expect(r1.distance(to: idler) > FrontGearLayout.dPlateRoundRadius + FrontGearLayout.dPlateLobeRadius)
        // Both bearings are under the Strap's metal: inside its width and clear of its central hole.
        for (name, point, hole) in [("r1", r1, FrontGearLayout.dPlateBearing), ("Venus 26", idler, FrontGearLayout.dPlateIdlerBearing)] {
            let place = FrontLayout.strapCoordinates(of: point)
            #expect(abs(place.across) + hole < FrontLayout.strapWidth / 2, "\(name)'s bearing across the Strap at \(place.across)")
            #expect(point.distance(to: PlanePoint(x: 0, y: 0)) - hole > FrontGearLayout.strapHole, "\(name)'s bearing")
        }
        let toAxis = Self.taperDistance(PlanePoint(x: 0, y: 0), r1, FrontGearLayout.dPlateRoundRadius, idler, FrontGearLayout.dPlateLobeRadius)
        #expect(toAxis > FrontGearLayout.strapHole, "the plate \(toAxis) mm from the axis")
    }

    /// The mean Sun's bar is fixed to Spoke D's block by a pin through the block's hole
    /// [F2021-SI §6.2.6, Fig. S12d]: the bar's end forks astride the block, the pin at the hole's
    /// height, thinner than the hole, through both cheeks with metal below it, and the fork's
    /// top piece clear over the block; the bar itself still bridges the fixed gears (step 38;
    /// until then the flat bar crossed the block's top with no pin).
    @Test func theBarIsPinnedThroughTheBlocksHole() {
        let fork = FrontGearLayout.barFork, block = FrontGearLayout.blockSize, hole = FrontGearLayout.blockHole
        let b1Front = FrontGearLayout.b1Front
        #expect(FrontGearLayout.barPinMiddle == b1Front + 2.3)  // [F2021-SI Fig. S12d]
        #expect(FrontGearLayout.barPinDiameter < hole.diameter && FrontGearLayout.barPinDiameter > hole.diameter - 0.3)
        // The cheeks stand either side of the block, clear of it and of the spoke under them.
        #expect(fork.innerHalfWidth > block.depth / 2 && fork.innerHalfWidth < block.depth / 2 + 0.2)
        #expect(fork.halfWidth - fork.innerHalfWidth >= 0.8)
        #expect(fork.cheekSpan.lowerBound > b1Front)
        #expect(fork.cheekSpan.lowerBound <= FrontGearLayout.barPinMiddle - hole.diameter / 2 - 0.5, "metal below the pin")
        // They cover the block's whole length, and the hole in its middle.
        let out = FrontGearLayout.meanSunBlockRadius
        #expect(out == 31.8)  // [F2021-SI Fig. S12d]
        let blockAlong = (out - block.length / 2)...(out + block.length / 2)
        #expect(fork.along.lowerBound < blockAlong.lowerBound && fork.along.upperBound > blockAlong.upperBound)
        // The pin reaches through both cheeks and shows beyond them.
        #expect(FrontGearLayout.barPinLength > 2 * fork.halfWidth)
        // The joining piece is over the block's top, and is the bar's own top.
        #expect(fork.bridgeSpan.lowerBound > b1Front + block.height)
        #expect(fork.bridgeSpan.upperBound - fork.bridgeSpan.lowerBound >= 0.5)
        #expect(fork.bridgeSpan.upperBound == Self.layerSpan(.meanSunBar).upperBound && fork.cheekSpan.upperBound == fork.bridgeSpan.upperBound)
        // The bar bridges the fixed gears: wholly in front of the 49's layer.
        #expect(Self.layerSpan(.meanSunBar).lowerBound > Self.layerSpan(.nodesInput).upperBound)
    }

    /// Mercury's idler and pin gear turn in the Strap and their arbors come through it, not
    /// recessed as Venus's are [F2021-SI §6.2.8; F2021 Fig. 5d]: each ends in front of the Strap,
    /// in a hole a little wider than itself, in the Strap's metal, clear of its edges, its
    /// central hole and the short pillars (step 38; until then they ended at the Strap's back).
    /// That the ends miss what turns in front of the Strap is
    /// `CircularPlateLayoutTests/nothingCollides`; that r1's arbor ends inside the Strap,
    /// `FragmentDTests`.
    @Test func mercurysArborsComeThroughTheStrap() throws {
        let strapFront = FrontGearLayout.strapBack + FrontLayout.strapThickness
        #expect(FrontGearLayout.strapBearings.count == 2)
        for name in ["Mercury 40", "Mercury 20"] {
            let arbor = try #require(FrontGearLayout.arbors.first { $0.name == name })
            #expect(arbor.span.upperBound >= strapFront + 0.5, "\(name) shows in front of the Strap")
            #expect(FrontGearLayout.strapBearings.contains(arbor.position), "\(name) has its hole")
            let radius = FrontGearLayout.radius(ofArbor: name), hole = FrontGearLayout.strapBearing
            #expect(hole > radius && hole < radius + 0.2)
            let place = FrontLayout.strapCoordinates(of: arbor.position)
            #expect(abs(place.across) + hole < FrontLayout.strapWidth / 2 - 1, "\(name) across the Strap at \(place.across)")
            #expect(abs(place.along) + hole < FrontLayout.strapLength / 2 - 1)
            #expect(arbor.position.distance(to: PlanePoint(x: 0, y: 0)) - hole > FrontGearLayout.strapHole + 1)
            for pillar in FrontLayout.shortPillars {
                #expect(arbor.position.distance(to: pillar.position) > hole + (pillar.width + pillar.depth) / 2, "\(name) and \(pillar.name)")
            }
        }
    }

    /// Venus's bracket stands on Spoke C's raised flat and holds the top of the long arbor of
    /// 44 + 34 [F2021-SI §5.4, Fig. S12c]: the post on the flat, the arm reaching past the arbor,
    /// the arbor up into the arm, and the arm clear in front of 34.
    @Test func venusBracketStandsOnSpokeCsFlatAndHoldsItsArbor() {
        let flat = FrontGearLayout.flat(onSpoke: 2), bracket = FrontGearLayout.venusBracket
        let center = PlanePoint(x: 0, y: 0)
        let spokeC = FrontGearLayout.spokeDirection(2)
        // The post's corners stay on the flat.
        let postAlong = bracket.post.distance(to: center)
        #expect(abs(postAlong - flat.radius) + bracket.postSide / 2 <= flat.length / 2)
        #expect(bracket.postSide / 2 <= flat.width / 2)
        #expect(abs(FrontGearAngles.direction(of: bracket.post) - spokeC.truncatingRemainder(dividingBy: 360)) < 1e-9)
        #expect(abs(bracket.postSpan.lowerBound - (FrontGearLayout.b1Front + flat.height)) < 1e-9)
        #expect(abs(bracket.postSpan.upperBound - bracket.armSpan.lowerBound) < 1e-9)
        // The arm runs from beyond the arbor to beyond the post.
        let venus = FrontGearLayout.arbors.first { $0.name == "Venus" }!
        let arborAt = venus.position.distance(to: center)
        // The arm reaches past the arbor and is wider than it, so the arbor's end is held all round.
        let arbor = FrontGearLayout.radius(ofArbor: "Venus")
        #expect(bracket.arm.lowerBound < arborAt - arbor && bracket.armWidth / 2 > arbor)
        #expect(bracket.arm.upperBound >= postAlong + bracket.postSide / 2)
        #expect(abs(venus.span.upperBound - bracket.armSpan.upperBound) < 1e-9)
        let gear34 = Self.layerSpan(FrontGearLayout.layer(of: "Venus 34"))
        #expect(bracket.armSpan.lowerBound > gear34.upperBound)
        #expect(bracket.armSpan.upperBound < FrontGearLayout.strapBack)
    }

    /// Mercury's arbor stands at the middle of Spoke A's depressed flat and through b1, and its
    /// pipe spans the 72 and the 89, which turn on it together [F2021-SI Fig. S12a, §6.2.8].
    @Test func mercurysPipeTurnsOnAnArborFixedInSpokeAsFlat() {
        let flat = FrontGearLayout.flat(onSpoke: 0)
        let mercury = FrontGearLayout.arbors.first { $0.name == "Mercury" }!
        #expect(flat.height < 0)
        #expect(abs(mercury.position.distance(to: PlanePoint(x: 0, y: 0)) - flat.radius) < 1e-9)
        #expect(mercury.span.lowerBound <= -FrontGearLayout.b1Front + 1e-9)
        let pipe = FrontGearLayout.mercuryPipe
        #expect(pipe.position == mercury.position)
        for gear in ["Mercury 72", "Mercury 89"] {
            let span = Self.layerSpan(FrontGearLayout.layer(of: gear))
            #expect(pipe.span.contains(span.lowerBound) && pipe.span.contains(span.upperBound), "\(gear)")
        }
        #expect(mercury.span.upperBound >= pipe.span.upperBound)
    }

    /// The tubes nest: round the central arbor the fixed tube and, in front of it and as wide,
    /// the mean Sun's; then the nodes', Mercury's, Venus's, the true Sun's, Mars's, Jupiter's,
    /// Saturn's and the Date's, each with a wall and its bore clear of the one inside it, the
    /// Date tube's outside the 8.8 mm of the whole system [F2021-SI §3.4] (step 32). That Venus's
    /// tube passes its idler is `nothingCollides`.
    @Test func tubesNestRoundTheCentralArborOutToThePublishedRadius() {
        typealias Inner = FrontGearLayout.Tube
        typealias Outer = CircularPlateLayout.Tube
        var nest: [(name: String, bore: Double, outside: Double)] = [Inner.meanSun, .nodes, .mercury, .venus].map {
            ("\($0)", FrontGearLayout.tubeBore($0), FrontGearLayout.tubeRadius($0))
        }
        nest += Outer.allCases.map { ("\($0)", CircularPlateLayout.tubeBore($0), CircularPlateLayout.tubeRadius($0)) }
        var inside = BackLayout.centralArborRadius
        for tube in nest {
            #expect(tube.bore > inside + 0.05, "\(tube.name)'s bore clear of what it is round")
            #expect(tube.outside - tube.bore >= 0.5 - 1e-9, "\(tube.name)'s wall")
            inside = tube.outside
        }
        #expect(abs(inside - FrontGearLayout.tubeSystemRadius) < 1e-9)
        // The fixed tube, 8.7 mm across on the CT (step 46), is round the arbor with the mean
        // Sun's play and ends behind where that one starts, so its width takes no room from
        // the nine. Its square is filed from its round: the corners inside it, the flats
        // outside its bore.
        #expect(FrontGearLayout.tubeBore(.fixed) > BackLayout.centralArborRadius)
        #expect(FrontGearLayout.fixedTubeEnd <= FrontGearLayout.tubeStart(.meanSun))
        let square = FrontGearLayout.fixedPipeSquare
        #expect(square / 2.0.squareRoot() <= FrontGearLayout.fixedPipeRadius && square / 2 > FrontGearLayout.tubeBore(.fixed))
        #expect(FrontGearLayout.fixedPipeSquareStart > BackLayout.mainPlateFront && FrontGearLayout.fixedPipeSquareStart < FrontGearLayout.b1Front)
        // A gear on the axis has a hole for the tube it sits on, well inside its teeth: b1, b2 and
        // the fixed gears on the fixed tube's outside; the nodes' 48 round the mean Sun's tube,
        // inside its own.
        let roots = ["b1": GearSpec.b1.rootRadius, "b2": GearSpec.back("b2")!.rootRadius,
                     "fixed gear 51": FrontGearing.gear("fixed gear 51").spec.rootRadius,
                     "fixed gear 49": FrontGearing.gear("fixed gear 49").spec.rootRadius]
        for (gear, root) in roots {
            let hole = FrontGearLayout.centralBore(of: gear) ?? 0
            // b1 and b2 turn round the tube's round part; the fixed gears sit on its square.
            let onIt = FrontGearLayout.onThePipesSquare.contains(gear) ? square / 2.0.squareRoot() : FrontGearLayout.fixedPipeRadius
            #expect(hole >= onIt && hole < root - 2, "\(gear)")
        }
        let through48 = FrontGearLayout.centralBore(of: "Nodes output gear 48") ?? 0
        #expect(through48 > FrontGearLayout.tubeRadius(.meanSun) && through48 < FrontGearLayout.tubeRadius(.nodes))
    }

    /// b1's hub as Fragment A's CT has it (step 46): one large rivet through each spoke, wholly
    /// inside the hub and clear of b1's hole round the fixed tube; the hub short of Spoke B's and
    /// C's bearings.
    @Test func theHubsRivetsAreInTheHubClearOfTheHole() {
        let hub = FrontGearLayout.centralDiskRadius, rivet = FrontGearLayout.spokeRivetRadius
        #expect(FrontGearLayout.spokeRivets.count == GearSpec.b1.spokes)
        for point in FrontGearLayout.spokeRivets {
            let out = point.distance(to: PlanePoint(x: 0, y: 0))
            #expect(out - rivet > FrontGearLayout.centralDiskHole && out + rivet < hub)
        }
        for bearing in GearSpec.b1.bearings { #expect(bearing.radius - bearing.diameter / 2 > hub) }
        #expect(FrontGearLayout.centralDiskHole >= FrontGearLayout.fixedPipeRadius)
    }

    @Test func nothingCollides() {
        var collisions: [String: Double] = [:]
        for moment in Self.moments {
            let parts = Self.parts(at: moment)
            for (i, a) in parts.enumerated() {
                for b in parts[(i + 1)...] where a.depth.upperBound > b.depth.lowerBound + 1e-9 && b.depth.upperBound > a.depth.lowerBound + 1e-9 {
                    guard !Self.touchOnPurpose(a, b) else { continue }
                    let g = Self.gap(a.footprint, b.footprint)
                    if g <= 0 { collisions["\(a.name) / \(b.name)"] = min(collisions["\(a.name) / \(b.name)"] ?? 0, g) }
                }
            }
        }
        #expect(collisions.isEmpty, "\(collisions.sorted { $0.key < $1.key }.map { "\($0.key) \(String(format: "%.2f", $0.value)) mm" })")
    }

    /// The gears and disks reach no further than b1's teeth.
    @Test func everythingIsOverB1() {
        for part in Self.parts(at: Epoch.moment) where !part.name.hasPrefix("pillar") {
            if case .circle(let c, let r) = part.footprint {
                #expect(c.distance(to: PlanePoint(x: 0, y: 0)) + r <= GearSpec.b1.tipRadius, "\(part.name)")
            }
        }
    }
}
