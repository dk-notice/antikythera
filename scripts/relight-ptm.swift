// Relights a polynomial texture map (PTM) and writes it as a PNG: the fragments' surfaces as
// they look under one light, so faint engraving shows when the light rakes across it. NYU's
// archive holds a PTM of every fragment ([ASSETS.md](../ASSETS.md), "NYU's archive, kept for
// measuring"). Both of the archive's formats are read: PTM_FORMAT_RGB (brightened) stores six
// coefficients per pixel for each color channel, PTM_FORMAT_LRGB (as taken) six for the pixel's
// brightness and then its color. Under a light (lu, lv) a polynomial gives
// a0·lu² + a1·lv² + a2·lu·lv + a3·lu + a4·lv + a5 (Malzbender, Gelb & Wolters 2001,
// "Polynomial Texture Maps", SIGGRAPH 2001; the file layout from HP Labs' PTM format note).
// Used in step 26b to measure where the Front Cover Inscription's lines lie on Fragment G.
//
//   swiftc -O scripts/relight-ptm.swift -o build/relight-ptm
//   build/relight-ptm <in.ptm> <out.png> <light azimuth°> <light elevation°>
//
// The azimuth is measured in the image from its right edge towards its top; an elevation of
// 10–25° rakes the light low across the surface.
import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

let args = CommandLine.arguments
guard args.count == 5, Double(args[3]) != nil, Double(args[4]) != nil else {
    print("usage: relight-ptm <in.ptm> <out.png> <light azimuth°> <light elevation°>")
    exit(2)
}
let data = try! Data(contentsOf: URL(fileURLWithPath: args[1]))
let azimuth = Double(args[3])! * .pi / 180, elevation = Double(args[4])! * .pi / 180
let lu = cos(elevation) * cos(azimuth), lv = cos(elevation) * sin(azimuth)

// Header: six text lines (version, format, width, height, scales, biases), then the bytes.
var offset = 0, lines: [String] = []
while lines.count < 6 {
    var end = offset
    while end < data.count && data[end] != 0x0A { end += 1 }
    guard end < data.count else {
        print("\(args[1]) is not a PTM: its header ends before its six lines")
        exit(1)
    }
    let line = String(decoding: data[offset..<end], as: UTF8.self).trimmingCharacters(in: .whitespaces)
    if !line.isEmpty { lines.append(line) }
    offset = end + 1
}
let format = lines[1]
guard format == "PTM_FORMAT_RGB" || format == "PTM_FORMAT_LRGB" else {
    print("relight-ptm reads PTM_FORMAT_RGB and PTM_FORMAT_LRGB only, not \(format)")
    exit(1)
}
// The header's numbers, and the file long enough for the pixels it promises, checked before any
// byte is read: a short or damaged file is refused, not read past its end.
let scale = lines[4].split(separator: " ").compactMap { Double($0) }
let bias = lines[5].split(separator: " ").compactMap { Double($0) }
guard let width = Int(lines[2]), let height = Int(lines[3]), (1...100_000).contains(width),
      (1...100_000).contains(height), scale.count == 6, bias.count == 6 else {
    print("\(args[1]) has a damaged header: its size, scales or biases don't read")
    exit(1)
}
let bytesPerPixel = format == "PTM_FORMAT_RGB" ? 3 * 6 : 6 + 3  // three polynomials, or one and a color
guard data.count - offset >= width * height * bytesPerPixel else {
    print("\(args[1]) is shorter than its header says: \(data.count - offset) bytes for \(width)x\(height) pixels")
    exit(1)
}
let terms = [lu * lu, lv * lv, lu * lv, lu, lv, 1.0]

/// One pixel's polynomial, its six coefficient bytes starting at `p`, under the light.
func lit(_ p: UnsafePointer<UInt8>) -> Double {
    var value = 0.0
    for k in 0..<6 { value += (Double(p[k]) - bias[k]) * scale[k] * terms[k] }
    return value
}

// Rows run bottom to top in the file, so each is written to the image's row from the top.
var out = [UInt8](repeating: 255, count: width * height * 4)
data.withUnsafeBytes { (raw: UnsafeRawBufferPointer) in
    let bytes = raw.bindMemory(to: UInt8.self).baseAddress! + offset
    let pixels = width * height
    if format == "PTM_FORMAT_RGB" {
        // Each color channel in turn, a polynomial (six bytes) per pixel.
        for channel in 0..<3 {
            for i in 0..<pixels {
                let y = height - 1 - i / width, x = i % width
                out[(y * width + x) * 4 + channel] = UInt8(max(0, min(255, lit(bytes + (channel * pixels + i) * 6))))
            }
        }
    } else {
        // One brightness polynomial per pixel, then each pixel's color (three bytes), scaled by it.
        let colors = bytes + pixels * 6
        for i in 0..<pixels {
            let y = height - 1 - i / width, x = i % width
            let brightness = lit(bytes + i * 6) / 255
            for channel in 0..<3 {
                out[(y * width + x) * 4 + channel] = UInt8(max(0, min(255, Double(colors[i * 3 + channel]) * brightness)))
            }
        }
    }
}
let context = CGContext(data: &out, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                        space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
guard let destination = CGImageDestinationCreateWithURL(URL(fileURLWithPath: args[2]) as CFURL, UTType.png.identifier as CFString, 1, nil) else {
    print("couldn't write \(args[2])")
    exit(1)
}
CGImageDestinationAddImage(destination, context.makeImage()!, nil)
guard CGImageDestinationFinalize(destination) else {
    print("couldn't write \(args[2])")
    exit(1)
}
print("wrote \(width)x\(height)")
