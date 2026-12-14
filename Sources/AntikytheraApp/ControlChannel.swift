import Foundation

/// A local socket a running window listens on (`--control`), so commands can be sent to it from a
/// terminal or a test (`scripts/control.sh`): one connection per command, one line in, one reply
/// out, then the connection closes. A Unix-domain socket, so only programs on this Mac, run by a
/// user allowed to open the socket file, can reach it; nothing listens on the network.
///
/// The reply is the command's own reply, or a line starting `error:`.
final class ControlChannel: Sendable {
    /// Where the socket file goes unless `--control` names a path: in macOS's own temporary folder
    /// for this user (`/var/folders/…/T/`, which only the user can open), not the shared /tmp,
    /// where another user could put a socket of their own at the path first. Its path stays well
    /// under the 103 bytes a Unix socket path may have, and `scripts/control.sh` finds the same
    /// folder with `getconf DARWIN_USER_TEMP_DIR`. The folder comes from `confstr`, not
    /// `$TMPDIR`, which an app opened from Finder may not have; failing that, Foundation's
    /// temporary folder, also per user on macOS. A path too long for a socket is refused by
    /// `init` with a message.
    static var defaultPath: String {
        var buffer = [CChar](repeating: 0, count: Int(PATH_MAX))
        let length = confstr(_CS_DARWIN_USER_TEMP_DIR, &buffer, buffer.count)
        let folder = length > 0 && length <= buffer.count
            ? String(decoding: buffer.prefix(length - 1).map { UInt8(bitPattern: $0) }, as: UTF8.self)
            : NSTemporaryDirectory()
        return (folder.hasSuffix("/") ? folder : folder + "/") + "antikythera.sock"
    }

    /// The longest command line read; a longer one is refused without being run.
    static let maxLineLength = 4096

    let path: String
    private let listener: Int32
    /// The socket file's inode, so `close` removes only the file this channel made, not one a
    /// later window has put at the same path.
    private let inode: ino_t

    /// How long a connection may take to send its whole line, newline included, and then to take
    /// each write of its reply, before it is dropped: one deadline for the line, not one per
    /// byte, so a client that connects and sends nothing, sends a byte at a time, or never reads
    /// can't hold up the commands after it (lines are read on the accepting thread) or a thread.
    static let defaultTimeout = Duration.seconds(5)

    /// Starts listening at `path`, replacing a socket file left there by an earlier run (but not
    /// one another window is still listening on: that is refused), and
    /// hands each line received to `respond`, which runs wherever it likes (the window's commands
    /// run on the main actor) and returns the reply. `timeout` is settable so a test can check
    /// it in a fraction of a second.
    init(path: String, timeout: Duration = defaultTimeout,
         respond: @escaping @Sendable (String) async -> String) throws {
        var address = sockaddr_un()
        address.sun_family = sa_family_t(AF_UNIX)
        let capacity = MemoryLayout.size(ofValue: address.sun_path)
        guard path.utf8.count < capacity else {
            throw CommandError("control socket path is longer than \(capacity - 1) bytes: \(path)")
        }
        withUnsafeMutableBytes(of: &address.sun_path) { buffer in
            buffer.copyBytes(from: path.utf8)
            buffer[path.utf8.count] = 0
        }
        // A client that hangs up before its reply (a window checking whether this path is in
        // use does) must not kill the app: writing to it would raise SIGPIPE, whose default is to
        // end the process. Ignored, the write just fails. SO_NOSIGPIPE on each connection was
        // tried first and didn't stop it (step 1).
        signal(SIGPIPE, SIG_IGN)
        if Self.someoneIsListening(at: address) {
            throw CommandError("another window is already listening at \(path): quit it, or use --control <other path>")
        }
        let listener = socket(AF_UNIX, SOCK_STREAM, 0)
        guard listener >= 0 else { throw CommandError("couldn't make a socket: \(Self.lastError)") }
        // A socket left by a run that ended without closing is replaced; anything else at the path
        // is someone's file, and stays (step 9b: `--control notes.txt` used to delete it).
        var existing = stat()
        if lstat(path, &existing) == 0 {
            guard existing.st_mode & S_IFMT == S_IFSOCK else {
                Darwin.close(listener)
                throw CommandError("\(path) is not a socket, so it is left alone: use --control <other path>")
            }
            unlink(path)
        }
        let bound = withUnsafePointer(to: &address) {
            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {
                bind(listener, $0, socklen_t(MemoryLayout<sockaddr_un>.size))
            }
        }
        // The socket file takes the umask's permissions when bound, so with `--control /tmp/…`
        // other users could connect: made the owner's alone before anyone can connect (a
        // connection needs listen, which comes after).
        guard bound == 0, chmod(path, 0o600) == 0, listen(listener, 8) == 0 else {
            let error = Self.lastError
            if bound == 0 { unlink(path) }  // the file this bind made, not left as litter
            Darwin.close(listener)
            throw CommandError("couldn't listen at \(path): \(error)")
        }
        var status = stat()
        lstat(path, &status)
        self.path = path
        self.listener = listener
        self.inode = status.st_ino

        // Accepting blocks, so it has a thread of its own. Each command's reply is awaited in a
        // task, so a slow command (a capture) doesn't stop the next connection being accepted.
        let thread = Thread {
            while true {
                let connection = accept(listener, nil, nil)
                if connection < 0 {
                    if errno == EINTR { continue }
                    // Shut down: stop listening. The descriptor is closed here, not in close(),
                    // so its number can't be reused by another socket while this thread may
                    // still call accept() on it (fresh-eyes review, step 64).
                    Darwin.close(listener)
                    return
                }
                var sendTimeout = Self.socketTimeout(timeout)
                setsockopt(connection, SOL_SOCKET, SO_SNDTIMEO, &sendTimeout, socklen_t(MemoryLayout<timeval>.size))
                let line = Self.readLine(connection, until: .now + timeout)
                Task {
                    let reply = switch line {
                    case .line(let text): await respond(text)
                    case .tooLong: "error: a line is at most \(Self.maxLineLength) bytes; nothing was run"
                    case .unfinished: "error: a line must end with a newline, and arrive whole within \(timeout); nothing was run"
                    }
                    Self.write(reply + "\n", to: connection)
                    Darwin.close(connection)
                }
            }
        }
        thread.name = "Control channel"
        thread.start()
    }

    /// Stops listening and removes the socket file. Connections already accepted still get their
    /// reply.
    func close() {
        // Shutting down wakes the thread blocked in accept() (closing alone may not on Darwin),
        // and makes its next accept() fail; the thread then closes the descriptor.
        shutdown(listener, SHUT_RDWR)
        var status = stat()
        if lstat(path, &status) == 0 && status.st_ino == inode { unlink(path) }
    }

    /// Whether a running program answers at the socket address.
    private static func someoneIsListening(at address: sockaddr_un) -> Bool {
        let probe = socket(AF_UNIX, SOCK_STREAM, 0)
        guard probe >= 0 else { return false }
        defer { Darwin.close(probe) }
        var address = address
        return withUnsafePointer(to: &address) {
            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {
                connect(probe, $0, socklen_t(MemoryLayout<sockaddr_un>.size)) == 0
            }
        }
    }

    /// What a connection sent: a whole line, one longer than `maxLineLength`, or one that ended
    /// (the client hung up) or ran out of time before its newline. Only a whole line is run: a
    /// cut-off command could do something else than the one meant (`date 2026-12-1` for
    /// `date 2026-12-14`).
    private enum Received {
        case line(String)
        case tooLong
        case unfinished
    }

    /// Reads up to a newline, by `deadline` at the latest: each read waits only for the time
    /// left, so the deadline holds for the whole line however the bytes trickle in.
    private static func readLine(_ connection: Int32, until deadline: ContinuousClock.Instant) -> Received {
        var bytes: [UInt8] = []
        var byte: UInt8 = 0
        while true {
            let left = deadline - .now
            guard left > .zero else { return .unfinished }
            var wait = socketTimeout(left)
            setsockopt(connection, SOL_SOCKET, SO_RCVTIMEO, &wait, socklen_t(MemoryLayout<timeval>.size))
            let count = read(connection, &byte, 1)
            if count < 0 && errno == EINTR { continue }
            guard count == 1 else { return .unfinished }  // the end of the input, the timeout or an error
            if byte == UInt8(ascii: "\n") { return .line(String(decoding: bytes, as: UTF8.self)) }
            if bytes.count == maxLineLength { return .tooLong }
            bytes.append(byte)
        }
    }

    /// A duration as a socket timeout, at least a microsecond: a zero timeval means "wait for
    /// ever".
    private static func socketTimeout(_ duration: Duration) -> timeval {
        let (seconds, attoseconds) = duration.components
        let microseconds = max(Int64(seconds) * 1_000_000 + attoseconds / 1_000_000_000_000, 1)
        return timeval(tv_sec: Int(microseconds / 1_000_000), tv_usec: Int32(microseconds % 1_000_000))
    }

    private static func write(_ text: String, to connection: Int32) {
        var bytes = Array(text.utf8)[...]
        while !bytes.isEmpty {
            let written = bytes.withUnsafeBytes { Darwin.write(connection, $0.baseAddress, $0.count) }
            if written <= 0 { return }
            bytes = bytes.dropFirst(written)
        }
    }

    private static var lastError: String { String(cString: strerror(errno)) }
}

extension Viewer {
    /// The reply to one line from the control channel.
    func respond(to line: String) -> String {
        switch ControlCommand.parse(line) {
        case .failure(let error):
            return "error: \(error)"
        case .success(let command):
            do { return try perform(command) } catch { return "error: \(error)" }
        }
    }
}
