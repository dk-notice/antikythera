import Foundation
import Mechanism
import Scene
import Renderer

/// What the command line asks for:
///
///     Antikythera [--date <date>] [--run <days a second>] [--views|--settings] [--no-bar] [--defaults] [--view front|back|side|three-quarter] [--plates <list>] [<evidence>] [--labels on|off] [--lettering greek|english] [--occlusion on|off] [--shadows on|off] [--finishes on|off] [--age polished|toned|used] [--b1 on|off] [<reset>] [<leap step>] [<moon phase>] [--calendar-ring 365|354] [<planets>] [--moon-cylinder 2021|wright] [--knob wood|bronze] [--anchor faithful|<date>] [--credit on|off] [--control [<socket path>]]
///         opens the window, running from the date if --run says how fast (`Running.speed`),
///         with its Views or Settings drawer open if --views or --settings asks and its control bar hidden if --no-bar does;
///         starting from the settings saved at its last use (`SavedSettings`), the options given
///         here replacing them for this launch, or from the defaults with --defaults;
///         --control also listens for commands (`ControlChannel`)
///     Antikythera --render <file.png> [--date <date>] [--view front|back|side|three-quarter] [--plates <list>] [<evidence>] [--labels on|off] [--lettering greek|english] [--occlusion on|off] [--shadows on|off] [--finishes on|off] [--age polished|toned|used] [<reset>] [<leap step>] [<moon phase>] [--calendar-ring 365|354] [<planets>] [--moon-cylinder 2021|wright] [--knob wood|bronze] [--anchor faithful|<date>] [--size <w>x<h>] [--credit on|off]
///         draws one frame without a window and saves it
///     Antikythera --video <file.mp4|file.mov|folder> --from <date> --to <date> [--duration <seconds>] [--fps <n>] [--format h264|hevc|prores|png] [--view …] [--orbit <turns>] [--caption on|off] [--size <w>x<h>] [--plates …] [<evidence>] [--labels on|off] [--lettering greek|english] [--occlusion on|off] [--shadows on|off] [--finishes on|off] [--age polished|toned|used] [<reset>] … [--anchor faithful|<date>] [--credit on|off]
///         writes a movie of the date range (`Movie`): 10 seconds at 30 frames a second, 1920x1080
///         H.264 with the date caption, unless told otherwise; manual settings count as set right at --from
///     Antikythera --readout [--date <date>] [<reset>] [<leap step>] [<moon phase>] [--calendar-ring 365|354] [<planets>] [--anchor faithful|<date>]
///         prints the moment and every dial's reading
///     Antikythera --glyphs [--date <date>]
///         lists every eclipse glyph on the Saros dial, with the dates it predicts in the Saros
///         cycle running at the date
///     Antikythera --version
///         prints the version and the credits (`AboutPanel`)
///     Antikythera --design-manifest
///     Antikythera --connections [<moon phase>] [--calendar-ring 365|354] [--dragon-hand on|off] [--moon-cylinder 2021|wright]
///         prints what drives and what holds every part drawn with those options, and the known
///         gaps (`ConnectionAudit`)
///     Antikythera --train <output> [<moon phase>] [--calendar-ring 365|354] [--dragon-hand on|off] [--moon-cylinder 2021|wright]
///         prints one output's train from the crank, with each part's teeth and turns (`TrainListing`)
///     Antikythera --layout <file.svg> [--face back|front] [--date <date>] [--credit on|off]
///         writes a flat drawing of one face (the back without --face), pointers at the date
///         (`LayoutDrawing`, `FrontLayoutDrawing`)
///     Antikythera --layout <file.svg> --train <output> [--date <date>] [<moon phase>] [--calendar-ring 365|354] [--dragon-hand on|off] [--credit on|off]
///         writes one output's train flat, on the face or faces its gears are on, each gear labeled,
///         with the table --train prints (`TrainDrawing`)
///
/// `<reset>` is `--pointer-reset auto|manual` (the window, `--render`, `--video` and `--readout`): how the spiral pointers
/// get back to the inner end of their slot. Manual counts as freshly reset at `--date`, unless
/// `--last-reset <date>` names when it was last done.
///
/// `<leap step>` is `--leap-step auto|manual` (the window, `--render`, `--video` and `--readout`): how the calendar ring
/// gets its extra day every fourth year. Manual counts as set right at `--date`, unless
/// `--last-leap-step <date>` names when it last was. `<moon phase>` is `--moon-phase
/// differential|carman-di-cocco` (the window, `--render`, `--video` and `--readout`), with `--sun-distance <n>`
/// for Carman & Di Cocco: the Sun's distance in the Moon's, a whole number from 2 to 1000 (19, as
/// Aristarchus, if not given). `--calendar-ring 365|354` (the window, `--render`, `--video` and `--readout`)
/// picks the calendar ring: the 2021 Egyptian ring (the default) or Budiselic et al.'s lunar ring
/// with its lunar-day pointer, whose intercalations `--leap-step` then sets.
///
/// `<planets>` is `--planet-calibration whole-tooth|exact` and `--dragon-hand on|off` (the window,
/// `--render`, `--video` and `--readout`): how the planets'
/// pin gears were set at the epoch (whole-tooth by default), and whether the hypothetical Dragon
/// Hand is fitted (on by default, as in the 2021 model).
///
/// `--moon-cylinder 2021|wright` (the window, `--render`, `--video`, `--connections` and `--train`
/// on its own) picks how
/// the Moon phase cylinder carries its sphere: the 2021 pictures' rod across the drum's front
/// (the default), or the arbor behind the disc as Wright found it in Fragment C.
///
/// `--knob wood|bronze` (the window, `--render` and `--video`) picks what the crank's knob is
/// made of: turned wood (the default) or turned bronze, the same shape
/// (`ReconstructionOptions.KnobMaterial`).
///
/// `--anchor <date>` (the window, `--render`, `--video` and `--readout`) re-anchors the dials: set up again
/// to the sky on that date (`Reanchor`); without it, or with `--anchor faithful`, they run faithfully from the epoch.
///
/// `<evidence>` is `--colors bronze|marked|evidence` and `--hypothetical shown|hidden` (the
/// window, `--render` and `--video`): how parts are colored, and whether hypothetical parts are
/// drawn (`EvidenceView`); bronze and shown by default.
///
/// `--credit on|off` (`--render`, `--video`, `--layout`, and the window for its `capture`): the
/// credit line in the picture's corner and the full record in its file (`ExportCredit`,
/// `ExportRecord`, step 56); on by default.
///
/// `--labels on|off` (the window, `--render` and `--video`) stamps each gear's, plate's and bracket's name,
/// teeth and source on it (`GearLabels`, `PartLabels`, steps 20b, 20c); off by default.
///
/// `--occlusion on|off` (the window, `--render` and `--video`): nearby parts darken the studio's
/// light (`ScreenSpaceOcclusion`, step 59); on by default, off for a slow Mac.
///
/// `--shadows on|off` (the window, `--render` and `--video`): parts cast shadows from the
/// studio's softbox and two lamps (`ShadowMaps`, step 60); on by default, off for a slow Mac.
///
/// `--finishes on|off` (the window, `--render` and `--video`): each part drawn with the marks of
/// how it was made (`Finish`, step 62); on by default, off for a slow Mac.
///
/// `--age polished|toned|used` (the window, `--render` and `--video`): how old the bronze looks
/// (`Age`, step 63); used by default (owner, 2026-12-13).
///
/// `--lettering greek|english` (the window, `--render` and `--video`) engraves the dials' words
/// and the four long inscriptions in Greek capitals, as the plates have them (the default), or in
/// English (`EnglishLettering`, steps 27h, 27i, 27j).
///
/// `--train <output>|all` (`--render`, `--video` and `--layout`) draws only that output's train (`Trains`):
/// sun, date, moon, nodes, mercury, venus, mars, jupiter, saturn, metonic, saros, exeligmos, games
/// or callippic; all, the default, draws every part. With `--layout` it draws the train flat
/// (one output, not all); on its own it prints the train.
///
/// `--parts "only <names>"|"hide <names>"|all` (`--render` and `--video`) is a debugging aid: it draws only the
/// parts named, or leaves them out, by the names `--connections` prints, with commas between
/// (`PartFilter`): `--parts "hide Strap, r1"`; all, the default, draws every part.
///
/// `--explode <amount>` (`--render` and `--video`) draws the parts pulled apart along b1's axis
/// (`ExplodedView`), from 0, assembled (the default), to 1, fully apart; `--explode <from>:<to>`
/// (`--video` only) comes apart, or together, over the movie.
///
/// `--cutaway half|quarter` (`--render` and `--video`) cuts a wedge out along b1's axis
/// (`Cutaway`): half of everything, or a quarter. `--cut-angle <degrees>` turns the wedge's
/// middle, clockwise from 12 o'clock seen from the front (90, the default, faces the side view);
/// `--cut-open <amount>` says how far open, 0 to 1 (the default); `--cut-open <from>:<to>`
/// (`--video` only) opens or closes it over the movie.
///
/// `--plates` lists the plates to draw from `front`, `back`, `circular`, `display` (the ring display), `main`, `case`,
/// `dome` (the Earth's dome), `cylinder` (the Moon phase cylinder), `front-cover` and `back-cover`, comma-separated, or `none`. The default is
/// `Plate.shownByDefault`: every plate but the two covers.
///
/// Dates are UT, Julian calendar before 15 October 1582: `-204-05-12`, `2026-12-06T18:30`.
/// Without `--date`, now.
struct LaunchOptions: Equatable {
    enum Action: Equatable {
        case window(controlPath: String?)
        case render(path: String, width: Int, height: Int)
        case readout
        case glyphs
        case layout(path: String, face: OrbitCamera.View)
        /// The movie's dates, length, size, format, camera and caption; drawn with the plates and
        /// reconstruction options given, set as at its start (`reconstruction(at:)`).
        case video(Movie)
        case version
        /// `--design-manifest`: the design lock's manifest as text (`DesignManifest`).
        case designManifest
        case connections
        /// `--train <output>` on its own: the train as text.
        case train(Trains.Output)
    }

    var action = Action.window(controlPath: nil)
    /// Nil: now, read from the clock when the action runs.
    var date: CalendarDate?
    /// Nil: the window opens at the three-quarter view, `--render` and `--video` look at the
    /// front (step 79b), so their pictures stay as they were.
    var view: OrbitCamera.View?
    /// `--guide` without `--view`, with the parts apart or cut: the card's face is seen at
    /// Explode's angle, turned towards the crank's side or away (`OrbitCamera.angledFromFace`), as
    /// the window's `guide` command turns it; nil: straight on.
    var guideTurnsTowardsCrank: Bool?
    /// The picture's or movie's camera: `view`, the front by default, turned from the face for a
    /// guide card apart or cut.
    var camera: OrbitCamera {
        let straight = OrbitCamera(view ?? .front)
        return guideTurnsTowardsCrank.map { straight.angledFromFace(towardsCrank: $0) } ?? straight
    }
    var plates = Plate.shownByDefault
    /// `--colors` picks the look (`EvidenceView.Colors`, bronze by default), `--hypothetical hidden`
    /// leaves hypothetical ones out.
    var evidence = EvidenceView.standard
    /// `--labels on`: each gear, plate and bracket drawn with its label (steps 20b, 20c); off by default.
    var labels = false
    /// `--lettering english`: the dials' words and all four long inscriptions in English (steps 27h,
    /// 27i, 27j); Greek by default.
    var lettering = LetteringLanguage.greek
    /// `--occlusion off`: no ambient occlusion (step 59); on by default.
    var occlusion = true
    /// `--shadows off`: no cast shadows (step 60); on by default.
    var shadows = true
    /// `--finishes off`: every part drawn plain (step 62); on by default.
    var finishes = true
    /// `--age`: how old the bronze looks (step 63); used by default (owner, 2026-12-13).
    var age = Age.used
    /// `--b1 on`: the window's readings card shows b1's angle (step 79d); off by default.
    var b1 = false
    /// `--train <output>`: only that train drawn; nil, every part.
    var train: Trains.Output?
    /// `--guide <card>` with `--render` or `--video`: that guide card's spotlight (step 80a), and
    /// its face unless `--view` says otherwise (`camera`); nil, none.
    var guide: GuideCard?
    /// `--parts`: the single parts drawn or left out (`PartFilter`); all by default.
    var parts = PartFilter.all
    /// `--explode <amount>` with `--render`: how far apart the parts are drawn (`ExplodedView`).
    /// With `--video` the movie holds it, as a ramp.
    var exploded = ExplodedView.assembled
    /// `--cutaway` with `--render`: the wedge cut away (`Cutaway`). With `--video` the movie
    /// holds it, its opening as a ramp.
    var cutaway = Cutaway.closed
    var manualPointerReset = false
    /// Nil: at the moment shown.
    var lastReset: CalendarDate?
    var manualLeapStep = false
    /// Nil: at the moment shown.
    var lastLeapStep: CalendarDate?
    // The reconstruction's defaults come from `ReconstructionOptions.standard`, the pure 2021
    // model, so they are set in one place.
    var moonPhase = ReconstructionOptions.standard.moonPhase
    var calendarRing = ReconstructionOptions.standard.calendarRing
    var planetCalibration = ReconstructionOptions.standard.planetCalibration
    var dragonHand = ReconstructionOptions.standard.dragonHand
    var moonCylinder = ReconstructionOptions.standard.moonCylinder
    var knob = ReconstructionOptions.standard.knob
    /// The date the dials are re-anchored to; nil: faithful.
    var anchor: CalendarDate?
    /// Days a second to run the window at from the start; nil: standing still.
    var run: Fraction?
    /// `--credit off`: no credit line or record in the pictures made (`ExportCredit`, step 56):
    /// `--render`, `--video`, `--layout` and the window's `capture`. On by default.
    var credit = true
    /// Open the window with a drawer open: `--views` or `--settings` (step 79d).
    var drawer: Drawer?
    /// Open the window with its control bar; `--no-bar` hides it (View → Hide Control Bar).
    var bar = true
    /// The window starts from the settings saved at its last use and saves what changes
    /// (`SavedSettings`); `--defaults` starts it from the defaults and saves nothing.
    var savedSettings = true

    static let usage = """
        usage: Antikythera [--date <date>] [--run <days a second>] [--views|--settings] [--no-bar] [--defaults] [--view front|back|side|three-quarter] [--plates \(Plate.usageList)] [<evidence>] [--labels on|off] [--lettering greek|english] [--occlusion on|off] [--shadows on|off] [--finishes on|off] [--age polished|toned|used] [--b1 on|off] [<reset>] [<leap step>] [<moon phase>] [--calendar-ring 365|354] [<planets>] [--moon-cylinder 2021|wright] [--knob wood|bronze] [--anchor faithful|<date>] [--credit on|off] [--control [<socket path>]]
               Antikythera --render <file.png> [--date <date>] [--view front|back|side|three-quarter] [--plates \(Plate.usageList)] [--train <output>|all] [--guide <card>] [--parts "only <names>"|"hide <names>"|all] [--explode <0 to 1>] [--cutaway half|quarter [--cut-angle <degrees>] [--cut-open <0 to 1>]] [<evidence>] [--labels on|off] [--lettering greek|english] [--occlusion on|off] [--shadows on|off] [--finishes on|off] [--age polished|toned|used] [<reset>] [<leap step>] [<moon phase>] [--calendar-ring 365|354] [<planets>] [--moon-cylinder 2021|wright] [--knob wood|bronze] [--anchor faithful|<date>] [--size <width>x<height>] [--credit on|off]
               Antikythera --video <file.mp4|file.mov|folder> --from <date> --to <date> [--duration <seconds>] [--fps <1...120>] [--format h264|hevc|prores|png] [--view front|back|side|three-quarter] [--orbit <turns>] [--caption on|off] [--credit on|off] [--size <width>x<height>] [--plates …] [--train <output>|all] [--guide <card>] [--parts "only <names>"|"hide <names>"|all] [--explode <amount>|<from>:<to>] [--cutaway half|quarter [--cut-angle <degrees>] [--cut-open <amount>|<from>:<to>]] [<evidence>] [--labels on|off] [--lettering greek|english] [--occlusion on|off] [--shadows on|off] [--finishes on|off] [--age polished|toned|used] [<reset>] [<leap step>] [<moon phase>] [--calendar-ring 365|354] [<planets>] [--moon-cylinder 2021|wright] [--knob wood|bronze] [--anchor faithful|<date>]
               Antikythera --readout [--date <date>] [<reset>] [<leap step>] [<moon phase>] [--calendar-ring 365|354] [<planets>] [--anchor faithful|<date>]
               Antikythera --glyphs [--date <date>]
               Antikythera --layout <file.svg> [--face back|front] [--date <date>] [--credit on|off]
               Antikythera --layout <file.svg> --train <output> [--date <date>] [<moon phase>] [--calendar-ring 365|354] [--dragon-hand on|off] [--credit on|off]
               Antikythera --version
               Antikythera --design-manifest
               Antikythera --connections [<moon phase>] [--calendar-ring 365|354] [--dragon-hand on|off] [--moon-cylinder 2021|wright]
               Antikythera --train <output> [<moon phase>] [--calendar-ring 365|354] [--dragon-hand on|off] [--moon-cylinder 2021|wright]
        <output> is sun, date, moon, nodes, mercury, venus, mars, jupiter, saturn, metonic, saros, exeligmos, games or callippic
        <evidence> is [--colors bronze|marked|evidence] [--hypothetical shown|hidden]
        <reset> is --pointer-reset auto|manual [--last-reset <date>]
        <leap step> is --leap-step auto|manual [--last-leap-step <date>]
        <moon phase> is --moon-phase differential|carman-di-cocco [--sun-distance <2...1000>]
        <planets> is [--planet-calibration whole-tooth|exact] [--dragon-hand on|off]
        dates are UT, Julian calendar before 1582-10-15: -204-05-12, 2026-12-06T18:30
        """

    /// The options, or why they can't be used.
    static func parse(_ arguments: [String]) -> Result<LaunchOptions, CommandError> {
        var options = LaunchOptions()
        if arguments.contains("--version") {
            guard arguments == ["--version"] else { return .failure(CommandError("--version takes no other option")) }
            options.action = .version
            return .success(options)
        }
        if arguments.contains("--design-manifest") {
            // Always the epoch, every setting and plate: nothing else would make it the lock's.
            guard arguments == ["--design-manifest"] else { return .failure(CommandError("--design-manifest takes no other option")) }
            options.action = .designManifest
            return .success(options)
        }
        var render: String?
        var size = AntikytheraApp.defaultSize
        var readout = false
        var glyphs = false
        var connections = false
        var layout: String?
        var face = OrbitCamera.View.back
        var control: String??
        var givenSunDistance: Fraction?
        var video: String?
        var from: CalendarDate?, to: CalendarDate?
        var movie = Movie(path: "", from: Epoch.moment, to: Epoch.moment, duration: Movie.defaultDuration)
        var givenSize: (width: Int, height: Int)?
        var givenTrain = false
        var rest = arguments[...]
        while let argument = rest.popFirst() {
            switch argument {
            case "--render":
                guard let path = rest.popFirst(), !path.hasPrefix("--") else {
                    return .failure(CommandError("--render needs a file name"))
                }
                render = path
            case "--video":
                guard let path = rest.popFirst(), !path.hasPrefix("--") else {
                    return .failure(CommandError("--video needs a file or folder name"))
                }
                video = path
            case "--from", "--to":
                guard let text = rest.popFirst(), let date = CalendarDate(text) else {
                    return .failure(CommandError("\(argument) needs a date such as -204-05-12 or 2026-12-06T18:30"))
                }
                if argument == "--from" { from = date } else { to = date }
            case "--duration":
                guard let text = rest.popFirst(), let seconds = ControlCommand.exactNumber(text), Fraction(0) < seconds else {
                    return .failure(CommandError("--duration needs seconds above 0: e.g. --duration 10, --duration 2.5"))
                }
                movie.duration = seconds
            case "--fps":
                guard let text = rest.popFirst(), let rate = Int(text), Movie.framesPerSecondRange.contains(rate) else {
                    return .failure(CommandError("--fps needs a whole number from 1 to 120"))
                }
                movie.framesPerSecond = rate
            case "--format":
                guard let text = rest.popFirst(), let format = Movie.Format(rawValue: text) else {
                    return .failure(CommandError("--format needs h264, hevc, prores or png"))
                }
                movie.format = format
            case "--orbit":
                guard let text = rest.popFirst(), let turns = ControlCommand.exactNumber(text),
                      !(ControlCommand.maximumOrbit < turns), !(turns < -ControlCommand.maximumOrbit) else {
                    return .failure(CommandError("--orbit needs turns round the mechanism, at most 100 either way: e.g. --orbit 1, --orbit -0.5"))
                }
                movie.orbit = turns
            case "--explode":
                guard let text = rest.popFirst(), let ramp = Ramp(text) else {
                    return .failure(CommandError("--explode needs an amount from 0 (assembled) to 1 (fully apart), or for --video <from>:<to>: e.g. --explode 1, --explode 0:1"))
                }
                movie.explode = ramp
                options.exploded = ExplodedView(amount: ramp.from)
            case "--cutaway":
                guard let text = rest.popFirst(), let kind = Cutaway.Kind(rawValue: text) else {
                    return .failure(CommandError("--cutaway needs half or quarter"))
                }
                movie.cutaway = movie.cutaway ?? Cutaway()
                movie.cutaway?.kind = kind
            case "--cut-angle":
                guard let text = rest.popFirst(), let angle = Cutaway.angle(text) else {
                    return .failure(CommandError("--cut-angle needs degrees from 0 to 360, clockwise from 12 o'clock seen from the front: e.g. --cut-angle 90"))
                }
                movie.cutaway = movie.cutaway ?? Cutaway()
                movie.cutaway?.angle = angle
            case "--cut-open":
                guard let text = rest.popFirst(), let ramp = Ramp(text) else {
                    return .failure(CommandError("--cut-open needs an amount from 0 (closed) to 1 (open), or for --video <from>:<to>: e.g. --cut-open 1, --cut-open 0:1"))
                }
                movie.cutOpen = ramp
            case "--caption":
                guard let text = rest.popFirst(), let shown = onOff(text) else {
                    return .failure(CommandError("--caption needs on or off"))
                }
                movie.caption = shown
            case "--credit":
                guard let text = rest.popFirst(), let shown = onOff(text) else {
                    return .failure(CommandError("--credit needs on or off"))
                }
                options.credit = shown
                movie.credit = shown
            case "--readout":
                readout = true
            case "--glyphs":
                glyphs = true
            case "--connections":
                connections = true
            case "--layout":
                guard let path = rest.popFirst(), !path.hasPrefix("--") else {
                    return .failure(CommandError("--layout needs a file name"))
                }
                layout = path
            case "--face":
                // Only the two faces have a layout drawing: not the side view.
                guard let text = rest.popFirst(), let value = OrbitCamera.View(rawValue: text), value == .front || value == .back else {
                    return .failure(CommandError("--face needs front or back"))
                }
                face = value
            case "--control":
                if let path = rest.first, !path.hasPrefix("--") {
                    rest.removeFirst()
                    control = .some(path)
                } else {
                    control = .some(nil)
                }
            case "--date":
                // Only the command-line form: given at launch, `205 BC May 12 13:21` stopped the
                // window opening (step 8a), so the historians' form is for the date field and the
                // `date` command.
                guard let text = rest.popFirst(), let date = CalendarDate(text) else {
                    return .failure(CommandError("--date needs a date such as -204-05-12 or 2026-12-06T18:30"))
                }
                options.date = date
            case "--run":
                guard let text = rest.popFirst(), let speed = Running.speed(text) else {
                    return .failure(CommandError("--run needs days a second, not 0, at most 3652.5 (ten years) either way: e.g. --run 1, --run -1/24"))
                }
                options.run = speed
            case "--settings", "--views":
                let drawer: Drawer = argument == "--views" ? .views : .settings
                if options.drawer != nil && options.drawer != drawer {
                    return .failure(CommandError("--views and --settings: one drawer is open at a time"))
                }
                options.drawer = drawer
            case "--no-bar":
                options.bar = false
            case "--defaults":
                options.savedSettings = false
            case "--view":
                guard let text = rest.popFirst(), let view = OrbitCamera.View(rawValue: text) else {
                    return .failure(CommandError("--view needs \(OrbitCamera.View.names)"))
                }
                options.view = view
            case "--plates":
                guard let text = rest.popFirst(), let plates = Plate.set(from: text) else {
                    return .failure(CommandError("--plates needs a list of \(Plate.names)"))
                }
                options.plates = plates
            case "--colors":
                guard let text = rest.popFirst(), let colors = EvidenceView.Colors(rawValue: text) else {
                    return .failure(CommandError("--colors needs bronze, marked or evidence"))
                }
                options.evidence.colors = colors
            case "--hypothetical":
                guard let text = rest.popFirst(), let shown = shownHidden(text) else {
                    return .failure(CommandError("--hypothetical needs shown or hidden"))
                }
                options.evidence.hidesHypothetical = !shown
            case "--labels":
                guard let text = rest.popFirst(), let shown = onOff(text) else {
                    return .failure(CommandError("--labels needs on or off"))
                }
                options.labels = shown
            case "--lettering":
                guard let text = rest.popFirst(), let language = LetteringLanguage(rawValue: text) else {
                    return .failure(CommandError("--lettering needs greek or english"))
                }
                options.lettering = language
            case "--occlusion":
                guard let text = rest.popFirst(), let on = onOff(text) else {
                    return .failure(CommandError("--occlusion needs on or off"))
                }
                options.occlusion = on
            case "--shadows":
                guard let text = rest.popFirst(), let on = onOff(text) else {
                    return .failure(CommandError("--shadows needs on or off"))
                }
                options.shadows = on
            case "--finishes":
                guard let text = rest.popFirst(), let on = onOff(text) else {
                    return .failure(CommandError("--finishes needs on or off"))
                }
                options.finishes = on
            case "--b1":
                guard let text = rest.popFirst(), let on = onOff(text) else {
                    return .failure(CommandError("--b1 needs on or off"))
                }
                options.b1 = on
            case "--age":
                guard let text = rest.popFirst(), let age = Age(rawValue: text) else {
                    return .failure(CommandError("--age needs polished, toned or used"))
                }
                options.age = age
            case "--train":
                guard let text = rest.popFirst(), text == "all" || Trains.Output(rawValue: text) != nil else {
                    return .failure(CommandError("--train needs all or one of \(Trains.Output.allCases.map(\.rawValue).joined(separator: ", "))"))
                }
                options.train = Trains.Output(rawValue: text)
                givenTrain = true
            case "--guide":
                guard let text = rest.popFirst(), text == "off" || GuideCard(rawValue: text) != nil else {
                    return .failure(CommandError("--guide needs off or one of \(GuideCard.names)"))
                }
                options.guide = GuideCard(rawValue: text)
            case "--parts":
                guard let text = rest.popFirst() else { return .failure(CommandError(PartFilter.optionNeeds)) }
                switch PartFilter.parse(text) {
                case .success(let filter): options.parts = filter
                // A refused form is answered in the option's words; a refused name reads as it is.
                case .failure(let error): return .failure(error == CommandError(PartFilter.needs) ? CommandError(PartFilter.optionNeeds) : error)
                }
            case "--pointer-reset":
                guard let text = rest.popFirst(), let manual = pointerReset(text) else {
                    return .failure(CommandError("--pointer-reset needs auto or manual"))
                }
                options.manualPointerReset = manual
            case "--last-reset":
                guard let text = rest.popFirst(), let date = CalendarDate(text) else {
                    return .failure(CommandError("--last-reset needs a date such as -204-05-12 or 2026-12-06T18:30"))
                }
                options.lastReset = date
            case "--leap-step":
                guard let text = rest.popFirst(), let manual = pointerReset(text) else {
                    return .failure(CommandError("--leap-step needs auto or manual"))
                }
                options.manualLeapStep = manual
            case "--last-leap-step":
                guard let text = rest.popFirst(), let date = CalendarDate(text) else {
                    return .failure(CommandError("--last-leap-step needs a date such as -204-05-12 or 2026-12-06T18:30"))
                }
                options.lastLeapStep = date
            case "--moon-phase":
                guard let text = rest.popFirst(), let phase = moonPhase(text, sunDistance: nil) else {
                    return .failure(CommandError("--moon-phase needs differential or carman-di-cocco"))
                }
                options.moonPhase = phase
            case "--calendar-ring":
                guard let text = rest.popFirst(), let kind = calendarRing(text) else {
                    return .failure(CommandError("--calendar-ring needs 365 or 354"))
                }
                options.calendarRing = kind
            case "--planet-calibration":
                guard let text = rest.popFirst(), let calibration = planetCalibration(text) else {
                    return .failure(CommandError("--planet-calibration needs whole-tooth or exact"))
                }
                options.planetCalibration = calibration
            case "--dragon-hand":
                guard let text = rest.popFirst(), let fitted = onOff(text) else {
                    return .failure(CommandError("--dragon-hand needs on or off"))
                }
                options.dragonHand = fitted
            case "--moon-cylinder":
                guard let text = rest.popFirst(), let cylinder = moonCylinder(text) else {
                    return .failure(CommandError("--moon-cylinder needs 2021 or wright"))
                }
                options.moonCylinder = cylinder
            case "--knob":
                guard let text = rest.popFirst(), let material = knobMaterial(text) else {
                    return .failure(CommandError("--knob needs wood or bronze"))
                }
                options.knob = material
            case "--anchor":
                // `faithful` too, so a launch can undo a re-anchoring the window saved (step 12).
                guard let text = rest.popFirst(), text == "faithful" || CalendarDate(text) != nil else {
                    return .failure(CommandError("--anchor needs faithful or a date such as 2026-12-06 or -100-03-21T12:00"))
                }
                if let date = CalendarDate(text), let refusal = Anchoring.refusal(for: date) { return .failure(refusal) }
                options.anchor = CalendarDate(text)
            case "--sun-distance":
                guard let text = rest.popFirst(), let distance = sunDistance(text) else {
                    return .failure(CommandError("--sun-distance needs a whole number from \(ReconstructionOptions.sunDistanceRangeText)"))
                }
                givenSunDistance = distance
            case "--size":
                let parts = rest.popFirst()?.split(separator: "x") ?? []
                guard parts.count == 2, let w = Int(parts[0]), let h = Int(parts[1]),
                      (1...16_384).contains(w), (1...16_384).contains(h) else {
                    return .failure(CommandError("--size needs <width>x<height>, each 1 to 16384"))
                }
                size = (w, h)
                givenSize = (w, h)
            default:
                return .failure(CommandError("unknown option \(argument)"))
            }
        }
        // Options the action wouldn't use are refused, not ignored, so none seems to take effect.
        // `--connections` uses only the options that change what is drawn or how it is joined.
        let connectionOptions: Set = ["--connections", "--moon-phase", "--sun-distance", "--calendar-ring", "--dragon-hand", "--moon-cylinder"]
        if connections, let option = arguments.first(where: { $0.hasPrefix("--") && !connectionOptions.contains($0) }) {
            return .failure(CommandError("\(option) isn't for --connections, which takes only --moon-phase, --sun-distance, --calendar-ring, --dragon-hand and --moon-cylinder"))
        }
        // `--train` with `--render` or `--video` draws it; on its own it prints it, and then takes
        // only the options that change which parts there are, as `--connections` does.
        let printsTrain = givenTrain && render == nil && video == nil && layout == nil
        if printsTrain {
            if let option = arguments.first(where: { $0.hasPrefix("--") && !connectionOptions.subtracting(["--connections"]).union(["--train"]).contains($0) }) {
                return .failure(CommandError("\(option) isn't for --train on its own, which prints the train and takes only --moon-phase, --sun-distance, --calendar-ring, --dragon-hand and --moon-cylinder; draw it with --render or --video"))
            }
            guard options.train != nil else { return .failure(CommandError("--train all prints nothing: name one output, or draw every part with --render")) }
        }
        // `--video` refuses the window's options with a message of its own, below.
        let opensNoWindow = render != nil || readout || glyphs || layout != nil
        if opensNoWindow && options.run != nil {
            return .failure(CommandError("--run is for the window only"))
        }
        if opensNoWindow, let drawer = options.drawer {
            return .failure(CommandError("--\(drawer.rawValue) is for the window only"))
        }
        if (opensNoWindow || video != nil) && arguments.contains("--b1") {
            return .failure(CommandError("--b1 is for the window only: the readings card"))
        }
        if opensNoWindow && !options.bar {
            return .failure(CommandError("--no-bar is for the window only"))
        }
        if (opensNoWindow || video != nil) && !options.savedSettings {
            return .failure(CommandError("--defaults is for the window only: the others never use saved settings"))
        }
        if render == nil && video == nil && arguments.contains("--size") {
            return .failure(CommandError("--size is for --render and --video only"))
        }
        if render == nil && video == nil && arguments.contains("--parts") {
            return .failure(CommandError("--parts is for --render and --video; a window takes the parts command over --control"))
        }
        if render == nil && video == nil && arguments.contains("--explode") {
            return .failure(CommandError("--explode is for --render and --video"))
        }
        if render != nil, let ramp = movie.explode, ramp.from != ramp.to {
            return .failure(CommandError("--explode <from>:<to> is for --video: a picture takes one amount"))
        }
        if render == nil && video == nil, let option = ["--cutaway", "--cut-angle", "--cut-open"].first(where: arguments.contains) {
            return .failure(CommandError("\(option) is for --render and --video"))
        }
        if !arguments.contains("--cutaway"), let option = ["--cut-angle", "--cut-open"].first(where: arguments.contains) {
            return .failure(CommandError("\(option) needs --cutaway half or quarter"))
        }
        if render != nil, let ramp = movie.cutOpen, ramp.from != ramp.to {
            return .failure(CommandError("--cut-open <from>:<to> is for --video: a picture takes one amount"))
        }
        if movie.cutaway != nil {
            movie.cutOpen = movie.cutOpen ?? .still(1)
            options.cutaway = movie.cutaway!
            options.cutaway.open = movie.cutOpen!.from
        }
        if video == nil, let option = ["--from", "--to", "--duration", "--fps", "--format", "--orbit", "--caption"]
            .first(where: arguments.contains) {
            return .failure(CommandError("\(option) is for --video only"))
        }
        if video != nil {
            if options.run != nil || options.drawer != nil || !options.bar {
                return .failure(CommandError("--run, --views, --settings and --no-bar are for the window only"))
            }
            if options.date != nil {
                return .failure(CommandError("--video takes --from and --to, not --date"))
            }
            guard from != nil, to != nil else {
                return .failure(CommandError("--video needs --from <date> and --to <date>"))
            }
        }
        if (readout || glyphs) && arguments.contains("--credit") {
            return .failure(CommandError("--credit is for pictures: --render, --video, --layout, and the window's capture"))
        }
        if (readout || glyphs) && arguments.contains("--view") {
            return .failure(CommandError("--readout and --glyphs have no view"))
        }
        if layout != nil && arguments.contains("--view") {
            return .failure(CommandError("--layout picks its face with --face, not --view"))
        }
        if (readout || glyphs || layout != nil) && arguments.contains("--plates") {
            return .failure(CommandError("--plates is for the window, --render and --video"))
        }
        if readout || glyphs || layout != nil, let option = ["--colors", "--hypothetical", "--labels", "--lettering", "--occlusion", "--shadows", "--finishes", "--age"].first(where: arguments.contains) {
            return .failure(CommandError("\(option) is for the window, --render and --video"))
        }
        if (readout || glyphs || layout != nil) && arguments.contains("--moon-cylinder") {
            return .failure(CommandError("--moon-cylinder is for the window, --render, --video, --connections and --train on its own"))
        }
        if (readout || glyphs || layout != nil) && arguments.contains("--knob") {
            return .failure(CommandError("--knob is for the window, --render and --video"))
        }
        if (glyphs || layout != nil) && arguments.contains("--pointer-reset") {
            return .failure(CommandError("--pointer-reset is for the window, --render, --video and --readout"))
        }
        // A train's drawing takes the options that change which parts there are, as `--train` on its own does.
        let layoutTakes: Set = givenTrain ? ["--moon-phase", "--calendar-ring", "--dragon-hand"] : []
        if glyphs || layout != nil, let option = ["--leap-step", "--moon-phase", "--calendar-ring", "--planet-calibration",
                                                  "--dragon-hand", "--anchor"].first(where: { arguments.contains($0) && (glyphs || !layoutTakes.contains($0)) }) {
            return .failure(CommandError("\(option) is for the window, --render, --video and --readout"))
        }
        if options.lastLeapStep != nil && !options.manualLeapStep {
            return .failure(CommandError("--last-leap-step needs --leap-step manual"))
        }
        if let givenSunDistance {
            guard options.moonPhase != .differential else {
                return .failure(CommandError("--sun-distance needs --moon-phase carman-di-cocco"))
            }
            options.moonPhase = .carmanDiCocco(sunDistanceInMoonDistances: givenSunDistance)
        }
        if options.lastReset != nil && !options.manualPointerReset {
            return .failure(CommandError("--last-reset needs --pointer-reset manual"))
        }
        if layout == nil && arguments.contains("--face") {
            return .failure(CommandError("--face is for --layout only"))
        }
        if layout != nil && givenTrain {
            if arguments.contains("--face") {
                return .failure(CommandError("--layout --train picks the face from the train: leave out --face"))
            }
            guard options.train != nil else { return .failure(CommandError("--layout --train needs one output, not all")) }
        }
        if arguments.contains("--guide") && render == nil && video == nil {
            return .failure(CommandError("--guide is for --render and --video; in the window, the Guide drawer or the guide command"))
        }
        // A card turns the picture to its dial's face, as picking it in the window does; apart or
        // cut at any frame, at Explode's angle, towards the crank unless the cut opens away from
        // it, as the window's `guide` command turns it (`Viewer`).
        if options.view == nil, let face = options.guide?.face {
            options.view = face == .front ? .front : .back
            func reaches(_ ramp: Ramp?) -> Bool { max(ramp?.from ?? 0, ramp?.to ?? 0) > 0 }
            let cut = movie.cutaway.flatMap { reaches(movie.cutOpen) ? $0 : nil }
            if reaches(movie.explode) || cut != nil {
                options.guideTurnsTowardsCrank = cut.map { sin($0.angle * .pi / 180) >= -1e-9 } ?? true
            }
        }
        let actions = [render != nil, video != nil, readout, glyphs, layout != nil, control != nil, connections, printsTrain].filter { $0 }.count
        guard actions <= 1 else {
            return .failure(CommandError("--render, --video, --readout, --glyphs, --layout, --connections, --train on its own and --control can't be combined"))
        }
        if let train = options.train, !train.isFitted(options.reconstruction(at: Epoch.moment)) {
            return .failure(CommandError("the nodes' train needs the Dragon Hand fitted: --dragon-hand on"))
        }
        if let video, let from, let to {
            movie.path = video
            movie.from = from.moment
            movie.to = to.moment
            movie.camera = options.camera
            (movie.width, movie.height) = givenSize ?? Movie.defaultSize
            if let problem = movie.problem { return .failure(problem) }
            // Manual settings count as set right at the movie's start, as `--render`'s at its date.
            options.date = from
            options.action = .video(movie)
        } else if let render {
            options.action = .render(path: render, width: size.width, height: size.height)
        } else if readout {
            options.action = .readout
        } else if glyphs {
            options.action = .glyphs
        } else if connections {
            options.action = .connections
        } else if printsTrain, let train = options.train {
            options.action = .train(train)
        } else if let layout {
            options.action = .layout(path: layout, face: face)
        } else {
            options.action = .window(controlPath: control.map { $0 ?? ControlChannel.defaultPath })
        }
        return .success(options)
    }

    /// The moment asked for, or now.
    var moment: Moment {
        date?.moment ?? Moment(Date())
    }

    /// The reconstruction options asked for, to show at `moment` (manual counts as reset then
    /// without `--last-reset`).
    func reconstruction(at moment: Moment) -> ReconstructionOptions {
        ReconstructionOptions(pointerReset: manualPointerReset ? .manual(lastReset: lastReset?.moment ?? moment) : .automatic,
                              leapStep: manualLeapStep ? .manual(lastStep: lastLeapStep?.moment ?? moment) : .automatic,
                              moonPhase: moonPhase, calendarRing: calendarRing,
                              planetCalibration: planetCalibration, dragonHand: dragonHand, moonCylinder: moonCylinder, knob: knob,
                              time: anchor.map { .reanchored(Anchoring.reanchor(at: $0.moment)) } ?? .faithful)
    }

    /// `whole-tooth` or `exact`; anything else nil. For `--planet-calibration` and the
    /// `planet-calibration` command.
    static func planetCalibration(_ text: String) -> ReconstructionOptions.PlanetCalibration? {
        switch text {
        case "whole-tooth": .wholeTooth
        case "exact": .exact
        default: nil
        }
    }

    /// `2021` or `wright`; anything else nil. For `--moon-cylinder` and the `moon-cylinder` command.
    static func moonCylinder(_ text: String) -> ReconstructionOptions.MoonCylinder? {
        switch text {
        case "2021": .rodOnFront
        case "wright": .arborBehind
        default: nil
        }
    }

    /// `wood` or `bronze`; anything else nil. For `--knob` and the `knob` command.
    static func knobMaterial(_ text: String) -> ReconstructionOptions.KnobMaterial? {
        switch text {
        case "wood": .wood
        case "bronze": .bronze
        default: nil
        }
    }

    /// `on` → true, `off` → false, anything else nil. For `--dragon-hand`, `--caption` and their
    /// commands.
    static func onOff(_ text: String) -> Bool? {
        switch text {
        case "on": true
        case "off": false
        default: nil
        }
    }

    /// `shown` true, `hidden` false; anything else nil. For `--hypothetical` and the `hypothetical` command.
    static func shownHidden(_ text: String) -> Bool? {
        switch text {
        case "shown": true
        case "hidden": false
        default: nil
        }
    }

    /// `365` or `354`; anything else nil. For `--calendar-ring` and the `calendar-ring` command.
    static func calendarRing(_ text: String) -> ReconstructionOptions.CalendarRingKind? {
        switch text {
        case "365": .egyptian365
        case "354": .lunar354
        default: nil
        }
    }

    /// `differential`, or `carman-di-cocco` with the Sun `sunDistance` Moon distances away
    /// (Aristarchus's 19 if nil); anything else nil. For `--moon-phase` and the `moon-phase` command.
    static func moonPhase(_ text: String, sunDistance: Fraction?) -> ReconstructionOptions.MoonPhase? {
        switch text {
        case "differential": .differential
        case "carman-di-cocco":
            .carmanDiCocco(sunDistanceInMoonDistances: sunDistance ?? ReconstructionOptions.aristarchusDistanceRatio)
        default: nil
        }
    }

    /// A whole number from 2 to 1000, or nil. The Sun must be farther than the Moon for the
    /// pin-and-slot to work; the ancient ratios run from about 5 (Eratosthenes) to 19
    /// (Aristarchus) [CDC2016 §3].
    static func sunDistance(_ text: String) -> Fraction? {
        guard let value = Int(text), ReconstructionOptions.sunDistanceRange.contains(value) else { return nil }
        return Fraction(value)
    }

    /// `auto` → false, `manual` → true, anything else nil; for `--pointer-reset` and the
    /// `pointer-reset` command.
    static func pointerReset(_ text: String) -> Bool? {
        switch text {
        case "auto": false
        case "manual": true
        default: nil
        }
    }
}
