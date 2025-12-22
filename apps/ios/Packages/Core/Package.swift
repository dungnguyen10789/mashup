	// swift-tools-version: 5.9
import PackageDescription

let package = Package(
	name: "Core",
	platforms: [.iOS(.v16)],
	products: [
		.library(name: "CoreDomain", targets: ["CoreDomain"]),
		.library(name: "CoreInfra", targets: ["CoreInfra"]),
		.library(name: "CoreUI", targets: ["CoreUI"]),
	],
	dependencies: [
		.package(url: "https://github.com/Alamofire/Alamofire.git", .upToNextMajor(from: "5.8.0"))
	],
	targets: [
		.target(name: "CoreDomain"),
		.target(name: "CoreInfra", dependencies: ["CoreDomain", "Alamofire"]),
		.target(name: "CoreUI", dependencies: ["CoreDomain"])
	]
)
