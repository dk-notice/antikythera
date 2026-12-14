import Testing
import Scene

/// The bronze's age (step 63, `Age`) as Scene decides it, with no GPU: which materials age.
/// Its pictures are tested in the App's `AgeTests`.
@Suite struct AgeColorTests {
    /// Only plain bronze ages, and only used bronze is worn: the dark bronze keeps the pointers
    /// readable, pale still means hypothetical, and iron, wood and the stones keep their colors.
    @Test func onlyPlainBronzeAges() {
        let others: [Material] = [.paleBronze, .darkBronze, .darkPaleBronze, .iron, .paleIron, .blueSteel, .darkBlueSteel,
                                  .engraving, .wood, .turnedWood, .gold, .silver, .phaseDark, .turquoise, .lapisLazuli,
                                  .redOnyx, .whiteCrystal, .obsidian]
        for age in Age.allCases {
            for material in others {
                let aged = age.aged(material)
                #expect(aged.material == material && !aged.worn, "\(age) changed \(material)")
            }
        }
        #expect(Age.toned.aged(.bronze) == (Material.bronze, false))
        #expect(Age.polished.aged(.bronze) == (Material.polishedBronze, false))
        #expect(Age.used.aged(.bronze) == (Material.usedBronze, true))
        #expect(Material.polishedBronze.problems.isEmpty && Material.usedBronze.problems.isEmpty)
    }
}
