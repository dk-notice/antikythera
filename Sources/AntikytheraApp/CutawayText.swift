import Foundation
import Scene

/// The cutaway as the control channel and the export record write it. Here, not with `Cutaway`
/// in Scene, as it formats with Foundation (`%g`, never the user's locale) and `Ramp`'s amounts.
extension Cutaway {
    /// As commands and replies write it: "half 90 1"; "off" when closed.
    var text: String {
        open == 0 ? "off" : "\(kind.rawValue) \(String(format: "%g", (angle * 10).rounded() / 10)) \(Ramp.text(open))"
    }
}
