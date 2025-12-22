// swift-tools-version: 5.9
import PackageDescription

let package = Package(
	name: "Auth",
	platforms: [.iOS(.v16)],
	products: [
		.library(
			name: "Auth",
			targets: ["AuthDI", "AuthDomain", "AuthPresentation"]
		),
		.library(
			name: "AuthDomain",
			targets: ["AuthDomain"]
		)
	],
	dependencies: [
		.package(path: "../../Core")
	],
	targets: [
		.target(
			name: "AuthDI",
			dependencies: ["AuthDomain", "AuthData", "AuthPresentation"]
		),
		.target(
			name: "AuthDomain",
			dependencies: [.product(name: "CoreDomain", package: "Core")]
		),
		.target(
			name: "AuthData",
			dependencies: [
				"AuthDomain", .product(name: "CoreInfra", package: "Core"),
			]
		),
		.target(
			name: "AuthPresentation",
			dependencies: [
				"AuthDomain", .product(name: "CoreUI", package: "Core"),
			]
		),
	]
)
