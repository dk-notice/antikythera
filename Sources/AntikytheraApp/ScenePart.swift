import Mechanism
import Renderer

/// A part as the scene draws it, with its name in Mechanism's `Connections` (what drives it,
/// what holds it) and how well it is attested (`Evidence`, from the same entry), so the evidence
/// view (`EvidenceView`) can tint it or leave it out.
struct ScenePart {
    var item: DrawItem
    let name: String
    let evidence: Evidence
    /// A gear's label (step 20b), drawn where the gear is: in the same place, turned, exploded and
    /// left out with it.
    var label: MeshHandle?

    /// The label as drawn: the gear's place, a darker shade of its material (`GearLabels`).
    var labelItem: DrawItem? {
        label.map { DrawItem(mesh: $0, transform: item.transform, material: GearLabels.material(on: item.material)) }
    }

    /// A name missing from `Connections` is drawn as hypothetical, the most cautious class, and
    /// fails `ConnectionAuditTests`.
    init(_ item: DrawItem, _ name: String) {
        self.item = item
        self.name = name
        self.evidence = Connections.evidence(of: name) ?? .hypothetical
    }
}
