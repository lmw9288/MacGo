// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "MacGo",
    platforms: [
        .macOS(.v14),
        .iOS(.v17)
    ],
    products: [
        .library(name: "GoCore", targets: ["GoCore"]),
        .executable(name: "MacGoApp", targets: ["MacGoApp"])
    ],
    targets: [
        .target(
            name: "GoCore",
            path: "Sources/GoCore"
        ),
        .executableTarget(
            name: "MacGoApp",
            dependencies: ["GoCore"],
            path: "Sources/MacGoApp"
        ),
        .testTarget(
            name: "GoCoreTests",
            dependencies: ["GoCore"],
            path: "Tests/GoCoreTests"
        )
    ]
)
