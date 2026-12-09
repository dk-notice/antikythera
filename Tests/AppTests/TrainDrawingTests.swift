import Foundation
import Testing
@testable import AntikytheraApp
import Mechanism

/// What `--layout <file> --train <output>` writes (step 18): one train drawn flat on the faces its
/// gears are on, each gear where the layouts put it, and the check on paper that the train's
/// meshing gears do meet.
@Suite struct TrainDrawingTests {
    static let dates = [Epoch.moment, CalendarDate(year: -100, month: 3, day: 1, hour: 6)!.moment]
    static let optionSets = [ReconstructionOptions.standard, ReconstructionOptions(moonPhase: .carmanDiCocco(sunDistanceInMoonDistances: Fraction(19)))]

    /// Every train's drawing is well-formed SVG with a circle (or edge-on bar) for exactly the
    /// gears of its train, each labelled with its name and teeth, and a table row for each part.
    @Test func drawsEachGearOfEveryTrainAndItsTable() throws {
        for output in Trains.Output.allCases {
            let chain = try #require(Trains.chain(output))
            let svg = try #require(TrainDrawing.svg(output, at: Epoch.moment, options: .standard))
            let parser = XMLParser(data: Data(svg.utf8))
            #expect(parser.parse(), "\(output): \(parser.parserError.map { "\($0)" } ?? "")")

            let circles = TrainDrawing.gearCircles(output, at: Epoch.moment, options: .standard)
            #expect(Set(circles.map(\.label)) == Set(chain.filter { $0.teeth != nil }.map(\.part)), "\(output)")
            func count(_ kind: String) -> Int { svg.components(separatedBy: "class=\"\(kind)\"").count - 1 }
            #expect(count("train-gear") == circles.count, "\(output)")
            #expect(count("train-label") == circles.count, "\(output)")
            for circle in circles {
                // The teeth once: "b1 · 223", but "Mercury 72", whose name holds them.
                let text = circle.label.hasSuffix(" \(circle.teeth)") ? circle.label : "\(circle.label) · \(circle.teeth)"
                #expect(svg.contains(">\(text)</text>"), "\(output): \(circle.label)")
                #expect(!svg.contains(">\(circle.label) · \(circle.label.split(separator: " ").last!)</text>"), "\(output): \(circle.label)")
            }
            #expect(count("train-row") == chain.count + 1, "\(output): a row per part and the heading")
        }
        #expect(TrainDrawing.svg(.nodes, at: Epoch.moment, options: ReconstructionOptions(dragonHand: false)) == nil)
    }

    /// The back dials' trains on the back, the front outputs' on the front, the Moon's on both;
    /// b1 and a1 on every face shown, every other gear on one.
    @Test func eachTrainIsOnTheFacesItsGearsAreOn() throws {
        func faces(_ output: Trains.Output) throws -> [TrainDrawing.Face] { TrainDrawing.faces(output, try #require(Trains.chain(output))) }
        for output in [Trains.Output.metonic, .saros, .exeligmos, .games, .callippic] { #expect(try faces(output) == [.back], "\(output)") }
        for output in [Trains.Output.sun, .date, .nodes, .mercury, .venus, .mars, .jupiter, .saturn] { #expect(try faces(output) == [.front], "\(output)") }
        #expect(try faces(.moon) == [.back, .front])

        let circles = TrainDrawing.gearCircles(.moon, at: Epoch.moment, options: .standard)
        #expect(Set(circles.filter { $0.label == "b1" }.map(\.face)) == [.back, .front])
        #expect(circles.first { $0.label == "q1" }?.face == .front)
        #expect(circles.first { $0.label == "e3" }?.face == .back)
        let svg = try #require(TrainDrawing.svg(.moon, at: Epoch.moment, options: .standard))
        #expect(svg.contains("class=\"face-back\"") && svg.contains("class=\"face-front\""))
    }

    /// The check on paper: wherever a train has one gear meshing another, the two drawn pitch
    /// circles touch, at two dates (the front gears turn with b1, k1 and k2 with the e3/e4 table).
    /// Touching: never nearer than the two pitch radii, where they would bind, and at most 0.5 mm
    /// further. Where nothing else fixes a place the layouts add 0.25 mm (`BackLayout.meshAllowance`);
    /// measured or chosen places stand 0.2 to 0.4 mm (Venus's and the nodes' bearings in b1, k1
    /// and k2 on the table). Whether the teeth engage is `BackGearMeshTests`' and
    /// `FrontGearMeshTests`' business. a1 and q1 are crown gears on axles across the face:
    /// `CrankMeshTests` and `PhaseDeviceTests` check them.
    @Test func everyMeshInEveryTrainTouches() throws {
        var checked = 0
        for options in Self.optionSets {
            for moment in Self.dates {
                for output in Trains.Output.allCases {
                    let chain = try #require(Trains.chain(output, options: options))
                    let circles = TrainDrawing.gearCircles(output, at: moment, options: options)
                    for link in chain {
                        guard case .meshesWith(let driver)? = link.drive, ![driver, link.part].contains(where: { ["a1", "q1"].contains($0) }) else { continue }
                        let driven = try #require(circles.first { $0.label == link.part }, "\(output): \(link.part) drawn")
                        let driving = try #require(circles.first { $0.label == driver && $0.face == driven.face }, "\(output): \(driver) drawn beside \(link.part)")
                        let gap = driving.center.distance(to: driven.center) - driving.radius - driven.radius
                        #expect(gap >= 0 && gap <= 0.5, "\(output): \(driver) ~ \(link.part) \(gap) mm apart beyond their pitch circles")
                        checked += 1
                    }
                }
            }
        }
        #expect(checked > 100)
    }

    /// `--layout <file> --train <output>`, with the options that change which parts there are;
    /// the face comes from the train, so `--face` is refused, and so are `all` and the options
    /// the drawing doesn't use.
    @Test func launchOptions() throws {
        func parse(_ text: String) -> Result<LaunchOptions, CommandError> { LaunchOptions.parse(text.split(separator: " ").map(String.init)) }
        let options = try parse("--layout a.svg --train mars --date -204-05-12").get()
        #expect(options.action == .layout(path: "a.svg", face: .back))
        #expect(options.train == .mars)
        #expect(try parse("--layout a.svg --train moon --moon-phase carman-di-cocco --sun-distance 5").get().train == .moon)
        #expect(try parse("--layout a.svg --train saros --calendar-ring 354 --dragon-hand off").get().train == .saros)
        for refused in ["--layout a.svg --train mars --face front", "--layout a.svg --train all", "--layout a.svg --train pluto",
                        "--layout a.svg --train mars --anchor 2026-12-07", "--layout a.svg --train mars --planet-calibration exact",
                        "--layout a.svg --train mars --leap-step manual", "--layout a.svg --train nodes --dragon-hand off",
                        "--layout a.svg --train mars --view back", "--layout a.svg --moon-phase differential"] {
            guard case .failure = parse(refused) else { Issue.record("accepted: \(refused)"); continue }
        }
    }
}
