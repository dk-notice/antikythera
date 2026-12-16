import Mechanism
import SwiftUI

/// The Guide drawer (step 80a): the cards, front dials, back dials and General help, and the card
/// picked, its paragraph from the cards file (`GuideFile`) and its dial's live reading, which
/// follows the date. Picking a card sends `guide <card>`, which spotlights its dial and turns the
/// view to its face; picking it again, or closing the drawer, turns the guide off.
struct GuideDrawer: View {
    let viewer: Viewer

    var body: some View {
        DrawerPanel(drawer: .guide, viewer: viewer) {
            if let card = viewer.guide { shown(card) }
            DrawerSection(title: "Front") { cards(GuideCard.allCases.filter { $0.face == .front }) }
            DrawerSection(title: "Back") { cards(GuideCard.allCases.filter { $0.face == .back }) }
            DrawerSection(title: "Help") { cards([.help]) }
        }
    }

    /// The card shown: its title, paragraphs, any note for the settings (`GuideCard.note`) and
    /// reading, as the `guide` command's reply has them.
    private func shown(_ card: GuideCard) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(card.label).font(.system(size: 14, weight: .semibold))
            ForEach(Array((GuideFile.text.paragraphs[card] ?? []).enumerated()), id: \.offset) { _, paragraph in
                Text(paragraph).fixedSize(horizontal: false, vertical: true)
            }
            if let note = card.note(options: viewer.options) {
                Text(note).fixedSize(horizontal: false, vertical: true)
            }
            let reading = card.reading(at: viewer.moment, options: viewer.options)
            if !reading.isEmpty {
                VStack(alignment: .leading, spacing: 3) {
                    ForEach(reading, id: \.self) { Text($0).monospacedDigit() }
                }
                .padding(8)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 7))
            }
        }
    }

    /// A list of cards, one button a card, the one shown lit.
    private func cards(_ list: [GuideCard]) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            ForEach(list, id: \.self) { card in
                PanelButton(title: card.label, isOn: viewer.guide == card) {
                    _ = try? viewer.perform(.guide(viewer.guide == card ? nil : card))
                }
            }
        }
    }
}
