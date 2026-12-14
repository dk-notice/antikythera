// swift-tools-version: 6.2
// Antikythera: one package, seven modules. Each may import only the modules listed before it
// (CLAUDE.md, "Architecture (fixed)"); ArchitectureTests also checks which Apple frameworks each
// may use.
import PackageDescription

let package = Package(
    name: "Antikythera",
    platforms: [.macOS("15.0")],
    products: [
        .executable(name: "Antikythera", targets: ["AntikytheraApp"]),
        // The portable core's exports, built to WebAssembly by Web/core/ (step 73).
        .library(name: "WebCore", targets: ["WebCore"]),
    ],
    targets: [
        .target(name: "Mechanism"),
        // The modern sky's formulas, for Re-anchor only: Mechanism never imports it.
        .target(name: "ModernSky"),
        // The letters' outlines are baked into its source (scripts/bake-fonts.sh): no font file.
        .target(name: "Geometry", dependencies: ["Mechanism"]),
        // What is drawn, platform-neutral: materials, finishes, the camera, the draw items and
        // which parts the views show. No Apple framework, so the web version builds it too.
        .target(name: "Scene", dependencies: ["Mechanism", "Geometry"]),
        // Renderer draws Scene's draw items with Metal; it knows no gear by name.
        // The studio image lighting the scene is copied into the module's bundle as it is.
        .target(name: "Renderer", dependencies: ["Geometry", "Scene"],
                resources: [.copy("Resources/studio_small_09_2k.hdr")]),
        // What JavaScript calls: Mechanism, Geometry and Scene's results as plain numbers and
        // text (step 73). Built on the Mac too, where its exports do nothing.
        .target(name: "WebCore", dependencies: ["Mechanism", "ModernSky", "Geometry", "Scene"]),
        .executableTarget(name: "AntikytheraApp", dependencies: ["Mechanism", "ModernSky", "Geometry", "Scene", "Renderer"]),
        // NASA's eclipse canon and JPL's Sun and Moon (Data/) are read by path, not bundled.
        .testTarget(name: "MechanismTests", dependencies: ["Mechanism", "ModernSky"], exclude: ["Data"]),
        // Reads MechanismTests' JPL data by path.
        .testTarget(name: "ModernSkyTests", dependencies: ["ModernSky"]),
        .testTarget(name: "GeometryTests", dependencies: ["Geometry", "Mechanism"]),
        // What Scene decides with no GPU: the bronze's age, the cutaway's wedge, the transforms
        // and the design lock. The approved design manifest is read from References/ by path.
        .testTarget(name: "SceneTests", dependencies: ["Scene", "Geometry", "Mechanism"], exclude: ["References"]),
        // The whole app as `--render`, `--readout` and the control channel run it. Stored
        // reference images are read from References/ by path, not bundled.
        .testTarget(name: "AppTests", dependencies: ["AntikytheraApp", "Mechanism", "ModernSky", "Scene", "Renderer"],
                    exclude: ["References"]),
        // The options' codes JavaScript passes the core (step 73).
        .testTarget(name: "WebCoreTests", dependencies: ["WebCore", "Mechanism"]),
        // Reads the source files as text; depends on no module.
        .testTarget(name: "ArchitectureTests"),
    ],
    swiftLanguageModes: [.v6]
)
