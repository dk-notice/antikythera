/// How a by-hand setting changes as someone works the machine (step 77a): switching to by hand,
/// lifting the spiral pointers back, setting the calendar ring right. The Mac's `Viewer` and the
/// web's `ShownSettings` both apply these, so the two can't drift.
extension ReconstructionOptions {
    /// Automatic, or by hand. Switching to by hand counts as a reset at `moment`; asking for by
    /// hand again keeps the last one (the Mac's `pointer-reset` command and the web's alike).
    public mutating func setPointerReset(manual: Bool, at moment: Moment) {
        switch (manual, pointerReset) {
        case (false, _): pointerReset = .automatic
        case (true, .automatic): pointerReset = .manual(lastReset: moment)
        case (true, .manual): break
        }
    }

    /// As the pointer reset: switching to by hand counts as setting the ring right at `moment`.
    public mutating func setLeapStep(manual: Bool, at moment: Moment) {
        switch (manual, leapStep) {
        case (false, _): leapStep = .automatic
        case (true, .automatic): leapStep = .manual(lastStep: moment)
        case (true, .manual): break
        }
    }

    /// The spiral pointers lifted back at `moment`; false, and nothing changed, while automatic.
    public mutating func resetPointers(at moment: Moment) -> Bool {
        guard case .manual = pointerReset else { return false }
        pointerReset = .manual(lastReset: moment)
        return true
    }

    /// The calendar ring set right at `moment`; false, and nothing changed, while automatic.
    public mutating func stepRing(at moment: Moment) -> Bool {
        guard case .manual = leapStep else { return false }
        leapStep = .manual(lastStep: moment)
        return true
    }
}
