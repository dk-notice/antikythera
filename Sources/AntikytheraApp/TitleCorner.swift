import Mechanism
import Scene
import SwiftUI

/// The window's top left, as the web viewer's (step 79c): the title; the date while the time
/// bar is hidden; how the dials are set
/// (`Readings.setting`, the web's words); the look's key, By Evidence's three colors as
/// swatches; under the manual pointer reset, which spiral pointers wait for one, and under the
/// manual leap step, how far a ring is off; and while one train is shown, a pill naming it, whose
/// ✕ shows every part again through `train all`.
struct TitleCorner: View {
    let viewer: Viewer

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            lines
                // Only words: a drag that starts on them still orbits, as before step 79c.
                .allowsHitTesting(false)
            if let train = viewer.train {
                HStack(spacing: 4) {
                    Text("One train: \(train.label(options: viewer.options))")
                    Button { _ = try? viewer.perform(.train(nil)) } label: { Image(systemName: "xmark") }
                        .buttonStyle(.plain)
                        .help("Show every part again")
                }
                .padding(.leading, 10).padding(.trailing, 6).padding(.vertical, 3)
                .glassPanel(padding: 0)
                .padding(.top, 5)
            }
        }
        .font(.system(size: 12))
        .foregroundStyle(.white.opacity(0.85))
        .shadow(color: .black.opacity(0.6), radius: 3)
        .environment(\.colorScheme, .dark)
    }

    private var lines: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text("Antikythera Mechanism").font(.system(size: 15, weight: .semibold))
            // With the time bar hidden (`--no-bar`), the date is said here, so it is never off screen.
            if !viewer.barShown { Text(DateCaption.text(at: viewer.moment)).monospacedDigit() }
            Text(Readings.setting(viewer.options.time))
            if viewer.evidence.colors == .evidence {
                EvidenceKey(hidesHypothetical: viewer.evidence.hidesHypothetical).padding(.top, 3)
            } else {
                Text(viewer.evidence.legend)
            }
            ForEach(Self.warnings(viewer), id: \.self) { warning in
                Text(warning).foregroundStyle(.orange)
            }
        }
    }

    /// What needs a hand on the machine: spiral pointers stopped for a reset, a ring off by days
    /// or months. Empty under the automatic reset and leap step.
    static func warnings(_ viewer: Viewer) -> [String] {
        var lines: [String] = []
        let dials = viewer.dials
        let waiting = [dials.metonicStop.map { _ in "Metonic" }, dials.sarosStop.map { _ in "Saros" }].compactMap { $0 }
        if !waiting.isEmpty { lines.append("Reset needed: \(waiting.joined(separator: " and ")) (Mechanism → Reset Spiral Pointers)") }
        if viewer.options.calendarRing == .egyptian365, viewer.calendarRing.stepsDue != 0 {
            lines.append("Calendar ring off by \(abs(viewer.calendarRing.stepsDue)) day(s) (Mechanism → Step Calendar Ring)")
        }
        if viewer.options.calendarRing == .lunar354, viewer.lunarRing.intercalationsDue != 0 {
            lines.append("Lunar ring off by \(abs(viewer.lunarRing.intercalationsDue)) month(s) (Mechanism → Step Calendar Ring)")
        }
        return lines
    }
}

/// By Evidence's key, under the title and in the Views drawer: the three classes' colors, the web's swatches (the classes' metals as the
/// studio light shows them, by eye: `Web/index.html`'s `.swatch`).
struct EvidenceKey: View {
    let hidesHypothetical: Bool

    var body: some View {
        HStack(spacing: 12) {
            swatch(Color(red: 0xb0 / 255, green: 0x7a / 255, blue: 0x3c / 255), "Survives")
            swatch(Color(red: 0x4f / 255, green: 0x6f / 255, blue: 0x9a / 255), "Reconstructed")
            swatch(Color(red: 0xd8 / 255, green: 0xcd / 255, blue: 0xb8 / 255), hidesHypothetical ? "Hypothetical: hidden" : "Hypothetical")
        }
    }

    private func swatch(_ color: Color, _ name: String) -> some View {
        HStack(spacing: 5) {
            RoundedRectangle(cornerRadius: 3).fill(color).frame(width: 10, height: 10)
            Text(name)
        }
    }
}
