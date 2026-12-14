#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(WASILibc)
import WASILibc
#endif

/// A flat shape: one outer boundary and any number of holes, in the XY plane, in millimeters.
/// Gears and plates are built as an outline pushed out to a thickness (`Extrusion`). Copied from
/// Lepine (`dk-notice/lepine`, Sources/Geometry).
///
/// The outer boundary runs counterclockwise and each hole clockwise, so the material is always
/// on the left when walking along any loop. No loop repeats its first point at the end.
public struct Outline: Sendable {
    public var outer: [SIMD2<Double>]
    public var holes: [[SIMD2<Double>]]

    public init(outer: [SIMD2<Double>], holes: [[SIMD2<Double>]] = []) {
        self.outer = outer
        self.holes = holes
    }

    /// A full circle, counterclockwise, in steps of at most `maxStep` radians.
    public static func circle(radius: Double, maxStep: Double) -> [SIMD2<Double>] {
        let steps = Int((2 * Double.pi / maxStep).rounded(.up))
        return (0..<steps).map { i in
            let a = 2 * Double.pi * Double(i) / Double(steps)
            return SIMD2(radius * cos(a), radius * sin(a))
        }
    }

    /// A round hole: the same circle, clockwise (as a hole runs).
    public static func hole(radius: Double, maxStep: Double) -> [SIMD2<Double>] {
        Array(circle(radius: radius, maxStep: maxStep).reversed())
    }

    /// An upright rectangle, counterclockwise from its bottom-left corner.
    public static func rectangle(minX: Double, maxX: Double, minY: Double, maxY: Double) -> [SIMD2<Double>] {
        [[minX, minY], [maxX, minY], [maxX, maxY], [minX, maxY]]
    }

    /// The area of material: the outer boundary's area minus the holes' (shoelace formula).
    public var area: Double {
        Self.signedArea(outer) + holes.reduce(0) { $0 + Self.signedArea($1) }
    }

    /// Positive for a counterclockwise loop, negative for a clockwise one.
    static func signedArea(_ loop: [SIMD2<Double>]) -> Double {
        var sum = 0.0
        for i in loop.indices {
            let a = loop[i], b = loop[(i + 1) % loop.count]
            sum += a.x * b.y - b.x * a.y
        }
        return sum / 2
    }
}
