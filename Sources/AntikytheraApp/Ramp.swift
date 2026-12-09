import Foundation

/// An amount from 0 to 1 over a movie, from its first frame to its last: how far apart the parts
/// are (`ExplodedView`, `--explode 0:1`) or how far open the cut is (`Cutaway`, `--cut-open 0:1`).
/// One amount stays still ("0.5"); two make a ramp ("0:1").
struct Ramp: Equatable {
    var from: Double
    var to: Double

    /// The amounts there are.
    static let amounts = 0.0...1.0

    static func still(_ amount: Double) -> Ramp { Ramp(from: amount, to: amount) }

    /// The amount at `fraction` of the way through, 0 to 1.
    func amount(at fraction: Double) -> Double {
        from + (to - from) * fraction
    }

    /// "0.5", or "0:1" for a ramp; each amount from 0 to 1.
    init?(_ text: String) {
        let parts = text.split(separator: ":", omittingEmptySubsequences: false).map { Double($0) }
        guard (1...2).contains(parts.count), parts.allSatisfy({ $0.map(Self.amounts.contains) ?? false }) else { return nil }
        self.init(from: parts[0]!, to: parts.last!!)
    }

    init(from: Double, to: Double) {
        self.from = from
        self.to = to
    }

    /// An amount as commands and replies write it: "0", "0.5", "1".
    static func text(_ amount: Double) -> String {
        // Not the user's locale: the reply must read back as a command ("0.5", never "0,5").
        String(format: "%g", (amount * 1000).rounded() / 1000)
    }
}
