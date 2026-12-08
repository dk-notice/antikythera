import AppKit
import CoreGraphics
import Mechanism
import Renderer

/// The date drawn in a movie frame's bottom left corner, as the window's label writes it:
/// "-0204-05-12 13:21:00 UT · 205 BC" (step 9a). On by default, since a movie of years passing is
/// hard to follow without it; `--caption off` leaves frames as `--render` draws them.
enum DateCaption {
    static func text(at moment: Moment) -> String {
        let date = CalendarDate(moment)
        return "\(date.description) UT · \(date.historicalYear)"
    }

    /// `image` with the caption drawn on: white, slightly see-through, with a soft shadow so it
    /// reads on bronze as well as on the dark background. Its size follows the frame's height, so a
    /// 4K movie's caption looks as a 1080p one's does.
    static func drawn(on image: OffscreenImage, at moment: Moment) -> OffscreenImage {
        var bytes = image.bgraBytes
        let height = CGFloat(image.height)
        bytes.withUnsafeMutableBytes { buffer in
            guard let space = CGColorSpace(name: CGColorSpace.sRGB),
                  let context = CGContext(data: buffer.baseAddress, width: image.width, height: image.height,
                                          bitsPerComponent: 8, bytesPerRow: image.width * 4, space: space,
                                          bitmapInfo: CGBitmapInfo.byteOrder32Little.rawValue
                                              | CGImageAlphaInfo.premultipliedFirst.rawValue)
            else { return }
            let fontSize = max(10, (height / 40).rounded())
            let shadow = NSShadow()
            shadow.shadowColor = NSColor.black.withAlphaComponent(0.8)
            shadow.shadowBlurRadius = fontSize / 4
            shadow.shadowOffset = .zero
            let text = NSAttributedString(string: Self.text(at: moment), attributes: [
                .font: NSFont.monospacedDigitSystemFont(ofSize: fontSize, weight: .regular),
                .foregroundColor: NSColor.white.withAlphaComponent(0.9),
                .shadow: shadow,
            ])
            NSGraphicsContext.saveGraphicsState()
            NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
            text.draw(at: NSPoint(x: fontSize, y: fontSize))
            NSGraphicsContext.restoreGraphicsState()
        }
        return OffscreenImage(width: image.width, height: image.height, bgraBytes: bytes)
    }
}
