/// Every choice of reconstruction a user can switch, as one value passed into Mechanism with the
/// moment; Mechanism never reads a setting any other way (CLAUDE.md, "Reconstruction options are
/// data"). Later steps add their fields here (leap-year step, Moon phase gearing, Dragon Hand, …).
public struct ReconstructionOptions: Sendable, Equatable {
    /// How the spiral pointers get back from the outer end of their slot to the inner end.
    public enum PointerReset: Sendable, Equatable {
        /// The follower jumps back by itself when a cycle ends (the default).
        case automatic
        /// As on the original: at the end of its slot the follower stops, and the pointer with it,
        /// until someone lifts it back to the inner end [ASCE2014 §2.1]. `lastReset` is the moment
        /// that was last done: each spiral pointer runs freely through the cycle running then,
        /// and stops at the slot's outer end after it, or at its inner end before it.
        case manual(lastReset: Moment)
    }

    public var pointerReset: PointerReset

    public init(pointerReset: PointerReset = .automatic) {
        self.pointerReset = pointerReset
    }

    /// Every option at its default.
    public static let standard = ReconstructionOptions()
}
