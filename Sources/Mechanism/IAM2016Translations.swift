// This file's English text is not under the project's MIT license.
//
// It is the editors' translation of the Back Cover, Front Cover and Parapegma inscriptions from
// "The Inscriptions of the Antikythera Mechanism", Almagest 7(1) (2016) [IAM2016]: §3.4 by
// Y. Bitsakis and A. Jones; §5.4 by Y. Bitsakis and A. Jones; §6.4 by M. Anastasiou,
// Y. Bitsakis, A. Jones, X. Moussas, A. Tselikas and M. Zafeiropoulou. Licensed CC BY-NC 4.0
// (https://creativecommons.org/licenses/by-nc/4.0/), per the NYU archive's record
// (https://archive.nyu.edu/handle/2451/71597). Typed in for the Lettering setting, with the
// changes listed above each table; no commercial use. See ASSETS.md.

import Foundation

/// IAM2016's English for three of the long inscriptions, line for line as it prints them, keyed
/// by the code's line numbers (step 27j). Typed as `EnglishLettering.typed` reads them:
/// - square brackets mark what the editors restore;
/// - `···` stands for the edition's "…" inside a line (text it doesn't translate, left blank),
///   and for a lost word or numeral it leaves open ("[…]", "[nn]");
/// - the edition's "]" and "[" at a line's ends, where the plate breaks off, are left out, and a
///   "…" at either end too: nothing precedes or follows it on the line;
/// - a line the edition translates only as "…" has no entry: its surviving Greek letters stay
///   Greek in English mode (owner, 2026-12-10).
/// The words are the edition's, spelling included ("travelling"): a quotation keeps its own
/// spelling, as `docs/research.md` does (step 27j).
public enum IAM2016Translations {
    /// The Back Cover Inscription, Part I [IAM2016 §5.4, "Part I, translation"]. Its brackets
    /// are only the gods' names, [Zeus] and [Kronos], whose Greek is restored (Διὸς Φα]έθοντος,
    /// Κρό]νου Φα]ίνοντος).
    public static let backCoverPartOne: [Int: String] = [
        2: "this",
        3: "One should understand",
        4: "Below the",
        9: "fitted(?)",
        10: "at the tip",
        12: "black",
        14: "one should understand",
        15: "the little sphere travels",
        16: "little pointer projecting from it",
        17: "arcs, the one next to the ··· of the",
        18: "Stilbon(?), and the ··· travelling through it",
        19: "of Aphrodite Phosphoros",
        20: "the arc of Phosphoros",
        21: "on the pointer lies a golden little sphere",
        22: "ray of the Sun, above the Sun is the circle(?)",
        23: "of Ares Pyroeis, and the ··· making its way through",
        24: "of [Zeus] Phaethon, and the ··· making its way through",
        25: "circle of [Kronos] Phainon, and the little sphere",
        26: "of the cosmos lies",
        27: "letters situated beside",
        28: "the little disks",
        29: "aforesaid",
        30: "disk(s)(?)",
    ]  // [IAM2016 §5.4]

    /// The Back Cover Inscription, Part II [IAM2016 §5.4, "Part II, translation"].
    public static let backCoverPartTwo: [Int: String] = [
        2: "from the divisions",
        3: "in the entire spiral 235 sectors",
        4: "and the omitted days",
        5: "having two bearings around a disk",
        6: "the aforesaid bearings, perforations",
        7: "to be pulled through the perforations",
        8: "similarly to the first(?)",
        9: "cause to be attached ··· disk(?)",
        10: "and attached",
        11: "bearings",
        14: "the opposite",
        15: "pin from whence it was pulled out",
        16: "the first space",
        17: "two pointers whose tips travel",
        18: "four ··· one of them indicates the",
        19: "the 19-year period of the 76-year period",
        20: "into 223 equal (parts?) with four(?)",
        21: "the whole has been divided",
        22: "times(?) of eclipses",
        23: "similarly to the ··· on the",
        24: "tip travels",
    ]  // [IAM2016 §5.4]

    /// The Front Cover Inscription [IAM2016 §6.4, "Translation", p.276]. Words the edition
    /// restores before a line's broken start ("greatest] elongation") or after its broken end
    /// ("from the [Sun") are bracketed whole here. Two of its misprints are corrected to its own
    /// Greek: line 5's "4[6]2", where the Greek reads υ̅ξ̅β̅ whole, is 462; line 36's "as far as
    /// far as" is "as far as" (step 27j).
    public static let frontCover: [Int: String] = [
        1: "regressing",
        2: "[greatest] elongation",
        3: "the initial",
        4: "··· in the following direction. Pho[sphoros]",
        5: "zodiacal sign (?), in equal 462 years, restitutions",
        6: "··· 462, and each restitution in 5[84] days",
        7: "··· And after the conjunction with the Sun it regresses",
        8: "[greatest] elongation in 224 days. It approaches the Sun",
        9: "it arrives at the evening station, being distant from the [Sun]",
        10: "it approaches the Sun by way of advances, and ··· conjunction",
        11: "to the greatest elongation in another 68 days",
        12: "[morning] station ··· advancing. Standing away from the Sun",
        13: "in 49 (?) days regressing to the greatest morning elongation",
        14: "[greatest] elongation it approaches the Sun regressing",
        17: "each restitution in a little less than ··· days",
        18: "··· It begins the regression ··· being distant [from the Sun]",
        19: "evening station, and it regresses as far as the morning stopping",
        20: "··· 349 days it makes a conjunction with the Sun",
        21: "349 [days] to the morning station, being distant from the Sun",
        22: "82 and it comes to the evening stopping, being distant from [the Sun]",
        23: "··· 8 (?) days, again ··· to regress. In",
        24: "··· stopping. Phaethon [makes] ··· restitutions",
        25: "each restitution in a little less than ··· days",
        26: "··· and a twelfth part ··· It begins the regression",
        27: "··· ···7 from the evening station and regresses",
        28: "··· in a time interval, 139 days, conjunction",
        29: "in another 139 [days] to the morning station, being distant [from the Sun]",
        30: "··· after pausing for 8 days it advances for ··· days",
        31: "··· and again after pausing for the 8 days it again begins (?)",
        32: "··· day of the 104 it comes to be diametrically opposite",
        33: "restitutions in 442 ··· having traversed the",
        34: "[each] restitution in",
        35: "the regression",
        36: "it regresses as far as",
        37: "it makes a conjunction",
        38: "station, being distant [from the Sun]",
        39: "days",
        40: "after pausing 8 [days]",
        41: "diametrically opposite",
    ]  // [IAM2016 §6.4]

    /// The Parapegma Inscription, by column ("i" to "iv") and the code's line numbers
    /// (`ParapegmaInscription`: col. ii's x+1 to x+9 are lines 3 to 11, col. i's x+1 line 8)
    /// [IAM2016 §3.4]. Each line's index letter isn't here: it stays Greek. The signs and stars by
    /// their names' meanings, as the zodiac's (`EnglishLettering.signNames`), not the edition's
    /// Latin names (owner, 2026-12-10), the stars' from IAM2016's own table [IAM2016 §3.13]:
    /// Hyades, Lyre, Pleiad, Hyad, Eagle (Aquila), Bear-guard (Arcturus), Orion, Dog (Sirius).
    /// The edition's gloss "(i.e. Libra)" is left out with the Latin names. Col. ii's line x+2
    /// ends "24" in the translation, a misprint for its Greek ΚΑ, 21 (step 27j).
    public static let parapegma: [String: [Int: String]] = [
        "i": [
            1: "[Goat-horned] begins to rise.",
            2: "Winter [solstice. 1]",
            3: "··· rises in the evening.",
            8: "11",
        ],
        "ii": [
            3: "··· in the evening.",
            4: "Hyades set in the evening. 21",
            5: "Bull begins to rise. 1",
            6: "Lyre rises in the evening. 11",
            7: "Pleiad rises in the morning. 17",
            8: "Hyad rises in the morning. 25",
            9: "Twins begin to rise. [1]",
            10: "Eagle rises in the evening.",
            11: "Bear-guard sets in the morning. 10",
        ],
        "iii": [
            1: "Claws begin to rise.",
            2: "Autumnal equinox. 1",
            3: "··· rise in the evening. 11",
            4: "··· rises in the evening. 14",
            5: "··· rises [in the morning/evening.] 16",
            6: "[Scorpion begins] to rise. 1",
        ],
        "iv": [
            1: "Crab [begins to rise.]",
            2: "[Summer solstice. 1]",
            3: "Orion [rises in the morning.]",
            4: "Dog [rises in the morning.]",
            5: "Eagle [sets in the morning.]",
            6: "Lion [begins to rise. 1]",
        ],
    ]  // [IAM2016 §3.4, §3.13]
}
