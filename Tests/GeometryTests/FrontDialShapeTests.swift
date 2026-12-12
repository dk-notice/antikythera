import Foundation
@testable import Mechanism
import Testing
import simd
@testable import Geometry

/// The front dial's shapes: the spheres and the drilled sink floor are closed solids of the
/// right size, the names read clockwise from the front, unmirrored, tops out, and stay inside
/// their scales.
@Suite struct FrontDialShapeTests {
    @Test func spheresAreClosedAndTheRightSize() {
        let r = 3.0
        let sphere = SphereShape.mesh(radius: r), half = SphereShape.hemisphere(radius: r)
        #expect(MeshChecks.edgeProblems(sphere).isEmpty)
        #expect(MeshChecks.edgeProblems(half).isEmpty)
        // Within 2% of a true sphere's volume: the facets cut a little off.
        #expect(abs(MeshChecks.volume(sphere) / (4 / 3 * .pi * r * r * r) - 1) < 0.02)
        #expect(abs(MeshChecks.volume(half) / (2 / 3 * .pi * r * r * r) - 1) < 0.02)
        #expect(half.positions.allSatisfy { $0.z >= 0 })
    }

    /// A planet's stone: a closed dome as wide and high as asked (a half ellipsoid, 2/3 π r² h,
    /// within 2%), its base at z = 0; the normals point out of the squashed surface.
    @Test func stoneIsAClosedDomeOfItsSize() {
        let d = FrontDialLayout.stoneDiameter, h = FrontDialLayout.stoneHeight
        let stone = SphereShape.cabochon(diameter: d, height: h)
        #expect(MeshChecks.edgeProblems(stone).isEmpty)
        #expect(abs(MeshChecks.volume(stone) / (2 / 3 * .pi * d * d / 4 * h) - 1) < 0.02)
        #expect(stone.positions.allSatisfy { $0.z >= 0 && $0.z <= Float(h) + 1e-5 })
        #expect(abs(Double(stone.positions.map(\.z).max()!) - h) < 1e-5)
        #expect(zip(stone.positions, stone.normals).allSatisfy { p, n in p.z == 0 || simd_dot(SIMD3(p.x, p.y, p.z * Float(d * d / 4 / (h * h))), n) > 0 })
    }

    /// The Earth's dome: a closed shell and post (touching pieces), its rim as wide as asked at
    /// z = 0, its crown as high, its post standing from its base.
    @Test func earthDomeIsClosedAndItsSize() {
        let a = 12.0, h = 4.3
        let dome = SphereShape.dome(radius: a, height: h, shell: 0.4, postRadius: 1.5, postBase: -0.6)
        #expect(dome.edgeProblems(touchingShells: true).isEmpty)
        #expect(abs(Double(dome.positions.map(\.z).max()!) - h) < 1e-5)
        #expect(abs(Double(dome.positions.map(\.z).min()!) + 0.6) < 1e-5)
        let reach = dome.positions.map { Double(simd_length(SIMD2($0.x, $0.y))) }.max()!
        #expect(abs(reach - a) < 1e-4)
    }

    /// The Moon phase cylinder (step 40) with the arbor behind its disc: closed (touching
    /// pieces), 60 mm across, its disc in front of z = 0 and its rim 6.3 mm behind it, with no
    /// material in the squared hole, q1's hole or the sphere's hole; with the rod on the front
    /// (step 41), closed, its face whole where the sphere stands and nothing behind the disc but
    /// the rim; a collared dome reaches down by its collar. The spacer: closed,
    /// between its radii, from the disc's back to its height, open over the arbor's side.
    @Test func moonCylinderIsClosedWithItsHolesAndRim() {
        typealias L = FrontDialLayout
        let cylinder = MoonCylinderShape.mesh(.arborBehind)
        #expect(cylinder.edgeProblems(touchingShells: true).isEmpty)
        let reach = cylinder.positions.map { Double(simd_length(SIMD2($0.x, $0.y))) }.max()!
        #expect(abs(reach - L.moonCylinderRadius) < 1e-4)
        #expect(abs(Double(cylinder.positions.map(\.z).max()!) - L.moonCylinderDiscThickness) < 1e-5)
        #expect(abs(Double(cylinder.positions.map(\.z).min()!) + L.moonCylinderRimHeight) < 1e-5)
        // The disc's front face has no triangle over any hole's middle, and has one beside them.
        func frontCovers(_ x: Double, _ y: Double, on other: Mesh? = nil) -> Bool {
            let cylinder = other ?? cylinder
            let p = SIMD2(Float(x), Float(y)), top = Float(L.moonCylinderDiscThickness)
            return stride(from: 0, to: cylinder.indices.count, by: 3).contains { t in
                let v = (0..<3).map { cylinder.positions[Int(cylinder.indices[t + $0])] }
                guard v.allSatisfy({ abs($0.z - top) < 1e-5 }) else { return false }
                let a = SIMD2(v[0].x, v[0].y), b = SIMD2(v[1].x, v[1].y), c = SIMD2(v[2].x, v[2].y)
                func side(_ p: SIMD2<Float>, _ q: SIMD2<Float>, _ r: SIMD2<Float>) -> Float { (q.x - p.x) * (r.y - p.y) - (q.y - p.y) * (r.x - p.x) }
                let s = [side(a, b, p), side(b, c, p), side(c, a, p)]
                return s.allSatisfy { $0 >= 0 } || s.allSatisfy { $0 <= 0 }
            }
        }
        #expect(!frontCovers(0, 0) && !frontCovers(0, L.q1Out) && !frontCovers(0, L.moonSphereRadiusOut))
        #expect(!frontCovers(L.moonSphereHoleDiameter / 2 - 0.2, L.moonSphereRadiusOut))
        #expect(frontCovers(0, -10) && frontCovers(15, 0) && frontCovers(L.moonSphereHoleDiameter / 2 + 0.2, L.moonSphereRadiusOut))

        // With the rod on the front (step 41) the face is whole where the sphere stands, and
        // nothing stands behind the disc but the rim: no cheeks.
        let plain = MoonCylinderShape.mesh(.rodOnFront)
        #expect(plain.edgeProblems(touchingShells: true).isEmpty)
        #expect(plain.positions.allSatisfy { $0.z > -1e-5 || Double(simd_length(SIMD2($0.x, $0.y))) > L.moonCylinderRadius - L.moonCylinderWall - 1e-4 })
        #expect(cylinder.positions.contains { $0.z < -1e-5 && Double(simd_length(SIMD2($0.x, $0.y))) < L.moonCheeksAlong.upperBound + 1 })
        #expect(abs(Double(plain.positions.map(\.z).min()!) + L.moonCylinderRimHeight) < 1e-5)
        #expect(frontCovers(0, L.moonSphereRadiusOut, on: plain) && !frontCovers(0, 0, on: plain) && !frontCovers(0, L.q1Out, on: plain))

        let collared = SphereShape.dome(radius: 12, height: 12, shell: 0.4, postRadius: 1.5, postBase: -0.5, collar: 1)
        #expect(collared.edgeProblems(touchingShells: true).isEmpty)
        #expect(abs(Double(collared.positions.map(\.z).min()!) + 1) < 1e-5)

        let spacer = MoonCylinderShape.spacer()
        #expect(spacer.edgeProblems().isEmpty)
        // About its own center, out along +y [CDC2016 §1].
        let c = Float(L.moonSpacerCenterOut)
        let radii = spacer.positions.map { Double(simd_length(SIMD2($0.x, $0.y - c))) }
        #expect(abs(radii.min()! - L.moonSpacerRadii.lowerBound) < 1e-3 && abs(radii.max()! - L.moonSpacerRadii.upperBound) < 1e-3)
        #expect(abs(Double(spacer.positions.map(\.z).min()!) + L.moonSpacerHeight) < 1e-5 && spacer.positions.allSatisfy { $0.z <= 1e-5 })
        // Nothing of it within the opening, 41.5° either side of +y about its center.
        let halfOpen = Float(tan(L.moonSpacerOpening / 2 * .pi / 180))
        #expect(spacer.positions.allSatisfy { !($0.y > c && abs($0.x) < ($0.y - c) * halfOpen * 0.99) })
        // Its end faces fill only the part-circle: none of their triangles lies over the axis
        // or the opening (a point there is in a triangle seen from the front).
        func covered(_ x: Float, _ y: Float) -> Bool {
            stride(from: 0, to: spacer.indices.count, by: 3).contains { t in
                let v = (0..<3).map { spacer.positions[Int(spacer.indices[t + $0])] }
                func side(_ p: SIMD3<Float>, _ q: SIMD3<Float>) -> Float { (q.x - p.x) * (y - p.y) - (q.y - p.y) * (x - p.x) }
                let s = [side(v[0], v[1]), side(v[1], v[2]), side(v[2], v[0])]
                return s.allSatisfy { $0 > 1e-6 } || s.allSatisfy { $0 < -1e-6 }
            }
        }
        let middle = Float((L.moonSpacerRadii.lowerBound + L.moonSpacerRadii.upperBound) / 2)
        #expect(!covered(0, 0) && !covered(3, -2) && !covered(0, c + middle))
        #expect(covered(0, c - middle) && covered(middle, c) && covered(-middle, c))
    }

    /// The Dragon Hand: its bar and disc closed (each edge shared by two faces), reaching to its
    /// length both ways, the Head's tip and the Tail's prongs; the disc as wide as the layout's
    /// (step 42).
    @Test func dragonHandIsClosedAndReachesBothWays() {
        let hand = PointerShape.dragonHandMesh()
        let reach = Float(FrontDialLayout.dragonHand.to)
        #expect(abs(hand.positions.map(\.y).max()! - reach) < 1e-5)
        #expect(abs(hand.positions.map(\.y).min()! + reach) < 1e-5)
        #expect(abs(hand.positions.map(\.x).max()! - Float(FrontDialLayout.dragonDiscRadius)) < 1e-3)
        #expect(MeshChecks.edgeProblems(hand).isEmpty)
        #expect(MeshChecks.volume(hand) > 0)
    }

    /// The Sun's rays: a closed star with as many tips as the layout says, each at the tips'
    /// radius, the first along the pointer; as much metal as a star of that outline.
    @Test func sunRaysAreAClosedStar() {
        typealias L = FrontDialLayout
        let rays = SunRaysShape.mesh(thickness: 0.8)
        #expect(MeshChecks.edgeProblems(rays).isEmpty)
        let front = Set(rays.positions.filter { $0.z > 0 }.map { SIMD2(($0.x * 1000).rounded(), ($0.y * 1000).rounded()) })
        let tips = front.filter { abs(simd_length($0) / 1000 - Float(L.sunRaysTip)) < 1e-3 }
        #expect(tips.count == L.sunRayCount && tips.contains(SIMD2(0, Float(L.sunRaysTip) * 1000)))
        #expect(front.allSatisfy { simd_length($0) / 1000 > Float(L.sunRaysRoot) - 1e-3 })
        // Each ray and the wedge under it: two triangles of half the root's and tip's product
        // times the sine of the half step.
        let area = Double(2 * L.sunRayCount) * 0.5 * L.sunRaysRoot * L.sunRaysTip * sin(.pi / Double(L.sunRayCount))
        #expect(abs(MeshChecks.volume(rays) / (area * 0.8) - 1) < 1e-4)
    }

    /// The sink's floor: as much bronze as the ring less 365 holes, and every hole where
    /// `FrontDialLayout` puts it: no material within a hole's radius of its center.
    @Test func sinkFloorIsDrilledWhereTheHolesAre() {
        let inner = FrontLayout.calendarInner, outer = FrontLayout.dialRadius, t = 0.6
        let holes = FrontDialLayout.holeDegrees(), d = FrontDialLayout.holeDiameter
        let floor = RingShape.drilled(inner: inner, outer: outer, thickness: t, holeCircle: FrontLayout.holeCircleRadius,
                                      holeDegrees: holes, holeDiameter: d)
        // Each hole is cut as a 12-sided polygon: 6 r² sin 30° of area.
        let hole = 6 * (d / 2) * (d / 2) * sin(Double.pi / 6)
        let expected = (Double.pi * (outer * outer - inner * inner) - Double(holes.count) * hole) * t
        #expect(abs(MeshChecks.volume(floor) / expected - 1) < 0.0005)
        let points = floor.positions.map { PlanePoint(x: Double($0.x), y: Double($0.y)) }
        for center in FrontDialLayout.holeCenters() {
            // Only points near the circle of holes can be inside one.
            let near = points.lazy.filter { abs($0.y - center.y) < d && abs($0.x - center.x) < d }
                .map { $0.distance(to: center) }.min() ?? .infinity
            #expect(near > d / 2 * 0.98)
        }
    }

    /// Γ at the top of the dial: its bar runs right of its stem seen from the front (not
    /// mirrored) at its top, which faces out; a word's first letter stands anticlockwise of its
    /// last, so it reads clockwise.
    @Test func frontNamesReadClockwiseUnmirroredTopsOut() {
        let gamma = Lettering(text: "Γ", around: PlanePoint(x: 0, y: 0), radius: 70, clockwiseFromTwelve: 0, height: 1.8)
        let points = LetteringShape.outlines(of: gamma).flatMap { $0.outer }
        let top = points.filter { $0.y > 70.5 }, bottom = points.filter { $0.y < 69.5 }
        #expect(!top.isEmpty && !bottom.isEmpty)
        #expect(top.map(\.x).reduce(0, +) / Double(top.count) > bottom.map(\.x).reduce(0, +) / Double(bottom.count) + 0.2)

        let word = Lettering(text: "ΛΙ", around: PlanePoint(x: 0, y: 0), radius: 70, clockwiseFromTwelve: 90, height: 1.8)
        let letters = LetteringShape.outlines(of: word)
        // At 3 o'clock, clockwise is downward: the Λ (first) stands above the Ι.
        let ys = letters.map { $0.outer.map(\.y).reduce(0, +) / Double($0.outer.count) }
        #expect(letters.count == 2 && ys[0] > ys[1])
    }

    /// The longest names fit their sectors: each sign's within its 30°, each month's within its 30
    /// days, with room to spare.
    @Test func namesFitTheirSectors() {
        func span(_ line: Lettering) -> Double {
            let angles = LetteringShape.outlines(of: line).flatMap { $0.outer }.map { atan2($0.x, $0.y) * 180 / .pi }
            let relative = angles.map { a -> Double in
                var d = a - line.upDegrees
                while d > 180 { d -= 360 }
                while d < -180 { d += 360 }
                return d
            }
            return relative.max()! - relative.min()!
        }
        for line in FrontDialLayout.signLettering() { #expect(span(line) < 26, "\(line.text)") }
        for line in FrontDialLayout.monthLettering() { #expect(span(line) < 26, "\(line.text)") }
    }
}
