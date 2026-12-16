import Mechanism
@testable import Scene
import Testing

/// The Moments list both apps run (`MomentLine`, step 79b): every moment the mechanism finds has
/// its line, and the Moon's motion takes away what covers the back gearing, as the Gears preset does.
@Suite struct MomentLineTests {
    @Test func everyNotableMomentHasOneLineAndNamesAreUnique() {
        let names = MomentLine.all.map(\.name)
        #expect(Set(names).count == names.count)
        for kind in NotableMoment.allCases {
            let lines = MomentLine.all.filter { $0.notable == kind }
            #expect(lines.count == 1 && lines.first?.name == kind.rawValue && lines.first?.commands.first == "moment \(kind.rawValue)")
        }
    }

    @Test func theMoonsMotionShowsTheBackGearing() throws {
        let line = try #require(MomentLine.named("moon-motion"))
        #expect(line.commands == ["view back", "plates \(Plate.text(Plate.Layers.gears.plates(seenFromBack: true)))", "run 1"])
        #expect(!Plate.Layers.gears.plates(seenFromBack: true).contains(.back))
    }

    /// A found line names the event's day, or why there is none (grayed out); a fixed one its own text.
    @Test func linesShowTheirDays() throws {
        let start = CalendarDate("2026-12-15")!.moment
        let mars = try #require(MomentLine.named("mars-retrograde")).shown(after: start, options: .standard)
        let station = try #require(NotableMoment.marsRetrograde.event(after: start))
        #expect(mars.title == "Mars turns retrograde" && mars.day == Readings.day(station) && mars.available)
        let epoch = try #require(MomentLine.named("epoch")).shown(after: start, options: .standard)
        #expect(epoch.title == "205 BC, the epoch" && epoch.day == "May 12" && epoch.available)
        let stopped = ReconstructionOptions(pointerReset: .manual(lastReset: Epoch.moment))
        let eclipse = try #require(MomentLine.named("solar-eclipse")).shown(after: Epoch.moment.adding(days: Fraction(20_000)), options: stopped)
        #expect(eclipse.day == "None until the pointer is reset" && !eclipse.available)
    }
}

/// The plates' order and the Layers presets (step 78 on the web, shared since step 79b).
@Suite struct PlateLayersTests {
    @Test func theOrderHoldsEveryPlateOnce() {
        #expect(Plate.fromFront.count == Plate.allCases.count && Set(Plate.fromFront) == Set(Plate.allCases))
    }

    @Test func presetsStartFromTheDefaults() {
        #expect(Plate.Layers.whole.plates(seenFromBack: false) == Plate.shownByDefault)
        #expect(Plate.Layers.noCase.plates(seenFromBack: true) == Plate.shownByDefault.subtracting([.woodenCase]))
        #expect(Plate.Layers.gears.plates(seenFromBack: true) == [.front, .circular, .display, .main, .earthDome, .moonCylinder])
        #expect(Plate.Layers.gears.plates(seenFromBack: false) == [.back, .main])
    }
}
