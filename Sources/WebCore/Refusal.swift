/// Why an export refused its input: its text is the answer JavaScript reads.
struct Refusal: Error {
    let reason: String
    init(_ reason: String) { self.reason = reason }
}
