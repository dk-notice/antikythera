import Foundation
import Mechanism

/// The front dial's engraving, as meshes in plate millimeters (`EngravingShape`,
/// `LetteringShape`): the zodiac's lines and sign names on the Dial Plate, and the calendar ring's
/// lines and month names in the ring's own frame, turned with it by the scene.
public enum FrontScalesShape {
    public static func zodiac(width: Double, depth: Double) -> Mesh {
        var mesh = EngravingShape.mesh(lines: FrontDialLayout.zodiacLines(), width: width, depth: depth)
        mesh.append(LetteringShape.mesh(FrontDialLayout.signLettering(), depth: depth))
        return mesh
    }

    public static func calendar(_ kind: ReconstructionOptions.CalendarRingKind = .egyptian365, width: Double, depth: Double) -> Mesh {
        var mesh = EngravingShape.mesh(lines: FrontDialLayout.calendarLines(kind), width: width, depth: depth)
        mesh.append(LetteringShape.mesh(FrontDialLayout.monthLettering(kind), depth: depth))
        return mesh
    }
}
