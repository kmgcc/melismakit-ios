// swift-tools-version: 6.1
import PackageDescription

let package = Package(
    name: "MelismaKit",
    platforms: [.iOS(.v18)],
    products: [
        .library(name: "MelismaKit", targets: ["MelismaKit"]),
        .library(name: "MelismaKitSwiftUI", targets: ["MelismaKitSwiftUI"])
    ],
    targets: [
        .target(name: "MelismaKit"),
        .target(name: "MelismaKitSwiftUI", dependencies: ["MelismaKit"]),
        .target(name: "MelismaKitBenchCore", dependencies: ["MelismaKit"]),
        .testTarget(name: "MelismaKitTests", dependencies: ["MelismaKit", "MelismaKitBenchCore"], resources: [.copy("Fixtures")])
    ],
    swiftLanguageModes: [.v5]
)
