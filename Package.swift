// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "MiTerminal",
    platforms: [.macOS(.v13)],
    dependencies: [
        .package(url: "https://github.com/migueldeicaza/SwiftTerm.git", exact: "1.13.0")
    ],
    targets: [
        .executableTarget(name: "MiTerminal", dependencies: ["SwiftTerm"])
    ]
)
