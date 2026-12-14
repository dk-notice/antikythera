import AVFoundation
import CoreVideo
import Foundation
import Scene
import Renderer

/// Writes a `Movie`'s frames as they are drawn: into a movie file with AVFoundation's hardware
/// encoders, or as PNG files in a folder. Adapted from Foldscape's `MovieWriter`, which encodes
/// PNG frames saved first because its ray-traced frames take seconds each; ours take
/// milliseconds, so each goes straight to the encoder.
///
/// **Color:** the frames are 8-bit sRGB. The movie is tagged Rec.709 primaries (the same red,
/// green and blue as sRGB) and matrix, with the **sRGB transfer curve** rather than Rec.709's:
/// tagged with Rec.709's curve, QuickTime shows mid-tones lighter than the frames (Foldscape
/// measured this, its step 14b).
@MainActor
final class MovieWriter {
    private let movie: Movie
    /// Where the finished movie (or the PNG folder) goes.
    private let url: URL
    /// Where the movie is written until it checks out whole: beside `url`, hidden, so a failed,
    /// canceled or interrupted movie never replaces a good one.
    private let partialURL: URL
    private let writer: AVAssetWriter?
    private let input: AVAssetWriterInput?
    /// Feeds the encoder pixel buffers from its own pool. The older adaptor rather than macOS 26's
    /// `PixelBufferReceiver`, so the app can target macOS 15 (owner, 2026-12-13); `append` waits for
    /// the input to be ready itself.
    private let adaptor: AVAssetWriterInputPixelBufferAdaptor?
    /// Each PNG frame's text chunks: the export's record.
    private let pngText: [String: String]
    /// PNG frames written so far, removed if the sequence fails.
    private var written: [URL] = []
    /// Whether this writer made the PNG folder, so a failure removes it too.
    private var madeFolder = false

    /// Opens the output. A movie file already at the path is replaced only once the new one is
    /// finished; a PNG sequence needs a new or empty folder, so frames of two runs never mix.
    /// `record` (step 56), if any, goes into the movie file's metadata, or each PNG frame's text.
    init(_ movie: Movie, record: ExportRecord? = nil) throws {
        self.movie = movie
        pngText = record?.pngText ?? [:]
        url = URL(fileURLWithPath: movie.path)
        partialURL = url.deletingLastPathComponent()
            .appendingPathComponent(".\(url.deletingPathExtension().lastPathComponent).partial.\(url.pathExtension)")
        var isFolder: ObjCBool = false
        let exists = FileManager.default.fileExists(atPath: url.path, isDirectory: &isFolder)
        guard let codec = Self.codec(movie.format) else {
            writer = nil; input = nil; adaptor = nil
            if exists {
                guard isFolder.boolValue else { throw CommandError("\(url.path) is a file, not a folder") }
                guard try FileManager.default.contentsOfDirectory(atPath: url.path).filter({ !$0.hasPrefix(".") }).isEmpty else {
                    throw CommandError("\(url.path) already holds files: PNG frames need a new or empty folder")
                }
            } else {
                try FileManager.default.createDirectory(at: url, withIntermediateDirectories: false)
                madeFolder = true
            }
            return
        }
        if exists && isFolder.boolValue { throw CommandError("\(url.path) is a folder, not a movie file") }
        try? FileManager.default.removeItem(at: partialURL)
        let writer = try AVAssetWriter(outputURL: partialURL, fileType: url.pathExtension.lowercased() == "mp4" ? .mp4 : .mov)
        let settings = Self.outputSettings(codec, movie)
        // Settings the encoder can't take (a size past the hardware's limit) make
        // AVAssetWriterInput raise an Objective-C exception, which would crash the app.
        guard writer.canApply(outputSettings: settings, forMediaType: .video) else {
            throw CommandError("\(movie.width)x\(movie.height) is too big for \(movie.format.label)")
        }
        if let record { writer.metadata = record.movieMetadata }
        let input = AVAssetWriterInput(mediaType: .video, outputSettings: settings)
        guard writer.canAdd(input) else { throw CommandError("the movie couldn't be written (unsupported settings)") }
        input.expectsMediaDataInRealTime = false
        writer.add(input)
        let adaptor = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: input, sourcePixelBufferAttributes: [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
            kCVPixelBufferWidthKey as String: movie.width,
            kCVPixelBufferHeightKey as String: movie.height,
        ])
        guard writer.startWriting() else {
            throw CommandError("the movie couldn't be started (\(writer.error?.localizedDescription ?? "unknown"))")
        }
        writer.startSession(atSourceTime: .zero)
        self.writer = writer
        self.input = input
        self.adaptor = adaptor
    }

    /// Adds frame `index`, shown from `index ÷ frame rate` seconds.
    func append(_ image: OffscreenImage, index: Int) async throws {
        guard let writer, let input, let adaptor else {
            let frame = url.appendingPathComponent(Self.pngName(index))
            try image.writePNG(to: frame, text: pngText)
            written.append(frame)
            return
        }
        // The encoder takes frames at its own pace: wait until it's ready, giving up if it failed
        // (a failed writer is never ready again).
        while !input.isReadyForMoreMediaData {
            guard writer.status == .writing else { throw Self.failure(writer) }
            try await Task.sleep(for: .milliseconds(1))
        }
        let buffer = try pixelBuffer(image, pool: adaptor.pixelBufferPool)
        guard adaptor.append(buffer, withPresentationTime: CMTime(value: Int64(index), timescale: CMTimeScale(movie.framesPerSecond))) else {
            throw Self.failure(writer)
        }
    }

    private static func failure(_ writer: AVAssetWriter) -> CommandError {
        CommandError("the movie couldn't be written (\(writer.error?.localizedDescription ?? "unknown"))")
    }

    /// Ends the movie at frames ÷ rate, so the last frame lasts a whole frame, and checks it
    /// reads back whole.
    func finish() async throws {
        // A cancel can come with the last frame, after the frame loop's last check, or while the
        // movie finishes: checked here, and again just before the file is replaced, so a movie
        // `video cancel` was told to stop never replaces anything.
        try Task.checkCancellation()
        guard let writer, let input else { return }
        input.markAsFinished()
        writer.endSession(atSourceTime: CMTime(value: Int64(movie.frameCount), timescale: CMTimeScale(movie.framesPerSecond)))
        await writer.finishWriting()
        guard writer.status == .completed else {
            throw CommandError("the movie didn't finish (\(writer.error?.localizedDescription ?? "unknown"))")
        }
        try await Self.check(partialURL, frames: movie.frameCount)
        try Task.checkCancellation()
        _ = try FileManager.default.replaceItemAt(url, withItemAt: partialURL)
    }

    /// Removes what was written: the half-made movie, or the PNG frames (and their folder if this
    /// writer made it).
    func discard() {
        if let writer {
            if writer.status == .writing { writer.cancelWriting() }
            try? FileManager.default.removeItem(at: partialURL)
        } else {
            for frame in written { try? FileManager.default.removeItem(at: frame) }
            if madeFolder { try? FileManager.default.removeItem(at: url) }
        }
    }

    /// `frame-00001.png` for frame 0: numbered from 1, as editors expect.
    static func pngName(_ index: Int) -> String {
        "frame-" + String(format: "%05d", index + 1) + ".png"
    }

    private static func codec(_ format: Movie.Format) -> AVVideoCodecType? {
        switch format {
        case .h264: .h264
        case .hevc: .hevc
        case .prores: .proRes422
        case .png: nil
        }
    }

    /// The color tags every movie carries (see the type's comment).
    private static let colorProperties: [String: Any] = [
        AVVideoColorPrimariesKey: AVVideoColorPrimaries_ITU_R_709_2,
        AVVideoTransferFunctionKey: AVVideoTransferFunction_IEC_sRGB,
        AVVideoYCbCrMatrixKey: AVVideoYCbCrMatrix_ITU_R_709_2,
    ]

    /// Constant quality for H.264 and HEVC, so the file's size follows the picture: Foldscape's
    /// values (0.85 and 0.75), measured there to leave an invisible error of about 1.7/255.
    private static func outputSettings(_ codec: AVVideoCodecType, _ movie: Movie) -> [String: Any] {
        var settings: [String: Any] = [
            AVVideoCodecKey: codec,
            AVVideoWidthKey: movie.width,
            AVVideoHeightKey: movie.height,
            AVVideoColorPropertiesKey: colorProperties,
        ]
        switch codec {
        case .h264:
            settings[AVVideoCompressionPropertiesKey] = [
                AVVideoProfileLevelKey: AVVideoProfileLevelH264HighAutoLevel,
                AVVideoQualityKey: 0.85,
                AVVideoExpectedSourceFrameRateKey: movie.framesPerSecond,
            ] as [String: Any]
        case .hevc:
            settings[AVVideoCompressionPropertiesKey] = [
                AVVideoQualityKey: 0.75,
                AVVideoExpectedSourceFrameRateKey: movie.framesPerSecond,
            ] as [String: Any]
        default:
            break
        }
        return settings
    }

    /// One frame copied into a pixel buffer tagged like the movie, so the encoder's RGB → YCbCr
    /// step uses the Rec.709 matrix and no curve conversion. The frame's bytes are already BGRA.
    private func pixelBuffer(_ image: OffscreenImage, pool: CVPixelBufferPool?) throws -> CVPixelBuffer {
        var made: CVPixelBuffer?
        guard let pool, CVPixelBufferPoolCreatePixelBuffer(nil, pool, &made) == kCVReturnSuccess, let made else {
            throw CommandError("the movie couldn't be written (no pixel buffer)")
        }
        try Self.copy(image, into: made)
        return made
    }

    private static func copy(_ image: OffscreenImage, into buffer: CVPixelBuffer) throws {
        CVBufferSetAttachment(buffer, kCVImageBufferColorPrimariesKey, kCVImageBufferColorPrimaries_ITU_R_709_2, .shouldPropagate)
        CVBufferSetAttachment(buffer, kCVImageBufferTransferFunctionKey, kCVImageBufferTransferFunction_sRGB, .shouldPropagate)
        CVBufferSetAttachment(buffer, kCVImageBufferYCbCrMatrixKey, kCVImageBufferYCbCrMatrix_ITU_R_709_2, .shouldPropagate)
        CVPixelBufferLockBaseAddress(buffer, [])
        defer { CVPixelBufferUnlockBaseAddress(buffer, []) }
        guard let base = CVPixelBufferGetBaseAddress(buffer) else {
            throw CommandError("the movie couldn't be written (no pixel buffer)")
        }
        let rowBytes = CVPixelBufferGetBytesPerRow(buffer)
        let imageRow = image.width * 4
        image.bgraBytes.withUnsafeBytes { source in
            for row in 0..<image.height {
                (base + row * rowBytes).copyMemory(from: source.baseAddress! + row * imageRow, byteCount: imageRow)
            }
        }
    }

    /// Opens a finished movie and checks it holds `frames` video frames: read back to the end, so
    /// a cut-off file fails (Foldscape's check).
    nonisolated static func check(_ url: URL, frames: Int) async throws {
        let asset = AVURLAsset(url: url)
        guard let track = try await asset.loadTracks(withMediaType: .video).first else {
            throw CommandError("the finished movie has no video track")
        }
        let reader = try AVAssetReader(asset: asset)
        let output = AVAssetReaderTrackOutput(track: track, outputSettings: nil)
        guard reader.canAdd(output) else { throw CommandError("the finished movie can't be read") }
        reader.add(output)
        guard reader.startReading() else {
            throw CommandError("the finished movie can't be read (\(reader.error?.localizedDescription ?? "unknown"))")
        }
        var count = 0
        while let sample = output.copyNextSampleBuffer() {
            count += CMSampleBufferGetNumSamples(sample)
        }
        // nil means the end or a failure; a failure part-way must not pass as a short count.
        guard reader.status == .completed else {
            throw CommandError("the finished movie can't be read (\(reader.error?.localizedDescription ?? "unknown"))")
        }
        guard count == frames else {
            throw CommandError("the finished movie holds \(count) of \(frames) frames")
        }
    }
}
