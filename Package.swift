// swift-tools-version: 6.2
// Antikythera: one package, seven modules. Each may import only the modules above it in the
// table in CLAUDE.md, "Architecture (fixed)"; ArchitectureTests checks that, and which Apple
// frameworks each may use.
import PackageDescription

// The portable modules and their tests, which also build on Linux (the CI, step 76b) and in
// WebAssembly. The Mac-only ones (Renderer, the App and AppTests) are added below on macOS only.
var products: [Product] = [
    // The portable core's exports, built to WebAssembly by Web/core/ (step 73).
    .library(name: "WebCore", targets: ["WebCore"]),
]
var targets: [Target] = [
    .target(name: "Mechanism"),
    // The modern sky's formulas, for Re-anchor only: Mechanism never imports it.
    .target(name: "ModernSky"),
    // The letters' outlines are baked into its source (scripts/bake-fonts.sh): no font file.
    .target(name: "Geometry", dependencies: ["Mechanism"]),
    // What is drawn, platform-neutral: materials, finishes, the camera, the draw items and
    // which parts the views show. No Apple framework, so the web version builds it too.
    .target(name: "Scene", dependencies: ["Mechanism", "Geometry"]),
    // What JavaScript calls: Mechanism, Geometry and Scene's results as plain numbers and
    // text (step 73). Built on the Mac too, where its exports do nothing.
    .target(name: "WebCore", dependencies: ["Mechanism", "ModernSky", "Geometry", "Scene"]),
    // NASA's eclipse canon and JPL's Sun and Moon (Data/) are read by path, not bundled.
    .testTarget(name: "MechanismTests", dependencies: ["Mechanism", "ModernSky"], exclude: ["Data"]),
    // Reads MechanismTests' JPL data by path.
    .testTarget(name: "ModernSkyTests", dependencies: ["ModernSky"]),
    .testTarget(name: "GeometryTests", dependencies: ["Geometry", "Mechanism"]),
    // What Scene decides with no GPU: the bronze's age, the cutaway's wedge, the transforms
    // and the design lock. The approved design manifest is read from References/ by path.
    .testTarget(name: "SceneTests", dependencies: ["Scene", "Geometry", "Mechanism"], exclude: ["References"]),
    // The options' codes JavaScript passes the core (step 73), and what core.js copies (step 76c).
    .testTarget(name: "WebCoreTests", dependencies: ["WebCore", "Mechanism", "Geometry", "Scene"]),
    // Reads the source files as text; depends on no module.
    .testTarget(name: "ArchitectureTests"),
]

#if os(macOS)
products.insert(.executable(name: "Antikythera", targets: ["AntikytheraApp"]), at: 0)
targets += [
    // Renderer draws Scene's draw items with Metal; it knows no gear by name.
    // The studio image lighting the scene is copied into the module's bundle as it is.
    .target(name: "Renderer", dependencies: ["Geometry", "Scene"],
            resources: [.copy("Resources/studio_small_09_2k.hdr")]),
    // The guide's cards (step 80a), Markdown read at launch, copied into the module's bundle.
    .executableTarget(name: "AntikytheraApp", dependencies: ["Mechanism", "ModernSky", "Geometry", "Scene", "Renderer"],
                      resources: [.copy("Resources/guide.md")]),
    // The whole app as `--render`, `--readout` and the control channel run it. Stored
    // reference images are read from References/ by path, not bundled.
    .testTarget(name: "AppTests", dependencies: ["AntikytheraApp", "Mechanism", "ModernSky", "Scene", "Renderer"],
                exclude: ["References"]),
]
#endif

let package = Package(
    name: "Antikythera",
    platforms: [.macOS("15.0")],
    products: products,
    targets: targets,
    swiftLanguageModes: [.v6]
)
