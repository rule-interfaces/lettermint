// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "lettermint",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Lettermint", targets: ["Lettermint"]),
        .library(name: "Lettermint Types", targets: ["Lettermint Types"]),
        .library(name: "Lettermint HTTP Client", targets: ["Lettermint HTTP Client"]),
        .library(name: "Lettermint Sender", targets: ["Lettermint Sender"]),
        .library(name: "Lettermint Test Support", targets: ["Lettermint Test Support"]),
    ],
    traits: [
        .trait(name: "HTTPClient", description: "Lettermint HTTP Client: the origin and the token header over http-client"),
        .trait(name: "Mail", description: "Lettermint Sender: a Mail.Sender of mail over the interface", enabledTraits: ["HTTPClient"]),
        .trait(name: "Generator", description: "Lettermint Generator: writes the Generated folders from the pinned description"),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/interface", branch: "main"),
        .package(url: "https://github.com/rule-codes/http", branch: "main"),
        .package(url: "https://github.com/rule-codes/http-router", branch: "main", traits: ["Either", "Form", "Interface", "JSON"]),
        .package(url: "https://github.com/rule-codes/form", branch: "main", traits: ["Macros"]),
        .package(
            url: "https://github.com/rule-codes/openapi",
            branch: "main",
            traits: [.trait(name: "Command", condition: .when(traits: ["Generator"]))]
        ),
        .package(
            url: "https://github.com/rule-codes/http-client",
            branch: "main",
            traits: [.trait(name: "Interface", condition: .when(traits: ["HTTPClient"]))]
        ),
        .package(url: "https://github.com/rule-codes/json", branch: "main", traits: ["IETF_RFC_4648", "Macros"]),
        .package(url: "https://github.com/rule-codes/coder", branch: "main", traits: ["Macros", "Syntax"]),
        .package(url: "https://github.com/rule-codes/email", branch: "main"),
        .package(url: "https://github.com/rule-codes/mail", branch: "main"),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3986", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-4648", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-5322", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-9110", branch: "main"),
    ],
    targets: [
        .target(
            name: "Lettermint Types",
            dependencies: [
                .product(name: "Byte", package: "byte"),
                .product(name: "Coder", package: "coder"),
                .product(name: "HTTP", package: "http"),
                .product(name: "HTTP Router", package: "http-router"),
                .product(name: "HTTP Router Interface", package: "http-router"),
                .product(name: "IETF RFC 4648", package: "ietf-rfc-4648"),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110"),
                .product(name: "JSON", package: "json"),
                .product(name: "JSON IETF RFC 4648", package: "json"),
                .product(name: "JSON Macros", package: "json"),
            ]
        ),
        .target(
            name: "Lettermint",
            dependencies: [
                .target(name: "Lettermint Types"),
                .product(name: "Coder Macros", package: "coder"),
                .product(name: "Form", package: "form"),
                .product(name: "Form Macros", package: "form"),
                .product(name: "HTTP", package: "http"),
                .product(name: "HTTP Router", package: "http-router"),
                .product(name: "HTTP Router Form", package: "http-router"),
                .product(name: "HTTP Router Interface", package: "http-router"),
                .product(name: "HTTP Router JSON", package: "http-router"),
                .product(name: "HTTP Router Reply", package: "http-router"),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110"),
                .product(name: "Interface", package: "interface"),
                .product(name: "JSON", package: "json"),
                .product(name: "JSON Macros", package: "json"),
            ]
        ),
        .target(
            name: "Lettermint HTTP Client",
            dependencies: [
                .target(name: "Lettermint"),
                .product(name: "HTTP", package: "http"),
                .product(name: "HTTP Client", package: "http-client"),
                .product(name: "HTTP Client Interface", package: "http-client"),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986"),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110"),
            ]
        ),
        .target(
            name: "Lettermint Sender",
            dependencies: [
                .target(name: "Lettermint"),
                .target(name: "Lettermint HTTP Client"),
                .product(name: "Mail", package: "mail", condition: .when(traits: ["Mail"])),
                .product(name: "Byte", package: "byte", condition: .when(traits: ["Mail"])),
                .product(name: "Email", package: "email", condition: .when(traits: ["Mail"])),
                .product(name: "IETF RFC 5322", package: "ietf-rfc-5322", condition: .when(traits: ["Mail"])),
                .product(name: "HTTP", package: "http", condition: .when(traits: ["Mail"])),
                .product(name: "HTTP Client", package: "http-client", condition: .when(traits: ["Mail"])),
                .product(name: "HTTP Client Interface", package: "http-client", condition: .when(traits: ["Mail"])),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110", condition: .when(traits: ["Mail"])),
                .product(name: "JSON", package: "json", condition: .when(traits: ["Mail"])),
                .product(name: "HTTP Router Interface", package: "http-router", condition: .when(traits: ["Mail"])),
            ]
        ),
        .target(
            name: "Lettermint Test Support",
            dependencies: [
                .target(name: "Lettermint"),
                .product(name: "Interface Test Support", package: "interface"),
            ]
        ),
        .executableTarget(
            name: "Lettermint Generator",
            dependencies: [
                .product(name: "OpenAPI Interface Command", package: "openapi", condition: .when(traits: ["Generator"]))
            ]
        ),
        .testTarget(
            name: "Lettermint HTTP Client Tests",
            dependencies: [
                .target(name: "Lettermint"),
                .target(name: "Lettermint HTTP Client"),
                .target(name: "Lettermint Test Support"),
                .product(name: "Byte", package: "byte"),
                .product(name: "HTTP", package: "http"),
                .product(name: "HTTP Client", package: "http-client"),
                .product(name: "HTTP Client Interface", package: "http-client"),
                .product(name: "HTTP Router", package: "http-router"),
                .product(name: "HTTP Router Interface", package: "http-router"),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110"),
                .product(name: "Interface", package: "interface"),
                .product(name: "Interface Test Support", package: "interface"),
            ]
        ),
        .testTarget(
            name: "Lettermint Test Support Tests",
            dependencies: [
                .target(name: "Lettermint"),
                .target(name: "Lettermint Test Support"),
                .product(name: "Byte", package: "byte"),
                .product(name: "HTTP", package: "http"),
                .product(name: "HTTP Router", package: "http-router"),
                .product(name: "HTTP Router Interface", package: "http-router"),
                .product(name: "IETF RFC 4648", package: "ietf-rfc-4648"),
                .product(name: "IETF RFC 5322", package: "ietf-rfc-5322"),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110"),
                .product(name: "Interface", package: "interface"),
                .product(name: "Interface Test Support", package: "interface"),
            ]
        ),
        .testTarget(
            name: "Lettermint Sender Tests",
            dependencies: [
                .target(name: "Lettermint Sender"),
                .target(name: "Lettermint Test Support"),
                .product(name: "Mail", package: "mail", condition: .when(traits: ["Mail"])),
                .product(name: "Email", package: "email", condition: .when(traits: ["Mail"])),
                .product(name: "HTTP", package: "http"),
                .product(name: "HTTP Router", package: "http-router"),
                .product(name: "HTTP Client", package: "http-client"),
                .product(name: "Byte", package: "byte"),
                .product(name: "IETF RFC 5322", package: "ietf-rfc-5322"),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
