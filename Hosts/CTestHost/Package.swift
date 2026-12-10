// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "CrestTapCTestHost",
    platforms: [.macOS(.v14)],
    dependencies: [.package(name: "CrestTap", path: "../..")],
    targets: [
        .executableTarget(name: "CrestTapCTestHost", dependencies: [
            .product(name: "CrestC", package: "CrestTap")
        ])
    ]
)
