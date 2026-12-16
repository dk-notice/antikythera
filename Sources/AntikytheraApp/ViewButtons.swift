import Scene
import SwiftUI

/// The window's bottom left, as the web viewer's (step 79c): the face to look at, with the Mac's
/// Side and Three-Quarter beside Front and Back (owner, 2026-12-15: the Mac-only controls on the
/// panels too); Explode; and the dials' language. Each sends a `ControlCommand` through
/// `Viewer.perform`, as the control channel does. A face shows pressed while the camera is
/// headed there, and none once the view is dragged away.
struct ViewButtons: View {
    let viewer: Viewer

    var body: some View {
        HStack(spacing: 8) {
            HStack(spacing: 2) {
                face("Front", .front)
                face("Back", .back)
                face("Side", .side, help: "Look at the right side, where the crank comes out")
                face("¾", .threeQuarter, help: "Three-quarter: the whole case at an angle")
            }
            PanelButton(title: "Explode", isOn: viewer.exploded.amount > 0, help: "Take the plates and gears apart (⌥⌘X)") {
                run(.explode(ExplodedView(amount: viewer.exploded.amount > 0 ? 0 : 1)))
            }
            HStack(spacing: 2) {
                PanelButton(title: "Greek", isOn: viewer.lettering == .greek, help: "The dials' words in Greek") { run(.lettering(.greek)) }
                PanelButton(title: "English", isOn: viewer.lettering == .english, help: "The dials' words in English") { run(.lettering(.english)) }
            }
        }
        .font(.system(size: 12))
        .glassPanel()
    }

    private func face(_ title: String, _ view: OrbitCamera.View, help: String? = nil) -> some View {
        PanelButton(title: title, isOn: viewer.camera == OrbitCamera(view), help: help ?? "Look at the \(title.lowercased())") {
            run(.view(view))
        }
    }

    private func run(_ command: ControlCommand) { _ = try? viewer.perform(command) }
}
