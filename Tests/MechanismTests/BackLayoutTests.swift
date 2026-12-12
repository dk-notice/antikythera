import Testing
@testable import Mechanism

/// The back layout fits together: meshing gears stand their teeth apart, gears that share
/// depth don't collide, pointers reach the plate clear of other gears, and everything sits on the plate.
@Suite struct BackLayoutTests {
    /// Every gear placed in the layout, with its spec.
    let placed: [GearSpec] = BackLayout.layers.keys.sorted().compactMap { GearSpec.back($0) }

    func layer(_ gear: GearSpec) -> Int { BackLayout.layers[gear.label]! }
    func center(_ gear: GearSpec) -> PlanePoint { BackLayout.center(of: gear.label) }
    func meshes(_ a: GearSpec, _ b: GearSpec) -> Bool {
        BackLayout.meshes.contains { ($0.driver == a.label && $0.driven == b.label) || ($0.driver == b.label && $0.driven == a.label) }
    }

    /// Two meshing gears' axes stand their pitch radii apart, plus the loose-mesh allowance.
    /// No arbor passes through a gear on another axis: where an arbor's span of depth meets a
    /// gear's, the arbor stands outside the gear's tips. The arbors have their own widths since
    /// step 46, up to 4 mm, so a neighbor's teeth could reach one.
    @Test func noArborPassesThroughAGearOnAnotherAxis() {
        for axis in BackLayout.backShaftAxes {
            let shaft = BackLayout.shaft(of: axis), radius = BackLayout.shaftRadius(of: axis.name)
            for label in BackLayout.layers.keys where BackLayout.axisName(of: label) != axis.name {
                let span = BackLayout.span(of: label)
                guard span.upperBound > shaft.lowerBound + 1e-9, shaft.upperBound > span.lowerBound + 1e-9 else { continue }
                let gap = BackLayout.center(of: label).distance(to: axis.position) - GearSpec.back(label)!.tipRadius - radius
                #expect(gap > 0, "arbor \(axis.name) and \(label): \(gap) mm")
            }
        }
    }

    @Test func everyMeshStandsItsPitchRadiiApart() throws {
        for mesh in BackLayout.meshes {
            let a = try #require(GearSpec.back(mesh.driver)), b = try #require(GearSpec.back(mesh.driven))
            let distance = center(a).distance(to: center(b))
            #expect(abs(distance - (a.pitchRadius + b.pitchRadius + BackLayout.meshAllowance)) < 1e-9,
                    "\(a.label) ~ \(b.label): \(distance) mm")
        }
    }

    /// The measured distances hold: n 65 mm above b, g 79.5 mm below it [IAM2016 §1.5]; o 24.4 mm
    /// from n [F2008-SI p.22].
    @Test func measuredAxesKeepTheirDistances() {
        let b = BackLayout.axis("b").position
        #expect(abs(BackLayout.axis("n").position.distance(to: b) - 65) < 1e-9)
        #expect(abs(BackLayout.axis("g").position.distance(to: b) - 79.5) < 1e-9)
        #expect(abs(BackLayout.axis("o").position.distance(to: BackLayout.axis("n").position) - 24.4) < 1e-9)
    }

    /// The axes stand where Fragment A has them: each of the nine found on its CT [PAK2018] is
    /// within 3.5 mm of its place there (docs/research.md, "The back axes on the CT": millimeters
    /// from b seen from the front, read off the slices to about 2 mm). The layout places an axis
    /// from its gears' sizes, which differ from the CT's center distances by up to 2.2 mm (c–d),
    /// so 3.5 mm. Axis e stood on the wrong side of b, and c and d with it, from step 3a to step
    /// 30, with every other test passing: 18 mm or more from their places on the CT, and f, which
    /// follows e, 10 mm from its own.
    @Test func axesStandWhereFragmentAsCTHasThem() {
        let onTheCT: [(axis: String, x: Double, y: Double)] = [
            ("m", -0.2, 46.0), ("g", -0.8, -79.5), ("i", -23.6, -73.2), ("l", 18.4, 14.5), ("h", -15.9, -85.9),
            ("e", 14.9, -10.9), ("c", -5.8, -24.6), ("d", -9.4, -42.5), ("f", 19.5, -73.6),
        ]  // [PAK2018], measured in step 30
        for found in onTheCT {
            let off = BackLayout.axis(found.axis).position.distance(to: PlanePoint(x: found.x, y: found.y))
            #expect(off < 3.5, "axis \(found.axis) is \(off) mm from its place on the CT")
        }
    }

    /// The layout's meshes are the trains' meshes: each one turns its driven arbor at the driver's
    /// rate times −(driver teeth / driven teeth), with the teeth from the gear specs. So the
    /// layout, the specs and `BackGearing` can't drift apart.
    @Test func layoutMeshesAreTheTrainsMeshes() throws {
        func arbor(of gear: String) -> Arbor? {
            BackGearing.all.first { $0.gears.map { $0.replacingOccurrences(of: "*", with: "") }.contains(gear) }
        }
        var checked = 0
        for mesh in BackLayout.meshes {
            // b3 ~ e1 returns the Moon to b's axis; e1's arbor turns unevenly and isn't in BackGearing.
            guard let driver = arbor(of: mesh.driver), let driven = arbor(of: mesh.driven) else { continue }
            let a = try #require(GearSpec.back(mesh.driver)), b = try #require(GearSpec.back(mesh.driven))
            #expect(driven.rate == driver.rate * Fraction(-Int128(a.teeth), Int128(b.teeth)),
                    "\(a.label) ~ \(b.label)")
            checked += 1
        }
        #expect(checked == BackLayout.meshes.count - 1)
        // Every gear of the trains has a spec and a layer.
        for gear in BackGearing.all.flatMap(\.gears).map({ $0.replacingOccurrences(of: "*", with: "") }) {
            #expect(GearSpec.back(gear) != nil && BackLayout.layers[gear] != nil, "\(gear)")
        }
    }

    /// A gear's depth, back to front (z).
    func span(_ gear: GearSpec) -> ClosedRange<Double> { BackLayout.span(of: gear.label) }
    /// How much two gears' depths overlap: 0 when they only touch, face to face.
    func sharedDepth(_ a: GearSpec, _ b: GearSpec) -> Double {
        max(0, min(span(a).upperBound, span(b).upperBound) - max(span(a).lowerBound, span(b).lowerBound))
    }

    /// The gears lie face to face and share depth, as in Fragment A [F2021-SI §5.5.2], without
    /// cutting into each other (step 33). For every pair of gears:
    /// - on one arbor, they stand one behind the other (faces may touch), but for e5 and e6,
    ///   which turn inside e4's toothed ring;
    /// - meshing, they share at least half the thinner one's depth;
    /// - otherwise, if their depths overlap at all, they are apart in plan;
    /// - and two that overlap in plan stand in the order of the 2008 diagram's rows [F2008-SI
    ///   Fig. 14]: the one in the earlier row wholly in front.
    /// And every gear but b1 stands behind b1 and in front of the back plate.
    @Test func gearsThatShareDepthAreApartUnlessTheyMesh() {
        var sharing = 0, ordered = 0
        for (i, a) in placed.enumerated() {
            if a.label != "b1" {
                #expect(span(a).upperBound <= -GearSpec.b1.thickness / 2 && span(a).lowerBound > BackLayout.backPlateFront, "\(a.label)")
            }
            for b in placed[(i + 1)...] {
                let shared = sharedDepth(a, b)
                let distance = center(a).distance(to: center(b))
                let insideE4Ring = Set([a.label, b.label]).isSubset(of: ["e4", "e5", "e6"]) && [a.label, b.label].contains("e4")
                if layer(a) != layer(b), !meshes(a, b), !insideE4Ring, distance < a.tipRadius + b.tipRadius {
                    let (front, back) = layer(a) < layer(b) ? (a, b) : (b, a)
                    ordered += 1
                    #expect(span(front).lowerBound >= span(back).upperBound - 1e-9, "\(front.label) isn't in front of \(back.label), as the diagram has them")
                }
                if distance < 1e-9 {
                    // That e4's ring is wide enough for them: `BackGearMeshTests/tableGearsHitNothing`.
                    #expect(shared < 1e-9 || insideE4Ring, "\(a.label) and \(b.label), on one arbor, overlap front to back by \(shared) mm")
                } else if meshes(a, b) {
                    #expect(shared >= min(a.thickness, b.thickness) / 2 - 1e-9, "\(a.label) ~ \(b.label) share only \(shared) mm of depth")
                } else if shared > 1e-9 {
                    sharing += 1
                    #expect(distance > a.tipRadius + b.tipRadius, "\(a.label) and \(b.label) share depth and overlap in plan: \(distance) mm apart")
                }
            }
        }
        // The rule has something to check: many gears do share depth without meshing.
        #expect(sharing > 20 && ordered > 20)
    }

    /// Each gear found on Fragment A's CT [PAK2018] stands at its depth there (docs/research.md,
    /// "Depths and places on the CT": the middle of its teeth, millimeters behind b1's middle,
    /// good to 0.3 mm near b and 0.6 mm at the bottom of the fragment), within 0.65 mm. Six
    /// stand deeper than that, never shallower, because the published thicknesses [F2021-SI Table
    /// S8] don't fit in the CT's depth: c2 must stand behind b2, which it overlaps in plan, though
    /// the CT reads them at one depth; m2 starts at the Main Plate's back face, 1.8 mm thick; and
    /// g2, h1, h2 and i1 end a chain (e1, d2, e3, f1, g1, h1, h2) in which each gear
    /// overlaps the one before in plan, with about 0.1 mm of slack.
    @Test func gearsStandAtTheirDepthsOnTheCT() {
        let onTheCT: [(gear: String, middle: Double)] = [
            ("l1", 2.4), ("c1", 2.6), ("b2", 3.1), ("c2", 3.2), ("m1", 3.4), ("l2", 4.1),
            ("m2", 7.5), ("e1", 8.0), ("b3", 8.1), ("d2", 9.3), ("e2", 9.5), ("e3", 11.0),
            ("f1", 11.9), ("e4", 12.8), ("g1", 13.5), ("f2", 13.6), ("h1", 14.1), ("g2", 14.5),
            ("h2", 15.0), ("i1", 15.2),
        ]  // [PAK2018], measured 2026-12-11
        let pushedBack: Set<String> = ["c2", "m2", "g2", "h1", "h2", "i1"]
        for found in onTheCT {
            let deeper = -BackLayout.middle(of: found.gear) - found.middle
            if pushedBack.contains(found.gear) {
                #expect(deeper > 0.65 && deeper < 1.3, "\(found.gear) stands \(deeper) mm deeper than on the CT")
            } else {
                #expect(abs(deeper) < 0.65, "\(found.gear) stands \(deeper) mm deeper than on the CT")
            }
        }
        // The Main Plate where the CT has it, and the back plate within 0.8 mm (16.2 ± 0.4 there).
        #expect(abs(-BackLayout.mainPlateFront - 5.4) < 0.3 && abs(-BackLayout.mainPlateBack - 7.5) < 0.3)
        #expect(-BackLayout.backPlateFront > 16.2 && -BackLayout.backPlateFront < 17.0)
    }

    /// The front plates stand in front of everything on b1: the long pillars are its tallest part.
    @Test func frontPlatesStandInFrontOfThePillars() {
        let plateBack = FrontLayout.plateMiddle - FrontLayout.plateThickness / 2
        let tallest = FrontLayout.longPillars.map(\.height).max()!
        #expect(plateBack > GearSpec.b1.thickness / 2 + tallest)
    }

    /// Every gear, both spirals' slots and the small dials lie on the back plate.
    @Test func everythingLiesOnThePlate() {
        let plate = BackLayout.plate
        func onPlate(_ p: PlanePoint, margin: Double) -> Bool {
            p.x - margin >= plate.minX && p.x + margin <= plate.maxX && p.y - margin >= plate.minY && p.y + margin <= plate.maxY
        }
        for gear in placed {
            #expect(onPlate(center(gear), margin: gear.tipRadius), "\(gear.label)")
        }
        for spiral in [BackDialLayout.metonic, BackDialLayout.saros] {
            for degrees in stride(from: 0.0, through: 360.0 * Double(spiral.turns), by: 1) {
                #expect(onPlate(spiral.slotPoint(degreesPastStart: degrees), margin: BackDialLayout.slotWidth / 2), "\(spiral.name) at \(degrees)°")
            }
        }
        for dial in BackDialLayout.subsidiaryDials {
            #expect(onPlate(dial.center, margin: dial.radius), "\(dial.name)")
        }
    }

    /// The small dials sit inside their spiral's innermost turn, clear of the slot.
    @Test func smallDialsSitInsideTheirSpirals() {
        let pairs = [(BackDialLayout.games, BackDialLayout.metonic), (BackDialLayout.callippic, BackDialLayout.metonic),
                     (BackDialLayout.exeligmos, BackDialLayout.saros)]
        for (dial, spiral) in pairs {
            for degrees in stride(from: 0.0, through: 360.0 * Double(spiral.turns), by: 1) {
                let gap = spiral.slotPoint(degreesPastStart: degrees).distance(to: dial.center)
                #expect(gap > dial.radius + BackDialLayout.slotWidth / 2, "\(dial.name) meets the \(spiral.name) slot at \(degrees)°")
            }
        }
        #expect(BackDialLayout.games.center.distance(to: BackDialLayout.callippic.center) > 2 * BackDialLayout.games.radius)
    }

    /// The slot runs on without a step where one half circle hands over to the next, and in the
    /// half centered on the axis its turns are a pitch apart.
    @Test func spiralSlotsAreContinuous() {
        for spiral in [BackDialLayout.metonic, BackDialLayout.saros] {
            for k in 1..<(2 * spiral.turns) {
                let before = spiral.slotPoint(degreesPastStart: 180 * Double(k) - 1e-7)
                let after = spiral.slotPoint(degreesPastStart: 180 * Double(k) + 1e-7)
                #expect(before.distance(to: after) < 1e-4, "\(spiral.name) steps at half circle \(k)")
            }
            let first = spiral.slotPoint(degreesPastStart: 270), second = spiral.slotPoint(degreesPastStart: 630)
            #expect(abs(first.distance(to: second) - 2 * spiral.halfPitch) < 1e-9)
        }
    }

    /// The Metonic slot's outer end, straight down from n, is the Saros slot's outer end, straight
    /// up from g: the two slots probably met [J2020 §2].
    @Test func theTwoSpiralsEndAtOnePoint() {
        let metonicEnd = BackDialLayout.metonic.slotPoint(degreesPastStart: 360 * 5)
        let sarosEnd = BackDialLayout.saros.slotPoint(degreesPastStart: 360 * 4)
        #expect(metonicEnd.distance(to: sarosEnd) < 1e-9)
    }

    /// Each dial turns about the axis of the arbor `BackDials` reads it from, and that axis comes
    /// out through the plate.
    @Test func eachDialCentersOnItsArborsAxis() {
        let dials: [(axis: String, arbor: Arbor)] = [
            (BackDialLayout.metonic.axis, BackGearing.n), (BackDialLayout.saros.axis, BackGearing.g),
            (BackDialLayout.games.axis, BackGearing.o), (BackDialLayout.callippic.axis, BackGearing.callippic),
            (BackDialLayout.exeligmos.axis, BackGearing.i),
        ]
        for dial in dials {
            #expect(dial.axis == dial.arbor.name)
            #expect(BackLayout.axis(dial.axis).carriesDial)
        }
        #expect(BackLayout.axes.filter(\.carriesDial).count == dials.count)
    }
}

/// Where the back pointers stand on the plate at the moments the papers describe.
@Suite struct BackPointerTests {
    let month = MainDrive.daysPerTurn / Epoch.monthsPerYear
    var yearOne: Moment { Epoch.moment.adding(days: Epoch.monthsToMetonicStart * month) }

    /// The difference between two directions, 0 ... 180°.
    func apart(_ a: Double, _ b: Double) -> Double {
        let d = abs(a - b).truncatingRemainder(dividingBy: 360)
        return min(d, 360 - d)
    }

    /// When Metonic year 1 begins, the upper pointers all point straight down [F2008-SI p.21;
    /// J2020 §5] and the lower two are nearly parallel: the Saros pointer 4 cells past the top
    /// (25.8°), the Exeligmos pointer just past its zero at 1 o'clock (32.2°) [J2020 §5].
    @Test func atMetonicYearOneTheUpperPointersPointDownAndTheLowerOnesAlike() {
        let dials = BackDials(at: yearOne)
        #expect(apart(dials.metonicPointerAngle, 180) < 1e-9)
        #expect(apart(dials.gamesPointerAngle, 180) < 1e-9)
        #expect(apart(dials.callippicPointerAngle, 180) < 1e-9)
        #expect(abs(dials.sarosPointerAngle - 4 * 360 / (223.0 / 4)) < 1e-9)
        #expect(apart(dials.sarosPointerAngle, dials.exeligmosPointerAngle) < 10)
        #expect(apart(dials.sarosPointerAngle, dials.exeligmosPointerAngle) > 1)
    }

    /// The fragments' setting: Fragment B's Metonic pointer on day 6 of month 143 and Fragment A's
    /// Exeligmos pointer "a little clockwise of the middle" of its blank sector, which Carman dates
    /// to about 22 February 193 BC [C2017; J2020 §5]. That day the layout puts the Metonic pointer
    /// early in cell 143 and the Exeligmos pointer between the middle of its blank sector (90°
    /// on the plate) and 30° clockwise of it.
    @Test func theFragmentsSettingFitsCarmansDate() throws {
        let dials = BackDials(at: try #require(CalendarDate(year: -192, month: 2, day: 22)).moment)
        #expect(dials.metonicCellNumber == 143)
        #expect(dials.metonicCell.fractionalPart.doubleValue < 0.5)
        #expect(dials.exeligmosSector == 1)
        let pastMiddle = dials.exeligmosPointerAngle - (BackDialLayout.exeligmos.zero + 60)
        #expect(pastMiddle > 0 && pastMiddle < 30, "\(pastMiddle)° past the middle of the blank sector")
    }
}
