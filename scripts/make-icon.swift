// Turns a square render of the front dial into the app icon's 1024 × 1024 master: the dial cut
// out of the render as a disc, on an 824 × 824 rounded square of the window's background color,
// centered on a transparent canvas. A disc, because the plate around the dial is a trapezoid in
// the front view's perspective, and a square cut shows the background at its top corners.
// That is Apple's macOS icon grid (since Big Sur: an 824-point body with corners of about 185 in
// a 1024 canvas), so macOS shows it as an icon of its own shape rather than shrinking it onto a
// gray tile. Adapted from Lepine's.
//
//   swift scripts/make-icon.swift render.png icon.png
//
// Used by scripts/make-app.sh, which renders the picture (`--render --view front --size
// 2048x2048` at the epoch) and makes the .icns from the result.
import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

/// The square around the front dial's outer scale in that render, as fractions of its width from
/// the top left: the dial is centered a little above the middle, because the camera looks at
/// b1's center and the dial sits above it. Measured on the render (step 13); a change to the
/// front camera or the dial's size moves it, and the icon shows it at once.
let dialCenter = (x: 0.5, y: 0.467)
let dialHalfWidth = 0.43

let arguments = CommandLine.arguments
guard arguments.count == 3,
      let source = CGImageSourceCreateWithURL(URL(fileURLWithPath: arguments[1]) as CFURL, nil),
      let picture = CGImageSourceCreateImageAtIndex(source, 0, nil),
      let space = CGColorSpace(name: CGColorSpace.sRGB),
      let context = CGContext(data: nil, width: 1024, height: 1024, bitsPerComponent: 8, bytesPerRow: 0,
                              space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else {
    print("usage: swift scripts/make-icon.swift render.png icon.png (render must be a readable image)")
    exit(1)
}

let side = Double(picture.width)
let crop = CGRect(x: (dialCenter.x - dialHalfWidth) * side, y: (dialCenter.y - dialHalfWidth) * side,
                  width: 2 * dialHalfWidth * side, height: 2 * dialHalfWidth * side).integral
guard let dial = picture.cropping(to: crop) else {
    print("can't cut the dial out of \(arguments[1])")
    exit(1)
}

let body = CGRect(x: 100, y: 100, width: 824, height: 824)
context.addPath(CGPath(roundedRect: body, cornerWidth: 185, cornerHeight: 185, transform: nil))
context.clip()
// The window's background, sRGB (30, 30, 32), as the render's own.
context.setFillColor(CGColor(srgbRed: 30 / 255, green: 30 / 255, blue: 32 / 255, alpha: 1))
context.fill(body)
// The disc: the cut-out square laid into the body less a margin, clipped to its inscribed circle,
// which takes in the outer scale and a rim of the plate around it.
let disc = body.insetBy(dx: 40, dy: 40)
context.addEllipse(in: disc)
context.clip()
context.interpolationQuality = .high
context.draw(dial, in: disc)

guard let icon = context.makeImage(),
      let destination = CGImageDestinationCreateWithURL(URL(fileURLWithPath: arguments[2]) as CFURL,
                                                        UTType.png.identifier as CFString, 1, nil) else {
    print("can't write \(arguments[2])")
    exit(1)
}
CGImageDestinationAddImage(destination, icon, nil)
exit(CGImageDestinationFinalize(destination) ? 0 : 1)
