import CoreGraphics
import Foundation
import ImageIO
import Testing
@testable import AntikytheraApp
import Mechanism
import Scene
import Renderer

/// The whole scene as `--render` draws it (`AntikytheraMain.frame`), compared with stored
/// pictures a person has looked at and approved. Adapted from Lepine.
///
/// A mismatch means "look at it", not "it's broken" (CLAUDE.md, "Testing"). The new image and a
/// difference image go to build/reference-images/; replace the stored one only after showing the
/// owner.
@MainActor @Suite(.serialized) struct ReferenceImageTests {
    struct Case: CustomTestStringConvertible, Sendable {
        let name: String
        let date: String
        let view: OrbitCamera.View
        var ring = ReconstructionOptions.CalendarRingKind.egyptian365
        /// Off here, though fitted by default: only `front-dragon-hand` shows the hand, so the other
        /// front images stay as they were stored.
        var dragonHand = false
        var testDescription: String { name }
    }

    /// 92 days after the epoch (b1 turned about 90.7° since, 107.2° from where Fragment A shows it),
    /// so a wheel drawn unturned, turned the wrong
    /// way or seen from the wrong side all fail.
    nonisolated static let cases = [
        Case(name: "front-quarter-year", date: "-204-08-12T13:21", view: .front),
        Case(name: "back-quarter-year", date: "-204-08-12T13:21", view: .back),
        // The 354-day lunar ring with its lunar-day pointer (step 6c).
        Case(name: "front-lunar-ring", date: "-204-08-12T13:21", view: .front, ring: .lunar354),
        // The Dragon Hand and the eclipse-limit triangles at the new moon of Saros cell 8's solar
        // glyph, the hand's Head 11° from the Sun, inside the wider limit (step 7b).
        Case(name: "front-dragon-hand", date: "-204-12-20T00:54", view: .front, dragonHand: true),
    ]

    /// Small enough to keep the stored files small, large enough to show the spokes' holes.
    static let size = (width: 640, height: 400)

    /// A pixel counts as changed if any channel moves by more than this (out of 255); the image
    /// matches if at most `allowedChangedFraction` of its pixels changed. Loose enough for a GPU
    /// or driver update to shift edge pixels, tight enough that b1 turned by a degree fails
    /// (Lepine's values).
    static let channelTolerance = 24
    static let allowedChangedFraction = 0.002
    /// And the whole picture may change by at most this much on average, per channel (out of 255),
    /// background included, so a broad shift too even to move any pixel past `channelTolerance`
    /// still fails: the exposure raised 6% moved the average 1.6 levels and no pixel past 24. A
    /// shift of one small part, a twentieth of the picture by 15 levels, passes both. Today's pictures differ from
    /// the stored ones by 0.19 to 0.30 (step 66). Chosen: three times that.
    static let allowedMeanChange = 1.0

    static let referenceFolder = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        .appendingPathComponent("References")
    static let outputFolder = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        .appendingPathComponent("build/reference-images")

    @Test(arguments: cases)
    func sceneMatchesItsReferenceImage(_ testCase: Case) throws {
        var options = LaunchOptions()
        options.date = CalendarDate(testCase.date)
        options.view = testCase.view
        options.calendarRing = testCase.ring
        options.dragonHand = testCase.dragonHand
        // All bronze (owner, 2026-12-13): the pictures show the light and the parts' places, and
        // the pale look of hypothetical parts is held by `EvidenceViewTests`.
        options.evidence.colors = .bronze
        // Lightly toned, the bronze they were approved in (step 62), not the app's default, used.
        options.age = .toned
        let (renderer, scene) = try SharedScene.get()
        let image = try AntikytheraMain.frame(options, width: Self.size.width, height: Self.size.height,
                                              renderer: renderer, scene: scene)

        try FileManager.default.createDirectory(at: Self.outputFolder, withIntermediateDirectories: true)
        let actualURL = Self.outputFolder.appendingPathComponent("\(testCase.name).png")
        let referenceURL = Self.referenceFolder.appendingPathComponent("\(testCase.name).png")
        guard let reference = Self.readBGRA(referenceURL, width: image.width, height: image.height) else {
            try image.writePNG(to: actualURL)
            Issue.record("No reference image \(referenceURL.lastPathComponent) of the right size. Look at \(actualURL.path); if it's right, copy it to \(Self.referenceFolder.path).")
            return
        }

        var changed = 0
        var total = 0
        var difference = [UInt8](repeating: 0, count: image.bgraBytes.count)
        for pixel in 0..<(image.width * image.height) {
            let i = pixel * 4
            let deltas = (0..<3).map { abs(Int(image.bgraBytes[i + $0]) - Int(reference[i + $0])) }
            let delta = deltas.max()!
            if delta > Self.channelTolerance { changed += 1 }
            total += deltas.reduce(0, +)
            // Difference image: white where they differ, scaled up so small changes show.
            let shade = UInt8(min(255, delta * 4))
            difference[i] = shade; difference[i + 1] = shade; difference[i + 2] = shade; difference[i + 3] = 255
        }
        let fraction = Double(changed) / Double(image.width * image.height)
        let meanChange = Double(total) / Double(image.width * image.height * 3)
        if fraction > Self.allowedChangedFraction || meanChange > Self.allowedMeanChange {
            try image.writePNG(to: actualURL)
            try OffscreenImage(width: image.width, height: image.height, bgraBytes: difference)
                .writePNG(to: Self.outputFolder.appendingPathComponent("\(testCase.name)-difference.png"))
            Issue.record("\(testCase.name): \(changed) pixels (\(String(format: "%.2f", fraction * 100))%) differ from the reference, the whole picture by \(String(format: "%.2f", meanChange)) levels on average. Look at \(actualURL.path) and its -difference.png.")
        }
    }

    /// A PNG's pixels as sRGB BGRA bytes, the layout of `OffscreenImage`; nil if it's missing or
    /// another size.
    static func readBGRA(_ url: URL, width: Int, height: Int) -> [UInt8]? {
        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil),
              let image = CGImageSourceCreateImageAtIndex(source, 0, nil),
              image.width == width, image.height == height,
              let colorSpace = CGColorSpace(name: CGColorSpace.sRGB) else { return nil }
        var bytes = [UInt8](repeating: 0, count: width * height * 4)
        let drawn = bytes.withUnsafeMutableBytes { buffer -> Bool in
            guard let context = CGContext(
                data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8,
                bytesPerRow: width * 4, space: colorSpace,
                bitmapInfo: CGBitmapInfo.byteOrder32Little.rawValue | CGImageAlphaInfo.premultipliedFirst.rawValue)
            else { return false }
            context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
            return true
        }
        return drawn ? bytes : nil
    }
}
