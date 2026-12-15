#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(WASILibc)
import WASILibc
#endif

/// How a surface reflects light, in the parameters of Filament's standard material model
/// (google.github.io/filament/Filament.md.html, "Parameterization"): a base color, how metallic it
/// is, how rough, and, for non-metals, how much light the clear surface itself reflects. Adapted
/// from Lepine, without its finishes, films and clear materials.
public struct Material: Sendable, Equatable {
    /// Linear RGB, 0...1. A metal's reflection color; a non-metal's diffuse color.
    public var baseColor: SIMD3<Float>
    /// 1 for a metal, 0 for anything else.
    public var metallic: Float
    /// Perceptual roughness, 0 (mirror) ... 1 (fully matte); squared before use, as in Filament.
    public var roughness: Float
    /// Non-metals only: reflectance at normal incidence is 0.16 · reflectance² (Filament), so
    /// 0.5 gives the 4% of glass and most plastics.
    public var reflectance: Float

    public init(baseColor: SIMD3<Float>, metallic: Float, roughness: Float, reflectance: Float = 0.5) {
        self.baseColor = baseColor
        self.metallic = metallic
        self.roughness = roughness
        self.reflectance = reflectance
    }

    public static func metal(_ color: SIMD3<Float>, roughness: Float) -> Material {
        Material(baseColor: color, metallic: 1, roughness: roughness)
    }

    /// Bronze lightly toned, as it is within weeks of polishing: the pale gold of uncirculated
    /// 95/5 bronze cents, the gears' alloy [MKBB2017] [P1974 Table 5]. Freshly polished, a 4–6 %
    /// tin bronze measures CIELAB about (88, 11, 19) [MKBB2017 Table 1], sRGB (1.00, 0.84, 0.73)
    /// as a metal's reflectance, which draws pale salmon, like a new copper cent; the color chosen
    /// by eye before step 61, sRGB (0.74, 0.52, 0.30), drew like a cent toned towards brown. This
    /// value was set so the plates draw in the studio as the photographed pale-gold cents look,
    /// their median about sRGB (242, 195, 141) of 255 (owner, 2026-12-13): chosen against
    /// photographs, not measured (step 61).
    public static let bronze = metal(linear(fromSRGB: [0.94, 0.75, 0.54]), roughness: 0.3)

    /// Bronze washed out towards gray, for parts the app shows as hypothetical: the same metal, so
    /// the scene reads as one machine, but plainly a different part. Chosen by eye (step 4a).
    public static let paleBronze = metal(linear(fromSRGB: [0.70, 0.66, 0.60]), roughness: 0.45)

    /// The pointers and the Main Plate: a darker bronze, so a pointer reads against the plate it
    /// lies on and the gears against the plate behind them. Chosen by eye (step 5b); still needed
    /// with shadows (step 61): in the plain bronze, b1 and the back gears vanished into the Main
    /// Plate, and the back pointers into the Back Plate.
    public static let darkBronze = metal(linear(fromSRGB: [0.40, 0.25, 0.12]), roughness: 0.35)

    /// Hypothetical pointers that lie over pale parts (the front's true Sun, Dragon Hand and
    /// lunar-day pointers over the planets' rings): pale bronze darkened, a gray that reads against
    /// pale bronze as dark bronze does against bronze. Chosen by eye (step 7b).
    public static let darkPaleBronze = metal(linear(fromSRGB: [0.36, 0.34, 0.31]), roughness: 0.4)

    /// The pins: iron, as most pins show brighter than the gears in the CT, which fits rust
    /// [V2018-DS]; an inference from X-ray absorption only. Forged and filed, not polished, so
    /// darker than polished iron. Chosen (step 61).
    public static let iron = metal(linear(fromSRGB: [0.42, 0.42, 0.43]), roughness: 0.45)

    /// Hypothetical pins: iron washed out to a pale gray, as pale bronze is for the other
    /// hypothetical parts. Chosen (step 61).
    public static let paleIron = metal(linear(fromSRGB: [0.70, 0.70, 0.70]), roughness: 0.5)

    /// The evidence view's tint for parts reconstructed but lost: a blue-gray steel, plainly not
    /// bronze, and its darker shade for pointers. Chosen by eye (step 11).
    public static let blueSteel = metal(linear(fromSRGB: [0.42, 0.55, 0.78]), roughness: 0.35)
    public static let darkBlueSteel = metal(linear(fromSRGB: [0.16, 0.24, 0.42]), roughness: 0.4)

    /// Engraved lines on the plates: a dark, matte brown, as a cut line reads in light that skims
    /// the plate. Chosen by eye (step 5b).
    public static let engraving = Material(baseColor: linear(fromSRGB: [0.16, 0.10, 0.05]), metallic: 0, roughness: 0.8)

    /// The hypothetical Callippic Scale's lines in the plain look: pale bronze, so on the
    /// surviving Back Plate they read as hypothetical, as the other pale parts do. It has
    /// `paleBronze`'s color and sheen (a metal's reflectance comes from its color, so the 0 here
    /// is never used) and, as every cut line, the plain finish (`PartFinish`); it is a value of
    /// its own so the other looks know these are cut lines, not a part: Bronze draws them in
    /// `engraving`, By Evidence gray (`EvidenceView`).
    public static let paleEngraving = Material(baseColor: paleBronze.baseColor, metallic: paleBronze.metallic,
                                               roughness: paleBronze.roughness, reflectance: 0)

    /// The case's wood: a matte mid brown, plainly not metal. The wood's kind is not known; chosen
    /// by eye (step 23a).
    public static let wood = Material(baseColor: linear(fromSRGB: [0.46, 0.31, 0.19]), metallic: 0, roughness: 0.75)

    /// The crank's turned wooden knob: a warm, mid-brown cedar (cedar of Lebanon), halfway between
    /// step 48's pale boxwood and the case's darker wood, so it still reads against the case's wall
    /// beside it (in the case's own wood it all but vanished there), and a little smoother than the
    /// case's. Chosen by eye (step 48; cedar, owner, 2026-12-14).
    public static let turnedWood = Material(baseColor: linear(fromSRGB: [0.66, 0.46, 0.30]), metallic: 0, roughness: 0.6)

    /// The true Sun's "little golden sphere" [F2021-SI p.5]: polished gold. Chosen by eye (step 6b),
    /// near Filament's gold, sRGB (1.00, 0.77, 0.34).
    public static let gold = metal(linear(fromSRGB: [1.0, 0.78, 0.36]), roughness: 0.2)

    /// The Moon's phase sphere is half silvered and half dark [F2021-SI p.8]: polished silver, and
    /// a dark, matte half. Chosen by eye (step 6b).
    public static let silver = metal(linear(fromSRGB: [0.96, 0.95, 0.92]), roughness: 0.2)
    public static let phaseDark = Material(baseColor: linear(fromSRGB: [0.05, 0.05, 0.06]), metallic: 0, roughness: 0.6)

    /// The planets' polished stones, as the Astrologer's Board lays them out [F2021-SI §2.3.2]:
    /// Hermes (Mercury) turquoise, Aphrodite (Venus) lapis lazuli, Ares (Mars) reddish onyx, Zeus
    /// (Jupiter) a whitish crystalline stone, Kronos (Saturn) obsidian. Polished non-metals; the
    /// colors chosen by eye (step 7b). Lapis's gold flecks come from its finish (`Finishes.h`).
    public static let turquoise = stone(linear(fromSRGB: [0.25, 0.72, 0.68]))
    public static let lapisLazuli = stone(linear(fromSRGB: [0.12, 0.20, 0.58]))
    public static let redOnyx = stone(linear(fromSRGB: [0.62, 0.16, 0.10]))
    public static let whiteCrystal = stone(linear(fromSRGB: [0.88, 0.88, 0.86]))
    public static let obsidian = stone(linear(fromSRGB: [0.03, 0.03, 0.04]))

    static func stone(_ color: SIMD3<Float>) -> Material {
        Material(baseColor: color, metallic: 0, roughness: 0.15)
    }

    /// What's impossible about this material, empty if nothing. The shader takes every value as
    /// given, so a roughness past 1 would draw something odd without any error;
    /// `FrameRenderer.renderFrame` refuses such a scene.
    public var problems: [String] {
        var found: [String] = []
        func unit(_ value: Float, _ name: String) {
            if !(0...1).contains(value) { found.append("\(name) \(value) is outside 0...1") }
        }
        for i in 0..<3 { unit(baseColor[i], "baseColor[\(i)]") }
        unit(metallic, "metallic")
        unit(roughness, "roughness")
        unit(reflectance, "reflectance")
        return found
    }

    /// The standard sRGB decoding curve (IEC 61966-2-1), for colors given in sRGB.
    public static func linear(fromSRGB c: SIMD3<Float>) -> SIMD3<Float> {
        SIMD3(c.indices.map { i -> Float in
            c[i] <= 0.04045 ? c[i] / 12.92 : pow((c[i] + 0.055) / 1.055, 2.4)
        })
    }
}
