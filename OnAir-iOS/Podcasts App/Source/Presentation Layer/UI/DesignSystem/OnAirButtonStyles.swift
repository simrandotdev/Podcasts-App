import SwiftUI

/// Capsule buttons for a screen's main actions.
struct OnAirButtonStyle: ButtonStyle {
    enum Kind { case primary, secondary }

    @Environment(\.isEnabled) private var isEnabled
    var kind = Kind.primary
    var fillsWidth = true

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(kind == .primary ? Color.onAccent : Color.primary)
            .padding(.horizontal, 20)
            .frame(maxWidth: fillsWidth ? .infinity : nil, minHeight: 50)
            .background(kind == .primary ? Color.onAir : Color.surfaceRaised, in: Capsule())
            .contentShape(Capsule())
            .opacity(isEnabled ? (configuration.isPressed ? 0.7 : 1) : 0.45)
    }
}

/// Round icon buttons. The tap target is always at least 44 points.
struct CircleButtonStyle: ButtonStyle {
    enum Kind { case accent, raised, plain }

    @Environment(\.isEnabled) private var isEnabled
    var kind = Kind.raised
    var diameter: CGFloat = 44

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .labelStyle(.iconOnly)
            .foregroundStyle(kind == .accent ? Color.onAccent : Color.primary)
            .frame(width: diameter, height: diameter)
            .background(fill, in: Circle())
            .frame(minWidth: 44, minHeight: 44)
            .contentShape(Rectangle())
            .opacity(isEnabled ? (configuration.isPressed ? 0.5 : 1) : 0.35)
    }

    private var fill: Color {
        switch kind {
        case .accent: return .onAir
        case .raised: return .surfaceRaised
        case .plain: return .clear
        }
    }
}

extension ButtonStyle where Self == OnAirButtonStyle {
    static var onAirPrimary: Self { Self(kind: .primary) }
    static var onAirSecondary: Self { Self(kind: .secondary) }
}

extension ButtonStyle where Self == CircleButtonStyle {
    static func circle(_ kind: CircleButtonStyle.Kind = .raised, diameter: CGFloat = 44) -> Self {
        Self(kind: kind, diameter: diameter)
    }
}
