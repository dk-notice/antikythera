import simd
import Testing
@testable import AntikytheraApp
import Geometry
import Mechanism
import Scene
import Renderer

/// The ambient occlusion (step 59, `ScreenSpaceOcclusion`) and the supersampled stills that came
/// with it (`Supersampling`), on the back gearing with the plates off, where gears lie face to
/// face (the step 34 case). Drawn without shadows (step 60), so only the occlusion differs.
@MainActor @Suite struct AmbientOcclusionTests {
    static let size = (width: 640, height: 400)

    /// The back gearing at the epoch; `bronze`, if given, stands in for the app's bronze.
    static func picture(occlusion: Bool, passes: Int = 1, bronze: Material? = nil) throws -> OffscreenImage {
        let (renderer, scene) = try SharedScene.get()
        var drawn = scene.scene(at: Epoch.moment, camera: OrbitCamera(.back).camera, plates: [])
        drawn.occlusion = occlusion
        drawn.shadows = false
        if let bronze {
            for i in drawn.items.indices where drawn.items[i].material == .bronze { drawn.items[i].material = bronze }
        }
        return try renderer.renderOffscreen(drawn, width: size.width, height: size.height, passes: passes)
    }

    /// The bronze the limits below were measured in (step 59), kept here so a new color for the
    /// app's bronze can't move them (step 61's lighter bronze darkened 3.8% of the pixels, not
    /// 8.6%; owner, 2026-12-13). The test is about the occlusion, not the color.
    static let measuredBronze = Material.metal(Material.linear(fromSRGB: [0.74, 0.52, 0.30]), roughness: 0.3)

    /// The brightest channel's change at each pixel the parts cover (not the background), from
    /// `before` to `after`, in 8-bit levels.
    static func changes(from before: OffscreenImage, to after: OffscreenImage) -> [Int] {
        let background = FrameRenderer.backgroundSRGB
        var found: [Int] = []
        for y in 0..<before.height {
            for x in 0..<before.width {
                let a = before.pixel(x: x, y: y), b = after.pixel(x: x, y: y)
                if (a.red, a.green, a.blue) == background { continue }
                found.append(Int(max(b.red, b.green, b.blue)) - Int(max(a.red, a.green, a.blue)))
            }
        }
        return found
    }

    /// Occlusion only takes light away, takes it where parts close a point in, and leaves open
    /// faces as they were. Without the gaps darkened the step's purpose is lost; with open faces
    /// darkened too (a bad normal, the background read as a surface), the whole machine dims.
    @Test func darkensTheGapsAndLeavesOpenFacesAlone() throws {
        let plain = try Self.picture(occlusion: false, bronze: Self.measuredBronze)
        let occluded = try Self.picture(occlusion: true, bronze: Self.measuredBronze)
        let changes = Self.changes(from: plain, to: occluded)
        #expect(changes.count > 10_000)
        // One level for rounding: the light is darkened before tone mapping, which keeps order.
        #expect(changes.max()! <= 1, "a pixel got brighter with occlusion")
        let darkened = changes.filter { $0 < -4 }.count
        let unchanged = changes.filter { abs($0) <= 1 }.count
        // Measured at 640 × 400 (step 59): 8.6% of the covered pixels darkened by over 4 levels,
        // 78% within a level; the limits are about half those margins.
        #expect(Double(darkened) / Double(changes.count) > 0.04, "\(darkened) of \(changes.count) darkened")
        #expect(Double(unchanged) / Double(changes.count) > 0.6, "\(unchanged) of \(changes.count) unchanged")
    }

    /// Where the darkening falls, on a made-up scene that can't change with the design: a block
    /// 30 mm square and 3 mm tall standing on a plate, seen from straight above. (Not taller:
    /// from above only the block's top shows, and a top beyond the 6 mm reach, `traceSlice` in
    /// `AmbientOcclusion.metal`, darkens nothing.) The plate is darkened in a strip along
    /// each side of the block's foot, where the block's wall closes it in, and left as it was on
    /// the block's top and well away from the block. An occlusion read shifted or smeared across
    /// the picture can darken as much in all, but in the wrong places, and
    /// `darkensTheGapsAndLeavesOpenFacesAlone` counts only how much.
    @Test func darkeningFallsAtTheFootOfAWall() throws {
        // A renderer of its own: the shared one is only read (`SharedScene`).
        let renderer = try FrameRenderer()
        let meshes = MeshList()
        let plate = try meshes.add(PlateShape.mesh(minX: -60, maxX: 60, minY: -60, maxY: 60, thickness: 2))
        let block = try meshes.add(PlateShape.mesh(minX: -15, maxX: 15, minY: -15, maxY: 15, thickness: 3))
        let matte = Material.metal(Material.linear(fromSRGB: [0.74, 0.52, 0.30]), roughness: 0.6)
        let distance: Float = 400, side = 320
        let camera = Camera(position: [0, 0, distance], target: .zero, fieldOfView: Float(OrbitCamera.fieldOfView), near: 1, far: 2000)
        func picture(occlusion: Bool) throws -> OffscreenImage {
            var drawn = RenderScene(meshes: meshes, camera: camera, items: [
                DrawItem(mesh: plate, transform: matrix_identity_float4x4, material: matte),
                DrawItem(mesh: block, transform: simd_float4x4(columns: ([1, 0, 0, 0], [0, 1, 0, 0], [0, 0, 1, 0], [0, 0, 2.5, 1])), material: matte),
            ])
            drawn.occlusion = occlusion
            drawn.shadows = false
            return try renderer.renderOffscreen(drawn, width: side, height: side)
        }
        let plain = try picture(occlusion: false), occluded = try picture(occlusion: true)
        // The mean change of the brightest channel over the pixels showing the points x, y (mm) at
        // height z, by a pinhole camera straight above; image y runs down.
        func meanChange(x: ClosedRange<Double>, y: ClosedRange<Double>, z: Double) -> Double {
            let scale = Double(side) / 2 / (Double(distance) - z) / tan(OrbitCamera.fieldOfView / 2)
            func px(_ mm: Double) -> Int { Int((Double(side) / 2 + mm * scale).rounded()) }
            var total = 0, count = 0
            for row in px(-y.upperBound)...px(-y.lowerBound) {
                for column in px(x.lowerBound)...px(x.upperBound) {
                    let a = plain.pixel(x: column, y: row), b = occluded.pixel(x: column, y: row)
                    total += Int(max(b.red, b.green, b.blue)) - Int(max(a.red, a.green, a.blue))
                    count += 1
                }
            }
            return Double(total) / Double(count)
        }
        let strips = [meanChange(x: 15.5...18, y: -10...10, z: 1), meanChange(x: -18 ... -15.5, y: -10...10, z: 1),
                      meanChange(x: -10...10, y: 15.5...18, z: 1), meanChange(x: -10...10, y: -18 ... -15.5, z: 1)]
        let top = meanChange(x: -12...12, y: -12...12, z: 4)
        let away = [meanChange(x: 35...50, y: -10...10, z: 1), meanChange(x: -50 ... -35, y: -10...10, z: 1),
                    meanChange(x: -10...10, y: 35...50, z: 1), meanChange(x: -10...10, y: -50 ... -35, z: 1)]
        // Measured at 320 × 320 (step 66): the strips 6.9 to 8.5 levels darker, the top 0.55, the
        // plate away from the block under 0.02. With the occlusion read 12 pixels to the side,
        // two strips 0 and the top 2.3. The limits are about halfway; away, chosen.
        #expect(strips.allSatisfy { $0 < -3.5 }, "strips: \(strips)")
        #expect(top > -1.4, "top: \(top)")
        #expect(away.allSatisfy { $0 > -0.5 }, "away: \(away)")
    }

    /// Off, nothing is darkened: the picture is the studio light alone, as before step 59.
    @Test func offDrawsTheStudioLightAlone() throws {
        let plain = try Self.picture(occlusion: false)
        let (renderer, scene) = try SharedScene.get()
        var drawn = scene.scene(at: Epoch.moment, camera: OrbitCamera(.back).camera, plates: [])
        drawn.occlusion = false
        drawn.shadows = false
        // Drawn again after an occluded frame, which leaves its half-size images behind.
        _ = try Self.picture(occlusion: true)
        #expect(try renderer.renderOffscreen(drawn, width: Self.size.width, height: Self.size.height).bgraBytes
                == plain.bgraBytes)
    }

    /// `--render` draws with occlusion unless `--occlusion off`, through the same option a movie
    /// and the window read.
    @Test func renderFollowsTheOcclusionOption() throws {
        let (renderer, scene) = try SharedScene.get()
        func frame(_ extra: [String]) throws -> [UInt8] {
            var options = try LaunchOptions.parse(["--render", "a.png", "--view", "back", "--plates", "none", "--shadows", "off",
                                                   "--age", "toned"] + extra).get()
            options.date = CalendarDate(Epoch.moment)
            return try AntikytheraMain.frame(options, width: Self.size.width, height: Self.size.height,
                                             renderer: renderer, scene: scene, passes: 1).bgraBytes
        }
        #expect(try frame(["--occlusion", "off"]) == (try Self.picture(occlusion: false)).bgraBytes)
        #expect(try frame([]) == (try Self.picture(occlusion: true)).bgraBytes)
    }

    /// A polished face's reflection is darkened where something blocks it even when the face is
    /// seen past 45° from its normal, as the back plate's spiral grooves' walls are: the angle was
    /// clamped at a right angle to the camera ray there, so the cone was looked for in the wrong
    /// place (Gemini review, 2026-12-13). Every part a polished metal, so it has no diffuse light
    /// and occlusion takes only the reflection's share; the back view with its plate.
    @Test func reflectionsAreOccludedAtASlant() throws {
        let (renderer, scene) = try SharedScene.get()
        func picture(occlusion: Bool) throws -> OffscreenImage {
            var drawn = scene.scene(at: Epoch.moment, camera: OrbitCamera(.back).camera, plates: [.back])
            drawn.occlusion = occlusion
            drawn.shadows = false
            drawn.finishes = false
            for i in drawn.items.indices { drawn.items[i].material = Self.mirror }
            return try renderer.renderOffscreen(drawn, width: Self.size.width, height: Self.size.height)
        }
        let changes = Self.changes(from: try picture(occlusion: false), to: try picture(occlusion: true))
        let darkened = Double(changes.filter { $0 < -8 }.count) / Double(changes.count)
        #expect(changes.max()! <= 1, "a pixel got brighter with occlusion")
        // Measured at 640 × 400 (2026-12-13): 3.83% of the covered pixels darkened by over 8
        // levels; 3.35% with the angle clamped. The limit is halfway.
        #expect(darkened > 0.036, "\(darkened * 100)% darkened")
    }

    /// The occlusion sees the cut: through a half cutaway, the gears it lays open, face to face,
    /// are darkened in their gaps, and nothing gets brighter. Drawn from the uncut parts (the
    /// occlusion pass without the cut), the occlusion reads the distances of surfaces the cut
    /// removed, and what shows through the opening is hardly darkened at all.
    @Test func occlusionSeesTheCut() throws {
        let (renderer, scene) = try SharedScene.get()
        func picture(occlusion: Bool) throws -> OffscreenImage {
            var drawn = scene.scene(at: Epoch.moment, camera: OrbitCamera(.side).camera,
                                    cutaway: Cutaway(kind: .half, angle: 90, open: 1))
            drawn.occlusion = occlusion
            drawn.shadows = false
            return try renderer.renderOffscreen(drawn, width: 320, height: 200)
        }
        let changes = Self.changes(from: try picture(occlusion: false), to: try picture(occlusion: true))
        let darkened = Double(changes.filter { $0 < -4 }.count) / Double(changes.count)
        #expect(changes.max()! <= 1, "a pixel got brighter with occlusion")
        // Measured at 320 × 200 (step 66): 8.8% of the covered pixels darkened by over 4 levels
        // (uncut, the same view: 0.36%); with the occlusion pass drawn uncut, 0.57%. The limit
        // is about halfway.
        #expect(darkened > 0.04, "\(darkened * 100)% darkened")
    }

    /// A polished metal for `reflectionsAreOccludedAtASlant`: under roughness 0.2 the reflection
    /// is occluded by its own cone alone.
    static let mirror = Material.metal(Material.linear(fromSRGB: [0.9, 0.9, 0.9]), roughness: 0.1)

    /// A supersampled still is the average of its passes: as bright overall as one pass, and
    /// different only where the passes differ (edges, fine detail). A pass counted twice or left
    /// out, or the sum not divided by the passes, shifts the whole picture.
    @Test func supersampledStillKeepsTheBrightness() throws {
        let one = try Self.picture(occlusion: true)
        let many = try Self.picture(occlusion: true, passes: Supersampling.stillPasses)
        #expect(one.bgraBytes != many.bgraBytes)
        func mean(_ image: OffscreenImage) -> Double {
            Double(image.bgraBytes.enumerated().filter { $0.offset % 4 != 3 }.reduce(0) { $0 + Int($1.element) })
                / Double(image.width * image.height * 3)
        }
        // Measured at 640 × 400 (step 59): the means differ by 0.08 levels.
        #expect(abs(mean(one) - mean(many)) < 1, "\(mean(one)) against \(mean(many))")
    }
}
