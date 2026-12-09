import Foundation
import Mechanism

/// The engraved lines of the back dials, as one mesh in plate millimeters (`EngravingShape`):
/// each spiral's cell dividers and the outer edge of its last turn (`BackDialLayout.cellDividers`,
/// `scaleOuterEdge`), the Metonic dividers' short runs inside its innermost turn
/// (`skippedDayDividers`), and each small dial's rim and dividers. The inscriptions are
/// `LetteringShape`'s.
public enum BackScalesShape {
    /// The lines of the dials with evidence (`hypothetical: false`), or of the hypothetical one,
    /// the Callippic dial, so the app can draw them apart.
    public static func mesh(width: Double, depth: Double, hypothetical: Bool) -> Mesh {
        var lines: [[PlanePoint]] = []
        if !hypothetical {
            for spiral in [BackDialLayout.metonic, BackDialLayout.saros] {
                lines += BackDialLayout.cellDividers(of: spiral).map { [$0.inner, $0.outer] }
                lines += BackDialLayout.scaleOuterEdge(of: spiral)
            }
            lines += BackDialLayout.skippedDayDividers().map { [$0.inner, $0.outer] }
        }
        for dial in BackDialLayout.subsidiaryDials where dial.isHypothetical == hypothetical {
            lines.append(EngravingShape.circle(center: dial.center, radius: dial.radius))
            // Dividers from 0.5 mm outside the pointer's hub (chosen: not published) to the rim.
            lines += dial.dividers.map { degrees in
                [dial.center.movedSeenFromBack(BackDialLayout.smallPointerHubRadius + 0.5, clockwiseFromTwelve: degrees),
                 dial.center.movedSeenFromBack(dial.radius, clockwiseFromTwelve: degrees)]
            }
        }
        return EngravingShape.mesh(lines: lines, width: width, depth: depth)
    }
}
