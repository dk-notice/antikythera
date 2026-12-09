import Foundation
import Mechanism

/// The front dial's engraving, as meshes in plate millimeters (`EngravingShape`,
/// `LetteringShape`): the zodiac's lines, sign names and index letters on the Dial Plate, and the calendar ring's
/// lines and month names in the ring's own frame, turned with it by the scene.
public enum FrontScalesShape {
    public static func zodiac(width: Double, depth: Double) -> Mesh {
        var mesh = EngravingShape.mesh(lines: FrontDialLayout.zodiacLines(), width: width, depth: depth)
        mesh.append(LetteringShape.mesh(FrontDialLayout.signLettering(), depth: depth))
        // The Parapegma's index letters between the strokes (step 26a).
        mesh.append(LetteringShape.mesh(ParapegmaInscription.indexLettering(strokeWidth: width), depth: depth))
        return mesh
    }

    public static func calendar(_ kind: ReconstructionOptions.CalendarRingKind = .egyptian365, width: Double, depth: Double) -> Mesh {
        var mesh = EngravingShape.mesh(lines: FrontDialLayout.calendarLines(kind), width: width, depth: depth)
        mesh.append(LetteringShape.mesh(FrontDialLayout.monthLettering(kind), depth: depth))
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
