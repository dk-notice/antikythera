import Foundation
import Testing
@testable import AntikytheraApp
import Mechanism
import Scene
import Renderer

/// The control channel end to end: a real socket, commands sent as `scripts/control.sh` sends
/// them, run by the same `Viewer` a window uses.
@MainActor @Suite(.serialized) struct ControlChannelTests {
    /// Sends one line and returns everything the channel writes back before it closes; with
    /// `hangUp`, closes without waiting for the reply.
    nonisolated static func send(_ line: String, hangUp: Bool = false, to path: String) async throws -> String {
        try await Task.detached {
            let fd = socket(AF_UNIX, SOCK_STREAM, 0)
            guard fd >= 0 else { throw CommandError("socket") }
            defer { close(fd) }
            var address = sockaddr_un()
            address.sun_family = sa_family_t(AF_UNIX)
            withUnsafeMutableBytes(of: &address.sun_path) { buffer in
                buffer.copyBytes(from: path.utf8)
                buffer[path.utf8.count] = 0
            }
            let connected = withUnsafePointer(to: &address) {
                $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {
                    connect(fd, $0, socklen_t(MemoryLayout<sockaddr_un>.size))
                }
            }
            guard connected == 0 else { throw CommandError("connect: \(String(cString: strerror(errno)))") }
            let bytes = Array((line + "\n").utf8)
            _ = bytes.withUnsafeBytes { write(fd, $0.baseAddress, $0.count) }
            if hangUp { return "" }
            var reply: [UInt8] = []
            var buffer = [UInt8](repeating: 0, count: 4096)
            while true {
                let n = read(fd, &buffer, buffer.count)
                if n <= 0 { break }
                reply += buffer[..<n]
            }
            return String(decoding: reply, as: UTF8.self)
        }.value
    }

    /// The default socket is in this user's own temporary folder, which no other user can open,
    /// not the shared /tmp; its path fits a Unix socket's 103 bytes; and `scripts/control.sh`
    /// finds the same path through `getconf`.
    @Test func defaultSocketIsInTheUsersOwnTemporaryFolder() throws {
        let path = ControlChannel.defaultPath
        #expect(!path.hasPrefix("/tmp/") && !path.hasPrefix("/private/tmp/"))
        #expect(path.utf8.count <= 103)
        let folder = (path as NSString).deletingLastPathComponent
        let attributes = try FileManager.default.attributesOfItem(atPath: folder)
        #expect((attributes[.ownerAccountID] as? NSNumber)?.uint32Value == getuid())
        #expect(((attributes[.posixPermissions] as? NSNumber)?.intValue ?? 0o777) & 0o077 == 0)
        let getconf = Process(), output = Pipe()
        getconf.executableURL = URL(fileURLWithPath: "/usr/bin/getconf")
        getconf.arguments = ["DARWIN_USER_TEMP_DIR"]
        getconf.standardOutput = output
        try getconf.run()
        getconf.waitUntilExit()
        let fromScript = String(decoding: output.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
            .trimmingCharacters(in: .whitespacesAndNewlines) + "antikythera.sock"
        #expect(fromScript == path)
    }

    /// Set a date, read it back, turn to the back, capture a frame: the round trip a check of the
    /// running window makes.
    @Test func setsTheDateReadsItBackAndCapturesAFrame() async throws {
        let (renderer, scene) = try SharedScene.get()
        let viewer = Viewer(renderer: renderer, scene: scene,
                            moment: Epoch.moment, view: .front)
        viewer.drawableSize = (320, 200)
        let path = "/tmp/antikythera-test-\(getpid()).sock"
        let channel = try ControlChannel(path: path) { line in await viewer.respond(to: line) }
        defer { channel.close() }

        #expect(try await Self.send("date -204-08-11T20:51", to: path) == "date -0204-08-11 20:51:00\n")
        let readout = try await Self.send("readout", to: path)
        #expect(readout.contains("b1 angle: 106.5300° clockwise from the front"))
        // About Antikythera's command: the version and credits, as `--version` prints them.
        #expect(try await Self.send("about", to: path) == AboutPanel.text + "\n")
        #expect(try await Self.send("view back", to: path) == "view back\n")
        #expect(viewer.camera == OrbitCamera(.back))
        // Orbit and zoom, as dragging and scrolling do; held in range (pitch at most 90°).
        #expect(try await Self.send("camera 30 120 250", to: path) == "camera 30.00 90.00 250.0\n")
        #expect(abs(viewer.camera.yaw - .pi / 6) < 1e-12 && viewer.camera.distance == 250)
        // Panned, as shift-dragging does: the point looked at, in the reply too; a view recenters.
        #expect(try await Self.send("camera 0 20 200 0 -100 5", to: path) == "camera 0.00 20.00 200.0 at 0.0 -100.0 5.0\n")
        #expect(viewer.camera.target == [0, -100, 5])
        _ = try await Self.send("view back", to: path)
        #expect(viewer.camera.target == .zero)

        let image = FileManager.default.temporaryDirectory.appendingPathComponent("capture-\(getpid()).png")
        defer { try? FileManager.default.removeItem(at: image) }
        let captured = try await Self.send("capture \(image.path)", to: path)
        #expect(captured == "captured 320x200 to \(image.path)\n")
        #expect(FileManager.default.fileExists(atPath: image.path))
    }

    /// `step`, `now`, `run` and `stop`, as the control bar and its keys send them. Time is the
    /// test's own clock, moved by hand, so the moment a run reaches is exact.
    @Test func stepsRunsAndStops() async throws {
        let (renderer, scene) = try SharedScene.get()
        let viewer = Viewer(renderer: renderer, scene: scene,
                            moment: Epoch.moment, view: .front)
        var time = ContinuousClock.now
        viewer.clock = { time }
        let path = "/tmp/antikythera-test-run-\(getpid()).sock"
        let channel = try ControlChannel(path: path) { line in await viewer.respond(to: line) }
        defer { channel.close() }

        #expect(try await Self.send("step 1 day", to: path) == "date -0204-05-13 13:21:00\n")
        #expect(try await Self.send("step -1 month", to: path) == "date -0204-04-13 13:21:00\n")
        #expect(try await Self.send("step 205 years", to: path) == "date 0001-04-13 13:21:00\n")
        #expect(try await Self.send("date 205 BC May 12 13:21", to: path) == "date -0204-05-12 13:21:00\n")
        #expect(viewer.moment == Epoch.moment)

        // A day a second for 3 s, then 2 s more after a date change; then stopped, time stands still.
        #expect(try await Self.send("run 1", to: path) == "running 1 days a second from -0204-05-12 13:21:00\n")
        time += .seconds(3)
        #expect(try await Self.send("readout", to: path).contains("-0204-05-15 13:21:00"))
        _ = try await Self.send("date -100-01-01", to: path)
        time += .seconds(2)
        #expect(try await Self.send("stop", to: path) == "stopped at -0100-01-03 00:00:00\n")
        time += .seconds(5)
        #expect(try await Self.send("stop", to: path) == "not running; date -0100-01-03 00:00:00\n")

        // Running backwards past 4713 BC stops at its first day.
        _ = try await Self.send("date -4712-01-03", to: path)
        _ = try await Self.send("run -1", to: path)
        time += .seconds(10)
        viewer.advance()
        #expect(viewer.moment == ShownDates.earliest && viewer.running == nil)
        #expect(try await Self.send("step -1 day", to: path).hasPrefix("error: before -4712-01-01"))
        #expect(try await Self.send("step -1 year", to: path).hasPrefix("error"))
        #expect(viewer.moment == ShownDates.earliest)

        // Now: the clock's moment, to the second.
        let before = Moment(Date())
        _ = try await Self.send("now", to: path)
        #expect(!(viewer.moment < before) && !(Moment(Date()) < viewer.moment))

        // Epoch: exactly the moment the dials count from, and a run keeps running from there.
        #expect(try await Self.send("epoch", to: path) == "date \(CalendarDate(Epoch.moment))\n")
        #expect(viewer.moment == Epoch.moment)
        _ = try await Self.send("run 1", to: path)
        _ = try await Self.send("now", to: path)
        _ = try await Self.send("epoch", to: path)
        #expect(viewer.moment == Epoch.moment && viewer.running?.daysPerSecond == Fraction(1))
        _ = try await Self.send("stop", to: path)

        // Live (step 79c): now, then a second a second; any other move of the date ends it,
        // and Play's speed stays the last one picked.
        let liveFrom = Moment(Date())
        #expect(try await Self.send("live", to: path).hasPrefix("live from "))
        #expect(viewer.live && viewer.running?.daysPerSecond == Viewer.liveSpeed && !(viewer.moment < liveFrom))
        time += .seconds(90)
        viewer.advance()
        #expect(viewer.moment == viewer.running?.from.adding(days: Fraction(90, 86_400)))
        _ = try await Self.send("step 1 day", to: path)
        #expect(!viewer.live && viewer.running == nil && viewer.speed == Fraction(1))
        _ = try await Self.send("live", to: path)
        _ = try await Self.send("run 7", to: path)
        #expect(!viewer.live && viewer.running?.daysPerSecond == Fraction(7))
        _ = try await Self.send("live", to: path)
        _ = try await Self.send("stop", to: path)
        #expect(!viewer.live && viewer.running == nil)

        for bad in ["step 0 day", "step 1 week", "step day", "step 1.5 day", "run 0", "run fast", "run 4000", "stop now", "now please", "epoch 1", "live now"] {
            #expect(try await Self.send(bad, to: path).hasPrefix("error"), "\(bad)")
        }
    }

    /// `crank` turns the date by 17532/223 days a turn, exactly, either way, as the bar's knob
    /// does; `view side` looks at the crank face on.
    @Test func crankAndSideView() async throws {
        let (renderer, scene) = try SharedScene.get()
        let viewer = Viewer(renderer: renderer, scene: scene,
                            moment: Epoch.moment, view: .front)
        let path = "/tmp/antikythera-test-crank-\(getpid()).sock"
        let channel = try ControlChannel(path: path) { line in await viewer.respond(to: line) }
        defer { channel.close() }

        let oneTurn = Epoch.moment.adding(days: Fraction(17532, 223))
        #expect(try await Self.send("crank 1", to: path) == "date \(CalendarDate(oneTurn))\n")
        #expect(viewer.moment == oneTurn)
        #expect(try await Self.send("readout", to: path).contains("crank turns since epoch: 1.000000"))
        _ = try await Self.send("crank -1", to: path)
        #expect(viewer.moment == Epoch.moment)
        // A quarter turn, typed as a decimal or a fraction, then back by four quarters.
        _ = try await Self.send("crank 0.25", to: path)
        _ = try await Self.send("crank 1/4", to: path)
        #expect(viewer.moment == Epoch.moment.adding(days: Fraction(17532, 446)))
        _ = try await Self.send("crank -2/4", to: path)
        #expect(viewer.moment == Epoch.moment)
        // 223 turns are 48 years of 365¼ days: b1 back where it was.
        _ = try await Self.send("crank 223", to: path)
        #expect(viewer.moment == Epoch.moment.adding(days: Fraction(48 * 1461, 4)))
        #expect(MainDrive.angle(at: viewer.moment) == MainDrive.angle(at: Epoch.moment))

        // An odd fraction of a turn is rounded to the crank's grid, not carried into the moment,
        // so the readout and the scene don't overflow, even repeated (step 9b).
        _ = try await Self.send("date 2026-01-01", to: path)
        for odd in ["crank 1/999999999989", "crank 1/999999999989", "crank 1/99999989", "crank 1/7"] {
            #expect(try await Self.send(odd, to: path).hasPrefix("date 2026-01-"), "\(odd)")
            #expect(Crank.momentGrid % viewer.moment.julianDay.denominator == 0, "\(odd)")
            #expect(try await Self.send("readout", to: path).contains("saros: cell "))
            #expect(!viewer.currentScene().items.isEmpty)
        }
        // Near the latest date, where the moment's numerator is largest.
        _ = try await Self.send("date 999999-12-01", to: path)
        for odd in ["crank 1/999999999989", "crank -1/999999999989", "crank 1/7"] {
            #expect(try await Self.send(odd, to: path).hasPrefix("date 999999-12-"), "\(odd)")
            #expect(Crank.momentGrid % viewer.moment.julianDay.denominator == 0, "\(odd)")
            #expect(try await Self.send("readout", to: path).contains("saros: cell "))
            #expect(!viewer.currentScene().items.isEmpty)
        }

        #expect(try await Self.send("view side", to: path) == "view side\n")
        #expect(viewer.camera == OrbitCamera(.side))
        for bad in ["crank", "crank 0", "crank x", "crank 1.5.2", "crank 100001", "crank -100001", "crank 1 turn"] {
            #expect(try await Self.send(bad, to: path).hasPrefix("error"), "\(bad)")
        }
    }

    /// Dates run from 4713 BC to the end of AD 999,999, the range `CalendarDate` names: at both
    /// ends every reading and the whole scene are computed with every setting off its default (no
    /// overflow trap), and a date, step, crank or run past the latest is refused or stops there,
    /// as past the earliest (step 9b).
    @Test func computesAtBothEndsAndRefusesPastTheLatest() async throws {
        let (renderer, scene) = try SharedScene.get()
        let viewer = Viewer(renderer: renderer, scene: scene,
                            moment: Epoch.moment, view: .front)
        var time = ContinuousClock.now
        viewer.clock = { time }
        #expect(CalendarDate(ShownDates.latest).description == "999999-12-31 23:59:59")

        let offDefault = ReconstructionOptions(
            pointerReset: .manual(lastReset: Epoch.moment), leapStep: .manual(lastStep: Epoch.moment),
            moonPhase: .carmanDiCocco(sunDistanceInMoonDistances: Fraction(19)), calendarRing: .lunar354,
            planetCalibration: .exact, dragonHand: false)
        for end in [ShownDates.earliest, ShownDates.latest] {
            let anchored = ReconstructionOptions(time: .reanchored(Anchoring.reanchor(at: end)))
            for options in [ReconstructionOptions.standard, offDefault, anchored] {
                #expect(Readout.text(at: end, options: options).contains("saros: cell "))
                viewer.options = options
                _ = try viewer.perform(.date(CalendarDate(end)))
                #expect(!viewer.currentScene().items.isEmpty)
            }
        }

        viewer.options = .standard
        let path = "/tmp/antikythera-test-range-\(getpid()).sock"
        let channel = try ControlChannel(path: path) { line in await viewer.respond(to: line) }
        defer { channel.close() }
        #expect(try await Self.send("date 999999-12-31T23:59:59", to: path) == "date 999999-12-31 23:59:59\n")
        #expect(try await Self.send("date 1000000-01-01", to: path).hasPrefix("error: not a date"))
        for past in ["step 1 day", "step 1 month", "step 1 year", "crank 1"] {
            #expect(try await Self.send(past, to: path).hasPrefix("error: after 999999-12-31 23:59:59"), "\(past)")
        }
        #expect(viewer.moment == ShownDates.latest)
        // Running forwards stops at the latest moment, as running backwards stops at the earliest.
        _ = try await Self.send("date 999999-12-25", to: path)
        _ = try await Self.send("run 1", to: path)
        time += .seconds(10)
        viewer.advance()
        #expect(viewer.moment == ShownDates.latest && viewer.running == nil)
    }

    /// `plates` shows and hides the plates, as View → Plates does: all three and the ring display,
    /// shown at first, hide the gearing behind them; `plates none` shows the gearing, and showing
    /// the plates again covers it, frame for frame as before. Seen from the front, the ring
    /// display stays when the front plate is hidden (nothing floats), and the Circular Plate
    /// covers b1's gearing until it is hidden too.
    @Test func platesCommandShowsAndHidesThePlates() async throws {
        let (renderer, scene) = try SharedScene.get()
        let viewer = Viewer(renderer: renderer, scene: scene,
                            moment: Epoch.moment, view: .back)
        var time = ContinuousClock.now
        viewer.clock = { time }
        let path = "/tmp/antikythera-test-plates-\(getpid()).sock"
        let channel = try ControlChannel(path: path) { line in await viewer.respond(to: line) }
        defer { channel.close() }
        func frame() throws -> [UInt8] { try renderer.renderOffscreen(viewer.currentScene(), width: 160, height: 100).bgraBytes }

        #expect(viewer.plates == [.back, .front, .circular, .display, .main, .woodenCase, .earthDome, .moonCylinder])
        let covered = try frame()
        #expect(try await Self.send("plates none", to: path) == "plates none\n")
        #expect(viewer.plates.isEmpty)
        let gearing = try frame()
        #expect(gearing != covered)
        #expect(try await Self.send("plates back", to: path) == "plates back\n")
        #expect(viewer.plates == [.back])
        #expect(try await Self.send("plates front,back,circular,display,main,case,dome,cylinder", to: path)
                == "plates back,case,circular,cylinder,display,dome,front,main\n")
        #expect(viewer.plates == [.front, .back, .circular, .display, .main, .woodenCase, .earthDome, .moonCylinder])
        #expect(try frame() == covered)
        // The Back Cover hides the back dials (step 23b).
        #expect(try await Self.send("plates front,back,circular,display,main,case,back-cover", to: path)
                == "plates back,back-cover,case,circular,display,front,main\n")
        #expect(try frame() != covered)
        _ = try await Self.send("plates front,back,circular,display,main,case,cylinder", to: path)
        _ = try await Self.send("view front", to: path)
        time += .seconds(1)  // the camera's move there done (`OrbitCamera.easeSeconds`)
        // The Earth's dome on its own (owner, 2026-12-09): from the front it covers q1
        // where it comes through the Moon phase cylinder's disc, and hiding it shows q1.
        let withoutDome = try frame()
        _ = try await Self.send("plates front,back,circular,display,main,case,cylinder,dome", to: path)
        let withDome = try frame()
        #expect(withDome != withoutDome)
        // The Moon phase cylinder (owner, 2026-12-15): hiding it shows the phase gearing under
        // its disc, and takes the dome with it.
        _ = try await Self.send("plates front,back,circular,display,main,case,dome", to: path)
        let withoutCylinder = try frame()
        #expect(withoutCylinder != withDome && withoutCylinder != withoutDome)
        _ = try await Self.send("plates front,back,circular,display,main,case", to: path)
        #expect(try frame() == withoutCylinder)
        _ = try await Self.send("plates cylinder,dome", to: path)
        let domeOnly = try frame()
        _ = try await Self.send("plates cylinder", to: path)
        #expect(try frame() != domeOnly)
        #expect(try await Self.send("plates display", to: path) == "plates display\n")
        let displayOnly = try frame()
        _ = try await Self.send("plates none", to: path)
        #expect(try frame() != displayOnly)
        #expect(try await Self.send("plates circular", to: path) == "plates circular\n")
        let plateShown = try frame()
        _ = try await Self.send("plates none", to: path)
        #expect(try frame() != plateShown)
        #expect(try await Self.send("plates side", to: path).hasPrefix("error"))
    }

    /// `pointer-reset manual` starts freshly reset; a date past a cycle's end stops the pointer
    /// (the frame changes and the readout says so), and `reset` puts it back where automatic
    /// would have it, frame for frame.
    @Test func pointerResetAndResetCommands() async throws {
        let (renderer, scene) = try SharedScene.get()
        let viewer = Viewer(renderer: renderer, scene: scene,
                            moment: Epoch.moment, view: .back)
        let path = "/tmp/antikythera-test-reset-\(getpid()).sock"
        let channel = try ControlChannel(path: path) { line in await viewer.respond(to: line) }
        defer { channel.close() }
        func frame() throws -> [UInt8] { try renderer.renderOffscreen(viewer.currentScene(), width: 160, height: 100).bgraBytes }

        #expect(try await Self.send("reset", to: path) == "pointer reset is automatic: nothing to reset\n")
        #expect(try await Self.send("pointer-reset manual", to: path)
                == "pointer-reset manual, last reset -0204-05-12 13:21:00 UT\n")
        _ = try await Self.send("date -185-09-01", to: path)
        #expect(viewer.dials.metonicStop == .outerEnd && viewer.dials.sarosStop == .outerEnd)
        #expect(try await Self.send("readout", to: path).contains("reset needed"))
        let stopped = try frame()
        #expect(try await Self.send("reset", to: path) == "reset spiral pointers at -0185-09-01 00:00:00 UT\n")
        #expect(viewer.dials == BackDials(at: viewer.moment))
        let running = try frame()
        #expect(running != stopped)
        #expect(try await Self.send("pointer-reset auto", to: path) == "pointer-reset automatic\n")
        #expect(try frame() == running)
        #expect(try await Self.send("pointer-reset sometimes", to: path).hasPrefix("error"))
    }

    /// The leap step's switch and the ring's step, and the Moon phase setting, through the
    /// channel: each reaches the window's options and its readout.
    @Test func leapStepStepRingAndMoonPhaseCommands() async throws {
        let (renderer, scene) = try SharedScene.get()
        let viewer = Viewer(renderer: renderer, scene: scene,
                            moment: Epoch.moment, view: .front)
        let path = "/tmp/antikythera-test-leap-\(getpid()).sock"
        let channel = try ControlChannel(path: path) { line in await viewer.respond(to: line) }
        defer { channel.close() }

        #expect(try await Self.send("step-ring", to: path) == "leap step is automatic: the ring steps by itself\n")
        #expect(try await Self.send("leap-step manual", to: path)
                == "leap-step manual, last set -0204-05-12 13:21:00 UT\n")
        _ = try await Self.send("date -194-09-01", to: path)
        #expect(viewer.calendarRing.stepsDue == 2)
        #expect(try await Self.send("readout", to: path).contains("ring 2 days behind, step needed"))
        #expect(try await Self.send("step-ring", to: path) == "calendar ring set right at -0194-09-01 00:00:00 UT\n")
        #expect(viewer.calendarRing == CalendarRing(at: viewer.moment))
        #expect(try await Self.send("leap-step auto", to: path) == "leap-step automatic\n")

        #expect(try await Self.send("moon-phase carman-di-cocco 12", to: path)
                == "moon-phase Carman & Di Cocco pin-and-slot, Sun 12 Moon distances away (hypothetical)\n")
        #expect(viewer.options.moonPhase == .carmanDiCocco(sunDistanceInMoonDistances: Fraction(12)))
        #expect(try await Self.send("moon-phase differential", to: path) == "moon-phase 2021 differential\n")

        // The lunar ring: the readout reads it, and under the manual setting step-ring makes the
        // intercalations due.
        #expect(try await Self.send("calendar-ring 354", to: path)
                == "calendar-ring 354 days, lunar (Budiselic et al. 2020, supported by Woan & Bayley 2024: a correction to the 2021 model)\n")
        #expect(viewer.options.calendarRing == .lunar354)
        _ = try await Self.send("date -204-05-28", to: path)
        #expect(try await Self.send("readout", to: path).contains("lunar ring: Pharmouthi 1 "))
        _ = try await Self.send("leap-step manual", to: path)
        _ = try await Self.send("date -199-05-28", to: path)
        let due = viewer.lunarRing.intercalationsDue
        #expect(due > 0)
        #expect(try await Self.send("readout", to: path).contains("months behind, intercalations needed"))
        _ = try await Self.send("step-ring", to: path)
        #expect(viewer.lunarRing == LunarRing(at: viewer.moment, options: ReconstructionOptions(calendarRing: .lunar354)))
        _ = try await Self.send("leap-step auto", to: path)
        #expect(try await Self.send("calendar-ring 365", to: path) == "calendar-ring 365 days, Egyptian civil (2021 model)\n")
        #expect(viewer.options == .standard)
        // The planets' settings: the readout shows the Dragon Hand only when it is fitted.
        #expect(try await Self.send("dragon-hand off", to: path) == "dragon-hand off\n")
        #expect(try await Self.send("readout", to: path).contains("dragon hand: off"))
        #expect(try await Self.send("planet-calibration exact", to: path) == "planet-calibration at the epoch, pin gears exactly\n")
        #expect(viewer.options == ReconstructionOptions(planetCalibration: .exact, dragonHand: false))
        #expect(try await Self.send("dragon-hand on", to: path) == "dragon-hand on (hypothetical)\n")
        #expect(try await Self.send("readout", to: path).contains("dragon hand: ascending node "))
        _ = try await Self.send("planet-calibration whole-tooth", to: path)
        #expect(viewer.options == .standard)
        // The Moon phase cylinder's arrangement: a different drum and arbor are drawn.
        let rodMeshes = Set(viewer.currentScene().items.map(\.mesh))
        #expect(try await Self.send("moon-cylinder wright", to: path)
                == "moon-cylinder Fragment C, the sphere's arbor behind the disc (Wright 2006)\n")
        #expect(viewer.options == ReconstructionOptions(moonCylinder: .arborBehind))
        #expect(Set(viewer.currentScene().items.map(\.mesh)) != rodMeshes)
        #expect(try await Self.send("moon-cylinder 2021", to: path) == "moon-cylinder 2021 model, the sphere's rod across the front\n")
        #expect(viewer.options == .standard && Set(viewer.currentScene().items.map(\.mesh)) == rodMeshes)
        // Re-anchoring: to a date, then back to faithful.
        #expect(try await Self.send("anchor 2026-12-07T12:00", to: path)
                == "anchor re-anchored to 2026-12-07 12:00:00 UT (Date pointer and calendar ring 17 holes on)\n")
        #expect(viewer.options.reanchor?.moment == CalendarDate(year: 2026, month: 12, day: 7, hour: 12, minute: 0)!.moment)
        #expect(try await Self.send("readout", to: path).contains("time: re-anchored to 2026-12-07 12:00:00 UT"))
        #expect(try await Self.send("anchor faithful", to: path) == "anchor faithful\n")
        #expect(viewer.options == .standard)
        // The evidence view: tint and hide, then back.
        #expect(try await Self.send("colors evidence", to: path) == "colors evidence\n")
        #expect(try await Self.send("hypothetical hidden", to: path) == "hypothetical hidden\n")
        #expect(viewer.evidence == EvidenceView(colors: .evidence, hidesHypothetical: true))
        #expect(viewer.currentScene().items.count < viewer.scene.parts(at: viewer.moment, plates: viewer.plates).count)
        #expect(try await Self.send("colors bronze", to: path) == "colors bronze\n")
        #expect(try await Self.send("hypothetical shown", to: path) == "hypothetical shown\n")
        #expect(viewer.evidence == .standard)
        // Gear labels: each label one more item drawn, then back.
        let unlabeled = viewer.currentScene().items.count
        #expect(try await Self.send("labels on", to: path) == "labels on\n")
        #expect(viewer.labels && viewer.currentScene().items.count > unlabeled)
        #expect(try await Self.send("labels off", to: path) == "labels off\n")
        #expect(!viewer.labels && viewer.currentScene().items.count == unlabeled)
        // Lettering (step 27h): as many parts drawn, the dials' words swapped for their English
        // meshes, then back.
        let greekMeshes = Set(viewer.currentScene().items.map(\.mesh))
        #expect(try await Self.send("lettering english", to: path) == "lettering english\n")
        let englishMeshes = Set(viewer.currentScene().items.map(\.mesh))
        #expect(viewer.lettering == .english && englishMeshes.count == greekMeshes.count && englishMeshes != greekMeshes)
        #expect(try await Self.send("lettering greek", to: path) == "lettering greek\n")
        #expect(viewer.lettering == .greek && Set(viewer.currentScene().items.map(\.mesh)) == greekMeshes)
        // Ambient occlusion (step 59): off and on again, in the scene the window draws.
        #expect(try await Self.send("occlusion off", to: path) == "occlusion off\n")
        #expect(!viewer.occlusion && !viewer.currentScene().occlusion)
        #expect(try await Self.send("occlusion on", to: path) == "occlusion on\n")
        #expect(viewer.occlusion && viewer.currentScene().occlusion)
        // Shadows (step 60), likewise.
        #expect(try await Self.send("shadows off", to: path) == "shadows off\n")
        #expect(!viewer.shadows && !viewer.currentScene().shadows && viewer.currentScene().occlusion)
        #expect(try await Self.send("shadows on", to: path) == "shadows on\n")
        #expect(viewer.shadows && viewer.currentScene().shadows)
        // Finishes (step 62), likewise.
        #expect(try await Self.send("finishes off", to: path) == "finishes off\n")
        #expect(!viewer.finishes && !viewer.currentScene().finishes && viewer.currentScene().shadows)
        #expect(try await Self.send("finishes on", to: path) == "finishes on\n")
        #expect(viewer.finishes && viewer.currentScene().finishes)
        // Age (step 63): each in turn, in the scene the window draws, ending at the default, used.
        for age in ["polished", "toned", "used"] {
            #expect(try await Self.send("age \(age)", to: path) == "age \(age)\n")
            #expect(viewer.age.rawValue == age && viewer.currentScene().age.rawValue == age)
        }
        // b1's angle on the readings card (step 79d): off by default, as on the web.
        #expect(!viewer.showsB1)
        #expect(try await Self.send("b1 on", to: path) == "b1 on\n")
        #expect(viewer.showsB1)
        #expect(try await Self.send("b1 off", to: path) == "b1 off\n")
        #expect(!viewer.showsB1)
        for refused in ["anchor", "anchor someday", "anchor 3001-01-01", "anchor 3001 BC May 1", "leap-step sometimes", "step-ring now", "moon-phase", "moon-phase carman-di-cocco 1",
                        "moon-phase differential 19", "moon-phase wright", "calendar-ring", "calendar-ring 360",
                        "dragon-hand", "dragon-hand maybe", "moon-cylinder", "moon-cylinder 2006", "planet-calibration", "planet-calibration rounded",
                        "colors", "colors maybe", "evidence on", "hypothetical", "hypothetical off", "labels", "labels maybe",
                        "lettering", "lettering latin", "occlusion", "occlusion maybe", "shadows", "shadows maybe", "finishes", "finishes maybe", "age", "age old", "age new", "b1", "b1 maybe"] {
            #expect(try await Self.send(refused, to: path).hasPrefix("error"), "\(refused)")
        }
    }

    @Test func refusesWhatItCantRunAndKeepsListening() async throws {
        let (renderer, scene) = try SharedScene.get()
        let viewer = Viewer(renderer: renderer, scene: scene,
                            moment: Epoch.moment, view: .front)
        let path = "/tmp/antikythera-test-\(getpid())-b.sock"
        let channel = try ControlChannel(path: path) { line in await viewer.respond(to: line) }
        defer { channel.close() }

        for line in ["frobnicate", "date 2026-02-30", "view top", "capture relative.png", "camera 1 2",
                     "camera 1 2 x", "camera 1 2 nan", "camera 1 2 3 4", "camera 1 2 3 4 5 inf"] {
            #expect(try await Self.send(line, to: path).hasPrefix("error: "), "\(line)")
        }
        // A line longer than the channel reads is refused whole, not cut off and run.
        let long = "date 2026-12-06" + String(repeating: " ", count: ControlChannel.maxLineLength)
        #expect(try await Self.send(long, to: path).hasPrefix("error: "))
        #expect(viewer.moment == Epoch.moment)
        // A client that hangs up before its reply (as a second window checking the path does)
        // once killed the app with SIGPIPE when the reply was written.
        _ = try await Self.send("", hangUp: true, to: path)
        try await Task.sleep(for: .milliseconds(200))
        #expect(try await Self.send("date 2026-12-06", to: path) == "date 2026-12-06 00:00:00\n")
    }

    /// Sends `chunks` one at a time, `gap` apart, then (with `hangUp`) ends its side, and returns
    /// what comes back: a client that trickles its line in, or never finishes it.
    nonisolated static func trickle(_ chunks: [String], gap: Duration, hangUp: Bool, to path: String) async throws -> String {
        try await Task.detached {
            let fd = socket(AF_UNIX, SOCK_STREAM, 0)
            guard fd >= 0 else { throw CommandError("socket") }
            defer { close(fd) }
            var address = sockaddr_un()
            address.sun_family = sa_family_t(AF_UNIX)
            withUnsafeMutableBytes(of: &address.sun_path) { buffer in
                buffer.copyBytes(from: path.utf8)
                buffer[path.utf8.count] = 0
            }
            let connected = withUnsafePointer(to: &address) {
                $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {
                    connect(fd, $0, socklen_t(MemoryLayout<sockaddr_un>.size))
                }
            }
            guard connected == 0 else { throw CommandError("connect: \(String(cString: strerror(errno)))") }
            for chunk in chunks {
                // A write after the channel gave up fails, and that's the point: stop sending.
                guard Array(chunk.utf8).withUnsafeBytes({ write(fd, $0.baseAddress, $0.count) }) > 0 else { break }
                try await Task.sleep(for: gap)
            }
            if hangUp { shutdown(fd, SHUT_WR) }
            var reply: [UInt8] = []
            var buffer = [UInt8](repeating: 0, count: 4096)
            while true {
                let n = read(fd, &buffer, buffer.count)
                if n <= 0 { break }
                reply += buffer[..<n]
            }
            return String(decoding: reply, as: UTF8.self)
        }.value
    }

    /// Only a whole line is run: one cut off by the client hanging up is refused, and so is one
    /// that trickles in a byte at a time past the deadline, which holds for the whole line, not
    /// each byte. Then the channel takes the next command as usual.
    @Test func runsOnlyWholeLinesInTime() async throws {
        let path = "/tmp/antikythera-test-\(getpid())-whole.sock"
        let channel = try ControlChannel(path: path, timeout: .milliseconds(300)) { line in "ran \(line)" }
        defer { channel.close() }

        let cut = try await Self.trickle(["date 2026-12-1"], gap: .zero, hangUp: true, to: path)
        #expect(cut.hasPrefix("error: a line must end with a newline"))
        let started = ContinuousClock.now
        // 16 bytes 100 ms apart: each well inside the timeout, the whole line not. A timeout per
        // byte would wait the full 1.6 s and then run it.
        let slow = try await Self.trickle("date 2026-12-14\n".map(String.init), gap: .milliseconds(100), hangUp: false, to: path)
        #expect(slow.hasPrefix("error: a line must end with a newline"))
        #expect(ContinuousClock.now - started < .milliseconds(1200))
        // Sent in pieces but in time, the line runs.
        #expect(try await Self.trickle(["da", "te 1\n"], gap: .milliseconds(20), hangUp: false, to: path) == "ran date 1\n")
        #expect(try await Self.send("readout", to: path) == "ran readout\n")
    }

    /// The socket file is the owner's alone, whatever the umask: with `--control /tmp/…` no
    /// other user can connect.
    @Test func socketIsTheOwnersAlone() throws {
        let path = "/tmp/antikythera-test-\(getpid())-mode.sock"
        let old = umask(0o022)
        defer { umask(old) }
        let channel = try ControlChannel(path: path) { _ in "" }
        defer { channel.close() }
        var status = stat()
        #expect(lstat(path, &status) == 0)
        #expect(status.st_mode & 0o777 == 0o600)
    }

    /// A second channel at a path where one is listening is refused, rather than taking the
    /// socket file over, and the first keeps working.
    @Test func secondChannelAtTheSamePathIsRefused() async throws {
        let path = "/tmp/antikythera-test-\(getpid())-c.sock"
        let first = try ControlChannel(path: path) { _ in "first" }
        defer { first.close() }
        #expect(throws: CommandError.self) { try ControlChannel(path: path) { _ in "second" } }
        #expect(try await Self.send("readout", to: path) == "first\n")
    }

    /// A path that holds an ordinary file is refused and the file left as it was: only a socket
    /// left behind is replaced (step 9b).
    @Test func fileAtThePathIsRefusedAndKept() throws {
        let path = "/tmp/antikythera-test-\(getpid())-file.sock"
        try "keep me".write(toFile: path, atomically: false, encoding: .utf8)
        defer { unlink(path) }
        #expect(throws: CommandError.self) { try ControlChannel(path: path) { _ in "" } }
        #expect(try String(contentsOfFile: path, encoding: .utf8) == "keep me")
    }
}
