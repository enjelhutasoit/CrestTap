// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "CrestTap",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "CrestTap", targets: ["CrestTap"]),
        .library(name: "CrestC", targets: ["CrestC"])
    ],
    targets: [
        .target(name: "CrestCore"),
        .target(name: "CrestC", dependencies: ["CrestCore"]),
        .target(
            name: "CrestTap",
            dependencies: ["CrestCore"],
            swiftSettings: [.interoperabilityMode(.Cxx)]
        ),
        .testTarget(
            name: "CrestTapTests",
            dependencies: ["CrestTap"],
            swiftSettings: [.interoperabilityMode(.Cxx)]
        )
    ],
    cxxLanguageStandard: .cxx20
)
