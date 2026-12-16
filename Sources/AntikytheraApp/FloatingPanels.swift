import SwiftUI

/// The panels floating over the mechanism, laid out as the web viewer's (step 79c): the title
/// corner at the top left; at the top right Guide (step 80a), Views, Settings and the Mac's Export
/// Video, the first three opening their drawer down the right side (step 79d); and along the bottom the view
/// buttons, the time bar and the readings card. An open drawer takes the right edge, and the
/// bottom row lays itself out in what is left, so the card steps aside and the bar centers there,
/// as on the web. When the three don't fit on one line, the side ones step up above the time
/// bar, as the web's do at 1440 px or less; the choice is made from their own sizes
/// (`ViewThatFits`), so it holds with a drawer open too. The window keeps its drag, orbit and
/// zoom wherever no panel is: only the panels themselves take clicks.
struct FloatingPanels: View {
    let viewer: Viewer
    /// The gap round the window's edge and between panels, as the web's `--gap`.
    static let gap: CGFloat = 12
    /// Whether the time bar and the readings card are folded to pills: kept here, not in each, so
    /// a fold survives the panels stepping up or down as the window is resized.
    @State private var barFolded = false
    @State private var readingsFolded = false
    /// The drawers' folds, kept here so a drawer closed and opened again shows them as left.
    @State private var platesOpen = false
    @State private var calibrationOpen = false
    @State private var aboutOpen = false

    var body: some View {
        VStack(spacing: Self.gap) {
            HStack(alignment: .top) {
                TitleCorner(viewer: viewer)
                Spacer(minLength: Self.gap)
                HStack(spacing: 2) {
                    PanelButton(title: "Guide", isOn: viewer.drawer == .guide, help: "Show or hide the Guide drawer (⌃⌘G)") {
                        viewer.toggle(.guide)
                    }
                    PanelButton(title: "Views", isOn: viewer.drawer == .views, help: "Show or hide the Views drawer (⌃⌘V)") {
                        viewer.toggle(.views)
                    }
                    PanelButton(title: "Settings", isOn: viewer.drawer == .settings, help: "Show or hide the Settings drawer (⌃⌘I)") {
                        viewer.toggle(.settings)
                    }
                    PanelButton(title: "Export Video", help: "Write a movie of a date range (⌘E)") {
                        viewer.videoSheetShown = true
                    }
                }
                .font(.system(size: 12))
                .glassPanel(padding: 4)
            }
            HStack(alignment: .bottom, spacing: Self.gap) {
                VStack(spacing: 0) {
                    Spacer(minLength: 0)
                    bottomRow
                }
                switch viewer.drawer {
                case .guide: GuideDrawer(viewer: viewer)
                case .views: ViewsDrawer(viewer: viewer, showsPlates: $platesOpen)
                case .settings: SettingsDrawer(viewer: viewer, showsCalibration: $calibrationOpen, showsAbout: $aboutOpen)
                case nil: EmptyView()
                }
            }
        }
        .padding(Self.gap)
    }

    /// The view buttons, the time bar and the readings card, on one line or stepped up.
    private var bottomRow: some View {
        ViewThatFits(in: .horizontal) {
            // The side panels each take half the room the bar leaves, so the bar stays in the
            // middle of the room left beside any drawer, as the web's, whatever folds.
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

    /// The time bar, unless View → Hide Control Bar (`--no-bar`) took it away.
    @ViewBuilder private var timeBar: some View {
        if viewer.barShown { TimeBar(viewer: viewer, folded: $barFolded).fixedSize() }
    }
}
