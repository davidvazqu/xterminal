// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "xterminal",
    platforms: [.macOS(.v13)],
    dependencies: [
        .package(url: "https://github.com/migueldeicaza/SwiftTerm.git", exact: "1.13.0")
    ],
    targets: [
        .executableTarget(name: "xterminal", dependencies: ["SwiftTerm"])
    ]
)
