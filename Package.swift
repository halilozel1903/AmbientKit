// swift-tools-version: 6.2

import PackageDescription

let package = Package(
    name: "AmbientKit",
    platforms: [
        .tvOS(.v17),
        .iOS(.v17)
    ],
    products: [
        .library(name: "AmbientKit", targets: ["AmbientKit"])
    ],
    targets: [
        .target(name: "AmbientKit"),
        .testTarget(name: "AmbientKitTests", dependencies: ["AmbientKit"])
    ]
)
