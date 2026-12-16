import Scene
import Testing
@testable import WebCore

/// The cutaway as the page passes it and reads it back (`CutWords`, step 78c): the codes pick the
/// cut the Mac's `cutaway` command picks, out-of-range codes are refused, and the words read at
/// `core.js`'s offsets (`cut`) give the Mac's `Cut` and its colors.
@Suite struct CutWordsTests {
    @Test func codesPickTheMacsCutAndRefuseTheRest() throws {
        #expect(try CutWords.cutaway(kind: 1, angle: 45, open: 0.5) == Cutaway(kind: .quarter, angle: 45, open: 0.5))
        #expect(try CutWords.cutaway(kind: 0, angle: 360, open: 1) == Cutaway(kind: .half, angle: 360, open: 1))
        for (kind, angle, open): (Int32, Double, Double) in
            [(2, 90, 1), (-1, 90, 1), (0, -1, 1), (0, 361, 1), (0, .nan, 1), (0, 90, 1.01), (0, 90, -0.1), (0, 90, .nan)] {
            #expect(throws: Refusal.self) { try CutWords.cutaway(kind: kind, angle: angle, open: open) }
        }
    }

    @Test func wordsReadBackAsTheMacsCut() throws {
        let cutaway = Cutaway(kind: .quarter, angle: 45, open: 0.75)
        let cut = try #require(cutaway.cut)
        let words = CutWords.words(of: cutaway)
        #expect(words.count == CutWords.count && words[0] == 1)
        let f = words.dropFirst().map { Float(bitPattern: $0) }
        func vector(_ at: Int) -> SIMD3<Float> { SIMD3(f[at - 1], f[at], f[at + 1]) }
        #expect(vector(1) == cut.point && vector(4) == cut.axis)
        #expect(vector(7) == cut.normals.0 && vector(10) == cut.normals.1)
        #expect(vector(13) == Cut.fillsSRGB.0 && vector(16) == Cut.fillsSRGB.1 && vector(19) == Cut.lineSRGB)
        #expect(f[21] == Cut.hatchSpacing)
        // Closed: nothing cut, and the uncut frame's normals.
        let closed = CutWords.words(of: Cutaway(kind: .half, angle: 90, open: 0))
        #expect(closed[0] == 0 && closed.count == CutWords.count)
        #expect(Float(bitPattern: closed[7]) == 1 && Float(bitPattern: closed[10]) == 1)
    }
}
