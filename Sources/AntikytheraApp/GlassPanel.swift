import SwiftUI

/// The floating panels' look, the web viewer's frosted glass on a dark ground (step 79c): a
/// rounded panel of the system's material, always in the dark appearance, since it floats over
/// the dark scene whatever the Mac's own appearance is.
extension View {
    func glassPanel(padding: CGFloat = 6) -> some View {
        self
            .padding(padding)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(.white.opacity(0.1)))
            .environment(\.colorScheme, .dark)
    }
}

/// A button on a panel that shows whether it is on, as the web's pressed buttons: Front while
/// facing the front, Explode while apart, Live while following the clock.
struct PanelButton: View {
    let title: String
    var isOn = false
    /// A red dot before the title while on: Live's, as on the web.
    var dot = false
    /// A fixed width for a button whose title changes look (Live's dot), so the panel round it
    /// doesn't shift.
    var width: CGFloat?
    var help: String?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                if dot && isOn { Circle().fill(Color(red: 1, green: 0.42, blue: 0.36)).frame(width: 7, height: 7) }
                Text(title)
            }
            .frame(minWidth: width)
            .padding(.horizontal, 9)
            .padding(.vertical, 4)
            .background(isOn ? Color.white.opacity(0.22) : Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 7))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(help ?? title)
    }
}
