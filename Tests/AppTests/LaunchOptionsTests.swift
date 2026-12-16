import Testing
@testable import AntikytheraApp
import Scene
import Mechanism

/// The command line: which action it asks for, and the mistakes it refuses rather than guessing.
@Suite struct LaunchOptionsTests {
    func parse(_ line: String) -> LaunchOptions? {
        try? LaunchOptions.parse(line.split(separator: " ").map(String.init)).get()
    }

    @Test func renderTakesItsSizeDateAndView() throws {
        let options = try #require(parse("--render out.png --size 640x400 --date -204-05-12 --view back"))
        #expect(options.action == .render(path: "out.png", width: 640, height: 400))
        #expect(options.date?.year == -204)
        #expect(options.view == .back)
        #expect(parse("--render out.png --view side")?.view == .side)
    }

    /// `--control` alone uses the default socket; followed by another option it still does, and
    /// doesn't take that option for a path.
    @Test func controlTakesAnOptionalPath() {
        #expect(parse("--control")?.action == .window(controlPath: ControlChannel.defaultPath))
        #expect(parse("--control --view back")?.action == .window(controlPath: ControlChannel.defaultPath))
        #expect(parse("--control /tmp/x.sock")?.action == .window(controlPath: "/tmp/x.sock"))
        #expect(parse("")?.action == .window(controlPath: nil))
    }

    /// `--version` prints the version and credits and does nothing else, so it stands alone; so
    /// does `--design-manifest`.
    @Test func versionStandsAlone() {
        #expect(parse("--version")?.action == .version)
        #expect(parse("--version --readout") == nil)
        #expect(parse("--date -204-05-12 --version") == nil)
        #expect(AboutPanel.text.hasPrefix("Antikythera \(AboutPanel.version)\n"))
        // So does `--design-manifest`: a date or setting would make it describe another model
        // than the lock's (step 53).
        #expect(parse("--design-manifest")?.action == .designManifest)
        #expect(parse("--design-manifest --date -204-05-12") == nil)
        // Links are written out in the plain text, the GitHub one by its address alone.
        #expect(AboutPanel.text.contains("Scientific Reports 11:5821 (https://doi.org/10.1038/s41598-021-84310-w)"))
        #expect(AboutPanel.text.contains("\ngithub.com/dk-notice/antikythera\n"))
    }

    /// The credits name IJ2019's first author rightly (Paul Iversen), and the license line says
    /// the translations aren't MIT: each keeps its own license, as `LICENSE` ends by saying.
    @Test func creditsAndLicenseLine() {
        #expect(AboutPanel.text.contains("P. Iversen and A. Jones"))
        #expect(!AboutPanel.text.contains("A. Iversen"))
        #expect(AboutPanel.copyright.contains("Code: MIT License"))
        #expect(AboutPanel.copyright.contains("CC BY 4.0 (Iversen & Jones 2019)"))
        #expect(AboutPanel.copyright.contains("CC BY-NC 4.0 (Almagest 2016)"))
    }

    @Test func layoutTakesAFileAndADate() throws {
        let options = try #require(parse("--layout back.svg --date -204-08-25"))
        #expect(options.action == .layout(path: "back.svg", face: .back))
        #expect(options.date?.month == 8)
        #expect(parse("--layout front.svg --face front")?.action == .layout(path: "front.svg", face: .front))
    }

    /// `--pointer-reset manual` counts as reset at the date shown, unless `--last-reset` says
    /// when; automatic by default. Refused where nothing would use it.
    @Test func pointerResetTakesAModeAndALastReset() throws {
        let date = try #require(CalendarDate("-185-09-01"))
        #expect(try #require(parse("--readout")).reconstruction(at: date.moment) == .standard)
        let manual = try #require(parse("--readout --date -185-09-01 --pointer-reset manual"))
        #expect(manual.reconstruction(at: date.moment).pointerReset == .manual(lastReset: date.moment))
        let earlier = try #require(parse("--render x.png --pointer-reset manual --last-reset -204-08-25T12:00"))
        #expect(earlier.reconstruction(at: date.moment).pointerReset
                == .manual(lastReset: try #require(CalendarDate("-204-08-25T12:00")).moment))
        #expect(parse("--pointer-reset auto")?.reconstruction(at: date.moment) == .standard)
        for refused in ["--pointer-reset sometimes", "--pointer-reset", "--last-reset -204-08-25",
                        "--pointer-reset auto --last-reset -204-08-25", "--glyphs --pointer-reset manual",
                        "--layout x.svg --pointer-reset manual", "--pointer-reset manual --last-reset soon"] {
            #expect(parse(refused) == nil, "\(refused)")
        }
    }

    /// The leap step and the Moon phase setting reach the options value, for the window,
    /// `--render` (since step 6b draws the ring and the phase sphere) and `--readout`.
    @Test func leapStepAndMoonPhaseTakeTheirSettings() throws {
        let date = try #require(CalendarDate("-185-09-01"))
        let manual = try #require(parse("--readout --date -185-09-01 --leap-step manual"))
        #expect(manual.reconstruction(at: date.moment).leapStep == .manual(lastStep: date.moment))
        let earlier = try #require(parse("--leap-step manual --last-leap-step -204-08-25T12:00"))
        #expect(earlier.reconstruction(at: date.moment).leapStep
                == .manual(lastStep: try #require(CalendarDate("-204-08-25T12:00")).moment))
        #expect(try #require(parse("--readout --moon-phase carman-di-cocco")).reconstruction(at: date.moment).moonPhase
                == .carmanDiCocco(sunDistanceInMoonDistances: Fraction(19)))
        #expect(try #require(parse("--readout --moon-phase carman-di-cocco --sun-distance 9")).reconstruction(at: date.moment).moonPhase
                == .carmanDiCocco(sunDistanceInMoonDistances: Fraction(9)))
        #expect(parse("--moon-phase differential --leap-step auto")?.reconstruction(at: date.moment) == .standard)
        let render = try #require(parse("--render x.png --date -185-09-01 --leap-step manual --moon-phase carman-di-cocco"))
        #expect(render.reconstruction(at: date.moment) == ReconstructionOptions(
            leapStep: .manual(lastStep: date.moment), moonPhase: .carmanDiCocco(sunDistanceInMoonDistances: Fraction(19))))
        #expect(try #require(parse("--readout --calendar-ring 354")).reconstruction(at: date.moment).calendarRing == .lunar354)
        #expect(parse("--calendar-ring 365")?.reconstruction(at: date.moment) == .standard)
        let planets = try #require(parse("--readout --planet-calibration exact --dragon-hand off"))
        #expect(planets.reconstruction(at: date.moment) == ReconstructionOptions(planetCalibration: .exact, dragonHand: false))
        #expect(parse("--planet-calibration whole-tooth --dragon-hand on")?.reconstruction(at: date.moment) == .standard)
        let drawn = try #require(parse("--render x.png --planet-calibration exact --dragon-hand off"))
        #expect(drawn.reconstruction(at: date.moment) == ReconstructionOptions(planetCalibration: .exact, dragonHand: false))
        let cylinder = try #require(parse("--render x.png --moon-cylinder wright"))
        #expect(cylinder.reconstruction(at: date.moment) == ReconstructionOptions(moonCylinder: .arborBehind))
        #expect(parse("--moon-cylinder 2021")?.reconstruction(at: date.moment) == .standard)
        #expect(parse("--connections --moon-cylinder wright") != nil)
        let anchored = try #require(parse("--readout --anchor 2026-12-07T12:00"))
        #expect(anchored.reconstruction(at: date.moment).reanchor?.moment == CalendarDate(year: 2026, month: 12, day: 7, hour: 12, minute: 0)!.moment)
        #expect(try #require(parse("--render x.png --anchor -100-03-21")).reconstruction(at: date.moment).reanchor != nil)
        #expect(parse("--readout")?.reconstruction(at: date.moment).time == .faithful)
        // Anchors only where ModernSky's formulas hold, 3000 BC to AD 3000 (`Anchoring.years`).
        #expect(parse("--readout --anchor -2999-01-01")?.anchor != nil)
        #expect(parse("--readout --anchor 3000-12-31")?.anchor != nil)
        for refused in ["--anchor -3000-12-31", "--anchor 3001-01-01", "--anchor 999999-01-01",
                        "--anchor", "--anchor soon", "--glyphs --anchor 2026-12-07", "--layout x.svg --anchor 2026-12-07",
                        "--planet-calibration", "--planet-calibration rounded", "--dragon-hand yes",
                        "--moon-cylinder", "--moon-cylinder 2006", "--readout --moon-cylinder wright", "--glyphs --moon-cylinder wright",
                        "--glyphs --dragon-hand on", "--layout x.svg --planet-calibration exact",
                        "--calendar-ring", "--calendar-ring 360", "--glyphs --calendar-ring 354", "--layout x.svg --calendar-ring 354",
                        "--leap-step sometimes", "--last-leap-step -204-08-25", "--leap-step auto --last-leap-step -204-08-25",
                        "--glyphs --leap-step manual", "--layout x.svg --moon-phase differential",
                        "--moon-phase wright", "--sun-distance 19", "--moon-phase differential --sun-distance 19",
                        "--moon-phase carman-di-cocco --sun-distance 1", "--moon-phase carman-di-cocco --sun-distance 18.5"] {
            #expect(parse(refused) == nil, "\(refused)")
        }
    }

    @Test func glyphsTakesADate() throws {
        let options = try #require(parse("--glyphs --date -194-05-21"))
        #expect(options.action == .glyphs)
        #expect(options.date?.year == -194)
    }

    /// All four plates (the two that carry the dials, the Circular Plate and the Main Plate), the
    /// ring display and the case are drawn unless the list says otherwise; the covers only when
    /// it names them (step 23b).
    @Test func allPlatesAreShownUnlessListed() throws {
        #expect(try #require(parse("--render a.png")).plates == [.back, .front, .circular, .display, .main, .woodenCase, .earthDome, .moonCylinder])
        #expect(try #require(parse("--render a.png --plates case")).plates == [.woodenCase])
        #expect(try #require(parse("--render a.png --plates front-cover,back-cover")).plates == [.frontCover, .backCover])
        #expect(try #require(parse("--render a.png --plates back,display")).plates == [.back, .display])
        #expect(try #require(parse("--render a.png --plates front,circular")).plates == [.front, .circular])
        #expect(try #require(parse("--render a.png --plates front,back")).plates == [.front, .back])
        #expect(try #require(parse("--plates back")).plates == [.back])
        #expect(try #require(parse("--plates none")).plates == [])
    }

    /// The evidence view is the standard one, all bronze (owner, 2026-12-14), unless asked for, for
    /// the window, `--render` and `--video` alike.
    @Test func evidenceViewIsOffUnlessAskedFor() throws {
        #expect(try #require(parse("--render a.png")).evidence == .standard)
        #expect(try #require(parse("--render a.png --colors evidence")).evidence == EvidenceView(colors: .evidence))
        #expect(try #require(parse("--hypothetical hidden")).evidence == EvidenceView(hidesHypothetical: true))
        #expect(try #require(parse("--video a.mp4 --from -204-05-12 --to -204-06-12 --colors evidence --hypothetical hidden")).evidence
                == EvidenceView(colors: .evidence, hidesHypothetical: true))
        #expect(try #require(parse("--colors bronze --hypothetical shown")).evidence == .standard)
        #expect(try #require(parse("--render a.png --colors marked")).evidence == EvidenceView(colors: .marked))
        #expect(try #require(parse("--render a.png --colors bronze")).evidence == EvidenceView(colors: .bronze))
    }

    /// Every usage text names every plate, the dome among them (step 55): the lists are built from
    /// `Plate.allCases`, so a new plate can't be left out of them.
    @Test func usageNamesEveryPlate() throws {
        // Each text's list after "plates ", read back up to "|none", names exactly the plates.
        for usage in [LaunchOptions.usage, ControlCommand.usage] {
            let list = try #require(usage.range(of: "plates ").map { usage[$0.upperBound...] })
            let names = try #require(list.range(of: "|none").map { list[..<$0.lowerBound] })
            #expect(Set(names.split(separator: ",").map(String.init)) == Set(Plate.allCases.map(\.rawValue)))
        }
    }

    /// The dials' words are Greek unless English is asked for, for the window, `--render` and
    /// `--video` alike (step 27h).
    @Test func letteringIsGreekUnlessAskedFor() throws {
        #expect(try #require(parse("--render a.png")).lettering == .greek)
        #expect(try #require(parse("--render a.png --lettering english")).lettering == .english)
        #expect(try #require(parse("--lettering english")).lettering == .english)
        #expect(try #require(parse("--video a.mp4 --from -204-05-12 --to -204-06-12 --lettering english")).lettering == .english)
        #expect(try #require(parse("--lettering greek")).lettering == .greek)
    }

    /// Gear labels are off unless asked for, for the window, `--render` and `--video` alike.
    @Test func labelsAreOffUnlessAskedFor() throws {
        #expect(try #require(parse("--render a.png")).labels == false)
        #expect(try #require(parse("--render a.png --labels on")).labels)
        #expect(try #require(parse("--labels on")).labels)
        #expect(try #require(parse("--video a.mp4 --from -204-05-12 --to -204-06-12 --labels on")).labels)
        #expect(try #require(parse("--labels off")).labels == false)
    }

    /// Ambient occlusion is on unless turned off (step 59), for the window, `--render` and `--video` alike.
    @Test func occlusionIsOnUnlessTurnedOff() throws {
        #expect(try #require(parse("--render a.png")).occlusion)
        #expect(try #require(parse("--render a.png --occlusion off")).occlusion == false)
        #expect(try #require(parse("--occlusion off")).occlusion == false)
        #expect(try #require(parse("--video a.mp4 --from -204-05-12 --to -204-06-12 --occlusion off")).occlusion == false)
        #expect(try #require(parse("--occlusion on")).occlusion)
    }

    /// Shadows are on unless turned off (step 60), for the window, `--render` and `--video` alike,
    /// and apart from the occlusion.
    @Test func shadowsAreOnUnlessTurnedOff() throws {
        #expect(try #require(parse("--render a.png")).shadows)
        #expect(try #require(parse("--render a.png --shadows off")).shadows == false)
        #expect(try #require(parse("--render a.png --shadows off")).occlusion)
        #expect(try #require(parse("--shadows off")).shadows == false)
        #expect(try #require(parse("--video a.mp4 --from -204-05-12 --to -204-06-12 --shadows off")).shadows == false)
        #expect(try #require(parse("--shadows on")).shadows)
    }

    /// Finishes are on unless turned off (step 62), for the window, `--render` and `--video`
    /// alike, and apart from the light.
    @Test func finishesAreOnUnlessTurnedOff() throws {
        #expect(try #require(parse("--render a.png")).finishes)
        #expect(try #require(parse("--render a.png --finishes off")).finishes == false)
        #expect(try #require(parse("--render a.png --finishes off")).shadows)
        #expect(try #require(parse("--finishes off")).finishes == false)
        #expect(try #require(parse("--video a.mp4 --from -204-05-12 --to -204-06-12 --finishes off")).finishes == false)
        #expect(try #require(parse("--finishes on")).finishes)
    }

    /// The bronze is used unless another age is chosen (step 63; used the default, owner,
    /// 2026-12-13), for the window, `--render` and `--video` alike.
    @Test func ageIsUsedUnlessChosen() throws {
        #expect(try #require(parse("--render a.png")).age == .used)
        #expect(try #require(parse("--render a.png --age toned")).age == .toned)
        #expect(try #require(parse("--age polished")).age == .polished)
        #expect(try #require(parse("--video a.mp4 --from -204-05-12 --to -204-06-12 --age used")).age == .used)
    }

    @Test func refusesWhatItCantDo() {
        for line in ["--render", "--render a.png --readout", "--readout --control", "--date 2026-02-30",
                     "--view top", "--render a.png --size 0x10", "--render a.png --size 640", "--frobnicate",
                     "--size 640x400", "--readout --view back",
                     "--layout", "--layout a.svg --readout", "--layout a.svg --view front",
                     "--layout a.svg --face side", "--layout a.svg --face", "--readout --face front",
                     "--plates side", "--plates", "--plates front,side", "--plates front,", "--readout --plates back",
                     "--layout a.svg --plates back", "--glyphs --readout", "--glyphs --view back",
                     "--glyphs --plates back", "--colors", "--colors maybe", "--evidence on", "--hypothetical off",
                     "--readout --colors evidence", "--glyphs --hypothetical hidden", "--layout a.svg --colors evidence",
                     "--labels", "--labels maybe", "--readout --labels on", "--layout a.svg --labels on",
                     "--connections --labels on", "--train moon --labels on",
                     "--lettering", "--lettering latin", "--readout --lettering english", "--layout a.svg --lettering english",
                     "--glyphs --lettering english", "--occlusion", "--occlusion maybe", "--readout --occlusion off",
                     "--layout a.svg --occlusion off", "--shadows", "--shadows maybe", "--readout --shadows off",
                     "--finishes", "--finishes maybe", "--readout --finishes off",
                     "--age", "--age old", "--readout --age used"] {
            #expect(parse(line) == nil, "\(line)")
        }
    }

    /// `--run`, `--settings` and `--no-bar` are for the window only. `--date` takes only the command-line
    /// form: given at launch, the historians' form stopped the window opening (step 8a).
    /// A drawer open at launch and b1's angle on the readings card are the window's alone (step 79d).
    @Test func drawersAndB1AreForTheWindowOnly() throws {
        #expect(parse("--views")?.drawer == .views)
        #expect(parse("")?.drawer == nil)
        #expect(parse("--views --settings") == nil)
        #expect(parse("--render x.png --views") == nil)
        #expect(parse("--b1 on")?.b1 == true)
        #expect(parse("")?.b1 == false)
        #expect(parse("--b1 maybe") == nil)
        #expect(parse("--render x.png --b1 on") == nil)
        #expect(parse("--video x.mp4 --from -204-05-12 --to -204-06-12 --b1 on") == nil)
    }

    @Test func runIsForTheWindowAndDateTakesThePlainForm() throws {
        #expect(parse("--run -1/24")?.run == Fraction(-1, 24))
        #expect(parse("--run 0") == nil)
        #expect(parse("--readout --run 1") == nil)
        #expect(parse("--render out.png --run 1") == nil)
        #expect(parse("--settings")?.drawer == .settings)
        #expect(parse("--readout --settings") == nil)
        #expect(parse("")?.bar == true)
        #expect(parse("--no-bar")?.bar == false)
        #expect(parse("--render x.png --no-bar") == nil)
        #expect(parse("--video x.mp4 --from -204-05-12 --to -204-06-12 --no-bar") == nil)
        #expect((try? LaunchOptions.parse(["--date", "205 BC May 12 13:21"]).get()) == nil)
    }

    /// `--video` takes its dates, length, rate, format, size, view, orbit and caption; without
    /// them, 10 seconds of 1920x1080 H.264 at 30 a second with the caption.
    @Test func videoTakesItsDatesAndSettings() throws {
        let plain = try #require(parse("--video out.mp4 --from -204-05-12 --to -203-05-12"))
        guard case .video(let movie) = plain.action else { Issue.record("not a video"); return }
        #expect(movie.from == CalendarDate("-204-05-12")!.moment && movie.to == CalendarDate("-203-05-12")!.moment)
        #expect(movie.frameCount == 300 && movie.width == 1920 && movie.height == 1080)
        #expect(movie.format == .h264 && movie.caption && movie.orbit == Fraction(0))
        // Manual settings count as set right at the movie's start.
        #expect(plain.date == CalendarDate("-204-05-12"))

        let full = try #require(parse("--video f --from -204-05-12 --to -150-05-12 --duration 2.5 --fps 24 --format png --size 640x401 --view back --orbit -1/2 --caption off"))
        guard case .video(let other) = full.action else { Issue.record("not a video"); return }
        #expect(other.frameCount == 60 && other.format == .png && other.width == 640 && other.height == 401)
        #expect(other.camera == OrbitCamera(.back) && other.orbit == Fraction(-1, 2) && !other.caption)
    }

    /// Movies it can't make are refused with the reason, before any frame is drawn.
    @Test func videoRefusesWhatItCantMake() {
        for line in ["--video out.mp4 --from -204-05-12",                                    // no end
                     "--video out.mp4 --from -204-05-12 --to -204-05-12",                    // no range
                     "--video out.mp4 --date -204-05-12 --from -204-05-12 --to -203-05-12",  // --date
                     "--video out.mp4 --from -204-05-12 --to -203-05-12 --size 641x400",     // odd for H.264
                     "--video out.png --from -204-05-12 --to -203-05-12 --format png",       // a folder, not a file
                     "--video out.mp4 --from -204-05-12 --to -203-05-12 --format prores",    // ProRes is .mov
                     "--video out.mp4 --from -204-05-12 --to -203-05-12 --duration 0",
                     "--video out.mp4 --from -204-05-12 --to -203-05-12 --run 1",
                     "--render out.png --from -204-05-12",                                   // --video's option
                     "--video out.mp4 --render x.png --from -204-05-12 --to -203-05-12"] {
            #expect(parse(line) == nil, "\(line)")
        }
        #expect(parse("--video out.mov --from -204-05-12 --to -203-05-12 --format prores") != nil)
    }
}
