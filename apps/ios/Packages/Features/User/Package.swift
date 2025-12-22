// swift-tools-version: 5.9
import PackageDescription

let package = Package(
	name: "User",
	platforms: [.iOS(.v16)],
	products: [
		.library(
			name: "User",
			targets: ["UserDI", "UserPresentation", "UserDomain"]
		),
		.library(
			name: "UserDomain",
			targets: ["UserDomain"]
		)
	],
	dependencies: [
		.package(path: "../../Core"),
		.package(path: "../Auth")
	],
	targets: [
		.target(
			name: "UserDI",
			dependencies: ["UserDomain", "UserData", "UserPresentation"]
		),
		.target(
			name: "UserDomain",
			dependencies: [
				.product(name: "CoreDomain", package: "Core")
			]
		),
		.target(
			name: "UserData",
			dependencies: [
				"UserDomain",
				.product(name: "CoreInfra", package: "Core"),
			]
		),
		.target(
			name: "UserPresentation",
			dependencies: [
				"UserDomain",
				.product(name: "CoreUI", package: "Core"),
				.product(name: "AuthDomain", package: "Auth")
			]
		),
	]
)
