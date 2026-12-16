import Mechanism
import SwiftUI

/// The window's bottom right, as the web viewer's (step 79c): what the dials read, in
/// Mechanism's `Readings` words, so both show the same text. ⌄ folds it to a pill. b1's angle is
/// always shown here, as the Mac's corner label showed it; the web shows it only when switched
/// on in Settings, a switch the Mac's Settings takes up in step 79d.
struct ReadingsCard: View {
    let viewer: Viewer
    /// Folded to a pill (`FloatingPanels` keeps it).
    @Binding var folded: Bool

    var body: some View {
        Group {
            if folded {
                Button { folded = false } label: {
                    HStack(spacing: 6) { Text("Readings"); Image(systemName: "chevron.up") }
                        .padding(.horizontal, 6).padding(.vertical, 2)
                }
                .buttonStyle(.plain)
                .help("Open the readings")
            } else {
                card
            }
        }
        .font(.system(size: 12))
        .glassPanel(padding: folded ? 6 : 10)
    }

    private var card: some View {
        let readings = Readings(at: viewer.moment, options: viewer.options)
        return VStack(alignment: .leading, spacing: 5) {
            HStack {
                Text("READINGS").font(.system(size: 11, weight: .semibold)).kerning(0.6).foregroundStyle(.secondary)
                Spacer()
                Button { folded = true } label: { Image(systemName: "chevron.down") }
                    .buttonStyle(.plain)
                    .help("Fold the readings")
            }
            Grid(alignment: .leading, horizontalSpacing: 10, verticalSpacing: 3) {
                row("Moon", readings.moon)
                row("Sun", readings.sun)
                row("Metonic", readings.metonic)
                row("Games", readings.games)
                row("Saros", readings.saros)
                row("Next eclipse", readings.nextEclipse)
                row("b1", readings.b1)
            }
        }
        .frame(width: 266)
    }

    private func row(_ name: String, _ value: String) -> some View {
        GridRow {
            Text(name).foregroundStyle(.secondary)
            Text(value).monospacedDigit()
        }
    }
}
