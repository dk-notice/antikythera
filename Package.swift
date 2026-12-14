// swift-tools-version: 6.2
// Antikythera: one package, five modules. Each may import only the modules listed before it
// (CLAUDE.md, "Architecture (fixed)"); ArchitectureTests also checks which Apple frameworks each
// may use.
import PackageDescription

let package = Package(
    name: "Antikythera",
    platforms: [.macOS("15.0")],
    products: [
        .executable(name: "Antikythera", targets: ["AntikytheraApp"]),
        // The portable modules, for the WebAssembly probe in Web/readout-probe/ (step 68).
        .library(name: "Mechanism", targets: ["Mechanism"]),
        .library(name: "ModernSky", targets: ["ModernSky"]),
    ],
    targets: [
        .target(name: "Mechanism"),
        // The modern sky's formulas, for Re-anchor only: Mechanism never imports it.
        .target(name: "ModernSky"),
        // The engraved letters' font (Aegean, George Douros) and the labels' (Routed Gothic
        // Narrow, Darren Embry, SIL OFL 1.1, with its license) are copied into the module's bundle.
        .target(name: "Geometry", dependencies: ["Mechanism"],
                resources: [.copy("Resources/Aegean.ttf"), .copy("Resources/routed-gothic-narrow.ttf"),
                            .copy("Resources/routed-gothic-LICENSE.md")]),
        // Renderer knows meshes and materials, not gears: it uses Geometry's types only.
        // The studio image lighting the scene is copied into the module's bundle as it is.
        .target(name: "Renderer", dependencies: ["Geometry"],
                resources: [.copy("Resources/studio_small_09_2k.hdr")]),
        .executableTarget(name: "AntikytheraApp", dependencies: ["Mechanism", "ModernSky", "Geometry", "Renderer"]),
        // NASA's eclipse canon and JPL's Sun and Moon (Data/) are read by path, not bundled.
        .testTarget(name: "MechanismTests", dependencies: ["Mechanism", "ModernSky"], exclude: ["Data"]),
        // Reads MechanismTests' JPL data by path.
        .testTarget(name: "ModernSkyTests", dependencies: ["ModernSky"]),
        .testTarget(name: "GeometryTests", dependencies: ["Geometry", "Mechanism"]),
        // The whole app as `--render`, `--readout` and the control channel run it. Stored
        // reference images are read from References/ by path, not bundled.
        .testTarget(name: "AppTests", dependencies: ["AntikytheraApp", "Mechanism", "ModernSky", "Renderer"],
                    exclude: ["References"]),
        // Reads the source files as text; depends on no module.
        .testTarget(name: "ArchitectureTests"),
    ],
    swiftLanguageModes: [.v6]
)
