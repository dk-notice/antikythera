import SwiftUI

/// The panels floating over the mechanism, laid out as the web viewer's (step 79c): the title
/// corner at the top left, Settings at the top right, and along the bottom the view buttons, the
/// time bar and the readings card. When the three don't fit on one line, the side ones step up
/// above the time bar, as the web's do at 1440 px or less; the choice is made from their own
/// sizes (`ViewThatFits`), so it holds with the Settings panel open too. The window's corner
/// keeps its drag, orbit and zoom: only the panels themselves take clicks.
struct FloatingPanels: View {
    let viewer: Viewer
    /// The gap round the window's edge and between panels, as the web's `--gap`.
    static let gap: CGFloat = 12
    /// Whether the time bar and the readings card are folded to pills: kept here, not in each, so
    /// a fold survives the panels stepping up or down as the window is resized.
    @State private var barFolded = false
    @State private var readingsFolded = false

    var body: some View {
        VStack(spacing: Self.gap) {
            HStack(alignment: .top) {
                TitleCorner(viewer: viewer)
                Spacer(minLength: Self.gap)
                PanelButton(title: "Settings", isOn: viewer.settingsShown, help: "Show or hide the Settings panel (⌃⌘I)") {
                    viewer.settingsShown.toggle()
                }
                .font(.system(size: 12))
                .glassPanel(padding: 4)
            }
            Spacer(minLength: 0)
            ViewThatFits(in: .horizontal) {
                // The side panels each take half the room the bar leaves, so the bar stays on the
                // window's middle, as the web's, whatever folds.
                HStack(alignment: .bottom, spacing: Self.gap) {
                    ViewButtons(viewer: viewer).frame(maxWidth: .infinity, alignment: .leading)
                    timeBar
                    ReadingsCard(viewer: viewer, folded: $readingsFolded).frame(maxWidth: .infinity, alignment: .trailing)
                }
                VStack(spacing: Self.gap) {
                    HStack(alignment: .bottom) {
                        ViewButtons(viewer: viewer)
                        Spacer(minLength: Self.gap)
                        ReadingsCard(viewer: viewer, folded: $readingsFolded)
                    }
                    timeBar
                }
            }
        }
        .padding(Self.gap)
    }

    /// The time bar, unless View → Hide Control Bar (`--no-bar`) took it away.
    @ViewBuilder private var timeBar: some View {
        if viewer.barShown { TimeBar(viewer: viewer, folded: $barFolded).fixedSize() }
    }
}
