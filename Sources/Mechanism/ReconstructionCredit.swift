/// What an exported picture says about whose reconstruction it shows (step 56): the one line
/// every export carries, and how the options chosen depart from it, each with its source. The App
/// adds the hypothetical parts drawn (`HypotheticalGroup`) and lays the lines out.
public enum ReconstructionCredit {
    /// The first line of every export's credit.
    public static let line = "Modern reconstruction (Freeth et al. 2021)"

    /// Each choice in `options` that departs from the 2021 model, short, with its source tag
    /// (docs/features/window-and-commands.md, "Pure 2021 and the alternatives"): "354-day calendar
    /// ring [BTDR2020]". Empty for `ReconstructionOptions.standard`. The manual pointer reset and
    /// leap step and the knob's material aren't departures (the same table says why), so they are
    /// left out here, as is the Sun's distance in Carman & Di Cocco's device; an export's full
    /// record names them all. Each is at most 36 characters, so the App's 60-character line always
    /// fits one with "+N more" (`ReconstructionCreditTests`).
    public static func departures(_ options: ReconstructionOptions) -> [String] {
        var list: [String] = []
        if options.calendarRing == .lunar354 { list.append("354-day calendar ring [BTDR2020]") }
        if case .carmanDiCocco = options.moonPhase { list.append("Carman & Di Cocco phase [CDC2016]") }
        if options.moonCylinder == .arborBehind { list.append("Moon phase arbor behind disc [W2006]") }
        if options.planetCalibration == .exact { list.append("exact planet setting (idealization)") }
        if !options.dragonHand { list.append("no Dragon Hand [F2021-SI §6.2.5]") }
        if let anchor = options.reanchor {
            let day = CalendarDate(anchor.moment).description.split(separator: " ")[0]
            list.append("re-anchored to the sky \(day)")
        }
        return list
    }
}
