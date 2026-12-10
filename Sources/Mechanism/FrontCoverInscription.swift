import Foundation

/// The Front Cover Inscription: the planets' synodic cycles, their stations, risings and the days
/// between them, in the same order as the Back Cover Inscription's [IAM2016 §6.1; F2021-SI
/// §2.4.1], engraved on the outside face of the Front Cover, upright, so it reads with the cover
/// on [IAM2016 §6.1]. What survives is 43 consecutive lines on Fragments G, 26 and 29 and the
/// accretion's offsets, each line broken off at both ends [IAM2016 §6.4]. Only the surviving
/// letters are drawn, in Greek capitals without accents, each in its place along its line, as the
/// Back Cover Inscription's (`BackCoverInscription`). Built in step 26b.
public enum FrontCoverInscription {
    /// The 43 lines as IAM2016 edits them, typed as `InscriptionLetter` reads them, line 1 first.
    /// A line starts with the letters the editors restore before its first surviving one ("παρ]"
    /// in line 9), if any. Numerals are barred as printed: υ̅ξ̅β̅ 462 (lines 5, 6), φ̅π̅δ̅ 584 (6),
    /// σ̅κ̅δ̅ 224 (8), ξ̅η̅ 68 (11), μ̅θ̅ 49 (13), τ̅μ̅θ̅ 349 (20, 21), π̅β̅ 82 (22), η̅ 8 (23, 31,
    /// 40), ρ̅λ̅θ̅ 139 (28, 29), ρ̅δ̅ 104 (32), υ̅μ̅β̅ 442 (33); L is the year sign (line 5). The
    /// edition's elision mark (δ᾿) takes no place.
    public static let lines: [String] = [
        "υπολειΠΟΜΕΝΟΣ",                                            // 1  ὑπολει]π̣όμενος [
        "μεγισΤΟΥΑΠΟΣΤΗΜατοσ",                                      // 2  μεγίσ]τ̣ο̣υ̣ ἀποστήμ[ατος
        "·ΟΝΕΞΑΡΧΗΣΠ",                                              // 3  ] ̣ο̣ν ἐξ ἀρχῆς Π̣[
        "Σ····ΕΙΣΔΕτΑΕΠΟΜΕΝΑ_ΟΔΕΦΩσφοροσ",                          // 4  ]Σ̣[ ̣ ̣] ̣ ̣ε̣ἰ̣ς̣ δὲ [τ]ὰ̣ ἑπόμενα. v ὁ δὲ Φώ̣[σφορος
        "ΖΩΙΔιΟΥΕΝΔΕΙΣΟΙΣ_Υ\u{304}Ξ\u{304}Β\u{304}L_ΑΠΟΚΑΤΑΣΤΑΣεισ",  // 5  ] ζ̣ω̣ι̣δ̣[ί]ου, ἐν δὲ ἴσοις v υ̅ξ̅β̣̅L v ἀποκατασ̣τάσ[εις
        "ΥΣΥ\u{304}Ξ\u{304}Β\u{304}ΕΚΑΣΤΗΝΔΑΠΟΚΑΤΑΣΤΑΣΙΝΕΝΗΜΕΡΑΙΣΦ\u{304}π\u{304}δ\u{304}",  // 6  ]ΥΣ υ̅ξ̅β̅, ἑ̣κάστην δ᾿ ἀποκατάστασιν ἐν ἡμέρ̣αις φ̅[π̅δ̅
        "·ΝΑΣΚΑΙΑΠΟΜΕΝτΗΣΠΡΟΣΤΟΝΗΛΙΟΝΣΥΝΟΔΟΥΥΠΟΛΕιπεται",          // 7  ] ̣ΝΑΣ. κ̣α̣ὶ̣ ἀ̣πὸ̣ μὲν [τ]ῆ̣ς πρὸς τὸν Ἥλιον συνό̣δου̣ ὑ̣πολε[ίπεται
        "ΝΑΠΟΣΤΗΜΑΕΝΗΜΕΡΑΙΣΣ\u{304}Κ\u{304}Δ\u{304}ΠΡΟΣΑΓΕΙΔΕΠΡΟΣΤΟΝΗΛιον",  // 8  ]Ν̣ ἀπόστημα ἐν ἡμέραις σ̅κ̅δ̣̅. προσάγει δὲ πρὸς τὸν Ἥλ[ιον
        "παρΑΓΙΝΕΤΑΙΕΠΙΤΟΝεΣΠΕΡΙΝΟΝΣΤΗΡΙΓΜΟΝΑΠΕΧΩΝΑΠΟΤΟυηλιου",    // 9  παρ]α̣γίνεται ἐπὶ τὸν [ἑ]σπεριν̣ὸν στηριγμὸν, ἀπέ̣χω̣ν ἀπὸ τ̣ο[ῦ Ἡλίου
        "πρΟΣΑΓΕΙΠΡΟΣΤΟΝΗΛΙΟΝΕΚΠΡΟΗΓΗΣΕΩΝΚΑΙΣΥΝΟΔΟΝΑ·Ω·",          // 10 πρ]οσάγει πρὸς τὸν Ἥ̣λιον ἐκ̣ προηγήσεων καὶ σύνοδον Α ̣Ω ̣[
        "ΕΠΙΤΟΜΕΓΙΣΤΟΝΑΠΟΣΤΗΜΑΕΝΑΛΛΑΙΣΗΜΕΡΑΙΣ_Ξ\u{304}Η\u{304}_··",  // 11 ] ἐπὶ τὸ μέγιστο̣ν ἀπόστη̣μ̣α ἐν ἄλλαις ἡμέραις v ξ̅η̅ v ̣ ̣[
        "στηριγΜΟΝ·ΣΠΡΟΗΓΟΥΜΕΝΟΣΑΠΟΣΤΑΣΔΑΠοτΟΥΗΛΙΟΥ·Μ",            // 12 στηριγ]μὸν ̣Σ̣ προηγο̣ύμενος, ἀ̣ποστὰς δ᾿ ἀπ[ὸ τ]ο̣ῦ̣ Ἡλίου ̣Μ̣[
        "ΗΜΕΡΑΙΣΜ\u{304}Θ\u{304}ΥΠΟΛΕΙΠΟΜΕΝΟΣΕΠΙΤΟΜΕΓΙΣΤονεΩΙΟΝΑΠΟΣΤΗμα",  // 13 ] ἡ̣μ̣έ̣ρ̣α̣ις μ̣̅θ̣̅ ὑπολ̣ειπό̣μ̣ενος ἐπὶ τὸ μέγισ̣τ̣[ον ἑ]ῶιον ἀπόστη[μα
        "αποΣΤΗΜΑΤΟΣΠΡΟΣΑγΕιΠΡΟΣΤΟνηλιονυπΟΛΕΙΠΟΜΕΝοσ",            // 14 ἀπο]στήματος̣ προσά[γ]ε̣[ι] πρὸς τ̣ὸ̣[ν Ἥλιον ὑπ]ολειπόμεν[ος
        "ΧΗΣΤ·Σ·Ο··ΑΕΠΙΤΕ·········Α·ΣΠ········ΠΟΣΤ··ΣΙΝ·",           // 15 ]Χ̣ΗΣΤ ̣Σ ̣Ο ̣ ̣Α̣ΕΠΙΤΕ ̣[ -7- ] ̣Α̣ ̣Σ̣Π[ ̣ ̣ ̣ ̣ ̣ ̣ ̣ ̣]Π̣Ο̣ΣΤ̣ ̣ ̣ΣΙΝ ̣[
        "ΣΤΑΤΑΙΣ·ΒΙΩΝΤΑ·····························ΤΑΣ·",           // 16 ]Σ̣Τ̣Α̣ΤΑΙΣ̣ ̣Β̣ΙΩΝΤ̣Α̣ (17 traces)[ -12- ]ΤΑΣ ̣[
        "εΚΑΣΤΗΝΔΑΠΟΚΑΤΑΣΤΑΣΙΝΕΝΗΜΕΡΑΙΣΜΙΚρωιελασσοσι",             // 17 ἑ]κ̣ά̣στην̣ δ̣᾿ ἀποκατάστασιν ἐν ἡμέραις μικ[ρῶι ἐλάσσοσι
        "·Σ··ΑΡΧΕΤΑΙΔΕΤΗΝΥΠΟΛΕΙΨΙΝ··Ν·Μ··ΣΑΠΕΧΩναποτου",            // 18 ] ̣Σ ̣ ̣ ἄρχεται δ̣έ τὴν ὑ̣πόλειψιν ̣ ̣Ν ̣Μ̣ ̣ ̣Σ ἀπέχω̣[ν ἀπὸ τοῦ
        "ΕΣΠερινουΣΤΗΡΙΓΜΟΥΚΑΙΥΠΟΛΕΙΠΕΤΑΙΜΕΧΡΙΤΗΣΕΩΙΑΣΣΤΑσεωσ",     // 19 ] ἑσπ[ερινοῦ] στηριγμοῦ, καὶ ὑπολείπεται μέχρι τῆς ἑῶιας στά[σεως
        "······ΑΙΣΤ\u{304}Μ\u{304}Θ\u{304}_ΗΜΕΡΑΙΣΣΥΝΟΔΟΝΠΟΙΕΙΤΑΙΤΩΙΗΛΙΩΙΜΑΣΗ",  // 20 ] ̣ ̣[ ̣ ̣] ̣ ̣αι̣ς τ̅μ̅θ̅ v ἡμέραις σύ̣νοδο̣ν ποι̣ε̣ῖται τῶι Ἡλ̣ί̣ω̣ι̣ ΜΑΣΗ̣[
        "ΑΙΣΤ\u{304}Μ\u{304}Θ\u{304}ΕΠΙΤΟΝΕΩΙΟΝΣΤΗΡΙΓΜΟΝΑΠΕΧΩΝΑΠΟΤΟΥΗΛΙΟΥΩΣ·····",  // 21 ]αις τ̅μ̅θ̣̅ ἐπὶ τ̣ὸν ἑ̣ῶ̣ι̣ο̣ν στ̣ηριγμὸν̣ ἀ̣πέχων ἀ̣πὸ τοῦ Ἡλίου ὡς ̣ ̣ ̣ ̣ ̣[
        "Π\u{304}Β\u{304}_ΚΑΙΕΠΙΤΗΝΕΣΠΕΡΙΝΗΝΠΑΡΑΓΙΝΕΤΑΙΣΤΑΣΙΝΑΠΕΧΩΝΑΠΟτου",  // 22 ]π̅β̣̅ v καὶ̣ ἐπὶ τὴ̣ν̣ ἑ̣σπερι̣νὴν παραγί̣νεται στάσιν ἀπέχω̣ν ἀπὸ [τοῦ
        "ΔΕΗΜΕΡΑΣΗ\u{304}ΠΑΛΙΝ···Ε·ΥΠΟΛΕΙΠΕΣΘΑΙΕΝΔΕΤΩ···Α",          // 23 ] δ̣ὲ ἡ̣μ̣έ̣ρ̣α̣ς η̣̅ πάλιν ̣ ̣ ̣Ε̣ ̣ ὑ̣πολεί̣π̣εσθ̣αι̣. ἐν δὲ ΤΩ ̣ ̣ ̣Α̣[
        "ΝΕ····ΣΤΑΣΙΝΟΔΕΦΑΕΘΩΝΕΝ_·····ΑΠΟΚΑΤΑΣΤΑΣεισ",               // 24 ]ΝΕ ̣ ̣ ̣ ̣ στάσι̣ν. ὁ δὲ Φ̣α̣έθω̣ν ἐν v ̣ ̣ ̣ ̣ ̣ ἀποκαταστ̣ά̣σ̣[εις
        "ΕΚΑΣΤΗΝΔΑΠΟΚΑΤΑΣΤΑΣΙΝΕΝΗΜΕΡΑΙΣΜΙΚΡΩΙΕΛΑΣΣοσι",             // 25 ] ἑκάστη̣ν̣ δ᾿ ἀπο̣κατάστασιν ἐν̣ ἡμέραις μικρῶι̣ ἐλάσσ[οσι
        "···ΚΑΙΔΩΔΕΚΑΤΗΜΟΡΙΟΝΩ·ΑΡΧΕΤΑΙΔΕΤΗΝΥΠΟΛΕΙΨΙΝ",              // 26 ] ̣ ̣ ̣ καὶ δω̣δεκατη̣μόριον Ω̣[ ̣] ἄ̣ρχεται δὲ τὴν ὑπόλε̣ι̣ψ̣ιν̣ [
        "·ΔΙΟΝ··Ζ_ΑΠΟΤΟΥΕΣΠΕΡΙΝΟΥΣΤΗΡΙΓΜΟΥΚΑΙΥΠΟΛΕΙΠεται",          // 27 ] ̣Δ̣ΙΟΝ[ ̣] ̣Ζ v ἀπὸ τοῦ ἑσπερινοῦ̣ στηριγμοῦ καὶ ὑπολείπ̣[εται
        "·······ΕΤΩΝΕΩΣΕΝΧΡΟΝΩΙΤΑΙΣ_Ρ\u{304}Λ\u{304}Θ\u{304}ΗΜΕΡΑΙΣΣΥΝΟΔον",  // 28 ] ̣ ̣ ̣ ̣ ̣ ̣ ̣ΕΤΩΝ̣ ἕ̣ω̣ς ἐν χρό̣ν̣ωι̣ τ̣αῖς v ρ̅λ̅θ̅ ἡμέραις σύνοδ̣[ον
        "ΤΑΙΣΑΛΛΑΙΣΡ\u{304}Λ\u{304}Θ\u{304}_ΕΠΙΤΟΝΕΩΙΟΝΣΤΗΡΙΓΜΟΝΑΠΕΧωναποτουηλιου",  // 29 ] τα̣ῖς ἄλλαις ρ̅λ̅θ̣̅ v ἐπὶ τὸν ἑ̣ῶιον στηριγμόν̣, ἀπέχ̣[ων ἀπὸ τοῦ Ἡλίου
        "·ΜΕΙΝΑΣΗΜΕΡΑΣ_Η\u{304}_ΠΡΟΗΓΕΙΤΑΙΗΜΕΡΑΣ",                  // 30 ] ̣ μείνας ἡμέρας v η̅ v προηγεῖται ἡμέρας [
        "·····ΚΑΙΠΑΛΙΜΕΙΝΑΣΤΑΣΗ\u{304}ΗΜΕΡΑΣΠΑΛΙΝΑΡ",                 // 31 ] ̣ ̣ ̣ ̣ ̣ καὶ πάλι μείνας τὰς η̅ ἡμέρας, πάλι̣ν̣ Α̣Ρ[
        "·ΤΩΝ_Ρ\u{304}Δ\u{304}_ΗΜΕΡΑΝΓΙΝΕΤΑΙΚΑΤΑΔΙΑΜΕΤΡΟΝ",          // 32 ] ̣ τῶν v ρ̅δ̅ v ἡμέραν, γίνεται κατὰ διάμετρο̣ν [
        "αποκαΤΑΣΤΑΣΕΙΣΕΝΜ······Υ\u{304}Μ\u{304}Β\u{304}_ΔΙΑΠΟΡΕΥΘΕΙΣΤΟΝ",  // 33 ἀποκα]ταστάσεις ἐν μ̣[ ̣ ̣ ̣] ̣ ̣[ ̣] υ̣̅μ̅β̅ v διαπο̣ρευθεὶ̣ς τ̣ὸ̣ν̣ [
        "αποκΑΤΑΣΤΑΣΙΝΕΝ·························",                  // 34 ἀποκ]ατάστασιν ἐν [ -9- ] ̣ ̣ ̣ ̣[ -5- ] ̣ ̣ ̣[ ̣] ̣ ̣ ̣
        "τηΝΥΠΟΛΕΙΨιΝΠ·················ΤΟΝ·",                       // 35 τὴ]ν ὑπόλει̣ψ̣[ι]ν Π[ -17- ]ΤΟΝ ̣[
        "υπολεΙΠΕΤΑΙΜΕΧΡι·····················",                     // 36 ὑπολε]ίπεται μέχρ[ι -19- ] ̣ ̣[
        "ΣυΝοΔΟΝΠΟΙΕΙΤαι",                                          // 37 ] σ̣[ύ]ν̣[ο]δον πο̣ιεῖτ[αι
        "στΗΡΙΓΜΟΝΑΠεχΩν",                                          // 38 στ]η̣ριγ̣μ̣ὸν ἀπ̣[έχ]ω[ν
        "ΗΜΕΡΑΣ",                                                   // 39 ] ἡμέρας [
        "μεΙΝΑΣ_Η\u{304}",                                          // 40 με]ίνας v η̅ [
        "ΚΑΤΑΔΙΑΜετρον",                                            // 41 ] κ̣ατὰ διάμ̣[ετρον
        "·ΠΟΣΤ",                                                    // 42 ] ̣ποστ[
        "····",                                                     // 43 ] ̣ ̣ ̣ ̣[
    ]  // [IAM2016 §6.4]

    /// Lines lost before the edition's line 1: Mercury's section needs six more at the beginning,
    /// and with Saturn running to line 43 the plate holds 49, about 127 mm at the measured
    /// spacing [F2021-SI §2.4.2, p.12]. That is the 2021 model's count, adopted with its cover.
    public static let linesLostBefore = 6  // [F2021-SI §2.4.2, p.12]
    public static let linesOnThePlate = 49  // [F2021-SI §2.4.2, p.12]

    /// The measured sizes on Fragment G: letters about 2.0 mm tall, a letter every 2.2 mm along a
    /// line on average (up to about 10% more or less from line to line), and baselines about
    /// 2.6 mm apart between lines 2 and 36 [IAM2016 §6.2].
    public static let letterHeight = 2.0  // [IAM2016 §6.2]
    public static let letterPitch = 2.2   // [IAM2016 §6.2]
    public static let lineSpacing = 2.6   // [IAM2016 §6.2]
    /// The least gap between neighboring letters: a wide letter is narrowed to keep it.
    static let letterGap = 0.2  // chosen: as the other plate inscriptions (step 25b)
    /// A numeral's bar runs just over its capitals, its middle 0.585 of their height above their
    /// middle (the stroke 0.12 of it, `LetteringShape.barWidth`): drawn in Aegean, 0.05 mm clear of
    /// its own capitals and at most half as far from them as from the line above's lowest point
    /// (`FrontCoverInscriptionTests/barsSitOverTheirOwnLetters`). The lines are only
    /// 0.6 mm apart, too close for the bar at its usual height (0.82), and halfway between them it
    /// reads as underlining the line above. A bar over the taller Φ rises to clear it
    /// (`LetteringShape.barClearance`).
    static let barHeight = 0.585  // chosen (step 26b; lowered from 0.6 for Aegean's letters, step 27c)
    /// The text's margin from the cover's left and right edges. Line 33's word ἀποκα]ταστάσεις,
    /// its first five letters restored, is taken to begin the line at the margin, as no line
    /// survives with its true beginning. 2 mm is the Back Cover's margin [IAM2016 §5.2], taken for
    /// the Front Cover too.
    public static let margin = 2.0  // chosen: the Back Cover's [IAM2016 §5.2] (step 26b)
    public static let marginLine = 33  // chosen (step 26b)

    /// Where each line's first surviving letter stands across the plate, in millimeters right of
    /// line 33's (its τ), lines 1 to 43. Measured on the CT composite of the three plate
    /// fragments [IAM2016 Fig. 6.1] as the plate's broken left edge at each line, with the lines'
    /// heights from the figure's line numbers and its scale from their spacing (12.12 pixels a
    /// line, at 2.6 mm), the figure turned 1.7° to set the lines level (step 26b). The text runs
    /// to the broken edge: across the upper lines, each line's letters fill the plate's measured
    /// width to within about three letters. Lines 37–43 survive on Fragment 29 alone.
    public static let firstLetterOffsets: [Double] = [
        85.6, 80.2, 79.4, 44.8, 26.0, 21.0, 18.7, 14.6, 14.2, 12.9,    // 1–10
        12.4, 11.6, 12.2, 12.4, 11.4, 11.2, 11.6, -3.4, -3.0, -3.2,    // 11–20
        -3.6, -0.6, 1.5, 6.0, 6.4, 8.2, 5.6, 5.4, 5.4, 7.5,            // 21–30
        6.4, 3.0, 0.0, 0.2, 1.3, 3.6, 1.3, 0.0, -0.4, 4.7,             // 31–40
        4.7, 5.4, 7.7,                                                 // 41–43
    ]  // measured: [IAM2016 Fig. 6.1] (step 26b)

    // MARK: Placing

    /// One line placed: its number in the edition, the middle of its letters' height, where its
    /// place 0 starts (the smaller x: read from the front, the text runs right, towards larger x),
    /// and its places' width.
    public struct PlacedLine: Sendable, Equatable {
        public let number: Int
        public let y: Double
        public let start: Double
        public let pitch: Double
    }

    /// The places along a line, and the first that survives.
    public static func letters(_ number: Int) -> [InscriptionLetter] { InscriptionLetter.places(in: lines[number - 1]) }
    static func firstSurviving(_ number: Int) -> Int { letters(number).firstIndex { !$0.character.isLowercase }! }

    /// Every line placed. The 49 lines' bands, each a spacing tall, are centered on the cover,
    /// the edition's line `n` the plate's line `n + 6`. Line 33's start (its restored ἀποκα)
    /// stands at the margin, and each line's first surviving letter or trace that line's measured
    /// offset from line 33's. A line whose last place, read, a trace or restored, would pass the
    /// right margin at the average pitch has its places narrowed to fit, as the spacing varies
    /// "by as much as roughly 10%" [IAM2016 §6.2]: lines 15 and 16 by under 2% for their traces;
    /// lines 7, 9, 13 and 29 by 3 to 8% for their restored endings (step 27e; owner,
    /// 2026-12-10: kept, the narrowing doesn't show). Only each line's first letter is
    /// measured, so no measured letter moves.
    public static var placedLines: [PlacedLine] {
        let half = Case.frontCoverSide / 2
        let firstOfLineThirtyThree = -half + margin + Double(firstSurviving(marginLine)) * letterPitch
        let right = half - margin
        return lines.indices.map { k in
            let number = k + 1
            let plateLine = Double(number + linesLostBefore)
            let y = (Double(linesOnThePlate + 1) / 2 - plateLine) * lineSpacing
            let first = firstOfLineThirtyThree + firstLetterOffsets[k] - firstLetterOffsets[marginLine - 1]
            let places = Double(letters(number).count - firstSurviving(number))
            let pitch = min(letterPitch, (right - first) / places)
            return PlacedLine(number: number, y: y, start: first - Double(firstSurviving(number)) * pitch, pitch: pitch)
        }
    }

    /// Each letter as a line of one letter, read from the front with its top up, each
    /// in its own place along its line, as measured, whatever the font's own spacing.
    /// `drawing` picks the letters: the surviving ones, or the restored ones for the evidence
    /// view (`InscriptionLetter.isRestored`, step 27e).
    public static func lettering(drawing isDrawn: (InscriptionLetter) -> Bool = \.survives) -> [Lettering] {
        placedLines.flatMap { line in letters(line.number).filter(isDrawn).map { lettering(of: $0, on: line) } }
    }

    static func lettering(of letter: InscriptionLetter, on line: PlacedLine) -> Lettering {
        Lettering(text: String(letter.engraved), barred: letter.barred,
                  center: PlanePoint(x: line.start + (Double(letter.place) + 0.5) * line.pitch, y: line.y),
                  upDegrees: 0, height: letterHeight, maxWidth: line.pitch - letterGap, readFromBack: false,
                  barHeight: barHeight)
    }

    // MARK: In English (step 27j)

    /// The English's capitals' height. Lower than the Greek's 2.0 mm: the lines are 0.6 mm apart,
    /// and English has punctuation that reaches past its capitals, a comma's tail 0.32 of their
    /// height below them and a parenthesis 0.17 above and below (measured on the font). At
    /// 1.7 mm a comma above a parenthesis keeps about 0.07 mm clear
    /// (`FrontCoverInscriptionTests/lettersDontTouch`).
    public static let englishLetterHeight = 1.7  // chosen (step 27j)

    /// The inscription in English (step 27j): each line IAM2016 translates, its translation as one
    /// line (`IAM2016Translations.frontCover`), from its Greek line's first read or restored letter
    /// to the end of its last place, fitted by `EnglishLettering.fitted` at `englishLetterHeight`,
    /// so the English stands over the Greek it translates. The words the translation brackets are restored. A line the
    /// edition doesn't translate keeps its Greek letters, read and restored (owner, 2026-12-10).
    public static func englishLettering(inkExtent: (String, Double) -> ClosedRange<Double>) -> [Lettering] {
        placedLines.flatMap { line -> [Lettering] in
            let places = letters(line.number)
            guard let typed = IAM2016Translations.frontCover[line.number], let first = places.firstIndex(where: \.isNamed) else {
                return places.filter(\.isNamed).map { lettering(of: $0, on: line).losingAll($0.isRestored) }
            }
            let inkStart = line.start + Double(first) * line.pitch + letterGap / 2
            let inkEnd = line.start + Double(places.count) * line.pitch - letterGap / 2
            return [EnglishLettering.fitted(typed, inkStart: inkStart, room: inkEnd - inkStart, y: line.y,
                                            height: englishLetterHeight, readFromBack: false, inkExtent: inkExtent)]
        }
    }
}
