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
        .target(name: "Renderer", dependencies: ["Geometry"]),
        .executableTarget(name: "AntikytheraApp", dependencies: ["Mechanism", "Geometry", "Renderer"]),
        // Reads the source files as text; depends on no module.
        .testTarget(name: "ArchitectureTests"),
    ],
    swiftLanguageModes: [.v6]
)
