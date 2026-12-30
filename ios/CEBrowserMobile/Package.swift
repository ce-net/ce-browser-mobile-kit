// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "CEBrowserMobile",
    platforms: [
        .iOS(.v16),
        .macOS(.v13)
    ],
    products: [
        .library(
            name: "CEBrowserMobile",
            targets: ["CEBrowserMobile"]
        )
    ],
    targets: [
        .target(
            name: "CEBrowserMobile",
            path: "Sources/CEBrowserMobile"
        )
    ]
)
