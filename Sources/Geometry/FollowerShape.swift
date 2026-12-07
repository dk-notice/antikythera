import Foundation
import Mechanism

/// A planet's slotted follower (`FrontGearLayout.Follower`): an arm along +y from its hub's edge
/// out to its length, with a slot through it the pin slides in; and the hub, a ring on the
/// planet's tube. In its own frame, centered on z = 0, unturned (pointing at 12 o'clock).
public enum FollowerShape {
    public static func arm(_ follower: FrontGearLayout.Follower, thickness: Double) -> Mesh {
        let half = follower.width / 2, slot = follower.slotWidth / 2
        // The arm starts half a millimeter inside the hub, so the two join.
        let start = follower.hubRadius - 0.5
        let outer: [SIMD2<Double>] = [[-half, start], [half, start], [half, follower.length], [-half, follower.length]]
        // Clockwise, as a hole runs.
        let hole: [SIMD2<Double>] = [[-slot, follower.slot.lowerBound], [-slot, follower.slot.upperBound],
                                     [slot, follower.slot.upperBound], [slot, follower.slot.lowerBound]]
        return Extrusion.mesh(of: Outline(outer: outer, holes: [hole]), thickness: thickness)
    }

    public static func hub(_ follower: FrontGearLayout.Follower, tubeRadius: Double, thickness: Double) -> Mesh {
        RingShape.mesh(inner: tubeRadius, outer: follower.hubRadius, thickness: thickness)
    }
}
