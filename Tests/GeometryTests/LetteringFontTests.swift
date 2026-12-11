import CoreText
import Foundation
@testable import Mechanism
import Testing
@testable import Geometry

/// The engraved letters' font (`LetteringShape.fontName`, bundled with Geometry) and the letters
/// drawn in the engraver's own forms (`DrawnLetter`, step 27c): the hooked alpha for the papers'
/// "2", the 6 and the two thetas.
@Suite struct LetteringFontTests {
    /// Every line of letters the scene engraves, front and back, with each calendar ring.
    static var everyEngravedLine: [Lettering] {
        var lines = EclipseGlyphs.all.flatMap { BackDialLayout.glyphMark($0) } + BackDialLayout.dialInscriptions()
            + BackPlateInscription.lettering(drawing: \.isNamed) + BackCoverInscription.lettering(drawing: \.isNamed)
            + ParapegmaInscription.lettering(drawing: \.isNamed) + ParapegmaInscription.indexLettering(strokeWidth: 0.2)
            + FrontCoverInscription.lettering(drawing: \.isNamed) + FrontDialLayout.signLettering() + AgeOfTheMoonScale.lettering()
            + SynodicScale.marks.map { SynodicScale.lettering($0, strokeWidth: 0.2) }
            + [FragmentD.letters()]
        for kind: ReconstructionOptions.CalendarRingKind in [.egyptian365, .lunar354] {
            lines += FrontDialLayout.monthLettering(kind)
        }
        return lines
    }

    /// Every line of the dials' words in English (step 27h), front and back, with each calendar ring,
    /// and the Back Plate Inscription's (step 27i).
    static var everyEnglishLine: [Lettering] {
        EclipseGlyphs.all.flatMap { BackDialLayout.glyphMark($0, .english) } + BackDialLayout.dialInscriptions(.english)
            + FrontDialLayout.signLettering(.english) + AgeOfTheMoonScale.lettering(.english)
            + FrontDialLayout.monthLettering(.egyptian365, .english) + FrontDialLayout.monthLettering(.lunar354, .english)
            + BackPlateInscription.englishLettering { LetteringShape.inkExtent(of: $0, height: $1) }
            + [FragmentD.letters(.english)]
    }

    /// The English words' letters and digits are the font's own glyphs too, and an English line's
    /// 2 is the font's digit, not the hooked alpha the Greek "2" is drawn as: "24" on the Age of
    /// the Moon scale is as wide as the font sets it, narrower than Λ4 (the bug this guards).
    @Test func englishLettersComeFromTheFontAsTheyAre() {
        let font = LetteringShape.font(LetteringShape.fontName, size: 1)
        let lines = Self.everyEnglishLine.filter { $0.language == .english }
        let characters = Set(lines.flatMap(\.text)).subtracting([" "])
        #expect(characters.isSuperset(of: Set("0123456789ACEHILMNOSTY-")), "\(String(characters.sorted()))")
        for character in characters {
            let units = Array(String(character).utf16)
            var glyphs = [CGGlyph](repeating: 0, count: units.count)
            #expect(CTFontGetGlyphsForCharacters(font, units, &glyphs, units.count), "\(character) isn't in the font")
        }
        // A straight line at the origin, read from the front: its x runs along the text.
        let greek = Lettering(text: "24", barred: false, center: PlanePoint(x: 0, y: 0), upDegrees: 0, height: 1.4, readFromBack: false)
        func width(_ outlines: [Outline]) -> Double {
            let xs = outlines.flatMap(\.outer).map(\.x)
            return xs.max()! - xs.min()!
        }
        let english = width(LetteringShape.outlines(of: greek.written(in: .english)))
        let digits = LetteringShape.letterLoops("24", height: 1.4, engraversForms: false).flatMap { $0 }.map(\.x)
        let engravers = width(LetteringShape.outlines(of: greek))
        #expect(abs(english - (digits.max()! - digits.min()!)) < 1e-6 && abs(english - engravers) > 0.05,
                "English \(english), Greek forms \(engravers)")
    }

    /// The engraved letters' font is the bundled file (version 6.14, whatever is installed), and every
    /// character the scene engraves is one of its own glyphs, so no letter falls back to a system
    /// font. The drawn letters are all used, and drawn, not taken from the font.
    @Test func everyEngravedLetterComesFromTheBundledFont() {
        let font = LetteringShape.font(LetteringShape.fontName, size: 1)
        #expect(CTFontCopyPostScriptName(font) as String == "Aegean")
        #expect(CTFontCopyName(font, kCTFontVersionNameKey) as String? == "Version 6.14")
        let drawn = Set(Self.everyEngravedLine.flatMap(\.text)).filter { DrawnLetter($0) != nil }
        #expect(drawn == [Lettering.thousandSign, "Ϛ", "Θ", Lettering.ovalTheta])
        let characters = Set(Self.everyEngravedLine.flatMap(\.text)).subtracting(drawn).subtracting([" "])
        // The year sign and the whole alphabet but Θ, which is drawn: all 24 (a floor of 25
        // characters until step 37 took away the Saros dial's digits 3 and 4, leaving these).
        #expect(characters.isSuperset(of: Set("LΑΒΓΔΕΖΗΙΚΛΜΝΞΟΠΡΣΤΥΦΧΨΩ")), "the scene's letters: \(String(characters.sorted()))")
        for character in characters {
            let units = Array(String(character).utf16)
            var glyphs = [CGGlyph](repeating: 0, count: units.count)
            #expect(CTFontGetGlyphsForCharacters(font, units, &glyphs, units.count), "\(character) isn't in the font")
        }
    }

    /// The thousand sign is engraved where the papers put the "2": the Back Plate Inscription's
    /// line 29 and the Saros dial's cell 213, and nowhere else.
    @Test func theThousandSignIsWhereThePapersPutIt() {
        let plate = BackPlateInscription.lettering().filter { $0.text.contains(Lettering.thousandSign) }
        #expect(plate.count == 1)
        #expect(BackPlateInscription.lines[29].contains(Lettering.thousandSign))
        let cells = EclipseGlyphs.all.filter { BackDialLayout.glyphMark($0).contains { $0.text.contains(Lettering.thousandSign) } }
        #expect(cells.map(\.cell) == [213])
        let elsewhere = Self.everyEngravedLine.filter { $0.text.contains(Lettering.thousandSign) }
        #expect(elsewhere.count == 2)
    }

    /// The sign is a hooked alpha, not the digit: one solid with no counter, standing in a Λ's
    /// room (a line with it is as wide as the same line with Λ), the capitals' height, its feet on
    /// the baseline at both sides as a Λ's are, and its hook reaching back over the left half near
    /// the top, where a Λ has no ink.
    @Test func theThousandSignIsAHookedAlpha() throws {
        let height = 1.4
        func loops(_ text: String) -> [[SIMD2<Double>]] { LetteringShape.letterLoops(text, height: height) }
        let sign = loops(String(Lettering.thousandSign)), lambda = loops("Λ")
        let line = Lettering(text: String(Lettering.thousandSign), barred: false, center: PlanePoint(x: 0, y: 0),
                             upDegrees: 0, height: height, readFromBack: false)
        let outlines = LetteringShape.outlines(of: line)
        #expect(outlines.count == 1)
        #expect(outlines.allSatisfy { $0.holes.isEmpty && $0.area > 0 })
        #expect(MeshChecks.edgeProblems(LetteringShape.mesh([line], depth: 0.06)).isEmpty)

        let xs = sign.flatMap { $0 }.map(\.x), ys = sign.flatMap { $0 }.map(\.y)
        let lambdaXs = lambda.flatMap { $0 }.map(\.x)
        let left = try #require(lambdaXs.min()), right = try #require(lambdaXs.max())
        #expect(abs(xs.min()! - left) < 0.02 && abs(xs.max()! - right) < 0.02, "sign \(xs.min()!)…\(xs.max()!), Λ \(left)…\(right)")
        #expect(abs((ys.max()! - ys.min()!) - height) < 0.03, "height \(ys.max()! - ys.min()!)")

        // A point a sixth of the way across, 0.85 of the way up (y from −height/2 at the baseline).
        let hook = SIMD2(left + (right - left) / 6, -height / 2 + 0.85 * height)
        let inSign = sign.filter { LetteringShape.contains($0, hook) }.count % 2 == 1
        let inLambda = lambda.filter { LetteringShape.contains($0, hook) }.count % 2 == 1
        #expect(inSign && !inLambda)

        // Laid out in a line, it takes a Λ's room: the letters after it stand where they would.
        let after = loops("Α\(Lettering.thousandSign)ΠΚ").flatMap { $0 }.map(\.x).max()!
        let afterLambda = loops("ΑΛΠΚ").flatMap { $0 }.map(\.x).max()!
        #expect(abs(after - afterLambda) < 1e-9)
    }

    /// Whether `p` (text frame) is inside the ink of `loops`, by even-odd crossings.
    static func inked(_ loops: [[SIMD2<Double>]], _ p: SIMD2<Double>) -> Bool {
        loops.filter { LetteringShape.contains($0, p) }.count % 2 == 1
    }

    /// The 6 is three straight strokes, an Ε without its middle stroke [IAM2016 §2.4]: one solid
    /// with no counter, in an Ε's room, standing between the baseline and the capitals' top (the
    /// font's stigma has a tail below the line), with no ink where Ε's middle stroke runs.
    @Test func theSixIsAnEWithoutItsMiddleStroke() throws {
        let height = 1.4
        let six = LetteringShape.letterLoops("Ϛ", height: height), epsilon = LetteringShape.letterLoops("Ε", height: height)
        let line = Lettering(text: "Ϛ", barred: false, center: PlanePoint(x: 0, y: 0), upDegrees: 0, height: height, readFromBack: false)
        let outlines = LetteringShape.outlines(of: line)
        #expect(outlines.count == 1 && outlines.allSatisfy { $0.holes.isEmpty && $0.area > 0 })
        #expect(MeshChecks.edgeProblems(LetteringShape.mesh([line], depth: 0.06)).isEmpty)
        let ys = six.flatMap { $0 }.map(\.y), xs = six.flatMap { $0 }.map(\.x)
        #expect(abs(ys.min()! + height / 2) < 0.01 && abs(ys.max()! - height / 2) < 0.01, "\(ys.min()!)…\(ys.max()!)")
        let epsilonXs = epsilon.flatMap { $0 }.map(\.x)
        #expect(abs(xs.min()! - epsilonXs.min()!) < 0.02 && abs(xs.max()! - epsilonXs.max()!) < 0.02)
        let middleStroke = SIMD2((xs.min()! + xs.max()!) / 2, 0)
        #expect(Self.inked(epsilon, middleStroke) && !Self.inked(six, middleStroke))
    }

    /// Θ is a circle with a central dot, as in every inscription but the Back Cover's, whose
    /// engraver cut a narrow oval with a cross stroke (`Lettering.ovalTheta`) [IAM2016 §2.4]. The
    /// dotted one: the ring and the dot, with ink at the middle but not between the dot and the
    /// ring, where the font's Θ has its cross stroke. The oval: one solid, its counter cut in two by
    /// the stroke, at most two thirds as wide as the round one.
    @Test func thetasHaveTheirEngraversForms() throws {
        let height = 1.4
        func line(_ text: Character) -> Lettering {
            Lettering(text: String(text), barred: false, center: PlanePoint(x: 0, y: 0), upDegrees: 0, height: height, readFromBack: false)
        }
        let round = LetteringShape.outlines(of: line("Θ")), oval = LetteringShape.outlines(of: line(Lettering.ovalTheta))
        #expect(round.count == 2 && round.reduce(0) { $0 + $1.holes.count } == 1)
        #expect(oval.count == 1 && oval[0].holes.count == 2)
        for text: Character in ["Θ", Lettering.ovalTheta] {
            #expect(MeshChecks.edgeProblems(LetteringShape.mesh([line(text)], depth: 0.06)).isEmpty, "\(text)")
        }
        let loops = LetteringShape.letterLoops("Θ", height: height)
        let xs = loops.flatMap { $0 }.map(\.x), middle = (xs.min()! + xs.max()!) / 2
        #expect(Self.inked(loops, SIMD2(middle, 0)))
        #expect(!Self.inked(loops, SIMD2(middle + 0.18 * height, 0)))
        let width = { (outlines: [Outline]) in
            let xs = outlines.flatMap(\.outer).map(\.x)
            return xs.max()! - xs.min()!
        }
        #expect(width(oval) <= width(round) * 2 / 3, "oval \(width(oval)), round \(width(round))")
    }

    /// The oval theta is the Back Cover's alone: its lettering has no round Θ, and no other
    /// inscription has the oval.
    @Test func onlyTheBackCoverHasTheOvalTheta() {
        let cover = BackCoverInscription.lettering(drawing: \.isNamed).flatMap(\.text)
        #expect(cover.contains(Lettering.ovalTheta) && !cover.contains("Θ"))
        let others = Self.everyEngravedLine.flatMap(\.text).count { $0 == Lettering.ovalTheta }
        #expect(others == cover.count { $0 == Lettering.ovalTheta })
    }
}
