import Foundation
import Mechanism
import Scene
import Renderer

/// One thing a user can do to a running window, as the control channel receives it: a line of
/// text such as `date -204-05-12`. The window's own controls run the same commands, so a feature
/// checked through the channel is the feature a user gets (CLAUDE.md, "Every action runs without
/// the window").
///
///     date <date>          show that moment (`-204-05-12`, `205 BC May 12 13:21`,
///                          `2026-12-06T18:30`, UT: `DateEntry`)
///     step <n> day|month|year   move by whole days, or by calendar months or years keeping the
///                          day and time; negative moves back
///     now                  show the moment the clock reads now
///     live                 follow the clock: now, then running on a second a second, until
///                          the date is moved any other way (the time bar's Live)
///     epoch                show the epoch, 205 BC May 12 13:21 UT, the moment the dials count
///                          from (`Epoch`)
///     run <days a second>  run on at that speed (`1`, `0.5`, `1/24`; negative runs backwards;
///                          at most `Run.fastest` either way)
///     stop                 stop running where it has got to
///     crank <turns>        turn the crank: one turn moves the date 17532/223 days, about 78.6
///                          (`Crank.daysPerTurn`); `1`, `-0.25`, `1/4`; negative turns it back;
///                          at most 100,000 turns either way
///     view front|back|side|three-quarter   look at a face, at the right side where the crank
///                          is, or from the front right and a little above, as the window opens;
///                          the window eases there over 0.6 s (`OrbitCamera.easeSeconds`)
///     moment <name>        go to the next such moment after the date shown, as the mechanism
///                          finds it (`NotableMoment`): full-moon, new-moon, lunar-eclipse,
///                          solar-eclipse, olympia, mars-retrograde (a month before it turns)
///     moments              the Moments list from the date shown: each line's name, title and day
///     jump <name>          run a line of the Moments list, as its menu item does (`MomentLine`):
///                          today, epoch, moon-motion, or a moment's name with its face and run
///     camera <yaw> <pitch> <distance> [<x> <y> <z>]   orbit, zoom and pan: degrees, degrees,
///                          millimeters, and the point looked at in millimeters from b1's center
///                          (b1's center if left out; what dragging, scrolling and shift-dragging
///                          in the window do)
///     plates <list>|none   which plates to draw, comma-separated (`Plate.names`)
///     colors bronze|marked|evidence   every part in bronze (the default), hypothetical parts
///                          pale, or every part by its evidence: survives, reconstructed or
///                          hypothetical (`EvidenceView.Colors`)
///     hypothetical shown|hidden   draw or leave out every hypothetical part (the evidence-only
///                          preset)
///     labels on|off        stamp each gear's, plate's and bracket's name and source on it (`GearLabels`, `PartLabels`)
///     lettering greek|english  engrave the dials' words and the four long inscriptions in Greek or English
///     occlusion on|off     nearby parts darken the studio's light (`ScreenSpaceOcclusion`); off for a slow Mac
///     shadows on|off       parts cast shadows from the studio's three brightest lights (`ShadowMaps`); off for a slow Mac
///     finishes on|off      each part drawn with the marks of how it was made (`Finish`); off for a slow Mac
///     age polished|toned|used  how old the bronze looks (`Age`)
///     b1 on|off            b1's angle on the window's readings card (step 79d)
///     train <output>|all   draw only one output's train, from the crank to its pointer or ring
///                          (`Trains`): sun, date, moon, nodes, mercury, venus, mars, jupiter,
///                          saturn, metonic, saros, exeligmos, games, callippic; all draws every part
///     parts all|only <names>|hide <names>   a debugging aid: draw only the parts named, or leave
///                          them out, by the names `--connections` prints, with commas between
///                          (`PartFilter`): `parts hide Strap, r1`; all draws every part again
///     explode <amount>     pull the parts apart along b1's axis, 0 (assembled) to 1 (fully apart):
///                          `0.5`; the window eases there over up to a second (`ExplodedView`)
///     cutaway off|half|quarter [<angle> [<open>]]   cut a wedge out along b1's axis (`Cutaway`):
///                          half of everything or a quarter, its middle at <angle> degrees
///                          clockwise from 12 o'clock seen from the front (as before if left out;
///                          90 at first, facing the side view), <open> from 0 to 1 (1 if left
///                          out); off closes it. The window eases open or closed over a second
///     capture <file.png>   save the window's frame as a PNG (an absolute path)
///     readout              the moment and every dial's reading, as `--readout` prints them
///     pointer-reset auto|manual   how the spiral pointers get back to the inner end of their slot
///                          (`ReconstructionOptions.PointerReset`); manual starts freshly reset
///     reset                under the manual reset, lift the spiral pointers back: the last reset
///                          becomes the moment shown
///     leap-step auto|manual   how the calendar ring gets its extra day every fourth year, or the
///                          lunar ring its month at each intercalation
///                          (`ReconstructionOptions.LeapStep`); manual starts set right
///     step-ring            under the manual leap step, set the calendar ring right for the moment
///                          shown, making the steps (or intercalations) that have fallen due
///     calendar-ring 365|354   the 2021 Egyptian ring, or Budiselic et al.'s lunar ring with its
///                          lunar-day pointer (`ReconstructionOptions.CalendarRingKind`)
///     moon-phase differential|carman-di-cocco [<sun distance>]   what turns the Moon's phase
///                          sphere (`ReconstructionOptions.MoonPhase`); Carman & Di Cocco with the
///                          Sun 2 to 1000 Moon distances away, 19 if not given
///     planet-calibration whole-tooth|exact   how the planets' pin gears were set at the epoch
///                          (`ReconstructionOptions.PlanetCalibration`)
///     dragon-hand on|off   whether the hypothetical Dragon Hand is fitted
///     moon-cylinder 2021|wright   how the Moon phase cylinder carries its sphere: the 2021
///                          pictures' rod across the front, or the arbor behind the disc as in
///                          Fragment C (`ReconstructionOptions.MoonCylinder`)
///     knob wood|bronze     what the crank's hypothetical knob is made of
///                          (`ReconstructionOptions.KnobMaterial`)
///     anchor faithful|<date>   run the gearing on from the epoch, or re-anchor the dials: set
///                          up again to the sky on that date (`Reanchor`)
///     defaults             every setting in the drawers back to its default, and the
///                          saved settings forgotten (`SavedSettings`)
///     video <path> from <date> to <date> [seconds <n>] [fps <n>] [format h264|hevc|prores|png]
///                          [size <w>x<h>] [view front|back|side|three-quarter] [orbit <turns>] [caption on|off]
///                          [credit on|off] [explode <amount>|<from>:<to>] [cutaway half|quarter [<angle>]]
///                          [cut-open <amount>|<from>:<to>]
///                          write a movie of the date range (`Movie`) with the settings and
///                          plates shown, from the window's camera unless a view is named, as far
///                          apart and as cut as the window shows the parts unless explode or
///                          cutaway is given; replies
///                          at once and works on while the window runs. The path may hold
///                          spaces; it runs to the first of the words above
///     video status         how far the movie has got, or how it ended
///     video cancel         stop it, removing what was written
///     about                the version and credits, as `--version` prints them; the window
///                          also shows its About panel (`AboutPanel`)
enum ControlCommand: Equatable {
    case date(CalendarDate)
    case step(count: Int, unit: StepUnit)
    case now
    case live
    case epoch
    case run(daysPerSecond: Fraction)
    case stop
    case crank(turns: Fraction)
    case moment(NotableMoment)
    case moments
    case jump(MomentLine)
    case view(OrbitCamera.View)
    case camera(OrbitCamera)
    case plates(Set<Plate>)
    case colors(EvidenceView.Colors)
    /// True: shown.
    case hypothetical(Bool)
    /// True: each gear labeled.
    case labels(Bool)
    case lettering(LetteringLanguage)
    /// True: nearby parts darken the light (step 59).
    case occlusion(Bool)
    /// True: parts cast shadows (step 60).
    case shadows(Bool)
    /// True: each part drawn with its finish (step 62).
    case finishes(Bool)
    /// How old the bronze looks (step 63).
    case age(Age)
    /// True: the readings card shows b1's angle (step 79d), as the web's Settings switch.
    case b1(Bool)
    /// Nil: every part.
    case train(Trains.Output?)
    /// `guide <card>|off`: guide mode's card (step 80a), its spotlight and its face; the reply
    /// is the card with its live reading. Not kept between launches.
    case guide(GuideCard?)
    case parts(PartFilter)
    case explode(ExplodedView)
    /// Nil kind: closed (off). Nil angle: as it is. Nil open: fully open.
    case cutaway(kind: Cutaway.Kind?, angle: Double?, open: Double?)
    case capture(path: String)
    case readout
    /// True: manual.
    case pointerReset(manual: Bool)
    case reset
    /// True: manual.
    case leapStep(manual: Bool)
    case stepRing
    case moonPhase(ReconstructionOptions.MoonPhase)
    case calendarRing(ReconstructionOptions.CalendarRingKind)
    case planetCalibration(ReconstructionOptions.PlanetCalibration)
    /// True: fitted.
    case dragonHand(Bool)
    case moonCylinder(ReconstructionOptions.MoonCylinder)
    case knob(ReconstructionOptions.KnobMaterial)
    /// Nil: faithful.
    case anchor(CalendarDate?)
    /// Every setting in the panel back to its default (Restore Defaults).
    case defaults
    /// The movie, its camera taken from `view` or, if nil, from the window.
    case video(Movie, view: OrbitCamera.View?)
    case videoStatus
    case videoCancel
    case about

    /// What `step` counts.
    enum StepUnit: String, CaseIterable {
        case day, month, year
    }

    static let usage = "commands: date <date>, step <n> day|month|year, now, live, epoch, run <days a second>, stop, crank <turns>, moment <name>, moments, jump <name>, view front|back|side|three-quarter, camera <yaw°> <pitch°> <distance mm> [<x> <y> <z> mm], plates \(Plate.usageList), colors bronze|marked|evidence, hypothetical shown|hidden, labels on|off, lettering greek|english, occlusion on|off, shadows on|off, finishes on|off, age polished|toned|used, b1 on|off, train <output>|all, guide <card>|off, parts all|only <names>|hide <names>, explode <0 to 1>, cutaway off|half|quarter [<angle°> [<0 to 1>]], capture <absolute path.png>, readout, pointer-reset auto|manual, reset, leap-step auto|manual, step-ring, moon-phase differential|carman-di-cocco [<sun distance>], calendar-ring 365|354, planet-calibration whole-tooth|exact, dragon-hand on|off, moon-cylinder 2021|wright, knob wood|bronze, anchor faithful|<date>, defaults, video <absolute path> from <date> to <date> [seconds <n>] [fps <n>] [format h264|hevc|prores|png] [size <w>x<h>] [view front|back|side|three-quarter] [orbit <turns>] [caption on|off] [credit on|off] [explode <amount>|<from>:<to>] [cutaway half|quarter [<angle°>]] [cut-open <amount>|<from>:<to>], video status, video cancel, about"

    /// The command a line asks for, or why it can't be run.
    static func parse(_ line: String) -> Result<ControlCommand, CommandError> {
        let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
        let name = trimmed.prefix { !$0.isWhitespace }
        let argument = trimmed.dropFirst(name.count).trimmingCharacters(in: .whitespaces)
        switch name {
        case "date":
            guard let date = DateEntry.parse(argument) else {
                return .failure(CommandError("not a date: \"\(argument)\" (e.g. \(DateEntry.example); 4713 BC to AD 999,999)"))
            }
            return .success(.date(date))
        case "step":
            let words = argument.split(separator: " ")
            // "1 days" reads as well as "1 day".
            guard words.count == 2, let count = Int(words[0]), (-CalendarDate.maximumStep...CalendarDate.maximumStep).contains(count), count != 0,
                  let unit = StepUnit(rawValue: words[1].hasSuffix("s") ? String(words[1].dropLast()) : String(words[1]))
            else {
                return .failure(CommandError("step needs a whole number (not 0) and day, month or year, e.g. step -1 month"))
            }
            return .success(.step(count: count, unit: unit))
        case "now" where argument.isEmpty:
            return .success(.now)
        case "live" where argument.isEmpty:
            return .success(.live)
        case "epoch" where argument.isEmpty:
            return .success(.epoch)
        case "run":
            guard let speed = Running.speed(argument) else {
                return .failure(CommandError("run needs days a second, not 0, at most 3652.5 (ten years) either way: e.g. run 1, run -0.5, run 1/24"))
            }
            return .success(.run(daysPerSecond: speed))
        case "stop" where argument.isEmpty:
            return .success(.stop)
        case "crank":
            guard let turns = exactNumber(argument), turns != Fraction(0), !(Crank.maximumTurns < turns), !(turns < -Crank.maximumTurns) else {
                return .failure(CommandError("crank needs a number of turns, not 0, at most 100000 either way: e.g. crank 1, crank -0.25, crank 1/4"))
            }
            return .success(.crank(turns: turns))
        case "view":
            guard let view = OrbitCamera.View(rawValue: argument) else {
                return .failure(CommandError("not a view: \"\(argument)\" (\(OrbitCamera.View.names))"))
            }
            return .success(.view(view))
        case "moment":
            guard let kind = NotableMoment(rawValue: argument) else {
                return .failure(CommandError("moment needs one of \(NotableMoment.allCases.map(\.rawValue).joined(separator: ", ")), not \"\(argument)\""))
            }
            return .success(.moment(kind))
        case "moments" where argument.isEmpty:
            return .success(.moments)
        case "jump":
            guard let line = MomentLine.named(argument) else {
                return .failure(CommandError("jump needs one of \(MomentLine.all.map(\.name).joined(separator: ", ")), not \"\(argument)\""))
            }
            return .success(.jump(line))
        case "camera":
            let words = argument.split(separator: " ")
            let numbers = words.compactMap { Double($0) }.filter(\.isFinite)
            guard numbers.count == words.count, numbers.count == 3 || numbers.count == 6 else {
                return .failure(CommandError("camera needs <yaw°> <pitch°> <distance mm> and, to pan, the point looked at <x> <y> <z> in mm, e.g. camera 30 20 300 or camera 0 20 200 0 -100 0"))
            }
            let target: SIMD3<Double> = numbers.count == 6 ? [numbers[3], numbers[4], numbers[5]] : .zero
            return .success(.camera(OrbitCamera(yaw: numbers[0] * .pi / 180, pitch: numbers[1] * .pi / 180,
                                                distance: numbers[2], target: target)))
        case "plates":
            guard let plates = Plate.set(from: argument) else {
                return .failure(CommandError("plates needs a list of \(Plate.names)"))
            }
            return .success(.plates(plates))
        case "colors":
            guard let colors = EvidenceView.Colors(rawValue: argument) else {
                return .failure(CommandError("colors needs bronze, marked or evidence"))
            }
            return .success(.colors(colors))
        case "hypothetical":
            guard let shown = LaunchOptions.shownHidden(argument) else {
                return .failure(CommandError("hypothetical needs shown or hidden"))
            }
            return .success(.hypothetical(shown))
        case "labels":
            guard let shown = LaunchOptions.onOff(argument) else {
                return .failure(CommandError("labels needs on or off"))
            }
            return .success(.labels(shown))
        case "lettering":
            guard let language = LetteringLanguage(rawValue: argument) else {
                return .failure(CommandError("lettering needs greek or english"))
            }
            return .success(.lettering(language))
        case "occlusion":
            guard let on = LaunchOptions.onOff(argument) else {
                return .failure(CommandError("occlusion needs on or off"))
            }
            return .success(.occlusion(on))
        case "shadows":
            guard let on = LaunchOptions.onOff(argument) else {
                return .failure(CommandError("shadows needs on or off"))
            }
            return .success(.shadows(on))
        case "finishes":
            guard let on = LaunchOptions.onOff(argument) else {
                return .failure(CommandError("finishes needs on or off"))
            }
            return .success(.finishes(on))
        case "b1":
            guard let on = LaunchOptions.onOff(argument) else {
                return .failure(CommandError("b1 needs on or off"))
            }
            return .success(.b1(on))
        case "age":
            guard let age = Age(rawValue: argument) else {
                return .failure(CommandError("age needs polished, toned or used"))
            }
            return .success(.age(age))
        case "explode":
            guard let ramp = Ramp(argument), ramp.from == ramp.to else {
                return .failure(CommandError("explode needs an amount from 0 (assembled) to 1 (fully apart): e.g. explode 0.5"))
            }
            return .success(.explode(ExplodedView(amount: ramp.from)))
        case "cutaway":
            let words = argument.split(separator: " ").map(String.init)
            let refusal = CommandError("cutaway needs off, or half or quarter, then an angle from 0 to 360 and an amount open from 0 to 1 if wanted: e.g. cutaway half, cutaway quarter 45 0.5")
            if words == ["off"] { return .success(.cutaway(kind: nil, angle: nil, open: nil)) }
            guard (1...3).contains(words.count), let kind = Cutaway.Kind(rawValue: words[0]) else { return .failure(refusal) }
            let angle = words.count > 1 ? Cutaway.angle(words[1]) : nil
            let open = words.count > 2 ? Ramp(words[2]).flatMap { $0.from == $0.to ? $0.from : nil } : nil
            guard words.count < 2 || angle != nil, words.count < 3 || open != nil else { return .failure(refusal) }
            return .success(.cutaway(kind: kind, angle: angle, open: open))
        case "train":
            if argument == "all" { return .success(.train(nil)) }
            guard let output = Trains.Output(rawValue: argument) else {
                return .failure(CommandError("train needs all or one of \(Trains.Output.allCases.map(\.rawValue).joined(separator: ", "))"))
            }
            return .success(.train(output))
        case "guide":
            if argument == "off" { return .success(.guide(nil)) }
            guard let card = GuideCard(rawValue: argument) else {
                return .failure(CommandError("guide needs off or one of \(GuideCard.names)"))
            }
            return .success(.guide(card))
        case "parts":
            return PartFilter.parse(argument).map { .parts($0) }
        case "capture":
            guard argument.hasPrefix("/"), argument.hasSuffix(".png") else {
                return .failure(CommandError("capture needs an absolute path ending in .png"))
            }
            return .success(.capture(path: argument))
        case "readout" where argument.isEmpty:
            return .success(.readout)
        case "pointer-reset":
            guard let manual = LaunchOptions.pointerReset(argument) else {
                return .failure(CommandError("pointer-reset needs auto or manual"))
            }
            return .success(.pointerReset(manual: manual))
        case "reset" where argument.isEmpty:
            return .success(.reset)
        case "leap-step":
            guard let manual = LaunchOptions.pointerReset(argument) else {
                return .failure(CommandError("leap-step needs auto or manual"))
            }
            return .success(.leapStep(manual: manual))
        case "step-ring" where argument.isEmpty:
            return .success(.stepRing)
        case "moon-phase":
            let words = argument.split(separator: " ").map(String.init)
            var distance: Fraction?
            if words.count == 2 {
                guard words[0] == "carman-di-cocco", let value = LaunchOptions.sunDistance(words[1]) else {
                    return .failure(CommandError("moon-phase carman-di-cocco takes a Sun distance from \(ReconstructionOptions.sunDistanceRangeText)"))
                }
                distance = value
            }
            guard (1...2).contains(words.count), let phase = LaunchOptions.moonPhase(words[0], sunDistance: distance) else {
                return .failure(CommandError("moon-phase needs differential or carman-di-cocco [<sun distance>]"))
            }
            return .success(.moonPhase(phase))
        case "calendar-ring":
            guard let kind = LaunchOptions.calendarRing(argument) else {
                return .failure(CommandError("calendar-ring needs 365 or 354"))
            }
            return .success(.calendarRing(kind))
        case "planet-calibration":
            guard let calibration = LaunchOptions.planetCalibration(argument) else {
                return .failure(CommandError("planet-calibration needs whole-tooth or exact"))
            }
            return .success(.planetCalibration(calibration))
        case "dragon-hand":
            guard let fitted = LaunchOptions.onOff(argument) else {
                return .failure(CommandError("dragon-hand needs on or off"))
            }
            return .success(.dragonHand(fitted))
        case "moon-cylinder":
            guard let cylinder = LaunchOptions.moonCylinder(argument) else {
                return .failure(CommandError("moon-cylinder needs 2021 or wright"))
            }
            return .success(.moonCylinder(cylinder))
        case "knob":
            guard let material = LaunchOptions.knobMaterial(argument) else {
                return .failure(CommandError("knob needs wood or bronze"))
            }
            return .success(.knob(material))
        case "anchor":
            if argument == "faithful" { return .success(.anchor(nil)) }
            guard let date = DateEntry.parse(argument) else {
                return .failure(CommandError("anchor needs faithful or a date (e.g. \(DateEntry.example))"))
            }
            return .success(.anchor(date))
        case "defaults" where argument.isEmpty:
            return .success(.defaults)
        case "about" where argument.isEmpty:
            return .success(.about)
        case "video" where argument == "status":
            return .success(.videoStatus)
        case "video" where argument == "cancel":
            return .success(.videoCancel)
        case "video":
            return video(argument).map { .video($0.movie, view: $0.view) }
        default:
            return .failure(CommandError("unknown command \"\(trimmed)\"; \(usage)"))
        }
    }
}

extension ControlCommand {
    /// The words `video` takes after its path, each followed by its value.
    private static let videoWords: Set<String> = ["from", "to", "seconds", "fps", "format", "size", "view", "orbit", "caption", "credit", "explode", "cutaway", "cut-open"]

    /// `video`'s movie. Its words may come in any order; a date's value runs to the next word,
    /// so `from 205 BC May 12 to 204 BC May 12` reads as two dates. The path, too, runs to the
    /// first of its words, so it may hold spaces (`/tmp/my movie.mp4`), but not a word of its own
    /// standing alone between spaces.
    private static func video(_ argument: String) -> Result<(movie: Movie, view: OrbitCamera.View?), CommandError> {
        // Split keeping empty pieces, so a path's double space survives; the words after it
        // don't care how many spaces stand between them.
        var tokens = argument.split(separator: " ", omittingEmptySubsequences: false).map(String.init)[...]
        var pathWords: [String] = []
        while let next = tokens.first, !videoWords.contains(next) { pathWords.append(next); tokens.removeFirst() }
        tokens = tokens.filter { !$0.isEmpty }[...]
        var path = pathWords.joined(separator: " ")
        while path.last == " " { path.removeLast() }
        guard path.hasPrefix("/") else {
            return .failure(CommandError("video needs an absolute path, then from <date> to <date>"))
        }
        var values: [String: String] = [:]
        while let word = tokens.popFirst() {
            guard videoWords.contains(word), values[word] == nil else {
                return .failure(CommandError("video doesn't know \"\(word)\" here; it takes \(videoWords.sorted().joined(separator: ", ")), each once"))
            }
            var value: [String] = []
            while let next = tokens.first, !videoWords.contains(next) { value.append(next); tokens.removeFirst() }
            guard !value.isEmpty else { return .failure(CommandError("video's \(word) needs a value")) }
            values[word] = value.joined(separator: " ")
        }
        guard let fromText = values["from"], let from = DateEntry.parse(fromText),
              let toText = values["to"], let to = DateEntry.parse(toText) else {
            return .failure(CommandError("video needs from <date> and to <date> (e.g. \(DateEntry.example))"))
        }
        var movie = Movie(path: path, from: from.moment, to: to.moment, duration: Movie.defaultDuration)
        (movie.width, movie.height) = Movie.defaultSize
        if let text = values["seconds"] {
            guard let seconds = exactNumber(text), Fraction(0) < seconds else {
                return .failure(CommandError("video's seconds must be above 0"))
            }
            movie.duration = seconds
        }
        if let text = values["fps"] {
            guard let rate = Int(text), Movie.framesPerSecondRange.contains(rate) else {
                return .failure(CommandError("video's fps must be a whole number from 1 to 120"))
            }
            movie.framesPerSecond = rate
        }
        if let text = values["format"] {
            guard let format = Movie.Format(rawValue: text) else {
                return .failure(CommandError("video's format must be h264, hevc, prores or png"))
            }
            movie.format = format
        }
        if let text = values["size"] {
            let parts = text.split(separator: "x")
            guard parts.count == 2, let w = Int(parts[0]), let h = Int(parts[1]) else {
                return .failure(CommandError("video's size must be <width>x<height>, e.g. 1920x1080"))
            }
            (movie.width, movie.height) = (w, h)
        }
        var view: OrbitCamera.View?
        if let text = values["view"] {
            guard let named = OrbitCamera.View(rawValue: text) else {
                return .failure(CommandError("video's view must be \(OrbitCamera.View.names)"))
            }
            view = named
        }
        if let text = values["orbit"] {
            guard let turns = exactNumber(text), !(maximumOrbit < turns), !(turns < -maximumOrbit) else {
                return .failure(CommandError("video's orbit must be turns, at most 100 either way"))
            }
            movie.orbit = turns
        }
        if let text = values["caption"] {
            guard let shown = LaunchOptions.onOff(text) else {
                return .failure(CommandError("video's caption must be on or off"))
            }
            movie.caption = shown
        }
        if let text = values["credit"] {
            guard let shown = LaunchOptions.onOff(text) else {
                return .failure(CommandError("video's credit must be on or off"))
            }
            movie.credit = shown
        }
        if let text = values["explode"] {
            guard let ramp = Ramp(text) else {
                return .failure(CommandError("video's explode must be an amount from 0 to 1, or <from>:<to> to come apart over the movie"))
            }
            movie.explode = ramp
        }
        if let text = values["cutaway"] {
            let words = text.split(separator: " ").map(String.init)
            let angle = words.count == 2 ? Cutaway.angle(words[1]) : Cutaway().angle
            guard (1...2).contains(words.count), let kind = Cutaway.Kind(rawValue: words[0]), let angle else {
                return .failure(CommandError("video's cutaway must be half or quarter, then an angle from 0 to 360 if wanted"))
            }
            movie.cutaway = Cutaway(kind: kind, angle: angle)
        }
        if let text = values["cut-open"] {
            guard movie.cutaway != nil else { return .failure(CommandError("video's cut-open needs cutaway half or quarter")) }
            guard let ramp = Ramp(text) else {
                return .failure(CommandError("video's cut-open must be an amount from 0 to 1, or <from>:<to> to open over the movie"))
            }
            movie.cutOpen = ramp
        }
        if movie.cutaway != nil && movie.cutOpen == nil { movie.cutOpen = .still(1) }
        if let problem = movie.problem { return .failure(problem) }
        return .success((movie, view))
    }

    /// The most turns a movie's camera makes round the mechanism, either way: more is a blur.
    static let maximumOrbit = Fraction(100)

    /// A number written exactly: a whole number, a decimal (`0.25`) or a fraction (`1/24`),
    /// optionally negative, at most 12 digits a part; nil for anything else.
    static func exactNumber(_ text: String) -> Fraction? {
        let negative = text.hasPrefix("-")
        let digits = negative ? String(text.dropFirst()) : text
        let isDigits = { (s: Substring) in !s.isEmpty && s.count <= 12 && s.allSatisfy { $0.isASCII && $0.isNumber } }
        let fraction = digits.split(separator: "/", omittingEmptySubsequences: false)
        let decimal = digits.split(separator: ".", omittingEmptySubsequences: false)
        var value: Fraction?
        if fraction.count == 2, isDigits(fraction[0]), isDigits(fraction[1]), let n = Int128(fraction[0]),
           let d = Int128(fraction[1]), d != 0 {
            value = Fraction(n, d)
        } else if decimal.count == 2, isDigits(decimal[0]), isDigits(decimal[1]), let whole = Int128(decimal[0]),
                  let part = Int128(decimal[1]) {
            var scale: Int128 = 1
            for _ in decimal[1] { scale *= 10 }
            value = Fraction(whole * scale + part, scale)
        } else if decimal.count == 1, isDigits(decimal[0]), let whole = Int128(decimal[0]) {
            value = Fraction(whole)
        }
        return value.map { negative ? -$0 : $0 }
    }
}

struct CommandError: Error, Equatable, CustomStringConvertible {
    let description: String
    init(_ description: String) { self.description = description }
}
