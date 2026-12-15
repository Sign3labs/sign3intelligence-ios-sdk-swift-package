// swift-tools-version: 6.0
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription
let version = "2.0.1"
let package = Package(
    name: "Sign3Intelligence",
    products: [
        .library(
            name: "Sign3Intelligence",
            targets: ["Sign3Intelligence"]),
    ],
    targets: [
        .binaryTarget(
            name: "Sign3Intelligence",
            url: "https://cdn.sign3.in/mobile-sdk/ios/test/intelligence/v\(version)/Sign3Intelligence.xcframework.zip",
            checksum: "ddca1cab56198f37bca651a3bd5a65a3d0afadeedb7e3a6d82a9afa41f773613"
        )
    ]
)
