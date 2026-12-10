import Foundation
import Mechanism

/// The front dial's engraving, as meshes in plate millimeters (`EngravingShape`,
/// `LetteringShape`): the zodiac's lines, sign names and index letters on the Dial Plate, and the calendar ring's
/// lines and month names in the ring's own frame, turned with it by the scene.
public enum FrontScalesShape {
    /// All of the zodiac's engraving, or only what survives on Fragment C or what doesn't
    /// (`MarkingEvidence`, step 27f), its signs named in `language` (step 27h).
    public static func zodiac(width: Double, depth: Double, drawing letters: LetteringShape.Letters = .all,
                              language: LetteringLanguage = .greek) -> Mesh {
        var mesh = EngravingShape.mesh(lines: FrontDialLayout.zodiacLines(surviving: letters.survivingLines), width: width, depth: depth)
        mesh.append(LetteringShape.mesh(FrontDialLayout.signLettering(language), depth: depth, drawing: letters))
        // The Parapegma's index letters between the strokes (step 26a): only the surviving ones
        // are drawn [IAM2016 §3.4].
        if letters != .lost {
            mesh.append(LetteringShape.mesh(ParapegmaInscription.indexLettering(strokeWidth: width), depth: depth))
        }
        return mesh
    }

    /// The same for the calendar ring.
    public static func calendar(_ kind: ReconstructionOptions.CalendarRingKind = .egyptian365, width: Double, depth: Double,
                                drawing letters: LetteringShape.Letters = .all, language: LetteringLanguage = .greek) -> Mesh {
        var mesh = EngravingShape.mesh(lines: FrontDialLayout.calendarLines(kind, surviving: letters.survivingLines), width: width, depth: depth)
        mesh.append(LetteringShape.mesh(FrontDialLayout.monthLettering(kind, language), depth: depth, drawing: letters))
        return mesh
    }

    /// The Age of the Moon scale on the true Sun's ring, in its pointer's frame
    /// (`AgeOfTheMoonScale`): the day strokes and their numbers.
    public static func ageOfTheMoon(width: Double, depth: Double, language: LetteringLanguage = .greek) -> Mesh {
        var mesh = EngravingShape.mesh(lines: AgeOfTheMoonScale.lines(), width: width, depth: depth)
        mesh.append(LetteringShape.mesh(AgeOfTheMoonScale.lettering(language), depth: depth))
        return mesh
    }

    /// One mark of a planet ring's synodic scale in the mark's own frame (`SynodicScale`): its
    /// stroke, if it has one, and its index letter.
    public static func synodicMark(_ mark: SynodicScale.Mark, width: Double, depth: Double) -> Mesh {
        var mesh = SynodicScale.stroke(mark).map { EngravingShape.mesh(lines: [$0], width: width, depth: depth) } ?? Mesh()
        mesh.append(LetteringShape.mesh([SynodicScale.lettering(mark, strokeWidth: width)], depth: depth))
        return mesh
    }

    /// The eclipse-limit triangles on the true Sun's ring, in its pointer's frame
    /// (`FrontDialLayout.eclipseLimitTriangles`), engraved `depth` deep.
    public static func eclipseLimits(depth: Double) -> Mesh {
        var mesh = Mesh()
        for triangle in FrontDialLayout.eclipseLimitTriangles() {
            mesh.append(Extrusion.mesh(of: Outline(outer: triangle.map { SIMD2($0.x, $0.y) }), thickness: depth))
        }
        return mesh
    }
}

extension LetteringShape.Letters {
    /// The same choice for engraved lines: nil for all.
    var survivingLines: Bool? {
        switch self {
        case .all: nil
        case .surviving: true
        case .lost: false
        }
    }
}
