import Foundation
import Testing
import Mechanism
@testable import Scene

/// Single parts shown or hidden (step 38a): `parts only` draws exactly the parts named and
/// `parts hide` everything else. Naming parts and the commands: AppTests' `PartFilterTests`.
@MainActor @Suite struct PartFilterTests {
    /// With `only`, exactly the named parts are drawn; with `hide`, every other part; together
    /// they are the whole scene. On top of a train, only what the train draws is left.
    @Test func onlyAndHideSplitTheScene() throws {
        let scene = try SharedScene.get()
        let named: Set = ["D-plate", "D-plate letters", "Strap"]
        func names(_ filter: PartFilter, train: Trains.Output? = nil) -> [String] {
            scene.shownParts(at: Epoch.moment, train: train, exploded: .assembled, only: filter).map(\.name).sorted()
        }
        let everything = names(.all)
        let only = names(.only(named))
        let rest = names(.hidden(named))
        #expect(Set(only) == named)
        #expect(Set(rest).isDisjoint(with: named))
        #expect((only + rest).sorted() == everything)
        // The Saros train has no Strap: `only` leaves nothing, `hide` takes nothing away.
        #expect(names(.only(named), train: .saros).isEmpty)
        #expect(names(.hidden(named), train: .saros) == names(.all, train: .saros))
        // Pulled apart, hiding a part moves none of the others: each stays where the whole
        // exploded view puts it.
        func places(_ filter: PartFilter) -> [Transform] {
            scene.shownParts(at: Epoch.moment, exploded: ExplodedView(amount: 1), only: filter).map(\.item.transform)
        }
        let apart = scene.shownParts(at: Epoch.moment, exploded: ExplodedView(amount: 1))
        #expect(places(.hidden(named)) == apart.filter { !named.contains($0.name) }.map(\.item.transform))
        #expect(places(.only(named)) == apart.filter { named.contains($0.name) }.map(\.item.transform))
        #expect(places(.all) != scene.shownParts(at: Epoch.moment, exploded: .assembled).map(\.item.transform))
    }
}
