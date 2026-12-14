/// A path of straight pieces and Bézier curves (a font's quadratic outlines, a drawn letter's
/// cubic strokes), cut as it is built into closed loops of straight pieces: each curve into
/// pieces at most `maxStep` long, measured along its control polygon, which is never shorter
/// than the curve. In place of Core Graphics' paths (step 69); the cutting is the one
/// `LetteringShape` did on Core Graphics' paths before, so a letter keeps its points.
struct CurvePath {
    let maxStep: Double
    private(set) var loops: [[SIMD2<Double>]] = []
    private var current: [SIMD2<Double>] = []

    init(maxStep: Double) {
        self.maxStep = maxStep
    }

    mutating func move(to p: SIMD2<Double>) {
        close()
        current = [p]
    }

    mutating func line(to p: SIMD2<Double>) {
        current.append(p)
    }

    /// A quadratic (one control point) or cubic (two) curve from the current point to `end`.
    mutating func curve(to end: SIMD2<Double>, controls: [SIMD2<Double>]) {
        guard let start = current.last else { return }
        let all = [start] + controls + [end]
        var length = 0.0
        for (a, b) in zip(all, all.dropFirst()) { length += ((b - a) * (b - a)).sum().squareRoot() }
        let steps = max(2, Int((length / maxStep).rounded(.up)))
        for i in 1...steps {
            let t = Double(i) / Double(steps)
            // de Casteljau: repeatedly interpolate between neighboring control points.
            var level = all
            while level.count > 1 { level = zip(level, level.dropFirst()).map { $0 + ($1 - $0) * t } }
            current.append(i == steps ? end : level[0])
        }
    }

    /// Ends the current loop: a closing point that repeats the first is dropped, and a loop of
    /// fewer than three points is no loop.
    mutating func close() {
        if current.count > 1, current.first == current.last { current.removeLast() }
        if current.count >= 3 { loops.append(current) }
        current = []
    }

    /// The points drawn so far as an open run, not a loop: a stroke's centerline.
    func openRun() -> [SIMD2<Double>] {
        current
    }

    /// The loops, the last one closed, with repeated points dropped (they would give the
    /// triangulation zero-length edges).
    mutating func finished() -> [[SIMD2<Double>]] {
        close()
        return loops.map { loop in
            loop.enumerated().filter { i, p in
                let next = loop[(i + 1) % loop.count]
                return ((next - p) * (next - p)).sum() > 1e-12
            }.map(\.element)
        }.filter { $0.count >= 3 }
    }

    /// A TrueType glyph's contours, scaled by `scale` (font units to millimeters): each a run of
    /// points on the curve and quadratic control points, two control points in a row having an
    /// implied point on the curve halfway between them.
    static func loops(of contours: [[TrueTypeFont.Point]], scale: Double, maxStep: Double) -> [[SIMD2<Double>]] {
        var path = CurvePath(maxStep: maxStep)
        for contour in contours where !contour.isEmpty {
            let points = contour.map { (p: SIMD2($0.x * scale, $0.y * scale), on: $0.onCurve) }
            // Start on the curve: at the first point that is on it, or halfway between the first
            // two control points when none is (a round letter can be all control points), the
            // first control point then coming last, as the one before the start.
            let first = points.firstIndex { $0.on }
            let start = first.map { points[$0].p } ?? (points[0].p + points[1 % points.count].p) / 2
            let order = first.map { Array(points[($0 + 1)...] + points[..<$0]) } ?? Array(points.dropFirst() + points.prefix(1))
            path.move(to: start)
            var control: SIMD2<Double>?
            for point in order + [(p: start, on: true)] {
                if point.on {
                    if let c = control { path.curve(to: point.p, controls: [c]) } else { path.line(to: point.p) }
                    control = nil
                } else {
                    if let c = control { path.curve(to: (c + point.p) / 2, controls: [c]) }
                    control = point.p
                }
            }
            path.close()
        }
        return path.finished()
    }
}
