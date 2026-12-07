// swift-tools-version: 6.2
// Antikythera: one package, four modules. Each may import only the modules listed before it
// (CLAUDE.md, "Architecture (fixed)"); ArchitectureTests also checks which Apple frameworks each
// may use.
import PackageDescription

let package = Package(
    name: "Antikythera",
    platforms: [.macOS("27.0")],
    products: [
        .executable(name: "Antikythera", targets: ["AntikytheraApp"]),
    ],
    targets: [
        .target(name: "Mechanism"),
        .target(name: "Geometry", dependencies: ["Mechanism"]),
        // Renderer knows meshes and materials, not gears: it uses Geometry's types only.
        // The studio image lighting the scene is copied into the module's bundle as it is.
        .target(name: "Renderer", dependencies: ["Geometry"],
                resources: [.copy("Resources/studio_small_09_2k.hdr")]),
        .executableTarget(name: "AntikytheraApp", dependencies: ["Mechanism", "Geometry", "Renderer"]),
        // NASA's eclipse canon and JPL's Sun and Moon (Data/) are read by path, not bundled.
        .testTarget(name: "MechanismTests", dependencies: ["Mechanism"], exclude: ["Data"]),
        .testTarget(name: "GeometryTests", dependencies: ["Geometry", "Mechanism"]),
        // The whole app as `--render`, `--readout` and the control channel run it. Stored
        // reference images are read from References/ by path, not bundled.
        .testTarget(name: "AppTests", dependencies: ["AntikytheraApp", "Mechanism", "Renderer"],
                    exclude: ["References"]),
        // Reads the source files as text; depends on no module.
        .testTarget(name: "ArchitectureTests"),
    ],
    swiftLanguageModes: [.v6]
)
