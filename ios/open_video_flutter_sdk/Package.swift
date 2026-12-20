// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "open_video_flutter_sdk",
    platforms: [.iOS("15.0")],
    products: [
        .library(name: "open-video-flutter-sdk", targets: ["open_video_flutter_sdk"])
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework"),
        .package(url: "https://github.com/ezoic/open-video-swift-sdk.git", exact: "0.2.0")
    ],
    targets: [
        .target(
            name: "open_video_flutter_sdk",
            dependencies: [
                .product(name: "FlutterFramework", package: "FlutterFramework"),
                .product(name: "OpenVideo", package: "open-video-swift-sdk")
            ],
            exclude: ["NativeCore"],
            resources: [.process("PrivacyInfo.xcprivacy")]
        )
    ]
)
