// swift-tools-version: 5.8
import PackageDescription

let package = Package(
    name: "SampleApp",
    platforms: [
        .iOS(.v16),
        .macOS(.v13)
    ],
    products: [
        .executable(
            name: "SampleApp",
            targets: ["AppModule"]
        )
    ],
    dependencies: [
        .package(path: "../")
    ],
    targets: [
        .executableTarget(
            name: "AppModule",
            dependencies: [
                .product(name: "Localflow", package: "localflow-ios")
            ],
            path: "."
        )
    ]
)
