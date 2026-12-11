import Foundation
import Testing
@testable import Mechanism

/// What carries a spiral pointer (`SpiralPointerFixing`, step 35): the parts stack and fit as the
/// paper's section draws them [ASCE2014 Fig. 5], and nothing of it reaches a small dial's pointer.
@Suite struct SpiralPointerFixingTests {
    typealias Fixing = SpiralPointerFixing

    /// From the plate out: the cap's three cylinders, each wider than the last, on the shaft's
    /// square tip; the bracket's base under the disc; the pin through the disc, under the
    /// pointer; the pointer resting just clear of the disc; the sides standing past it.
    @Test func thePartsStackAndFitAsTheSectionDrawsThem() {
        #expect(Fixing.narrowEnd.radius < Fixing.middleSegment.radius && Fixing.middleSegment.radius < Fixing.discFlat)
        #expect(Fixing.discFlat < Fixing.discRadius, "the disc is cut to its flats")
        #expect(Fixing.squareTip / 2 * 2.0.squareRoot() < Fixing.narrowEnd.radius, "the square tip's corners inside the narrow end")
        #expect(Fixing.squareTip <= 2 * Fixing.shaftRadius, "the tip is trimmed from the shaft")
        #expect(Fixing.base.lowerBound > Fixing.narrowEnd.height.lowerBound && Fixing.base.upperBound == Fixing.disc.lowerBound)
        // The cavities are sunk into the layer of the disc above the pin's channel.
        #expect(Fixing.pin.lowerBound > Fixing.disc.lowerBound
                && Fixing.pin.upperBound + Fixing.holePlay / 2 < Fixing.disc.upperBound - Fixing.cavityDepth,
                "the pin passes through the disc, under its cavities")
        #expect(Fixing.pinLength / 2 > Fixing.halfLength, "the pin sticks out of both sides")
        #expect(Fixing.cavityRadii.upperBound < Fixing.discFlat, "the cavities inside the flats")
        let rest = Fixing.pointer.lowerBound - Fixing.disc.upperBound
        #expect(rest > 0 && rest < 0.3, "the pointer rests just clear of the disc")
        #expect(Fixing.sideTop > Fixing.pointer.upperBound + Fixing.holePlay, "the sides close over the pointer")
        #expect(BackDialLayout.spiralPointer.width / 2 + Fixing.holePlay < Fixing.halfWidth)
    }

    /// The small pointers turn close to the plate, where a spiral pointer's turned-down tip and
    /// arrow pin pass, and the bracket turns just behind them: at every reading the tip stays
    /// clear of the circle each small pointer sweeps, and the circle each bracket sweeps stays
    /// clear of it too.
    @Test func tipAndBracketClearTheSmallPointers() {
        let clearance = 0.3
        // Along the pointer from the guiding pin: the tip's inner face to the arrow pin's point.
        let along = (-Fixing.tipLength / 2)...(Fixing.tipLength / 2 + Fixing.arrowPinReach)
        let across = BackDialLayout.spiralPointer.width / 2
        let bracketSweep = (Fixing.halfLength * Fixing.halfLength + Fixing.halfWidth * Fixing.halfWidth).squareRoot()
        for spiral in [BackDialLayout.metonic, BackDialLayout.saros] {
            for dial in BackDialLayout.subsidiaryDials {
                let reach = max(BackDialLayout.pointerSize(of: dial).length, BackDialLayout.smallPointerTail)
                #expect(dial.center.distance(to: spiral.center) > bracketSweep + reach + clearance,
                        "the \(spiral.name) bracket and the \(dial.name) pointer")
                var nearest = Double.infinity
                for quarter in 0...(4 * spiral.cells) {
                    let pin = spiral.followerPoint(cells: Double(quarter) / 4)
                    let length = pin.distance(to: spiral.center)
                    let ux = (pin.x - spiral.center.x) / length, uy = (pin.y - spiral.center.y) / length
                    // The dial's center in the tip's frame: along the pointer and across it.
                    let dx = dial.center.x - pin.x, dy = dial.center.y - pin.y
                    let a = dx * ux + dy * uy, c = abs(-dx * uy + dy * ux)
                    let outside = (max(along.lowerBound - a, 0, a - along.upperBound), max(c - across, 0))
                    nearest = min(nearest, (outside.0 * outside.0 + outside.1 * outside.1).squareRoot())
                }
                #expect(nearest > reach + clearance, "the \(spiral.name) tip comes \(nearest) mm from the \(dial.name) dial's center")
            }
        }
    }
}
