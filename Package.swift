// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "send-to-chatgpt",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .library(
            name: "SendToChatGPTCore",
            targets: ["SendToChatGPTCore"]
        )
    ],
    dependencies: [
        .package(url: "https://github.com/typelift/SwiftCheck.git", from: "0.12.0")
    ],
    targets: [
        .target(
            name: "SendToChatGPTCore",
            path: "send-to-chatgpt",
            exclude: [
                "Assets.xcassets",
                "Info.plist",
                "send_to_chatgptApp.swift",
                "ContentView.swift"
            ]
        ),
        .testTarget(
            name: "SendToChatGPTTests",
            dependencies: [
                "SendToChatGPTCore",
                "SwiftCheck"
            ],
            path: "send-to-chatgptTests"
        )
    ]
)
