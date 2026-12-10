import Foundation

/// One letter's place along a line of an inscription, as an edition reads it: what it is, whether
/// barred, and its place from the line's start. The plate inscriptions (`BackPlateInscription`,
/// `BackCoverInscription`) type each line as one character per place: a capital for a letter
/// read on the plate (a dotted, uncertain one too), a small letter for one the editors restore,
/// `·` for a letter lost but not restored, a trace too faint to name or a letter erased, `_` for
/// a letter's width left blank (the edition's *v*). A letter followed by a combining macron
/// (U+0304) has a bar over it. The edition's accents, word spaces, punctuation and line-end
/// hyphens are left out: the plates have none. Built in step 25b, shared in step 25c.
public struct InscriptionLetter: Sendable, Equatable {
    public let character: Character
    public let barred: Bool
    /// 0-based: the letter's place counted in letters from the start of its line.
    public let place: Int
    /// Read on the plate (a capital in the typed line), not restored or a trace. "2" is the Back
    /// Plate Inscription's special symbol, drawn as the Saros dial's glyph for cell 213.
    public var survives: Bool { character.isUppercase || character == "2" }
    /// Restored by the editors (a small letter in the typed line): drawn only by the evidence
    /// view, in the class "reconstructed" (step 27e).
    public var isRestored: Bool { character.isLowercase }
    /// Read or restored: every letter the edition names (tests draw both together).
    public var isNamed: Bool { survives || isRestored }
    /// The letter as engraved: a restored one in capitals, as the surviving letters are (a final
    /// ς as Σ).
    public var engraved: Character { isRestored ? Character(character.uppercased()) : character }

    /// The places along a typed line, in order, with their characters and bars.
    public static func places(in line: String) -> [InscriptionLetter] {
        var result: [InscriptionLetter] = []
        for scalar in line.unicodeScalars {
            if scalar == "\u{304}" {
                precondition(!result.isEmpty, "inscription line \"\(line)\" starts with a bar, over no letter")
                let last = result.removeLast()
                result.append(InscriptionLetter(character: last.character, barred: true, place: last.place))
            } else {
                result.append(InscriptionLetter(character: Character(scalar), barred: false, place: result.count))
            }
        }
        return result
    }
}
