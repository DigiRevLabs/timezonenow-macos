// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "TimezoneNow",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "TimezoneNow", targets: ["TimezoneNow"]),
        .library(name: "TimezoneCore", targets: ["TimezoneCore"])
    ],
    targets: [
        .target(
            name: "TimezoneCore",
            path: "Sources/TimezoneCore"
        ),
        .executableTarget(
            name: "TimezoneNow",
            dependencies: ["TimezoneCore"],
            path: "Sources/TimezoneNow"
        ),
        .testTarget(
            name: "TimezoneCoreTests",
            dependencies: ["TimezoneCore"],
            path: "Tests/TimezoneCoreTests"
        )
    ]
)

