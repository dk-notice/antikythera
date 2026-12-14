import Testing
import simd
@testable import AntikytheraApp
import Mechanism
import Scene
@testable import Renderer

/// Cast shadows (step 60, `ShadowMaps`, `ShadowLights`): the studio's softbox and two lamps
/// shadow the parts by shadow maps. On the back gearing with the plates off, where gears stand
/// in front of each other, and with the occlusion off, so only the shadows differ.
@MainActor @Suite struct ShadowTests {
    static let size = (width: 640, height: 400)

    static func scene(shadows: Bool, at moment: Moment = Epoch.moment) throws -> RenderScene {
        let (_, scene) = try SharedScene.get()
        var drawn = scene.scene(at: moment, camera: OrbitCamera(.back).camera, plates: [])
        drawn.occlusion = false
        drawn.shadows = shadows
        return drawn
    }

    static func picture(_ scene: RenderScene) throws -> OffscreenImage {
        try SharedScene.get().renderer.renderOffscreen(scene, width: size.width, height: size.height)
    }

    /// The softbox is the most powerful and widest, high up; the lamps narrow and low, about
    /// 120° apart round the horizon (measured in Lepine: softbox 13° × 11° half-widths at 25° up,
    /// lamps about 2.7° × 1.2° at 13° up, 118° apart). A changed threshold or a broken patch
    /// search would shadow from the wrong places.
    @Test func theSoftboxAndTwoLampsAreSplitOff() throws {
        let lights = try StudioEnvironment.shadowLights.get().lights
        #expect(lights.count == ShadowLights.count)
        let degrees = { (tangent: Float) in atan(tangent) * 180 / .pi }
        let softbox = lights[0], lamps = lights[1...]
        #expect(degrees(softbox.halfWidths.x) > 8 && degrees(softbox.halfWidths.x) < 20)
        #expect(asin(softbox.direction.y) * 180 / .pi > 15)
        for lamp in lamps {
            #expect(degrees(lamp.halfWidths.x) < 5)
            #expect(abs(asin(lamp.direction.y) * 180 / .pi - 13) < 5)
        }
        let apart = acos(dot(lights[1].direction, lights[2].direction)) * 180 / .pi
        #expect(abs(apart - 118) < 10)
    }

    /// Shadows only take light away, and take it from a fair share of what the parts cover: the
    /// gears and pointers shade what stands behind them. Brighter pixels would mean a light's
    /// share given back twice; none darkened, the maps or their lookup broken.
    @Test func shadowsDarkenWhatStandsBehindAndBrightenNothing() throws {
        let plain = try Self.picture(try Self.scene(shadows: false))
        let shadowed = try Self.picture(try Self.scene(shadows: true))
        let changes = AmbientOcclusionTests.changes(from: plain, to: shadowed)
        #expect(changes.count > 10_000)
        #expect(changes.max()! <= 1, "a pixel got brighter with shadows")
        let darkened = changes.filter { $0 < -8 }.count
        // Measured at 640 × 400 (step 60): 11.8% of the covered pixels darkened by over 8
        // levels, none brighter; the limit is about half that.
        #expect(Double(darkened) / Double(changes.count) > 0.05, "\(darkened) of \(changes.count) darkened")
    }

    /// The maps are kept while the parts stay put, and drawn again when they move: a picture of
    /// another date drawn straight after the epoch's is the same as one drawn with fresh maps, so
    /// no stale map is read, and the epoch again is the same as the first. (The camera doesn't
    /// count: the studio is fixed to the world.) Comparing with fresh maps matters: the pointers
    /// move in the main pass, so a later picture differs from the epoch's even with stale maps
    /// (fresh-eyes review, step 64).
    @Test func mapsFollowThePartsWhenTheyMove() throws {
        let (renderer, _) = try SharedScene.get()
        let laterMoment = CalendarDate("-203-06-20")!.moment
        let epoch = try Self.picture(try Self.scene(shadows: true))
        let later = try Self.picture(try Self.scene(shadows: true, at: laterMoment))
        renderer.letGoOfShadowMaps()
        let laterFresh = try Self.picture(try Self.scene(shadows: true, at: laterMoment))
        #expect(later.bgraBytes == laterFresh.bgraBytes, "the maps weren't drawn again when the parts moved")
        #expect(later.bgraBytes != epoch.bgraBytes)
        #expect(try Self.picture(try Self.scene(shadows: true)).bgraBytes == epoch.bgraBytes)
    }

    /// The maps (192 MB, a lot on an 8 GB M1) are let go when the window's Shadows goes off
    /// (Gemini review, 2026-12-13), not by a frame drawn without them: a movie written from the
    /// window shares the renderer and may draw with the other setting.
    @Test func theMapsAreLetGoWhenShadowsGoOff() throws {
        let (renderer, scene) = try SharedScene.get()
        _ = try Self.picture(try Self.scene(shadows: true))
        _ = try Self.picture(try Self.scene(shadows: false))
        #expect(renderer.holdsShadowMaps, "a frame without shadows let the maps go")
        let viewer = Viewer(renderer: renderer, scene: scene, moment: Epoch.moment, view: .back)
        _ = try viewer.perform(.shadows(false))
        #expect(!renderer.holdsShadowMaps)
    }

    /// `--render` casts shadows unless `--shadows off`, through the same option a movie and the
    /// window read; off, the picture is the studio light alone, even after a shadowed frame.
    @Test func renderFollowsTheShadowsOption() throws {
        let (renderer, scene) = try SharedScene.get()
        func frame(_ extra: [String]) throws -> [UInt8] {
            var options = try LaunchOptions.parse(["--render", "a.png", "--view", "back", "--plates", "none",
                                                   "--occlusion", "off", "--age", "toned"] + extra).get()
            options.date = CalendarDate(Epoch.moment)
            return try AntikytheraMain.frame(options, width: Self.size.width, height: Self.size.height,
                                             renderer: renderer, scene: scene, passes: 1).bgraBytes
        }
        #expect(try frame([]) == (try Self.picture(try Self.scene(shadows: true))).bgraBytes)
        #expect(try frame(["--shadows", "off"]) == (try Self.picture(try Self.scene(shadows: false))).bgraBytes)
    }
}
