// swift-tools-version:5.5
import PackageDescription

let package = Package(
    name: "Test_Luxury",
    platforms: [
        .iOS(.v13)
    ],
    dependencies: [
        .package(url: "https://github.com/SnapKit/SnapKit.git", from: "5.0.0")
    ],
    targets: [
        .target(
            name: "Test_Luxury",
            dependencies: ["SnapKit"]
        )
    ]
)
