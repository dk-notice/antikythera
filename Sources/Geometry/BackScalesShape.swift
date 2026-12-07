import Foundation
import Mechanism

/// The engraved lines of the back dials, as one mesh in plate millimeters (`EngravingShape`):
/// each spiral's cell dividers and the outer edge of its last turn (`BackDialLayout.cellDividers`,
/// `scaleOuterEdge`), and each small dial's rim and dividers. Inscriptions wait for Part 2.
public enum BackScalesShape {
    public static func mesh(width: Double, depth: Double) -> Mesh {
        var lines: [[PlanePoint]] = []
        for spiral in [BackDialLayout.metonic, BackDialLayout.saros] {
            lines += BackDialLayout.cellDividers(of: spiral).map { [$0.inner, $0.outer] }
            lines += BackDialLayout.scaleOuterEdge(of: spiral)
        }
        for dial in BackDialLayout.subsidiaryDials {
            lines.append(EngravingShape.circle(center: dial.center, radius: dial.radius))
            // Dividers from the pointer's hub to the rim.
            lines += dial.dividers.map { degrees in
                [dial.center.movedSeenFromBack(BackDialLayout.smallPointerHubRadius + 0.5, clockwiseFromTwelve: degrees),
                 dial.center.movedSeenFromBack(dial.radius, clockwiseFromTwelve: degrees)]
            }
        }
        return EngravingShape.mesh(lines: lines, width: width, depth: depth)
    }
}
