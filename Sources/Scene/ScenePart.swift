import Mechanism

/// A part as the scene draws it, with its name in Mechanism's `Connections` (what drives it,
/// what holds it) and how well it is attested (`Evidence`, from the same entry), so the evidence
/// view (`EvidenceView`) can tint it or leave it out.
public struct ScenePart: Sendable {
    public var item: DrawItem
    public let name: String
    public let evidence: Evidence
    /// A gear's label (step 20b), drawn where the gear is: in the same place, turned, exploded and
    /// left out with it.
    public var label: MeshHandle?
    /// For a catch's bolt: how far it slides to let go of what it is bolted into (world
    /// millimeters). Always drawn engaged, but for the exploded view, which draws it back
    /// before the Back Cover leaves the case (step 44).
    public var drawnBack: SIMD3<Float>?

    /// The label as drawn: the gear's place, a darker shade of its material (`GearLabels`).
    public var labelItem: DrawItem? {
        label.map { DrawItem(mesh: $0, transform: item.transform, material: Self.labelMaterial(on: item.material)) }
    }

    /// A name missing from `Connections`' class table is drawn as hypothetical, the most cautious
    /// class, and fails `ConnectionAuditTests/everyDrawnPartHasAClass`.
    public init(_ item: DrawItem, _ name: String) {
        self.item = item
        self.name = name
        self.evidence = Connections.evidence(of: name) ?? .hypothetical
        if Self.isPin(name) { self.item.material = evidence == .hypothetical ? .paleIron : .iron }
        self.item.finish = PartFinish.finish(of: name, material: self.item.material)
    }

    /// This part turned on a lathe, where its name doesn't say so: a follower's hub, named for
    /// the follower it belongs to (`PartFinish`).
    public func turned() -> ScenePart {
        var part = self
        part.item.finish = Finish(.turned, seededBy: name)
        return part
    }

    /// A gear's label is a darker shade of its gear's metal, as an inlay of darker alloy would be
    /// (`GearLabels`, which builds the labels' meshes).
    public static func labelMaterial(on gear: Material) -> Material {
        switch gear {
        case .bronze: .darkBronze
        case .paleBronze: .darkPaleBronze
        case .blueSteel: .darkBlueSteel
        default: gear
        }
    }

    /// Every pin is iron (`Material.iron`, step 61), set here rather than where each is built, so
    /// a new pin can't be left bronze. A pin is named as one: "k1 pin", "long pillar pin". The
    /// crank knob's pin is drawn as part of the knob, named for it, and stays pale bronze.
    public static func isPin(_ name: String) -> Bool { name.hasSuffix(" pin") }
}
