// swift-tools-version: 6.0
import PackageDescription

// Keeps the same source tree buildable as a Swift Package for command-line validation.
let package = Package(
    name: "MenuBarCalendar",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(
            name: "MenuBarCalendar",
            targets: ["MenuBarCalendar"]
        )
    ],
    dependencies: [
        .package(url: "https://github.com/6tail/tyme4swift.git", exact: "1.5.2")
    ],
    targets: [
        .executableTarget(
            name: "MenuBarCalendar",
            dependencies: [.product(name: "Tyme4Swift", package: "tyme4swift")],
            path: ".",
            exclude: [
                ".build",
                ".DerivedData",
                ".git",
                "Assets.xcassets",
                "MenuBarCalendar.xcodeproj",
                "README-assets",
                "Releases",
                "SupportingFiles",
                "Tests",
                "Tools",
                ".DS_Store",
                "CHANGELOG.md",
                "README.md"
            ],
            sources: [
                "App",
                "Models",
                "Services",
                "Support",
                "ViewModels",
                "Views"
            ],
            resources: [
                .process("Resources")
            ]
        ),
        .testTarget(
            name: "MenuBarCalendarTests",
            dependencies: ["MenuBarCalendar"]
        )
    ]
)
