import AVFoundation
import CoreGraphics
import Foundation
import ImageIO
import Testing
@testable import AntikytheraApp
import Mechanism
@testable import Scene
import Renderer

/// Movies (step 9a): their frames' moments and cameras, the files `--video` and the `video`
/// command write, and that a frame is the picture `--render` draws at the same moment.
/// A class, not a struct, so each test's instance removes the temporary folder when it ends.
@MainActor @Suite(.serialized) final class MovieTests {
    static let epoch = CalendarDate("-204-05-12T13:21")!.moment
    static let yearLater = CalendarDate("-203-05-12T13:21")!.moment
    nonisolated static let folder = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("antikythera-movie-tests-\(getpid())")

    deinit { try? FileManager.default.removeItem(at: Self.folder) }

    static func movie(_ name: String, format: Movie.Format = .h264, frames: Int = 6) -> Movie {
        Movie(path: folder.appendingPathComponent(name).path, from: epoch, to: yearLater,
              duration: Fraction(Int128(frames), 30), width: 320, height: 200, format: format, caption: false,
              credit: false)
    }

    static func write(_ movie: Movie) async throws {
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let (renderer, scene) = try SharedScene.get()
        try await movie.write(scene: scene, renderer: renderer,
                              plates: Plate.shownByDefault, options: .standard)
    }

    /// The frame `--render` draws for a movie's frame: its moment, its camera.
    static func rendered(_ movie: Movie, frame index: Int) throws -> OffscreenImage {
        let (renderer, scene) = try SharedScene.get()
        var drawn = scene.scene(at: movie.moment(ofFrame: index), camera: movie.camera(ofFrame: index).camera)
        drawn.age = .used  // a movie's default, as the window's
        return try renderer.renderOffscreen(drawn, width: movie.width, height: movie.height, passes: Supersampling.stillPasses)
    }

    static func bgra(_ image: CGImage) -> [UInt8] {
        var bytes = [UInt8](repeating: 0, count: image.width * image.height * 4)
        bytes.withUnsafeMutableBytes { buffer in
            let context = CGContext(data: buffer.baseAddress, width: image.width, height: image.height, bitsPerComponent: 8,
                                    bytesPerRow: image.width * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                    bitmapInfo: CGBitmapInfo.byteOrder32Little.rawValue | CGImageAlphaInfo.premultipliedFirst.rawValue)!
            context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        }
        return bytes
    }

    /// The first frame shows the start date and the last the end date exactly; between, each
    /// frame is its share of the range, worked out from the start, not added up.
    @Test func framesRunExactlyFromTheStartToTheEndDate() {
        let movie = Self.movie("dates.mp4", frames: 300)
        #expect(movie.frameCount == 300)
        #expect(movie.moment(ofFrame: 0) == Self.epoch)
        #expect(movie.moment(ofFrame: 299) == Self.yearLater)
        let span = Self.yearLater.julianDay - Self.epoch.julianDay
        #expect(movie.moment(ofFrame: 123) == Self.epoch.adding(days: span * Fraction(123, 299)))
        // Across 2,600 years, too: the last frame lands on the end date to the exact fraction.
        let long = Movie(path: "/x.mp4", from: CalendarDate("-499-01-01")!.moment,
                         to: CalendarDate("2100-12-31T23:59")!.moment, duration: Fraction(60))
        #expect(long.moment(ofFrame: long.frameCount - 1) == CalendarDate("2100-12-31T23:59")!.moment)
    }

    /// Seconds times frames a second, rounded to whole frames.
    @Test func frameCountIsTheDurationTimesTheRateRounded() {
        var movie = Self.movie("count.mp4")
        movie.duration = Fraction(101, 100)  // 30.3 frames
        #expect(movie.frameCount == 30)
        movie.duration = Fraction(1, 60)  // half a frame rounds up
        #expect(movie.frameCount == 1)
        #expect(movie.problem != nil)
    }

    /// A duration far past the limit is refused by its exact frame count, before that count
    /// becomes an `Int` (10²⁰ seconds once trapped there).
    @Test func aHugeDurationIsRefusedNotTrapped() {
        var movie = Self.movie("huge.mp4")
        movie.duration = Fraction(100_000_000_000_000_000_000 as Int128)
        #expect(movie.problem?.description.contains("at most \(Movie.maximumFrames)") == true)
    }

    /// One whole turn: half way through, the camera looks from the opposite side; the turn
    /// doesn't repeat the first frame at the end.
    @Test func orbitTurnsTheCameraEvenlyRoundTheMechanism() throws {
        var movie = Self.movie("orbit.mp4", frames: 60)
        movie.orbit = Fraction(1)
        #expect(movie.camera(ofFrame: 0) == movie.camera)
        #expect(abs(abs(movie.camera(ofFrame: 30).yaw - movie.camera.yaw) - .pi) < 1e-9)
        #expect(abs(movie.camera(ofFrame: 59).yaw - movie.camera.yaw) > 0.05)
        movie.orbit = Fraction(0)
        #expect(movie.camera(ofFrame: 30) == movie.camera)
        // A panned window's camera orbits round the point it was panned to.
        movie.orbit = Fraction(1)
        movie.camera.target = [20, -90, 5]
        #expect(movie.camera(ofFrame: 30).target == movie.camera.target)
    }

    /// Each movie format reads back with every frame, at the size and frame rate asked for, in
    /// the codec asked for.
    @Test(arguments: [(Movie.Format.h264, "avc1"), (.hevc, "hvc1"), (.prores, "apcn")])
    func movieHasItsFramesSizeAndCodec(_ format: Movie.Format, _ codec: String) async throws {
        let movie = Self.movie("codec-\(format.rawValue).\(format == .prores ? "mov" : "mp4")", format: format)
        try await Self.write(movie)
        let asset = AVURLAsset(url: URL(fileURLWithPath: movie.path))
        let track = try #require(try await asset.loadTracks(withMediaType: .video).first)
        let size = try await track.load(.naturalSize)
        #expect(size == CGSize(width: 320, height: 200))
        let description = try #require(try await track.load(.formatDescriptions).first)
        let fourCC = CMFormatDescriptionGetMediaSubType(description)
        #expect(String(bytes: withUnsafeBytes(of: fourCC.bigEndian) { Array($0) }, encoding: .ascii) == codec)
        #expect(try await asset.load(.duration) == CMTime(value: 6, timescale: 30))
        try await MovieWriter.check(URL(fileURLWithPath: movie.path), frames: 6)
    }

    /// A PNG frame is `--render`'s picture at that frame's moment and camera, up to the GPU's
    /// rounding noise (`GPUNoise`).
    @Test func pngFrameIsTheRenderedFrame() async throws {
        var movie = Self.movie("frames", format: .png, frames: 4)
        movie.orbit = Fraction(1, 2)
        try await Self.write(movie)
        let url = URL(fileURLWithPath: movie.path).appendingPathComponent(MovieWriter.pngName(2))
        let png = try #require(ReferenceImageTests.readBGRA(url, width: 320, height: 200))
        #expect(GPUNoise.sameUpToNoise(png, try Self.rendered(movie, frame: 2).bgraBytes))
        let names = try FileManager.default.contentsOfDirectory(atPath: movie.path).sorted()
        #expect(names == (0..<4).map(MovieWriter.pngName))
    }

    /// An H.264 frame decodes to `--render`'s picture within the encoder's loss, on average a
    /// couple of levels out of 255 (Foldscape measured about 1.7 at this quality). A movie tagged
    /// with the wrong color curve is off by far more in the mid-tones, and so is a frame a quarter
    /// year away, so the check tells both apart. The camera orbits half a turn over the movie
    /// (step 40): seen from the front alone, the Moon phase cylinder and the taller dome cover so
    /// much of what turns that the other frame came within 1.9 times the encoder's loss.
    @Test func h264FrameMatchesTheRenderedFrame() async throws {
        var movie = Self.movie("match.mp4", frames: 6)
        movie.orbit = Fraction(1, 2)
        try await Self.write(movie)
        let generator = AVAssetImageGenerator(asset: AVURLAsset(url: URL(fileURLWithPath: movie.path)))
        generator.requestedTimeToleranceBefore = .zero
        generator.requestedTimeToleranceAfter = .zero
        let decoded = Self.bgra(try await generator.image(at: CMTime(value: 3, timescale: 30)).image)
        let error = Self.meanError(decoded, try Self.rendered(movie, frame: 3).bgraBytes)
        let otherFrame = Self.meanError(decoded, try Self.rendered(movie, frame: 1).bgraBytes)
        #expect(error < 3, "\(error)")
        #expect(otherFrame > error * 2, "\(otherFrame) vs \(error)")
    }

    /// A movie's own settings reach every frame: a PNG frame of a movie exploded, cut, without
    /// occlusion and with the 354-day ring is exactly that picture drawn by hand, and each setting
    /// left out changes the picture, so `Movie.write` dropping any one of them fails here. Seen
    /// from three quarters, where the cut, the layers apart and the front's ring all show.
    @Test func everySettingReachesTheFrames() async throws {
        var movie = Self.movie("settings", format: .png, frames: 2)
        movie.camera = OrbitCamera(yaw: 0.7, pitch: 0.35, distance: 300)
        movie.explode = .still(0.5)
        movie.cutaway = Cutaway(kind: .half, angle: 90, open: 0)
        movie.cutOpen = .still(1)
        let lunar = ReconstructionOptions(calendarRing: .lunar354)
        try FileManager.default.createDirectory(at: Self.folder, withIntermediateDirectories: true)
        let (renderer, scene) = try SharedScene.get()
        try await movie.write(scene: scene, renderer: renderer, plates: Plate.shownByDefault, options: lunar, occlusion: false)

        func drawn(options: ReconstructionOptions = lunar, exploded: Double = 0.5, cut: Double = 1, occlusion: Bool = false) throws -> [UInt8] {
            var drawn = scene.scene(at: movie.moment(ofFrame: 1), camera: movie.camera.camera, options: options,
                                    exploded: ExplodedView(amount: exploded), cutaway: Cutaway(kind: .half, angle: 90, open: cut))
            drawn.occlusion = occlusion
            drawn.age = .used
            return try renderer.renderOffscreen(drawn, width: movie.width, height: movie.height, passes: Supersampling.stillPasses).bgraBytes
        }
        let expected = try drawn()
        let url = URL(fileURLWithPath: movie.path).appendingPathComponent(MovieWriter.pngName(1))
        #expect(GPUNoise.sameUpToNoise(ReferenceImageTests.readBGRA(url, width: movie.width, height: movie.height), expected))
        #expect(!GPUNoise.sameUpToNoise(try drawn(options: .standard), expected), "the 354-day ring changes nothing seen")
        #expect(!GPUNoise.sameUpToNoise(try drawn(exploded: 0), expected), "the exploded view changes nothing seen")
        #expect(!GPUNoise.sameUpToNoise(try drawn(cut: 0), expected), "the cut changes nothing seen")
        #expect(!GPUNoise.sameUpToNoise(try drawn(occlusion: true), expected), "occlusion changes nothing seen")
    }

    /// The noise allowance (`GPUNoise`) passes a few pixels one level out and fails the next
    /// frame, or a pixel two levels out.
    @Test func noiseAllowanceStillTellsFramesApart() throws {
        let movie = Self.movie("noise.mp4")
        let frame = try Self.rendered(movie, frame: 2).bgraBytes
        var noisy = frame
        for pixel in 0..<5 { noisy[pixel * 4 * 997] ^= 1 }
        #expect(GPUNoise.sameUpToNoise(noisy, frame))
        var twoLevels = frame
        twoLevels[0] = twoLevels[0] > 127 ? twoLevels[0] - 2 : twoLevels[0] + 2
        #expect(!GPUNoise.sameUpToNoise(twoLevels, frame))
        #expect(!GPUNoise.sameUpToNoise(try Self.rendered(movie, frame: 3).bgraBytes, frame))
    }

    /// The mean difference per color channel, out of 255.
    static func meanError(_ a: [UInt8], _ b: [UInt8]) -> Double {
        var total = 0
        for i in 0..<a.count where i % 4 != 3 { total += abs(Int(a[i]) - Int(b[i])) }
        return Double(total) / Double(a.count / 4 * 3)
    }

    /// The caption changes the bottom left corner and nothing above it.
    @Test func captionIsDrawnInTheCornerOnly() throws {
        let movie = Self.movie("caption.mp4")
        let plain = try Self.rendered(movie, frame: 0)
        let captioned = PictureCaption.drawn(on: plain, date: DateCaption.text(at: movie.moment(ofFrame: 0)), credit: [])
        let row = plain.width * 4
        let topHalf = 0..<(plain.height / 2 * row)
        #expect(Array(captioned.bgraBytes[topHalf]) == Array(plain.bgraBytes[topHalf]))
        #expect(captioned.bgraBytes != plain.bgraBytes)
        #expect(DateCaption.text(at: Self.epoch) == "-0204-05-12 13:21:00 UT · 205 BC")
    }

    /// A failed or canceled movie leaves nothing: here a PNG folder this writer made.
    @Test func canceledMovieLeavesNothing() async throws {
        let movie = Self.movie("canceled", format: .png, frames: 300)
        try FileManager.default.createDirectory(at: Self.folder, withIntermediateDirectories: true)
        let (renderer, scene) = try SharedScene.get()
        let task = Task {
            try await movie.write(scene: scene, renderer: renderer, plates: Plate.shownByDefault, options: .standard) { done in
                if done == 3 { withUnsafeCurrentTask { $0?.cancel() } }
            }
        }
        await #expect(throws: CancellationError.self) { try await task.value }
        #expect(!FileManager.default.fileExists(atPath: movie.path))
    }

    /// The `video` command reads dates as the date field does, words in any order.
    @Test func videoCommandReadsItsWords() throws {
        let command = try ControlCommand.parse("video /tmp/a.mov orbit 1 to 204 BC May 12 from 205 BC May 12 13:21 format prores view side").get()
        guard case .video(let movie, let view) = command else { Issue.record("not a video"); return }
        #expect(movie.from == Self.epoch && movie.to == CalendarDate("-203-05-12")!.moment)
        #expect(movie.format == .prores && movie.orbit == Fraction(1) && view == .side)
        // The path runs to the first of the command's words, spaces and all (double ones too).
        for path in ["/tmp/my movie.mov", "/tmp/a  b/c d.mp4"] {
            guard case .video(let spaced, _) = try ControlCommand.parse("video \(path) from 205 BC May 12  to 204 BC May 12").get() else {
                Issue.record("not a video"); return
            }
            #expect(spaced.path == path)
            #expect(spaced.from == CalendarDate("-204-05-12")!.moment && spaced.to == CalendarDate("-203-05-12")!.moment)
        }
        for bad in ["video a.mp4 from -204-05-12 to -203-05-12",                 // not absolute
                    "video /tmp/a.mp4 from -204-05-12",                          // no end
                    "video /tmp/a.mp4 from -204-05-12 to -203-05-12 speed 2",    // unknown word
                    "video /tmp/a.mp4 from -204-05-12 to -203-05-12 to -202-05-12"] {
            #expect(throws: CommandError.self, "\(bad)") { try ControlCommand.parse(bad).get() }
        }
    }

    /// From the window: the movie starts from the window's camera and settings, `video status`
    /// follows it, and a second movie is refused while the first is written.
    @Test func windowWritesAMovieFromItsCamera() async throws {
        try FileManager.default.createDirectory(at: Self.folder, withIntermediateDirectories: true)
        let (renderer, scene) = try SharedScene.get()
        let viewer = Viewer(renderer: renderer, scene: scene, moment: Self.epoch, view: .front)
        _ = try viewer.perform(.camera(OrbitCamera(yaw: 0.5, pitch: 0.2, distance: 300)))
        let movie = Self.movie("window", format: .png, frames: 3)
        _ = try viewer.perform(.video(movie, view: nil))
        #expect(throws: CommandError.self) { try viewer.perform(.video(Self.movie("second.mp4"), view: nil)) }
        await viewer.video?.task?.value
        #expect(try viewer.perform(.videoStatus) == "finished \(movie.path)")
        var asShown = movie
        asShown.camera = viewer.camera
        let url = URL(fileURLWithPath: movie.path).appendingPathComponent(MovieWriter.pngName(1))
        #expect(GPUNoise.sameUpToNoise(ReferenceImageTests.readBGRA(url, width: 320, height: 200),
                                       try Self.rendered(asShown, frame: 1).bgraBytes))
    }

    /// A movie from the window draws only the single parts shown there (`parts hide Strap`), as a
    /// picture does, and its record says so; `Movie.write` once drew every part and recorded none
    /// hidden. Seen from the side with no plates, where the Strap shows.
    @Test func windowMovieKeepsThePartsFilter() async throws {
        try FileManager.default.createDirectory(at: Self.folder, withIntermediateDirectories: true)
        let (renderer, scene) = try SharedScene.get()
        let viewer = Viewer(renderer: renderer, scene: scene, moment: Self.epoch, view: .side, plates: [])
        _ = try viewer.perform(.parts(.hidden(["Strap"])))
        func written(_ name: String, credit: Bool) async throws -> Movie {
            var movie = Self.movie(name, format: .png, frames: 2)
            movie.credit = credit
            _ = try viewer.perform(.video(movie, view: nil))
            await viewer.video?.task?.value
            #expect(try viewer.perform(.videoStatus) == "finished \(movie.path)")
            return movie
        }
        let movie = try await written("filtered", credit: false)
        func drawn(_ filter: PartFilter) throws -> [UInt8] {
            var drawn = scene.scene(at: movie.moment(ofFrame: 1), camera: viewer.camera.camera, plates: [], only: filter)
            drawn.age = .used
            return try renderer.renderOffscreen(drawn, width: movie.width, height: movie.height, passes: Supersampling.stillPasses).bgraBytes
        }
        let frame = ReferenceImageTests.readBGRA(URL(fileURLWithPath: movie.path).appendingPathComponent(MovieWriter.pngName(1)),
                                                 width: movie.width, height: movie.height)
        #expect(GPUNoise.sameUpToNoise(frame, try drawn(.hidden(["Strap"]))))
        #expect(!GPUNoise.sameUpToNoise(frame, try drawn(.all)), "the Strap hidden changes nothing seen")

        let credited = try await written("credited", credit: true)
        let text = ExportCreditTests.pngText(URL(fileURLWithPath: credited.path).appendingPathComponent(MovieWriter.pngName(0)))
        let record = try #require(text[kCGImagePropertyPNGDescription as String])
        #expect(record.contains("--parts \"hide Strap\""), "\(record)")
    }

    /// A movie that doesn't finish leaves the file it would have replaced as it was, and a path
    /// that is a folder is refused rather than emptied.
    @Test func unfinishedMovieKeepsTheOldFile() async throws {
        let movie = Self.movie("kept.mp4", frames: 300)
        try FileManager.default.createDirectory(at: Self.folder, withIntermediateDirectories: true)
        let old = Data("an earlier movie".utf8)
        try old.write(to: URL(fileURLWithPath: movie.path))
        let (renderer, scene) = try SharedScene.get()
        let task = Task {
            try await movie.write(scene: scene, renderer: renderer, plates: Plate.shownByDefault, options: .standard) { done in
                if done == 3 { withUnsafeCurrentTask { $0?.cancel() } }
            }
        }
        await #expect(throws: CancellationError.self) { try await task.value }
        #expect(try Data(contentsOf: URL(fileURLWithPath: movie.path)) == old)
        #expect(try FileManager.default.contentsOfDirectory(atPath: Self.folder.path).filter { $0.contains("partial") }.isEmpty)

        // A cancel that comes with the last frame, after the loop's last check, still cancels:
        // `video cancel` must not reply "canceling" for a movie that then replaces the file.
        let late = Self.movie("kept-late.mp4", frames: 3)
        try old.write(to: URL(fileURLWithPath: late.path))
        let lateTask = Task {
            try await late.write(scene: scene, renderer: renderer, plates: Plate.shownByDefault, options: .standard) { done in
                if done == 3 { withUnsafeCurrentTask { $0?.cancel() } }
            }
        }
        await #expect(throws: CancellationError.self) { try await lateTask.value }
        #expect(try Data(contentsOf: URL(fileURLWithPath: late.path)) == old)
        #expect(try FileManager.default.contentsOfDirectory(atPath: Self.folder.path).filter { $0.contains("partial") }.isEmpty)

        let folderPath = Self.folder.appendingPathComponent("a-folder.mov")
        try FileManager.default.createDirectory(at: folderPath, withIntermediateDirectories: true)
        try Data().write(to: folderPath.appendingPathComponent("keep.txt"))
        var intoFolder = Self.movie("a-folder.mov", format: .prores)
        intoFolder.path = folderPath.path
        await #expect(throws: CommandError.self) { try await Self.write(intoFolder) }
        #expect(FileManager.default.fileExists(atPath: folderPath.appendingPathComponent("keep.txt").path))
    }

    /// PNG frames go only into a new or empty folder, so two runs' frames never mix.
    @Test func pngFramesNeedANewOrEmptyFolder() async throws {
        let movie = Self.movie("used-frames", format: .png, frames: 2)
        try FileManager.default.createDirectory(atPath: movie.path, withIntermediateDirectories: true)
        try Data().write(to: URL(fileURLWithPath: movie.path).appendingPathComponent(MovieWriter.pngName(5)))
        await #expect(throws: CommandError.self) { try await Self.write(movie) }
    }
}
