// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "SoundCloud",
    platforms: [.macOS(.v14)],
    dependencies: [
        .package(url: "https://github.com/swiftlang/swift-testing.git", exact: "6.2.4"),
    ],
    targets: [
        .target(
            name: "SoundCloudCore",
            path: "Sources/SoundCloudCore"
        ),
        .executableTarget(
            name: "SoundCloud",
            dependencies: ["SoundCloudCore"],
            path: "Sources/SoundCloud"
        ),
        .testTarget(
            name: "SoundCloudCoreTests",
            dependencies: [
                "SoundCloudCore",
                .product(name: "Testing", package: "swift-testing"),
            ],
            path: "Tests/SoundCloudCoreTests",
            resources: [.copy("Fixtures")]
        )
    ]
)
