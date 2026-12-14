import Testing
@testable import AntikytheraApp
import Mechanism
@testable import Renderer

/// The bronze's age (step 63, `Age`): freshly polished, lightly toned or used. A look only: it recolors the
/// plain bronze and leaves every other material, every part and every reading alone.
@MainActor @Suite struct AgeTests {
    /// Only plain bronze ages, and only used bronze is worn: the dark bronze keeps the pointers
    /// readable, pale still means hypothetical, and iron, wood and the stones keep their colors.
    @Test func onlyPlainBronzeAges() {
        let others: [Material] = [.paleBronze, .darkBronze, .darkPaleBronze, .iron, .paleIron, .blueSteel, .darkBlueSteel,
                                  .engraving, .wood, .turnedWood, .gold, .silver, .phaseDark, .turquoise, .lapisLazuli,
                                  .redOnyx, .whiteCrystal, .obsidian]
        for age in Age.allCases {
            for material in others {
                let aged = age.aged(material)
                #expect(aged.material == material && !aged.worn, "\(age) changed \(material)")
            }
        }
        #expect(Age.toned.aged(.bronze) == (Material.bronze, false))
        #expect(Age.polished.aged(.bronze) == (Material.polishedBronze, false))
        #expect(Age.used.aged(.bronze) == (Material.usedBronze, true))
        #expect(Material.polishedBronze.problems.isEmpty && Material.usedBronze.problems.isEmpty)
    }

    /// The back, drawn without occlusion, shadows or finishes, so only the age differs: its mean
    /// color over the parts. Mostly the Back Plate's bronze.
    static func meanColor(_ age: Age) throws -> SIMD3<Double> {
        let (renderer, scene) = try SharedScene.get()
        var drawn = scene.scene(at: Epoch.moment, camera: OrbitCamera(.back).camera)
        drawn.occlusion = false
        drawn.shadows = false
        drawn.finishes = false
        drawn.age = age
        let image = try renderer.renderOffscreen(drawn, width: 320, height: 200)
        let background = FrameRenderer.backgroundSRGB
        var sum = SIMD3<Double>.zero, count = 0.0
        for y in 0..<image.height {
            for x in 0..<image.width {
                let p = image.pixel(x: x, y: y)
                if (p.red, p.green, p.blue) == background { continue }
                sum += SIMD3(Double(p.red), Double(p.green), Double(p.blue))
                count += 1
            }
        }
        return sum / count
    }

    /// Freshly polished draws paler and pinker than lightly toned, its blue nearer its red, as the
    /// measured fresh color is; used draws darker and browner, its blue further from its red.
    @Test func polishedIsPalerAndUsedBrowner() throws {
        let toned = try Self.meanColor(.toned), polished = try Self.meanColor(.polished), used = try Self.meanColor(.used)
        func blueToRed(_ c: SIMD3<Double>) -> Double { c.z / c.x }
        func brightness(_ c: SIMD3<Double>) -> Double { c.x + c.y + c.z }
        #expect(blueToRed(polished) > blueToRed(toned) + 0.03, "polished \(polished), toned \(toned)")
        #expect(blueToRed(used) < blueToRed(toned) - 0.03, "used \(used), toned \(toned)")
        #expect(brightness(polished) > brightness(toned), "polished \(polished), toned \(toned)")
        #expect(brightness(used) < brightness(toned) * 0.9, "used \(used), toned \(toned)")
    }

    /// Used bronze is more than its brown: drawn in the used color but with no wear (the color
    /// set on the parts directly, lightly toned), its rubbed edges, blotches and darker recesses are
    /// gone, so the two pictures differ, the edges lighter and the recesses darker.
    @Test func usedBronzeShowsWear() throws {
        let (renderer, scene) = try SharedScene.get()
        var drawn = scene.scene(at: Epoch.moment, camera: OrbitCamera(.back).camera, plates: [.main])
        drawn.shadows = false
        drawn.finishes = false
        var unworn = drawn
        for i in unworn.items.indices where unworn.items[i].material == .bronze { unworn.items[i].material = .usedBronze }
        drawn.age = .used
        let worn = try renderer.renderOffscreen(drawn, width: 640, height: 400)
        let plain = try renderer.renderOffscreen(unworn, width: 640, height: 400)
        let changes = AmbientOcclusionTests.changes(from: plain, to: worn)
        let lighter = changes.filter { $0 > 4 }.count, darker = changes.filter { $0 < -4 }.count
        #expect(Double(lighter) / Double(changes.count) > 0.01, "\(lighter) of \(changes.count) lighter")
        #expect(Double(darker) / Double(changes.count) > 0.01, "\(darker) of \(changes.count) darker")
    }
}
