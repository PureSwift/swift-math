// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "swift-math",
    products: [
        .library(name: "SwiftMath", targets: ["SwiftMath"]),
    ],
    targets: [
        // Elementary functions ported from musl's libm: no imports, so it
        // builds as Embedded Swift and gives the same bits everywhere.
        .target(name: "SwiftMath"),
        .testTarget(name: "SwiftMathTests", dependencies: ["SwiftMath"]),
    ]
)
