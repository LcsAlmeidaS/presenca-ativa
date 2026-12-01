// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "PresencaAtiva",
    platforms: [.macOS(.v13)],
    targets: [
        .target(name: "PresencaCore"),
        .executableTarget(name: "PresencaAtiva", dependencies: ["PresencaCore"]),
        .executableTarget(name: "Verificacoes", dependencies: ["PresencaCore"]),
    ]
)
