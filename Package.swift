// swift-tools-version: 5.9
// DesignKit: the UI rules of an iOS app, as code. Tokens, styles and generic components, each with
// its rule in its doc comment. Any app can add it as a local or remote package; see README.md.
import PackageDescription

let package = Package(
    name: "DesignKit",
    platforms: [.iOS(.v17)],
    products: [.library(name: "DesignKit", targets: ["DesignKit"])],
    targets: [
        .target(name: "DesignKit"),
        .testTarget(name: "DesignKitTests", dependencies: ["DesignKit"]),
    ]
)
