/// How numbers and text cross between Swift and JavaScript (step 73). JavaScript sees only the
/// WebAssembly file's memory, a flat run of bytes: it writes an input there (in a block it asked
/// for with `wc_alloc`), calls an export, and reads the answer from the block `wc_answer` points
/// to, `wc_answer_length` bytes long, until the next call replaces it. Every answer is little-endian
/// 32-bit words (`UInt32`, `Int32`, `Float`) or UTF-8 text, as `wc_*`'s comments say.
enum Handoff {
    /// The last answer, in a block of its own that stays where it is until the next answer
    /// frees it: JavaScript reads it by address after the call returns, so it can't live in an
    /// array, whose bytes Swift promises only inside `withUnsafeBytes`.
    nonisolated(unsafe) static var answer = UnsafeMutableRawBufferPointer(start: nil, count: 0)

    /// The text JavaScript wrote at `pointer`, `length` bytes of UTF-8.
    static func text(at pointer: UnsafeRawPointer?, length: Int32) -> String {
        guard let pointer, length > 0 else { return "" }
        return String(decoding: UnsafeRawBufferPointer(start: pointer, count: Int(length)), as: UTF8.self)
    }

    /// The `count` 32-bit whole numbers JavaScript wrote at `pointer`.
    static func numbers(at pointer: UnsafeRawPointer?, count: Int32) -> [Int32] {
        guard let pointer, count > 0 else { return [] }
        return (0..<Int(count)).map { pointer.loadUnaligned(fromByteOffset: 4 * $0, as: Int32.self) }
    }

    /// Bytes as the answer, replacing the last one.
    static func answer(bytes: some Collection<UInt8>) {
        answer.deallocate()
        answer = UnsafeMutableRawBufferPointer.allocate(byteCount: bytes.count, alignment: 8)
        answer.copyBytes(from: bytes)
    }

    /// Text as the answer.
    static func answer(_ text: String) {
        answer(bytes: Array(text.utf8))
    }

    /// Words as the answer: each `UInt32` as it is, each `Float` by its bits, little-endian as
    /// WebAssembly's memory is.
    static func answer(_ words: [UInt32]) {
        answer(bytes: littleEndian(words))
    }

    /// Words as bytes, little-endian, for an answer that also carries text (`PartWords`).
    static func littleEndian(_ words: [UInt32]) -> [UInt8] {
        var bytes: [UInt8] = []
        bytes.reserveCapacity(words.count * 4)
        for word in words {
            bytes.append(UInt8(truncatingIfNeeded: word))
            bytes.append(UInt8(truncatingIfNeeded: word >> 8))
            bytes.append(UInt8(truncatingIfNeeded: word >> 16))
            bytes.append(UInt8(truncatingIfNeeded: word >> 24))
        }
        return bytes
    }
}
