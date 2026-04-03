// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "OrbitTime",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(
            name: "OrbitTime",
            path: "Sources",
            resources: [
                .copy("../Resources/Info.plist")
            ]
        )
    ]
)
