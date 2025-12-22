// swift-tools-version: 5.9
import PackageDescription

let package = Package(
	name: "Chat",
	platforms: [.iOS(.v16)],
	products: [
		.library(
			name: "Chat",
			targets: ["ChatDI", "ChatPresentation", "ChatDomain"]
		),
		.library(
			name: "ChatDomain",
			targets: ["ChatDomain"]
		)
	],
	dependencies: [
		.package(path: "../../Core")
	],
	targets: [
		.target(
			name: "ChatDI",
			dependencies: ["ChatDomain", "ChatData", "ChatPresentation"]
		),

		.target(
			name: "ChatDomain",
			dependencies: [.product(name: "CoreDomain", package: "Core")]
		),

		.target(
			name: "ChatData",
			dependencies: [
				"ChatDomain", .product(name: "CoreInfra", package: "Core"),
			]
		),
		
		.target(
			name: "ChatPresentation",
			dependencies: [
				"ChatDomain",
				.product(name: "CoreUI", package: "Core"),
				.product(name: "CoreDomain", package: "Core"),
			]
		),
	]
)
