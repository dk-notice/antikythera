import Foundation

/// Which language the dials' words are engraved in: Greek capitals as the plate has them (the
/// default), or English (step 27h, owner, 2026-12-10). A setting of how the machine is shown, not
/// of the reconstruction, so it is passed beside the options, not in them. The four long
/// inscriptions follow it too, in their editions' translations (steps 27i, 27j). The index
/// letters stay Greek in both, as the editions' translations print them (owner, 2026-12-10).
public enum LetteringLanguage: String, Sendable, CaseIterable {
    case greek, english
}

/// The dials' words in English, as the edition translates them where it does [IAM2016 §3.4,
/// §4.4]: numerals as digits, names of months spelled in Latin letters, festivals and the
/// eclipse glyphs' Moon and Sun in the edition's English. Engraved in capitals, as the Greek is,
/// so every line keeps the capitals' height its room was measured for.
public enum EnglishLettering {
    /// The zodiac's signs by what their Greek names mean, in the order of
    /// `FrontDialLayout.signNames`: Chelai is the Claws (of the Scorpion), not yet Libra
    /// [IAM2016 §3.4: "Claws (i.e. Libra)"]. Not the Latin names (owner, 2026-12-10): those
    /// belong in the readout and the guide.
    public static let signNames = ["RAM", "BULL", "TWINS", "CRAB", "LION", "MAIDEN",
                                   "CLAWS", "SCORPION", "ARCHER", "GOAT-HORNED", "WATER-POURER", "FISHES"]  // chosen: the names' meanings (owner, 2026-12-10)

    /// The Games dial's festivals, in the order of `BackDialLayout.festivalNames`
    /// [IAM2016 §4.4 iii, translation].
    public static let festivalNames = [["ISTHMIANS", "OLYMPICS"], ["NEMEANS", "NAA"],
                                       ["ISTHMIANS", "PYTHIANS"], ["NEMEANS", "HALIEIA"]]  // [IAM2016 §4.4 iii]

    /// The eclipse glyphs' symbols: Σ (Selene) for the Moon, Η (Helios) for the Sun
    /// [IAM2016 §4.4 iv, translation: "Moon, 10th hour of day"].
    public static let moon = "MOON", sun = "SUN"  // [IAM2016 §4.4 iv]

    /// The year sign and a year's number: "(ἔτος) α΄", translated "Year 1" [IAM2016 §4.4 i, iii],
    /// abbreviated as the plate abbreviates it with its L: "YEAR 2" would be squeezed to 55% of
    /// its width at the top of a Metonic cell, "YR 2" no more than the Greek's narrow cells are.
    public static func year(_ n: Int) -> String { "YR \(n)" }  // chosen: an abbreviation of [IAM2016 §4.4 i]'s "Year" (step 27h)

    /// A Greek word's lines in Latin capitals, letter by letter, by the usual scheme for Greek
    /// names (θ th, φ ph, χ ch, ψ ps, η e, ω o, υ y but u after a vowel, γ n before γ κ ξ χ). The
    /// word is read across its lines, as a name split over a cell's lines is one word
    /// (ΔΩΔΕ|ΚΑΤΕ|ΥΣ is Dodekateus). Each line comes back with, for each of its Greek letters,
    /// the places of the Latin letters it became, so lost letters stay lost.
    public static func transliterated(_ lines: [String]) -> [(text: String, places: [[Int]])] {
        let word = Array(lines.joined())
        var k = 0
        return lines.map { line in
            var text = "", places: [[Int]] = []
            for _ in line {
                let latin = latinLetters(word, at: k)
                places.append(Array(text.count ..< text.count + latin.count))
                text += latin
                k += 1
            }
            return (text, places)
        }
    }

    /// A line of an edition's translation as typed (`BackPlateInscription.english`): its text in
    /// capitals, as the plate's letters are, and the places of the letters the editors restore,
    /// those inside its square brackets. `·` is a letter's width of lost text it doesn't restore,
    /// left blank. The brackets take no place (step 27i).
    public static func typed(_ line: String) -> (text: String, restored: Set<Int>) {
        var text = "", restored: Set<Int> = [], inside = false
        for character in line {
            switch character {
            case "[": precondition(!inside, "nested [ in \"\(line)\""); inside = true
            case "]": precondition(inside, "] without [ in \"\(line)\""); inside = false
            default:
                if inside, character != "·", character != " " { restored.insert(text.count) }
                text += character == "·" ? " " : character.uppercased()
            }
        }
        precondition(!inside, "[ left open in \"\(line)\"")
        return (text, restored)
    }

    /// The most an English line of a long inscription is squeezed along its length to fit its
    /// room: a line that would need more is drawn smaller instead, at this squeeze, so no letter
    /// loses its shape.
    public static let squeezeFloor = 0.7  // chosen: as the dials' English (`englishCellLinesStayReadable`, step 27h)
    /// How wide a blank a translation's line starts with is kept, as a fraction of the capitals'
    /// height (`fitted`).
    public static let blankWidth = 0.5  // chosen: about a narrow capital's width (step 27j)

    /// One line of a translation, typed as `typed` reads it, fitted into a straight room
    /// (steps 27i, 27j): its ink starts at `inkStart` and runs `room` millimeters along the line,
    /// towards smaller x when read from the back, larger x when read from the front; blanks it
    /// starts with first (`blankWidth`). At `height`
    /// where it fits; squeezed along its length (to `squeezeFloor`) and then made smaller where it
    /// doesn't. The letters the edition restores are `lost`, for the evidence view. `inkExtent`
    /// is how far a line of capitals' ink runs along its length at a height, measured on the font
    /// (`LetteringShape.inkExtent`), which Mechanism doesn't read.
    public static func fitted(_ typed: String, inkStart: Double, room: Double, y: Double, height fullHeight: Double,
                              readFromBack: Bool, inkExtent: (String, Double) -> ClosedRange<Double>) -> Lettering {
        var (text, restored) = Self.typed(typed)
        // A gap the line starts with (the Parapegma's lost star, an untranslated start) has no ink
        // for `inkExtent` to measure: it is kept as room before the ink, `blankWidth` a blank.
        let lead = text.prefix { $0 == " " }.count
        text.removeFirst(lead)
        restored = Set(restored.map { $0 - lead })
        let gap = Double(lead) * blankWidth * fullHeight
        let inkStart = readFromBack ? inkStart - gap : inkStart + gap, room = room - gap
        precondition(room > 0, "\"\(typed)\": its leading blanks fill its room")
        let natural = inkExtent(text, fullHeight)
        let width = natural.upperBound - natural.lowerBound
        let squeeze = min(1, room / width)
        let height = fullHeight * min(1, squeeze / squeezeFloor)
        let scale = height / fullHeight  // the extent at the drawn height
        let inkWidth = min(room, width * scale)
        let middle = (natural.lowerBound + natural.upperBound) / 2 * scale
        // `LetteringShape` squeezes about the ink's middle, so the ink runs from `middle - inkWidth/2`
        // to `middle + inkWidth/2` in the text's frame; its start lands on `inkStart`. Read from the
        // back, the text's x runs towards smaller plate x.
        let x = readFromBack ? inkStart + middle - inkWidth / 2 : inkStart - middle + inkWidth / 2
        return Lettering(text: text, barred: false, center: PlanePoint(x: x, y: y), upDegrees: 0, height: height,
                         maxWidth: inkWidth < width * scale ? inkWidth : nil, readFromBack: readFromBack)
            .losing(restored).written(in: .english)
    }

    static let latin: [Character: String] = [
        "Α": "A", "Β": "B", "Γ": "G", "Δ": "D", "Ε": "E", "Ζ": "Z", "Η": "E", "Θ": "TH", "Ι": "I",
        "Κ": "K", "Λ": "L", "Μ": "M", "Ν": "N", "Ξ": "X", "Ο": "O", "Π": "P", "Ρ": "R", "Σ": "S",
        "Τ": "T", "Υ": "Y", "Φ": "PH", "Χ": "CH", "Ψ": "PS", "Ω": "O",
    ]

    static func latinLetters(_ word: [Character], at k: Int) -> String {
        let letter = word[k]
        if letter == "Υ", k > 0, "ΑΕΟΗ".contains(word[k - 1]) { return "U" }
        if letter == "Γ", k + 1 < word.count, "ΓΚΞΧ".contains(word[k + 1]) { return "N" }
        guard let latin = latin[letter] else { preconditionFailure("no Latin letters for \(letter)") }
        return latin
    }
}

extension Lettering {
    /// The same line, marked as written in `language`.
    public func written(in language: LetteringLanguage) -> Lettering {
        var line = self
        line.language = language
        return line
    }

    /// The same line saying `text` instead, its lost letters carried over: `places` gives, for
    /// each letter of the old text, the places in `text` it became; without it, each letter of
    /// `text` is lost if the old letter as far along the line was (a word for a word, or a number
    /// for a numeral, has no letter-for-letter match).
    public func saying(_ text: String, places: [[Int]]? = nil) -> Lettering {
        var line = written(in: .english)
        line.text = text
        let old = self.text.count, new = text.count
        if let places {
            line.lost = Set(lost.flatMap { places[$0] })
        } else if lost.count == old {
            line.lost = Set(0..<new)
        } else {
            line.lost = Set((0..<new).filter { lost.contains($0 * old / max(new, 1)) })
        }
        return line
    }
}
