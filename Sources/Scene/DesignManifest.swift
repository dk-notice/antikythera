import Geometry
import Mechanism

/// The design lock (step 53, docs/features/design-lock.md): one line per drawn part name, with
/// how many pieces carry the name, the box round them where they stand, their triangles and
/// their volume. Written by `--design-manifest`; `DesignLockTests` compares the drawn model with
/// the stored copy, so a part that moves, grows or changes shape fails until the owner approves
/// the new manifest, as a reference picture is approved.
///
/// The box finds a part moved or resized, the triangle count a part re-cut, the volume a wall or
/// hole changed inside the same box. The volume is what the mesh encloses, exact for a closed
/// mesh, which every drawn mesh is (`CutawayTests/everyDrawnMeshIsClosed`).
@MainActor
public enum DesignManifest {
    /// A setting that draws parts the default doesn't, or draws them differently: every
    /// combination of the four options that change which parts are drawn or where (the
    /// options can shift each other's parts: the front's stack rises by both the lunar ring's
    /// and the Dragon Hand's lifts, `FrontDial.lifts`), so each `PartLabels.optionSets` entry
    /// is among them (`DesignLockTests` checks); and English lettering. Restored letters are
    /// drawn in every one, as they are locked too.
    struct Setting {
        let title: String
        let options: ReconstructionOptions
        let lettering: LetteringLanguage
    }

    static let settings: [Setting] = {
        let carmanDiCocco = ReconstructionOptions.MoonPhase.carmanDiCocco(sunDistanceInMoonDistances: ReconstructionOptions.aristarchusDistanceRatio)
        var result: [Setting] = []
        for ring in [ReconstructionOptions.CalendarRingKind.egyptian365, .lunar354] {
            for phase in [ReconstructionOptions.MoonPhase.differential, carmanDiCocco] {
                for cylinder in [ReconstructionOptions.MoonCylinder.rodOnFront, .arborBehind] {
                    for dragonHand in [true, false] {
                        let options = ReconstructionOptions(moonPhase: phase, calendarRing: ring, dragonHand: dragonHand, moonCylinder: cylinder)
                        let names = [ring == .lunar354 ? "354-day calendar ring" : nil,
                                     phase == carmanDiCocco ? "Carman & Di Cocco's moon phase" : nil,
                                     cylinder == .arborBehind ? "Wright's Moon phase cylinder" : nil,
                                     dragonHand ? nil : "no Dragon Hand"].compactMap { $0 }
                        result.append(Setting(title: names.isEmpty ? "default, Greek" : names.joined(separator: " + "),
                                              options: options, lettering: .greek))
                    }
                }
            }
        }
        return result + [Setting(title: "English lettering", options: .standard, lettering: .english)]
    }()

    /// One part name's line.
    struct Entry: Equatable {
        var pieces: Int
        var min: SIMD3<Double>
        var max: SIMD3<Double>
        var triangles: Int
        var volume: Double

        /// The same within the file's rounding: boxes and volume to a hundredth, counts exactly.
        func matches(_ other: Entry) -> Bool {
            pieces == other.pieces && triangles == other.triangles
                && (0..<3).allSatisfy { i in abs(min[i] - other.min[i]) <= DesignManifest.slack && abs(max[i] - other.max[i]) <= DesignManifest.slack }
                && abs(volume - other.volume) <= Swift.max(DesignManifest.slack, abs(volume) * DesignManifest.volumeSlack)
        }

        var text: String {
            func xyz(_ v: SIMD3<Double>) -> String { [v.x, v.y, v.z].map(DesignManifest.twoPlaces).joined(separator: " ") }
            return "\(pieces) | \(xyz(min)) | \(xyz(max)) | \(triangles) | \(DesignManifest.twoPlaces(volume))"
        }
    }

    /// A number to two decimal places exactly as C's `printf("%.2f")` writes it, which the stored
    /// manifest was written with before step 72 moved it out of Foundation: the exact binary value
    /// rounded, an exact half to the even hundredth (0.125 → "0.12"), and a minus sign kept on
    /// what rounds to zero ("-0.00").
    nonisolated static func twoPlaces(_ x: Double) -> String {
        let sign = x.sign == .minus ? "-" : ""
        let a = Swift.abs(x)
        // Beyond about 10¹⁶ the hundredths overflow 128 bits; no manifest number comes near.
        guard a.isFinite, a < 1e16 else { return "\(x)" }
        var hundredths: UInt128 = 0
        if a.isNormal {
            // a = significand × 2^shift exactly; the significand times 100 fits in 60 bits.
            let significand = UInt128(a.significandBitPattern | 1 << UInt64(Double.significandBitCount))
            let shift = Int(a.exponent) - Double.significandBitCount
            let scaled = significand * 100
            if shift >= 0 {
                hundredths = scaled << shift
            } else if -shift < 127 {
                let k = -shift
                hundredths = scaled >> k
                let rest = scaled & ((1 << k) - 1), half: UInt128 = 1 << (k - 1)
                if rest > half || (rest == half && hundredths % 2 == 1) { hundredths += 1 }
            }
        }
        let cents = hundredths % 100
        return "\(sign)\(hundredths / 100).\(cents < 10 ? "0" : "")\(cents)"
    }

    /// How far a number may move before it counts as changed: a little over the file's rounding
    /// to 0.01, so a value that rounds the other way after a compiler update doesn't fail.
    nonisolated static let slack = 0.011  // millimeters (or mm³); chosen (step 53)
    /// A large part's volume, printed to a hundredth of a mm³, may move by a millionth of itself:
    /// summed from single-precision corners, its last digits are noise.
    nonisolated static let volumeSlack = 1e-6  // chosen (step 53)

    /// The parts as drawn under one setting, by name.
    typealias Table = [String: Entry]

    /// Every setting's table, in `settings`' order, measured at the epoch with every plate and
    /// cover shown. The epoch, so a train that turns wrong also moves its parts' boxes.
    static func tables(scene: MechanismScene) -> [Table] {
        let meshes = scene.meshes
        var known: [MeshHandle: (triangles: Int, volume: Double)] = [:]
        func measure(_ handle: MeshHandle) -> (triangles: Int, volume: Double) {
            if let measured = known[handle] { return measured }
            let mesh = meshes[handle]
            var volume = 0.0
            for t in stride(from: 0, to: mesh.indices.count, by: 3) {
                let a = SIMD3<Double>(mesh.positions[Int(mesh.indices[t])])
                let b = SIMD3<Double>(mesh.positions[Int(mesh.indices[t + 1])])
                let c = SIMD3<Double>(mesh.positions[Int(mesh.indices[t + 2])])
                volume += dot(a, cross(b, c)) / 6
            }
            let measured = (mesh.triangleCount, volume)
            known[handle] = measured
            return measured
        }
        return settings.map { setting in
            var table: Table = [:]
            for part in scene.parts(at: Epoch.moment, plates: Set(Plate.allCases), options: setting.options,
                                    restored: true, lettering: setting.lettering) {
                // The box of the mesh's own box where it stands: a turned part's is a little
                // larger than its own, the same at every run.
                let own = meshes.bounds(of: part.item.mesh)
                let corners = (0..<8).map { i -> SIMD3<Double> in
                    let p = SIMD3(i & 1 == 0 ? own.min.x : own.max.x, i & 2 == 0 ? own.min.y : own.max.y, i & 4 == 0 ? own.min.z : own.max.z)
                    let q = part.item.transform * SIMD4(p, 1)
                    return SIMD3<Double>(SIMD3(q.x, q.y, q.z))
                }
                let low = corners.dropFirst().reduce(corners[0]) { pointwiseMin($0, $1) }
                let high = corners.dropFirst().reduce(corners[0]) { pointwiseMax($0, $1) }
                let (triangles, volume) = measure(part.item.mesh)
                if var entry = table[part.name] {
                    entry.pieces += 1
                    entry.min = pointwiseMin(entry.min, low)
                    entry.max = pointwiseMax(entry.max, high)
                    entry.triangles += triangles
                    entry.volume += volume
                    table[part.name] = entry
                } else {
                    table[part.name] = Entry(pieces: 1, min: low, max: high, triangles: triangles, volume: volume)
                }
            }
            return table
        }
    }

    static let header = """
        # The design manifest (docs/features/design-lock.md). Generated by `Antikythera --design-manifest`;
        # never edited by hand. One line per drawn part name, at the epoch, every plate and cover shown:
        # name | pieces | box min x y z | box max x y z | triangles | volume
        # Millimeters and mm³. The first section lists every part; each later one only what differs from it.
        """

    /// The manifest of `scene` as text, as `--design-manifest` prints it.
    public static func text(of scene: MechanismScene) -> String {
        text(tables(scene: scene))
    }

    /// The manifest as text: the first setting in full, each other only where it differs.
    static func text(_ tables: [Table]) -> String {
        var lines = [header]
        let base = tables[0]
        for (setting, table) in zip(settings, tables) {
            lines.append("")
            lines.append("## \(setting.title)")
            for name in Set(table.keys).union(base.keys).sorted() {
                switch (table[name], base[name]) {
                case let (entry?, baseEntry) where setting.title == settings[0].title || entry.text != baseEntry?.text:
                    lines.append("\(name) | \(entry.text)")
                case (nil, _?):
                    lines.append("\(name) | not drawn")
                default:
                    break
                }
            }
        }
        return lines.joined(separator: "\n") + "\n"
    }

    /// The tables a manifest's text describes, each section filled in from the first; nil for
    /// text that isn't a manifest of these settings.
    static func tables(from text: String) -> [Table]? {
        var sections: [(title: String, table: Table, gone: Set<String>)] = []
        for line in text.split(separator: "\n", omittingEmptySubsequences: true) where !line.hasPrefix("#") || line.hasPrefix("## ") {
            if line.hasPrefix("## ") {
                sections.append((String(line.dropFirst(3)), [:], []))
                continue
            }
            let fields = line.split(separator: " | ", omittingEmptySubsequences: false).map(String.init)
            guard !sections.isEmpty, let name = fields.first else { return nil }
            if fields.count == 2, fields[1] == "not drawn" {
                sections[sections.count - 1].gone.insert(name)
                continue
            }
            func xyz(_ s: String) -> SIMD3<Double>? {
                let v = s.split(separator: " ").compactMap { Double($0) }
                return v.count == 3 ? SIMD3(v[0], v[1], v[2]) : nil
            }
            guard fields.count == 6, let pieces = Int(fields[1]), let low = xyz(fields[2]), let high = xyz(fields[3]),
                  let triangles = Int(fields[4]), let volume = Double(fields[5]) else { return nil }
            sections[sections.count - 1].table[name] = Entry(pieces: pieces, min: low, max: high, triangles: triangles, volume: volume)
        }
        guard sections.map(\.title) == settings.map(\.title) else { return nil }
        let base = sections[0].table
        return sections.enumerated().map { index, section in
            index == 0 ? base : base.filter { !section.gone.contains($0.key) }.merging(section.table) { $1 }
        }
    }

    /// What differs between two sets of tables, one line per part and setting: empty when the
    /// drawn model matches the manifest.
    static func differences(stored: [Table], drawn: [Table]) -> [String] {
        var result: [String] = []
        for (index, (setting, (old, new))) in zip(settings, zip(stored, drawn)).enumerated() {
            for name in Set(old.keys).union(new.keys).sorted() {
                // A change the default shows too is listed once, under the default.
                if index > 0, old[name] == stored[0][name], new[name] == drawn[0][name] { continue }
                switch (old[name], new[name]) {
                case let (a?, b?) where !a.matches(b):
                    result.append("\(setting.title): \(name)\n  was \(a.text)\n  now \(b.text)")
                case (_?, nil):
                    result.append("\(setting.title): \(name) no longer drawn")
                case (nil, let b?):
                    result.append("\(setting.title): \(name) new: \(b.text)")
                default:
                    break
                }
            }
        }
        return result
    }
}
