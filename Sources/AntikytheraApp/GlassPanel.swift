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
