import SwiftUI

extension AnyTransition {

	public static var blurCrossFade: AnyTransition {
		.modifier(
			active: BlurFadeModifier(blur: 10, opacity: 0),
			identity: BlurFadeModifier(blur: 0, opacity: 1)
		)
	}

	public static var springPop: AnyTransition {
		.scale(scale: 0.85)
			.combined(with: .opacity)
	}

	public static var fadeScale: AnyTransition {
		.asymmetric(
			insertion: .opacity.combined(with: .scale(scale: 1.05)),
			removal: .opacity.combined(with: .scale(scale: 0.95))
		)
	}

	public static func slideUp(_ distance: CGFloat = 50) -> AnyTransition {
		.move(edge: .bottom).combined(with: .opacity)
	}

	public static func slideDown(_ distance: CGFloat = 50) -> AnyTransition {
		.move(edge: .top).combined(with: .opacity)
	}

	public static func slideLeft(_ distance: CGFloat = 50) -> AnyTransition {
		.move(edge: .trailing).combined(with: .opacity)
	}

	public static func slideRight(_ distance: CGFloat = 50) -> AnyTransition {
		.move(edge: .leading).combined(with: .opacity)
	}

	public static var heroDepth: AnyTransition {
		.modifier(
			active: DepthModifier(depth: 0.9, opacity: 0),
			identity: DepthModifier(depth: 1, opacity: 1)
		)
	}

	public static var zoomOut: AnyTransition {
		.modifier(
			active: ZoomModifier(scale: 1.1, opacity: 0),
			identity: ZoomModifier(scale: 1, opacity: 1)
		)
	}

	public static var materialFade: AnyTransition {
		.modifier(
			active: MaterialFadeModifier(blur: 12, opacity: 0),
			identity: MaterialFadeModifier(blur: 0, opacity: 1)
		)
	}
}

// MARK: - Custom Modifiers

public struct BlurFadeModifier: ViewModifier {
	public let blur: CGFloat
	public let opacity: CGFloat
	public func body(content: Content) -> some View {
		content
			.blur(radius: blur)
			.opacity(opacity)
	}
}

public struct DepthModifier: ViewModifier {
	public let depth: CGFloat
	public let opacity: CGFloat

	public func body(content: Content) -> some View {
		content
			.scaleEffect(depth)
			.opacity(opacity)
	}
}

public struct ZoomModifier: ViewModifier {
	public let scale: CGFloat
	public let opacity: CGFloat

	public func body(content: Content) -> some View {
		content
			.scaleEffect(scale)
			.opacity(opacity)
	}
}

public struct MaterialFadeModifier: ViewModifier {
	public let blur: CGFloat
	public let opacity: CGFloat
	public func body(content: Content) -> some View {
		content
			.blur(radius: blur)
			.opacity(opacity)
	}
}
