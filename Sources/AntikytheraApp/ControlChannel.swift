import Foundation

/// A local socket a running window listens on (`--control`), so commands can be sent to it from a
/// terminal or a test (`scripts/control.sh`): one connection per command, one line in, one reply
/// out, then the connection closes. A Unix-domain socket, so only programs on this Mac, run by a
/// user allowed to open the socket file, can reach it; nothing listens on the network.
///
/// The reply is the command's own reply, or a line starting `error:`.
final class ControlChannel: Sendable {
    /// Where the socket file goes unless `--control` names a path: one per user, in /tmp, which
    /// keeps it short (Unix socket paths may be at most 103 bytes) and easy for scripts to find.
    static var defaultPath: String { "/tmp/antikythera-\(getuid()).sock" }

    /// The longest command line read; anything longer is cut off and won't parse.
    static let maxLineLength = 4096

    let path: String
    private let listener: Int32

    /// Starts listening at `path`, replacing any socket file left there by an earlier run, and
    /// hands each line received to `respond`, which runs wherever it likes (the window's commands
    /// run on the main actor) and returns the reply.
    init(path: String, respond: @escaping @Sendable (String) async -> String) throws {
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
        let listener = socket(AF_UNIX, SOCK_STREAM, 0)
        guard listener >= 0 else { throw CommandError("couldn't make a socket: \(Self.lastError)") }
        unlink(path)
        let bound = withUnsafePointer(to: &address) {
            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {
                bind(listener, $0, socklen_t(MemoryLayout<sockaddr_un>.size))
            }
        }
        guard bound == 0, listen(listener, 8) == 0 else {
            let error = Self.lastError
            Darwin.close(listener)
            throw CommandError("couldn't listen at \(path): \(error)")
        }
        self.path = path
        self.listener = listener

        // Accepting blocks, so it has a thread of its own. Each command's reply is awaited in a
        // task, so a slow command (a capture) doesn't stop the next connection being accepted.
        let thread = Thread {
            while true {
                let connection = accept(listener, nil, nil)
                if connection < 0 {
                    if errno == EINTR { continue }
                    return  // closed: stop listening
                }
                let line = Self.readLine(connection)
                Task {
                    let reply = await respond(line)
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
        Darwin.close(listener)
        unlink(path)
    }

    /// Reads until a newline or the end of the input, whichever comes first.
    private static func readLine(_ connection: Int32) -> String {
        var bytes: [UInt8] = []
        var byte: UInt8 = 0
        while bytes.count < maxLineLength, read(connection, &byte, 1) == 1, byte != UInt8(ascii: "\n") {
            bytes.append(byte)
        }
        return String(decoding: bytes, as: UTF8.self)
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
