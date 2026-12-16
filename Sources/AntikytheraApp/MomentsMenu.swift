import Mechanism
import Scene
import SwiftUI

/// The Moments list (step 79b, the web's since step 78b): dates worth seeing, each found one
/// with its day, in the menu bar and on the control bar. Each item sends `jump`, the same
/// command the control channel takes, so what is checked there is what these items do. A line
/// with nothing to go to is grayed out, its day saying why.
struct MomentsMenu: View {
    let viewer: Viewer

    var body: some View {
        ForEach(viewer.momentsShown(), id: \.line.name) { shown in
            Button {
                _ = try? viewer.perform(.jump(shown.line))  // refused: none to be found, and nothing changes
            } label: {
                Text(shown.day.isEmpty ? shown.title : "\(shown.title) — \(shown.day)")
            }
            .disabled(!shown.available)
        }
        Divider()
        Text(MomentLine.note)
    }
}
