// swift-tools-version: 6.2
// The WebAssembly probe (step 68): Mechanism and ModernSky built for the browser, printing what
// `--readout` prints, so the two can be compared. A package of its own, so the Mac app's package
// gains no target; built with the open-source toolchain and the Swift SDK for WebAssembly
// (docs/features/web-core.md).
import PackageDescription

let package = Package(
    name: "ReadoutProbe",
    platforms: [.macOS("15.0")],
    dependencies: [.package(name: "Antikythera", path: "../..")],
    targets: [
        .executableTarget(name: "ReadoutProbe", dependencies: [
            .product(name: "Mechanism", package: "Antikythera"),
            .product(name: "ModernSky", package: "Antikythera"),
        ]),
    ],
    swiftLanguageModes: [.v6]
)
