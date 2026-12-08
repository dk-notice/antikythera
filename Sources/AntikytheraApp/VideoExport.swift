import Observation

/// A movie the window is writing or has written: how far it has got and how it ended, for the
/// `video status` command and the Export Video sheet.
@MainActor @Observable
final class VideoExport {
    enum Outcome: Equatable {
        case finished, cancelled
        case failed(String)
    }

    let movie: Movie
    var framesDone = 0
    /// Nil while writing.
    var outcome: Outcome?
    @ObservationIgnored var task: Task<Void, Never>?

    init(movie: Movie) { self.movie = movie }

    var isWriting: Bool { outcome == nil }

    var status: String {
        switch outcome {
        case nil: "writing \(framesDone)/\(movie.frameCount) frames to \(movie.path)"
        case .finished: "finished \(movie.path)"
        case .cancelled: "cancelled \(movie.path): nothing kept"
        case .failed(let message): "failed \(movie.path): \(message)"
        }
    }
}
