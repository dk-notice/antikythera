// swift-tools-version: 6.2
// The portable core as one WebAssembly file (step 73): the main package's WebCore module, linked
// as a "reactor" (a library JavaScript calls into, with no main program that runs and exits).
// A package of its own, so the Mac app's package gains no WebAssembly-only flags; built with the
// open-source toolchain and the Swift SDK for WebAssembly by build.sh (docs/features/web-core.md).
import PackageDescription

let package = Package(
    name: "AntikytheraCore",
    platforms: [.macOS("15.0")],
    dependencies: [.package(name: "Antikythera", path: "../..")],
    targets: [
        .executableTarget(
            name: "AntikytheraCore",
            dependencies: [.product(name: "WebCore", package: "Antikythera")],
            linkerSettings: [.unsafeFlags(["-Xclang-linker", "-mexec-model=reactor"])]),
    ],
    swiftLanguageModes: [.v6]
)
