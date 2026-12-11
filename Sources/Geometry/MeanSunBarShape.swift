import Foundation
import Mechanism

/// The forked end of the mean Sun's bar, astride Spoke D's block (`FrontGearLayout.barFork`,
/// step 38): a cheek either side of the block and the piece that joins them over its top, three
/// touching solids. Built at its depths (z in millimeters from b1's middle), y along the spoke
/// from b1's center and x across it, so it is placed at z = 0 and turned to Spoke D.
public enum MeanSunBarShape {
    public static func fork(_ fork: FrontGearLayout.BarFork = FrontGearLayout.barFork) -> Mesh {
        func slab(_ x: ClosedRange<Double>, _ z: ClosedRange<Double>) -> Mesh {
            PlateShape.mesh(minX: x.lowerBound, maxX: x.upperBound, minY: fork.along.lowerBound, maxY: fork.along.upperBound,
                            thickness: z.upperBound - z.lowerBound).moved(byZ: Float((z.lowerBound + z.upperBound) / 2))
        }
        var mesh = slab(-fork.halfWidth...(-fork.innerHalfWidth), fork.cheekSpan)
        mesh.append(slab(fork.innerHalfWidth...fork.halfWidth, fork.cheekSpan))
        mesh.append(slab(-fork.innerHalfWidth...fork.innerHalfWidth, fork.bridgeSpan))
        return mesh
    }
}
