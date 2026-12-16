import Mechanism

/// The engraved lines of the back dials, one mesh per dial in plate millimeters (`EngravingShape`):
/// a spiral's cell dividers and the outer edge of its last turn (`BackDialLayout.cellDividers`,
/// `scaleOuterEdge`), with the Metonic dividers' short runs inside its innermost turn
/// (`skippedDayDividers`) and the Saros dial's surviving fiducial mark (`sarosFiducialMarks`); a
/// small dial's rim and dividers. One mesh a dial since step 80a, so the guide can light one dial's
/// scale alone; the lines themselves are as before. The inscriptions are `LetteringShape`'s.
public enum BackScalesShape {
    /// The dials, by their names in `BackDialLayout` (`metonic`, `saros`, and the small dials'
    /// `games`, `callippic`, `exeligmos`).
    public static let dials = ["metonic", "saros"] + BackDialLayout.subsidiaryDials.map(\.name)

    /// The lines of one dial, named as in `dials`.
    public static func mesh(of dial: String, width: Double, depth: Double) -> Mesh {
        var lines: [[PlanePoint]] = []
        switch dial {
        case "metonic":
            lines += BackDialLayout.cellDividers(of: BackDialLayout.metonic).map { [$0.inner, $0.outer] }
            lines += BackDialLayout.scaleOuterEdge(of: BackDialLayout.metonic)
            lines += BackDialLayout.skippedDayDividers().map { [$0.inner, $0.outer] }
        case "saros":
            lines += BackDialLayout.cellDividers(of: BackDialLayout.saros).map { [$0.inner, $0.outer] }
            lines += BackDialLayout.scaleOuterEdge(of: BackDialLayout.saros)
            lines += BackDialLayout.sarosFiducialMarks.filter(\.survives).map { [$0.inner, $0.outer] }
        default:
            guard let small = BackDialLayout.subsidiaryDials.first(where: { $0.name == dial }) else {
                preconditionFailure("BackScalesShape: no dial named \(dial)")
            }
            lines.append(EngravingShape.circle(center: small.center, radius: small.radius))
            // Dividers from 0.5 mm outside the pointer's hub (chosen: not published) to the rim.
            lines += small.dividers.map { degrees in
                [small.center.movedSeenFromBack(BackDialLayout.smallPointerHubRadius + 0.5, clockwiseFromTwelve: degrees),
                 small.center.movedSeenFromBack(small.radius, clockwiseFromTwelve: degrees)]
            }
        }
        return EngravingShape.mesh(lines: lines, width: width, depth: depth)
    }

    /// The Saros dial's three fiducial marks that don't survive (`BackDialLayout.sarosFiducialMarks`),
    /// apart from the scales so the evidence view can class them as lost (step 37).
    public static func presumedFiducialMarks(width: Double, depth: Double) -> Mesh {
        EngravingShape.mesh(lines: BackDialLayout.sarosFiducialMarks.filter { !$0.survives }.map { [$0.inner, $0.outer] },
                            width: width, depth: depth)
    }
}
