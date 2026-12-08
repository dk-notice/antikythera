import Mechanism
import Renderer

/// A part as the scene draws it, with how well it is attested (`Evidence`), so the evidence view
/// (`EvidenceView`) can tint it or leave it out.
struct ScenePart {
    var item: DrawItem
    let evidence: Evidence

    init(_ item: DrawItem, _ evidence: Evidence) {
        self.item = item
        self.evidence = evidence
    }
}
