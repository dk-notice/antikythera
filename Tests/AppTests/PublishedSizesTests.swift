import Foundation
import Geometry
import Mechanism
import Renderer
import simd
import Testing
@testable import AntikytheraApp

/// The sizes step 50 took from a source that outranks a choice, measured on the parts as drawn:
/// each drawn part's own mesh, in its own frame, against the published number and its tolerance.
/// A test of the constant alone would pass with a part drawn from some other number.
@MainActor @Suite struct PublishedSizesTests {
    /// Every vertex of the mesh drawn for the part named `name`, in the part's own frame.
    static func vertices(of name: String, options: ReconstructionOptions = .standard) throws -> [SIMD3<Float>] {
        let (renderer, scene) = try SharedScene.get()
        let part = try #require(scene.parts(at: Epoch.moment, plates: Set(Plate.allCases), options: options).first { $0.name == name },
                                "\(name) isn't drawn")
        return renderer.uploadedMesh(part.item.mesh).positions
    }

    static func span(_ values: [Float]) -> Double { Double(values.max()! - values.min()!) }
    static func radii(_ vertices: [SIMD3<Float>]) -> [Double] { vertices.map { Double(simd_length(SIMD2($0.x, $0.y))) } }

    /// The Circular Plate's central hole, 40.0 mm across [FJ2012 §4.2.2], and the planets' pins,
    /// "1 mm in radius" [FJ2012 §4.2.3, §4.2.4].
    @Test func theFrontPlatesHoleAndPinsAreFreethAndJoness() throws {
        #expect(abs(Self.radii(try Self.vertices(of: "Circular Plate")).min()! - 20.0) < 1e-3)
        for name in ["true Sun pin"] + FrontGearing.superiorPlanets.map({ Connections.planetPart($0, "pin") })
            + [Planet.Name.mercury, .venus].map({ Connections.planetPart($0, "pin") }) {
            #expect(abs(Self.radii(try Self.vertices(of: name)).max()! - 1.0) < 1e-3, "\(name)")
        }
    }

    /// b1's central disk 1.1 ± 0.3 mm thick on Fragment A's CT (ours, step 46), inside the
    /// 1.2 mm that disk and rivets take together [F2021-SI §6.2.2].
    @Test func b1sCentralDiskIsTheCTs() throws {
        let thickness = Self.span(try Self.vertices(of: "central disk").map(\.z))
        #expect(abs(thickness - 1.1) < 1e-3 && thickness < 1.2)
    }

    /// The case's walls "about 6.0 mm" thick [P1974 p.15], and wood against the Main Plate's
    /// side edges out to the wall [W2006 p.324].
    @Test func theCaseIsPricesAndWrights() throws {
        let walls = try Self.vertices(of: "case")
        #expect(abs(Double(walls.map(\.x).max()!) - (Case.inside.maxX + 6.0)) < 1e-3)
        #expect(abs(Double(walls.map(\.x).min()!) - (Case.inside.minX - 6.0)) < 1e-3)
        let batten = try Self.vertices(of: "Main Plate batten")
        // Beside each edge, a face at the plate's edge reaching its front face.
        for edge in [Frame.mainPlate.maxX, Frame.mainPlate.minX] {
            #expect(batten.contains { abs(Double($0.x) - edge) < 1e-3 && abs(Double($0.z) - BackLayout.mainPlateFront) < 1e-3 },
                    "no wood against the edge at \(edge)")
        }
    }

    /// The Moon phase cylinder's sizes measured on Fragment C's CT by Carman & Di Cocco, times
    /// the 0.9 of their note 8 [CDC2016 §1]: the disc 1.4 mm thick, the cheeks 1.2 high and
    /// their holders 2.9, the cheeks 3.2 wide beside Wright's 2.5 mm gap, the spacer 14.2 to
    /// 16.4 mm about a point 4.2 mm out towards the sphere. With the arbor behind the disc,
    /// where the cheeks are.
    @Test func theMoonCylinderIsCarmanAndDiCoccos() throws {
        let behind = ReconstructionOptions(moonCylinder: .arborBehind)
        let cylinder = try Self.vertices(of: "Moon phase cylinder", options: behind)
        #expect(abs(Double(cylinder.map(\.z).max()!) - 1.4 * 0.9) < 1e-3, "the disc")
        // The cheeks and holders: what stands behind the disc's inside face inside the rim.
        let inside = FrontDialLayout.moonCylinderRadius - FrontDialLayout.moonCylinderWall - 1e-3
        let fittings = cylinder.filter { $0.z < -1e-4 && Double(simd_length(SIMD2($0.x, $0.y))) < inside }
        let depths = Set(fittings.map { (Double($0.z) * 1000).rounded() / 1000 })
        #expect(depths.contains(-1.2 * 0.9) && depths.min()! >= -2.9 * 0.9 - 1e-3, "cheeks 1.08 and holders 2.61 high")
        // The cheeks' top face (the cross-pin stands proud of them, at other depths).
        let cheekTop = Float(-1.2 * 0.9)
        let cheekOuter = Double(fittings.filter { abs($0.z - cheekTop) < 1e-4 }.map(\.x).max()!)
        #expect(abs(cheekOuter - (2.5 / 2 + 3.2 * 0.9)) < 1e-3, "the cheeks' outside")
        let spacer = try Self.vertices(of: "Moon phase cylinder spacer", options: behind)
        let about = spacer.map { Double(simd_length(SIMD2($0.x, $0.y - Float(4.2 * 0.9)))) }
        #expect(abs(about.min()! - 14.2 * 0.9) < 1e-3 && abs(about.max()! - 16.4 * 0.9) < 1e-3)
    }

    /// The back dials' month names "about 1.2 mm" high [FJ2012 §1] wherever a cell has room for
    /// them, and the Back Plate Inscription's letters 1.6 mm on Fragment A and 2.0 on F
    /// [IAM2016 §4.4 vi].
    @Test func theBackLettersAreTheirMeasuredSizes() {
        let heights = (1...235).flatMap { BackDialLayout.monthLettering(cell: $0).map(\.height) }
        #expect(abs(heights.max()! - 1.2) < 1e-9)
        #expect(heights.filter { abs($0 - 1.2) < 1e-9 }.count > heights.count / 2, "most cells at full size")
        for line in BackPlateInscription.placedLines {
            let expected = line.number <= 18 ? 1.6 : 2.0
            let letters = BackPlateInscription.lettering(drawing: \.isNamed).filter { abs($0.center.y - line.y) < 1e-9 }
            #expect(letters.allSatisfy { abs($0.height - expected) < 1e-9 }, "line \(line.number)")
        }
    }
}
