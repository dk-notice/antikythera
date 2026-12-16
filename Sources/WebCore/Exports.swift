import Mechanism
import Scene

// The functions JavaScript calls (step 73): Mechanism, Geometry and Scene's results as plain
// numbers and text (`Handoff`). `@_expose(wasm)` names each in the WebAssembly file's exports;
// on the Mac it does nothing, so this module builds there with the rest. Each returns 0 when it
// answered and 1 when it refused, the answer then being the reason as text.
//
// The scene's code is main-actor code, as the Mac's window calls it. A WebAssembly page has one
// thread, and every call arrives on it, so `MainActor.assumeIsolated` holds.

/// A block of `size` bytes for JavaScript to write an input into; freed with `wc_free`.
@_expose(wasm, "wc_alloc")
@_cdecl("wc_alloc")
public func wcAlloc(_ size: Int32) -> UnsafeMutableRawPointer {
    UnsafeMutableRawPointer.allocate(byteCount: Int(max(size, 1)), alignment: 8)
}

@_expose(wasm, "wc_free")
@_cdecl("wc_free")
public func wcFree(_ pointer: UnsafeMutableRawPointer?) {
    pointer?.deallocate()
}

/// Where the last answer starts in memory.
@_expose(wasm, "wc_answer")
@_cdecl("wc_answer")
public func wcAnswer() -> UnsafeRawPointer? {
    UnsafeRawPointer(Handoff.answer.baseAddress)
}

/// The last answer's length in bytes.
@_expose(wasm, "wc_answer_length")
@_cdecl("wc_answer_length")
public func wcAnswerLength() -> Int32 {
    Int32(Handoff.answer.count)
}

/// The readout for a date (the App's form, `-204-05-12`, `2000-01-01T12:00`) and the options'
/// codes (`OptionCodes`): the text `--readout --date` prints with the same options.
@_expose(wasm, "wc_readout")
@_cdecl("wc_readout")
public func wcReadout(_ date: UnsafeRawPointer?, _ dateLength: Int32, _ codes: UnsafeRawPointer?, _ codeCount: Int32) -> Int32 {
    answering {
        let (moment, options) = try momentAndOptions(date, dateLength, codes, codeCount)
        Handoff.answer(Readout.text(at: moment, options: options))
    }
}

/// Builds the scene, every mesh in its `MeshList`: about two seconds on the Mac, so a page does
/// it once, before anything else that needs the scene.
@_expose(wasm, "wc_build_scene")
@_cdecl("wc_build_scene")
public func wcBuildScene() -> Int32 {
    answering {
        try MainActor.assumeIsolated {
            if Built.scene == nil { Built.scene = try MechanismScene() }
        }
        Handoff.answer("")
    }
}

/// How many meshes the scene holds so far: lettering is added the first time it is drawn, so
/// the count grows after `wc_parts`.
@_expose(wasm, "wc_mesh_count")
@_cdecl("wc_mesh_count")
public func wcMeshCount() -> Int32 {
    MainActor.assumeIsolated { Int32(Built.scene?.meshes.count ?? 0) }
}

/// One mesh, as words (`MeshWords`).
@_expose(wasm, "wc_mesh")
@_cdecl("wc_mesh")
public func wcMesh(_ index: Int32) -> Int32 {
    answering {
        try MainActor.assumeIsolated {
            let scene = try Built.needed()
            guard index >= 0, Int(index) < scene.meshes.count else {
                throw Refusal("no mesh \(index): there are \(scene.meshes.count)")
            }
            Handoff.answer(MeshWords.words(of: scene.meshes[MeshHandle(index: Int(index))]))
        }
    }
}

/// Every part drawn at a date with the options' codes, the plates shown (`OptionCodes.plates`),
/// the lettering (0 Greek, 1 English) and the bronze's age (`OptionCodes.age`), in the standard
/// look (`EvidenceView.standard`: all bronze, the restored letters drawn), as words followed by
/// their names (`PartWords`).
@_expose(wasm, "wc_parts")
@_cdecl("wc_parts")
public func wcParts(_ date: UnsafeRawPointer?, _ dateLength: Int32, _ codes: UnsafeRawPointer?, _ codeCount: Int32,
                    _ plates: Int32, _ lettering: Int32, _ age: Int32) -> Int32 {
    answering {
        let (moment, options) = try momentAndOptions(date, dateLength, codes, codeCount)
        try answerParts(at: moment, options: options, plates, lettering, age)
    }
}

/// The same at the moment shown (`wc_show` and the moves after it) with the settings held
/// (`wc_setting`), `explode` apart (0 assembled to 1 fully apart, `ExplodedView`; step 76e), in
/// the Views drawer's look, train and part stamps (`ShownView`'s codes; step 78), with a guide
/// card's spotlight (step 80b).
@_expose(wasm, "wc_shown_parts")
@_cdecl("wc_shown_parts")
public func wcShownParts(_ plates: Int32, _ lettering: Int32, _ age: Int32, _ explode: Double,
                         _ colors: Int32, _ hypothetical: Int32, _ train: Int32, _ stamps: Int32,
                         _ guide: Int32) -> Int32 {
    answering {
        guard ExplodedView.amounts.contains(explode) else { throw Refusal("explode needs 0 to 1, not \(explode)") }
        let options = Shown.settings.options
        let view = try ShownView(colors: colors, hypothetical: hypothetical, train: train, stamps: stamps, guide: guide,
                                 options: options)
        try answerParts(at: Shown.moment.moment, options: options, plates, lettering, age,
                        exploded: ExplodedView(amount: explode), view: view)
    }
}

/// The cutaway for a kind (0 half, 1 quarter), an angle in degrees and an amount open from 0 to
/// 1, as the renderer needs it (`CutWords`; step 78c).
@_expose(wasm, "wc_cut")
@_cdecl("wc_cut")
public func wcCut(_ kind: Int32, _ angle: Double, _ open: Double) -> Int32 {
    answering { Handoff.answer(CutWords.words(of: try CutWords.cutaway(kind: kind, angle: angle, open: open))) }
}

/// The Views drawer's words with the settings held (`ShownView.words`): the plates, the looks
/// and their keys, and the trains the settings fit.
@_expose(wasm, "wc_view_words")
@_cdecl("wc_view_words")
public func wcViewWords() -> Int32 {
    answering { Handoff.answer(ShownView.words(options: Shown.settings.options)) }
}

/// What the dials show at the moment shown with the settings held, for the readings card
/// (`Readings`, step 76e): one `name<tab>value` line a field, in the order `Readings` lists them.
/// The guide's own readings (`GuideCard.reading`, step 80a) aren't among them.
@_expose(wasm, "wc_shown_readings")
@_cdecl("wc_shown_readings")
public func wcShownReadings() -> Int32 {
    answering {
        let r = Readings(at: Shown.moment.moment, options: Shown.settings.options)
        Handoff.answer([("setting", r.setting), ("moon", r.moon), ("sun", r.sun), ("metonic", r.metonic),
                        ("games", r.games), ("saros", r.saros), ("nextEclipse", r.nextEclipse), ("b1", r.b1)]
            .map { "\($0.0)\t\($0.1)" }.joined(separator: "\n"))
    }
}

/// Reads the guide's cards file (step 80b), the Mac's `guide.md` as the page fetched it, and
/// keeps it for `wc_guide`; answers with the cards' list (`ShownGuide.cards`).
@_expose(wasm, "wc_guide_text")
@_cdecl("wc_guide_text")
public func wcGuideText(_ text: UnsafeRawPointer?, _ textLength: Int32) -> Int32 {
    answering {
        // Checked before anything is read, as the date's length is.
        guard textLength <= ShownGuide.longestFile else {
            throw Refusal("the cards file is at most \(ShownGuide.longestFile) bytes, not \(textLength)")
        }
        Shown.guide = GuideText(markdown: Handoff.text(at: text, length: textLength))
        Handoff.answer(ShownGuide.cards(Shown.guide))
    }
}

/// One guide card (by its code, `ShownGuide.card`) at the moment shown with the settings held,
/// as the drawer shows it (`ShownGuide.card`): its paragraphs from the file `wc_guide_text` read,
/// and its live reading.
@_expose(wasm, "wc_guide")
@_cdecl("wc_guide")
public func wcGuide(_ code: Int32) -> Int32 {
    answering {
        guard let card = try ShownGuide.card(code) else { throw Refusal("no guide card -1: pick one, 0 to \(GuideCard.allCases.count - 1)") }
        Handoff.answer(ShownGuide.card(card, text: Shown.guide, at: Shown.moment.moment, options: Shown.settings.options))
    }
}

/// The readout at the moment shown with the settings held: the text `--readout` prints.
@_expose(wasm, "wc_shown_readout")
@_cdecl("wc_shown_readout")
public func wcShownReadout() -> Int32 {
    answering { Handoff.answer(Readout.text(at: Shown.moment.moment, options: Shown.settings.options)) }
}

// The settings held (`ShownSettings`): each command answers, or refuses changing nothing, with
// the settings' text (`ShownSettings.text`).

/// One setting command in the Mac's words (`dragon-hand off`, `anchor 2026-12-15`, `reset`).
@_expose(wasm, "wc_setting")
@_cdecl("wc_setting")
public func wcSetting(_ line: UnsafeRawPointer?, _ lineLength: Int32) -> Int32 {
    answering {
        // Checked before anything is read, as the date's length is; the control channel's limit.
        guard lineLength <= 4096 else { throw Refusal("a setting is at most 4096 bytes, not \(lineLength)") }
        var settings = Shown.settings
        try settings.perform(Handoff.text(at: line, length: lineLength), at: Shown.moment.moment)
        Shown.settings = settings
        Handoff.answer(settings.text(at: Shown.moment.moment))
    }
}

/// The settings held, unchanged.
@_expose(wasm, "wc_settings")
@_cdecl("wc_settings")
public func wcSettings() -> Int32 {
    answering { Handoff.answer(Shown.settings.text(at: Shown.moment.moment)) }
}

/// The Settings drawer's words (`ShownSettings.words`).
@_expose(wasm, "wc_setting_words")
@_cdecl("wc_setting_words")
public func wcSettingWords() -> Int32 {
    answering { Handoff.answer(ShownSettings.words) }
}

/// The credits in Markdown, then a blank line and the license line (`Credits`).
@_expose(wasm, "wc_credits")
@_cdecl("wc_credits")
public func wcCredits() -> Int32 {
    answering { Handoff.answer("\(Credits.markdown)\n\n\(Credits.copyright)") }
}

// The moment shown, and the moves that change it (`ShownMoment`). Each answers, or refuses
// leaving the moment as it was, with the moment's text (`ShownMoment.text`).

/// A date as typed in the date field.
@_expose(wasm, "wc_show")
@_cdecl("wc_show")
public func wcShow(_ date: UnsafeRawPointer?, _ dateLength: Int32) -> Int32 {
    moving { shown throws(Refusal) in
        guard dateLength <= 64 else { throw Refusal("a date is at most 64 bytes, not \(dateLength)") }
        try shown.show(Handoff.text(at: date, length: dateLength))
    }
}

/// `count` days (`unit` 0), months (1) or years (2), back when negative.
@_expose(wasm, "wc_step")
@_cdecl("wc_step")
public func wcStep(_ count: Int32, _ unit: Int32) -> Int32 {
    moving { shown throws(Refusal) in try shown.step(count: count, unit: unit) }
}

/// The crank turned `numerator`/`denominator` times.
@_expose(wasm, "wc_crank")
@_cdecl("wc_crank")
public func wcCrank(_ numerator: Int32, _ denominator: Int32) -> Int32 {
    moving { shown throws(Refusal) in try shown.crank(numerator: numerator, denominator: denominator) }
}

@_expose(wasm, "wc_epoch")
@_cdecl("wc_epoch")
public func wcEpoch() -> Int32 {
    moving { shown in shown.epoch() }
}

/// The next notable moment after the one shown (`moment full-moon`), with the settings held.
@_expose(wasm, "wc_moment")
@_cdecl("wc_moment")
public func wcMoment(_ name: UnsafeRawPointer?, _ nameLength: Int32) -> Int32 {
    moving { shown throws(Refusal) in
        guard nameLength <= 64 else { throw Refusal("a moment's name is at most 64 bytes, not \(nameLength)") }
        try shown.notable(Handoff.text(at: name, length: nameLength), options: Shown.settings.options)
    }
}

/// The Moments list after the moment shown, with the settings held (`ShownMoment.moments`).
@_expose(wasm, "wc_moments")
@_cdecl("wc_moments")
public func wcMoments() -> Int32 {
    answering { Handoff.answer(Shown.moment.moments(options: Shown.settings.options)) }
}

/// The page's clock, in milliseconds since 1970 (`Date.now()`).
@_expose(wasm, "wc_now")
@_cdecl("wc_now")
public func wcNow(_ unixMilliseconds: Double) -> Int32 {
    moving { shown throws(Refusal) in try shown.now(unixMilliseconds: unixMilliseconds) }
}

/// Starts a run from the moment shown.
@_expose(wasm, "wc_run_start")
@_cdecl("wc_run_start")
public func wcRunStart() -> Int32 {
    moving { shown in shown.startRun() }
}

/// Where the run has got to `milliseconds` after `wc_run_start`, at `numerator`/`denominator`
/// days a second; the text's last line says whether it stopped at an end.
@_expose(wasm, "wc_run")
@_cdecl("wc_run")
public func wcRun(_ milliseconds: Double, _ numerator: Int32, _ denominator: Int32) -> Int32 {
    answering {
        let stopped = try Shown.moment.run(milliseconds: milliseconds, numerator: numerator, denominator: denominator)
        Handoff.answer(Shown.moment.text(stopped: stopped))
    }
}

/// The moment shown, unmoved.
@_expose(wasm, "wc_shown")
@_cdecl("wc_shown")
public func wcShown() -> Int32 {
    moving { _ in }
}

/// The speeds the bar offers (`Run.presets`), one a line: name, then days a second as a
/// numerator and denominator, tab-separated.
@_expose(wasm, "wc_speeds")
@_cdecl("wc_speeds")
public func wcSpeeds() -> Int32 {
    answering {
        Handoff.answer(Run.presets.map { "\($0.name)\t\($0.daysPerSecond.numerator)\t\($0.daysPerSecond.denominator)" }
            .joined(separator: "\n"))
    }
}

/// The design manifest, as `--design-manifest` prints it (`DesignManifest`).
@_expose(wasm, "wc_design_manifest")
@_cdecl("wc_design_manifest")
public func wcDesignManifest() -> Int32 {
    answering {
        try MainActor.assumeIsolated {
            Handoff.answer(DesignManifest.text(of: try Built.needed()))
        }
    }
}

/// What has been built, kept between calls.
@MainActor
private enum Built {
    static var scene: MechanismScene?

    static func needed() throws(Refusal) -> MechanismScene {
        guard let scene else { throw Refusal("the scene isn't built: call wc_build_scene first") }
        return scene
    }
}

/// Runs `body`; a refusal or a thrown error becomes the answer, as text, and 1.
private func answering(_ body: () throws -> Void) -> Int32 {
    do {
        try body()
        return 0
    } catch let refusal as Refusal {
        Handoff.answer(refusal.reason)
        return 1
    } catch {
        Handoff.answer("\(error)")
        return 1
    }
}

/// The moment shown and the settings held, kept between calls. Plain data on the page's one thread, as
/// `Handoff.answer` is, so it needs no actor.
private enum Shown {
    nonisolated(unsafe) static var moment = ShownMoment()
    nonisolated(unsafe) static var settings = ShownSettings()
    /// The guide's cards file, once the page has passed it (`wc_guide_text`); empty until then,
    /// so a card shows its title and reading only.
    nonisolated(unsafe) static var guide = GuideText(markdown: "")
}

/// Runs a move on the moment shown; answers with its text, or refuses leaving it as it was.
private func moving(_ move: (inout ShownMoment) throws(Refusal) -> Void) -> Int32 {
    answering {
        var shown = Shown.moment
        try move(&shown)
        Shown.moment = shown
        Handoff.answer(shown.text())
    }
}

private func answerParts(at moment: Moment, options: ReconstructionOptions, _ plates: Int32,
                         _ lettering: Int32, _ age: Int32, exploded: ExplodedView = .assembled,
                         view: ShownView? = nil) throws {
    guard let shown = OptionCodes.plates(plates) else { throw Refusal("no plate has bit \(plates)") }
    guard lettering == 0 || lettering == 1 else { throw Refusal("lettering needs 0 (Greek) or 1 (English), not \(lettering)") }
    guard let aged = OptionCodes.age(age) else { throw Refusal("the age needs 0 to \(Age.allCases.count - 1), not \(age)") }
    try MainActor.assumeIsolated {
        // The window's default look (owner, 2026-12-14) unless the Views drawer picked another.
        let look = view?.evidence ?? .standard
        // The exploded layout is the window's: worked out at the epoch and kept, so no part
        // jumps as the date runs (`MechanismScene.shownParts`).
        let parts = try Built.needed().shownParts(at: moment, plates: shown, options: options, evidence: look,
                                                  train: view?.train, exploded: exploded, labels: view?.stamps ?? false,
                                                  lettering: lettering == 1 ? .english : .greek)
        // The spotlight dims the colors the look chose, as the Mac's frame does (`MechanismFrame`).
        let spotlit = try Built.needed().spotlit(look.parts(parts), card: view?.guide, options: options)
        Handoff.answer(bytes: PartWords.answer(of: spotlit, age: aged))
    }
}

private func options(_ codes: UnsafeRawPointer?, _ codeCount: Int32, at moment: Moment) throws(Refusal) -> ReconstructionOptions {
    guard codeCount == OptionCodes.count else {
        throw Refusal("options need \(OptionCodes.count) numbers, not \(codeCount)")
    }
    return try OptionCodes.options(Handoff.numbers(at: codes, count: codeCount), at: moment).get()
}

private func momentAndOptions(_ date: UnsafeRawPointer?, _ dateLength: Int32, _ codes: UnsafeRawPointer?,
                              _ codeCount: Int32) throws(Refusal) -> (Moment, ReconstructionOptions) {
    // Checked before anything is read: a wild length from JavaScript would otherwise read
    // past the memory, a trap that leaves the core unusable (fresh-eyes review, step 74).
    guard dateLength <= 64 else { throw Refusal("a date is at most 64 bytes, not \(dateLength)") }
    let text = Handoff.text(at: date, length: dateLength)
    guard let calendarDate = CalendarDate(text) else {
        throw Refusal("not a date: \(text) (e.g. -204-05-12, 2026-12-06T18:30)")
    }
    let moment = calendarDate.moment
    return (moment, try options(codes, codeCount, at: moment))
}
