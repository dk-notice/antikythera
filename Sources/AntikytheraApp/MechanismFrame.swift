import Mechanism
import Scene
import Renderer

/// The scene's parts at a moment as one frame for the Mac's renderer: the draw items with the
/// mesh list they name, the camera and the cut, with guide mode's spotlight. Here, not in Scene,
/// which knows no renderer (step 72).
extension MechanismScene {
    func scene(at moment: Moment, camera: Camera, plates shown: Set<Plate> = Plate.shownByDefault,
               options: ReconstructionOptions = .standard, evidence: EvidenceView = .standard,
               train: Trains.Output? = nil, guide: GuideCard? = nil, exploded: ExplodedView = .assembled,
               cutaway: Cutaway = .closed, labels: Bool = false, lettering: LetteringLanguage = .greek,
               only filter: PartFilter = .all) -> RenderScene {
        let drawn = shownParts(at: moment, plates: shown, options: options, evidence: evidence, train: train,
                               exploded: exploded, labels: labels, lettering: lettering, only: filter)
        // The spotlight dims the colors the look chose (`Spotlight`, step 80a); each stamp follows its part.
        let parts = spotlit(evidence.parts(drawn), card: guide, options: options)
        return RenderScene(meshes: meshes, camera: camera,
                           items: parts.flatMap { [$0.item] + ($0.labelItem.map { [$0] } ?? []) }, cut: cutaway.cut)
    }
}
