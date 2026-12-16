import SwiftUI

/// The drawers opened from the window's top right, as the web viewer's (step 79d): Guide, a card
/// for each dial (step 80a); Views, how the machine is seen; and Settings, the reconstruction and
/// the display. One is open at a time. Only how the window looks, not what it shows, so not a
/// command: every control in them is one.
enum Drawer: String, Sendable {
    case guide, views, settings

    var title: String {
        switch self {
        case .guide: "Guide"
        case .views: "Views"
        case .settings: "Settings"
        }
    }
}

/// A drawer's frame: a frosted panel down the window's right side, under the top-right buttons,
/// that floats over the mechanism and never blocks it: the picture keeps its size and still turns
/// when dragged beside it, as on the web. Its title and ✕ at the top; its sections scroll.
struct DrawerPanel<Content: View>: View {
    let drawer: Drawer
    let viewer: Viewer
    @ViewBuilder let content: Content
    /// The web's drawer width.
    static var width: CGFloat { 320 }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(drawer.title).font(.system(size: 15, weight: .semibold))
                Spacer()
                Button { viewer.show(nil) } label: { Image(systemName: "xmark") }
                    .buttonStyle(.plain)
                    .help("Close")
            }
            .padding(.bottom, 10)
            ScrollView {
                VStack(alignment: .leading, spacing: 16) { content }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.bottom, 4)
            }
            .scrollIndicators(.automatic)
        }
        .font(.system(size: 12))
        .controlSize(.small)
        .frame(width: Self.width)
        .frame(maxHeight: .infinity, alignment: .top)
        .glassPanel(padding: 14)
    }
}

/// One section of a drawer, as the web's: a small capitalized heading, its controls, and a plain
/// line saying what they do.
struct DrawerSection<Content: View>: View {
    let title: String
    var note: String?
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title.uppercased())
                .font(.system(size: 11, weight: .semibold)).kerning(0.6).foregroundStyle(.secondary)
            content
            if let note {
                Text(note).font(.system(size: 12)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
