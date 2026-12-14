import AppKit
import CoreGraphics
import Scene
import Renderer

/// The words drawn into a picture's bottom left corner: a movie frame's date (`DateCaption`,
/// step 9a), and under it the credit (`ExportCredit`, step 56). White, slightly see-through, with
/// a soft shadow so they read on bronze as well as on the dark background. Their size follows the
/// picture's height, so a 4K movie's look as a 1080p one's do: the date at a 40th of it, the
/// credit at a 60th, small enough to stay out of the way.
enum PictureCaption {
    static func drawn(on image: OffscreenImage, date: String?, credit: [String]) -> OffscreenImage {
        guard date != nil || !credit.isEmpty else { return image }
        var bytes = image.bgraBytes
        let height = CGFloat(image.height)
        bytes.withUnsafeMutableBytes { buffer in
            guard let space = CGColorSpace(name: CGColorSpace.sRGB),
                  let context = CGContext(data: buffer.baseAddress, width: image.width, height: image.height,
                                          bitsPerComponent: 8, bytesPerRow: image.width * 4, space: space,
                                          bitmapInfo: CGBitmapInfo.byteOrder32Little.rawValue
                                              | CGImageAlphaInfo.premultipliedFirst.rawValue)
            else { return }
            let dateSize = max(10, (height / 40).rounded())
            let creditSize = max(8, (height / 60).rounded())  // chosen: not published (step 56)
            func attributed(_ text: String, _ font: NSFont) -> NSAttributedString {
                let shadow = NSShadow()
                shadow.shadowColor = NSColor.black.withAlphaComponent(0.8)
                shadow.shadowBlurRadius = font.pointSize / 4
                shadow.shadowOffset = .zero
                return NSAttributedString(string: text, attributes: [
                    .font: font, .foregroundColor: NSColor.white.withAlphaComponent(0.9), .shadow: shadow,
                ])
            }
            // From the bottom up: the credit's last line first, then the date above the credit.
            var lines = credit.reversed().map { attributed($0, NSFont.systemFont(ofSize: creditSize)) }
            if let date { lines.append(attributed(date, NSFont.monospacedDigitSystemFont(ofSize: dateSize, weight: .regular))) }
            NSGraphicsContext.saveGraphicsState()
            NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
            var y = dateSize
            for line in lines {
                line.draw(at: NSPoint(x: dateSize, y: y))
                y += line.size().height
            }
            NSGraphicsContext.restoreGraphicsState()
        }
        return OffscreenImage(width: image.width, height: image.height, bgraBytes: bytes)
    }
}
