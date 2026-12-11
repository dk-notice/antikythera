import Foundation

/// The Back Cover Inscription: a description of the mechanism's dials and pointers, engraved on
/// the inside face of the Back Cover, the right way up and read from the front once the cover is
/// off [IAM2016 §5.1]. What survives is two runs of lines, from towards their beginnings (left
/// ends): Part I, 30 lines describing the front face (the planets' "little spheres", the golden
/// sphere on the Sun's pointer), and Part II, 25 lines describing the back dials (the spiral's 235
/// sectors, the 19-year and 76-year cycles, the 223 equal parts) [IAM2016 §5.1, §5.4]. Only the
/// surviving letters are drawn, in Greek capitals without accents, each in its place along its
/// line, as the Back Plate Inscription's (`BackPlateInscription`). Built in step 25c.
public enum BackCoverInscription {
    /// One run of lines, as IAM2016 edits it, typed as `InscriptionLetter` reads them; and its
    /// line spacing, baseline to baseline, as measured.
    public struct Part: Sendable {
        public let name: String
        /// Line 1 first.
        public let lines: [String]
        public let lineSpacing: Double
    }

    /// Part I, read on Fragment B [IAM2016 §5.4]. The engraver left out the ς of Ἀφροδίτη<ς> in
    /// line 19; the edition adds it in angle brackets, and it takes no place here.
    public static let partOne = Part(name: "I", lines: [
        "··",                                         // 1  ̣ ̣[
        "ΤΑΥΤΗΝΔ",                                    // 2  ταύτην δ[
        "ΔΕΙΔΥΠΟΛΑΒειν",                              // 3  δεῖ δ᾿ ὑπολαβ̣[εῖν
        "ΥΠΟΔΕΤΟΝΤΩ·",                                // 4  ὑπὸ δὲ τὸν τω ̣[
        "Δ·······ΟΙΚΑ",                               // 5  δ ̣[ -6- ]οικα[
        "Ε·········ΗΙΣΠ",                             // 6  ε[ -9- ]ηι σπ̣[
        "··········ΠΡΟΣ",                             // 7  [ -10- ] π̣ροσ̣[
        "Ο··········ΜΘΕ·",                            // 8  ο̣[ -10- ]μ̣θε ̣[
        "···········ΝΗΡΜΟΣ",                          // 9  ̣[ -10- ]ν ἡρμοσ[
        "···········ΕΠΑΚΡΟΥΔ",                        // 10 [ -11- ] ἐ̣π᾿ ἄκρου δ[
        "············ΩΣΜΕΝΩΝ·",                       // 11 [ -11- ] ̣ωσμένων ̣[
        "············ΕΜΕΛΑΝΟΤ·",                      // 12 [ -12- ]ε̣ μέλαν οτ ̣[
        "·················ΛΩΝΓΕΓ",                    // 13 [ -11- ] ̣ ̣ ̣ ̣ ̣ ̣ λ̣ω̣ν γεγ[
        "···········Ε·ΔΥΠΟΛΑΒΕΙν",                    // 14 [ -10- ] ̣ε ̣ δ᾿ ὑπολαβεῖ[ν
        "··ΟΘΕ··ΤΟΣΦΑΙΡΙΟΝΦΕΡΕ·",                     // 15 [ ̣ ̣]οθ̣ε ̣ ̣ τὸ σφαιρίον φερε ̣[
        "ΠΡΟΕΧΟΝΑΥΤΟΥΓΝΩΜΟΝΙΟΝΣ",                     // 16 προέχον αὐτοῦ γνωμόνιον σ[
        "ΦΕΡΕΙΩΝΗΜΕΝΕΧΟΜΕΝΗΤΩΙΤΗΣ",                   // 17 φερειῶν ἡ μὲν ἐχομένη τῶι τῆς [
        "ΤΟΣΤΟΔΕΔΙΑΥΤΟΥΦΕΡΟΜΕΝον",                    // 18 τος, τὸ δὲ δι᾿ αὐτοῦ φερόμεν[ον
        "ΤΗΣΑΦΡΟΔΙΤΗΦΩΣΦΟΡΟΥ···",                     // 19 τῆς Ἀφροδίτη<ς> Φωσφόρου ̣ ̣ ̣[
        "ΤΟΥφωΣΦΟΡΟΥΠΕΡΙΦΕΡΕΙΑΝ·",                    // 20 τοῦ [Φω]σφόρου περιφέρειαν ̣[
        "ΓΝΩΜΩ·ΚΕΙΤΑΙΧΡΥΣΟΥΝΣΦΑΙΡΙΟΝ··",              // 21 γνώμω[ ̣] κεῖται χρυσοῦν σφαιρίον ̣ ̣[
        "ΗΛΙουΑΚΤΙΝΥΠΕΡΔΕΤΟΝΗΛΙΟΝΕΣΤΙΝΚΥ",            // 22 Ἡλί̣[ου] ἀκτίν᾿, ὑπὲρ δὲ τὸν Ἥλιόν ἐστιν κυ[
        "···τοΥΑΡΕΩΣΠΥΡΟΕΝΤΟΣΤΟΔΕΔΙΑΠΟΡΕυομενον",     // 23 [ -3- το]ῦ Ἄρεως Πυρόεντος, τὸ δὲ διαπορε[υόμενον
        "διοσφαΕΘΟΝΤΟΣΤΟΔΕΔΙΑΠΟΡΕΥΟΜΕΝΟΝ",            // 24 [Διὸς Φα]έθοντος, τὸ δὲ διαπορευόμενον̣ [
        "νουφαΙΝΟΝΤΟΣΚΥΚΛΟΣΤΟΔΕΣΦΑΙΡΙΟΝΦΛ",           // 25 [νου Φα]ίνοντ̣ος κύκλος, τὸ δὲ σφαιρίον φλ̣[
        "·······ΑΡΑΔΕΤΟΥΚΟΣΜΟΥΚΕΙΤΑΙ···",             // 26 [ -7- ]α̣ρα δ̣ὲ τοῦ κόσμου κεῖται ̣ ̣ ̣[ (IAM2016's ε̣ revised to α̣, "to match the word Παρά" [F2021-SI p.6])
        "··········ΜΕΝ·ΣΤΟΙΧΕΙΑΠΑΡΑΚΕΙΜενα",          // 27 [ -10- ]μεν[ ̣] στοιχεῖα παρακείμ[ενα
        "·············ΑΥΤΑΤΑΙΣΑΣΠΙΔισκαισ",           // 28 [ -12- ] ̣αυτα ταῖς ἀσπιδ̣[ίσκαις
        "············ΠΡΟΕΙΡΗΜΕΝΑ",                    // 29 [ -12- ] π̣ρ̣οειρημένα̣[
        "················ΑΣΠ···",                     // 30 [ -16- ]α̣σ̣π̣[ ̣ ̣] ̣[
    ], lineSpacing: 3.5)  // [IAM2016 §5.4]; spacing [IAM2016 §5.2]

    /// Part II, read on Fragments A, E, 19 and 67 [IAM2016 §5.4]: where they differ, the
    /// edition's combined text. Letters read only on the 1918 photograph count as read. A blank
    /// (*v*) the apparatus measures as half a letter or one and a half takes a whole place more
    /// (lines 5, 16, 17, 19, 20, 21): chosen, as places are whole letters. In line 8 the edition's
    /// lost stretch `[ ]` gives no count: taken as one letter (chosen). The engraver left out the ι
    /// of ὅλη<ι> (line 3) and διαιρέθη<ι> (line 21); they take no place. Numerals: σ̅λ̅ε, 235,
    /// with its bar over σλ as printed (line 3); οϛL and ιθL (line 19), 76 and 19 with the year
    /// sign, drawn as L.
    public static let partTwo = Part(name: "II", lines: [
        "·····ΛΟΣ",                                   // 1  [ -4- ] ̣λοσ̣[
        "····ΑΠΟΤΩΝΔΙΑΙΡΕΣΕων",                       // 2  [ -4- ] ἀπὸ τῶν διαιρέ̣σε̣[ων
        "··εΝΟΛΗΤΗΙΕΛΙΚΙΤΜΗΜΑΤΑ_Σ\u{304}Λ\u{304}Ε",  // 3  [ ̣ ̣ ἐ]ν ὅλη<ι> τῆι ἕλικι τμήματα v σ̅λ̅ε [
        "ΤΑΙΔΕΚΑΙΑΙΕΞΑΙΡΕΣΙΜΟΙΗΜΕΡΑΙΚΑ",              // 4  ΤΑΙ δὲ καὶ αἱ ἐξαιρεσιμοὶ ἡμέραι κα̣[
        "εΧΟΝΣΤΗΜΑΤΙΑΔΥΟ_ΠΕΡΙΤΥΜΠΑΝΙον",              // 5  [ἔ]χον στημάτια δύο v περὶ τυμπάνι̣[ον
        "τΑΠΡΟΕΙΡΗΜΕΝΑΣΤΗΜΑΤΙΑΤΡΗΜΑ",                 // 6  [τ]ὰ̣ προειρημένα στημάτια τρημα̣[
        "διΑΤΩΝΤΡΗΜΑΤΩΝΔΙΕΛΚΕΣΘΑΙ··",                 // 7  [δι]ὰ τῶν τρήματων διέλκεσθαι ̣ ̣[
        "ΟΜΟΙΩΣΤΟΙΣΠΡΩ·····",                         // 8  ὁμοίως τοῖς πρω ̣[ ] ̣ ̣ ̣[
        "ΦΥΕΣΠΟΙΗΣ··ΤΥΜΠ",                            // 9  φυὲς ποιησ̣[ ̣ ̣ ] τ̣υ̣μπ[
        "ΚΑΙΣΥΜΦΥΕσ",                                 // 10 καὶ συμφυὲ[ς
        "·ΑΣΤΗΜΑΤΙΑ",                                 // 11 [ ̣]α̣ στημά̣τια̣ [
        "·······Σ··ΑΓΕΣ",                             // 12 [ -7- ]σ̣[ ̣ ̣]α̣γ̣ε̣σ̣[
        "··ΡΟΥ··ΘΟΔΟΥ·Η",                             // 13 [ -2- ]ρ̣ο̣υ̣ ̣ ̣θ̣ο̣δ̣ου[ ̣]η[
        "····ΤΗΝΕΝΑΝΤΙΑΝ_Ε",                          // 14 [ -4- ] τ̣ὴν ἐ̣ναντίαν v ε̣ [
        "···ΠΕΡΟΝΗΝΟΘΕΝΕΞΗΛΚΥΣθη",                    // 15 [ ̣ ̣ ̣] π̣ερόνην ὅθεν ἐξηλκύσ̣[θη
        "···ΤΗΣΠΡΩΤΗΣΧΩΡΑΣ_Μ",                        // 16 [ ̣ ̣ ̣] τ̣ῆς πρώτης χώρας v μ[
        "γνωΜΟΝΙΑΔΥΟ_ΩΝΤΑΑΚΡΑΦΕρεται",                // 17 [γνω]μόνια δύο v ὧν τὰ ἄκρα φέ̣[ρεται
        "··ΤΕΣΣΑΡΑΔΗΛΟΙΔΟΜΕΝΤΗν",                     // 18 [ ̣ ̣] τέσσαρα, δηλοῖ δ᾿ ὁ μὲν τὴ[ν
        "·ΣΤΗΝΤΗΣ__ΟϚL_ΙΘL_ΤΟΥ",                      // 19 ̣ς τ̣ὴ̣ν τῆς v οϛL v ιθL v του[
        "ΜΟΣΕΙΣΙΣΑ_ΣΚΓ_ΣΥΝΤΕΣ",                       // 20 μ̣ος εἰ̣ς̣ ἴσα v σκγ v συν τεσ[
        "ΤΕ·Α··ΟΣΔΙΑΙΡΕΘΗ_Η_ΟΛΗ",                     // 21 τ̣ε ̣α̣ ̣ ̣ος διαιρέθη <ι> v ἡ v ὅλη [
        "ΜΟΝ····ΟΙΕΓΛΕΙΠΤΙΚΟΙΧΡ",                     // 22 μ̣ο̣ν[ ̣ ̣ ̣ ̣ ]οι ἐγλειπτικοὶ χρ̣[
        "ΟΜΟιωΣΤΟΙΣΕΠΙΤΗΣΕ",                          // 23 ὁμο[ίω]ς̣ τοῖς ἐπὶ τῆς ε[
        "ΑΚΡΟΝΦΕΡΕΤΑΙΚ···",                           // 24 ἄκρον̣ φέρεται κ[ ̣] ̣ ̣[
        "···ΜΕΝΤ·ΥΠ",                                 // 25 ̣ ̣ ̣μ̣εντ ̣υ̣π̣[
    ], lineSpacing: 3.7)  // [IAM2016 §5.4]; spacing [IAM2016 §5.2], measured on Fragment 19

    public static let parts = [partOne, partTwo]

    /// The letters' size as measured on Fragment B: about 2.0 mm tall, a letter every 2.2 mm
    /// along a line on average (1.9 to 2.6 from line to line); Part II's are "consistent" with
    /// them [IAM2016 §5.2].
    public static let letterHeight = 2.0  // [IAM2016 §5.2]
    public static let letterPitch = 2.2   // [IAM2016 §5.2]
    /// The least gap between neighboring letters: a wide letter is narrowed to keep it.
    static let letterGap = 0.2  // chosen: as the Back Plate Inscription's (step 25b)
    /// The text's left margin, "at most about 2 mm" from the cover's left edge on Fragment B
    /// [IAM2016 §5.2]. Read from the front, the left edge is the one at the plate's least x, the
    /// side of Fragments A and B. Part II's margin is taken as Part I's: when found, its plate had
    /// shifted about a centimeter and turned slightly against Part I's [IAM2016 §5.1], which is
    /// taken as damage, not drawn.
    public static let margin = 2.0  // [IAM2016 §5.2]

    /// The surviving letters of Part II read on Fragment A, lines 8 to 25, lie over the Exeligmos
    /// dial [F2008-SI Fig. 24; J2017 Fig. M2; IAM2016 §5.4]: their middle is placed level with
    /// its center (chosen: no source gives the lines' height on the plate). Part I runs straight
    /// on above Part II, its last line one Part I spacing above Part II's first: the edition's
    /// placing of the fragments leaves no line lost between them [IAM2016 §5.4].
    public static let fragmentALines = 8...25  // [IAM2016 §5.4]

    /// One line placed: its part, its number in its part, the middle of its letters' height, and
    /// where its first letter's place starts (the smaller x: read from the front, the text runs
    /// right, towards larger x).
    public struct PlacedLine: Sendable, Equatable {
        public let part: String
        public let number: Int
        public let y: Double
        public let start: Double
    }

    /// Every line placed, Part I's then Part II's.
    public static var placedLines: [PlacedLine] {
        let middle = Double(fragmentALines.lowerBound + fragmentALines.upperBound) / 2
        let firstOfTwo = BackLayout.axis("i").position.y + (middle - 1) * partTwo.lineSpacing
        let start = Case.backCover.minX + margin
        let one = partOne.lines.indices.map { k in
            PlacedLine(part: partOne.name, number: k + 1,
                       y: firstOfTwo + Double(partOne.lines.count - k) * partOne.lineSpacing, start: start)
        }
        let two = partTwo.lines.indices.map { k in
            PlacedLine(part: partTwo.name, number: k + 1, y: firstOfTwo - Double(k) * partTwo.lineSpacing, start: start)
        }
        return one + two
    }

    /// The places along a placed line.
    public static func letters(of line: PlacedLine) -> [InscriptionLetter] {
        let part = line.part == partOne.name ? partOne : partTwo
        return InscriptionLetter.places(in: part.lines[line.number - 1])
    }

    /// Each letter as a line of one letter, read from the front with its top up, so
    /// each stands in its own place along its line, as measured, whatever the font's own spacing.
    /// Its thetas are this engraver's narrow oval form (`Lettering.ovalTheta`).
    /// `drawing` picks the letters: the surviving ones, or the restored ones for the evidence
    /// view (`InscriptionLetter.isRestored`, step 27e).
    public static func lettering(drawing isDrawn: (InscriptionLetter) -> Bool = \.survives) -> [Lettering] {
        placedLines.flatMap { line in letters(of: line).filter(isDrawn).map { lettering(of: $0, on: line) } }
    }

    static func lettering(of letter: InscriptionLetter, on line: PlacedLine) -> Lettering {
        Lettering(text: letter.engraved == "Θ" ? String(Lettering.ovalTheta) : String(letter.engraved), barred: letter.barred,
                  center: PlanePoint(x: line.start + (Double(letter.place) + 0.5) * letterPitch, y: line.y),
                  upDegrees: 0, height: letterHeight, maxWidth: letterPitch - letterGap, readFromBack: false)
    }

    // MARK: In English (step 27j)

    /// The inscription in English (step 27j): each line IAM2016 translates, its translation as one
    /// line (`IAM2016Translations.backCoverPartOne`, `backCoverPartTwo`), from its Greek line's
    /// first read or restored letter to the end of its last place, fitted by
    /// `EnglishLettering.fitted`, so the English stands over the Greek it translates. A line the edition
    /// doesn't translate keeps its Greek letters, read and restored (owner, 2026-12-10). The
    /// restored English is what the translation brackets, only [Zeus] and [Kronos]: no English
    /// line's Greek is restored whole.
    public static func englishLettering(inkExtent: (String, Double) -> ClosedRange<Double>) -> [Lettering] {
        placedLines.flatMap { line -> [Lettering] in
            let places = letters(of: line)
            let table = line.part == partOne.name ? IAM2016Translations.backCoverPartOne : IAM2016Translations.backCoverPartTwo
            guard let typed = table[line.number], let first = places.firstIndex(where: \.isNamed) else {
                return places.filter(\.isNamed).map { lettering(of: $0, on: line).losingAll($0.isRestored) }
            }
            let inkStart = line.start + Double(first) * letterPitch + letterGap / 2
            let inkEnd = line.start + Double(places.count) * letterPitch - letterGap / 2
            return [EnglishLettering.fitted(typed, inkStart: inkStart, room: inkEnd - inkStart, y: line.y,
                                            height: letterHeight, readFromBack: false, inkExtent: inkExtent)]
        }
    }
}
