import SwiftUI
import UIKit

// The design system's foundations. Everything in this folder takes plain values and closures, never view
// models, so any screen can use it. `DesignSystemGallery` previews every component.

// MARK: - Color

extension Color {
    /// Behind every screen: the app icon's midnight navy, or a cool off-white in light mode.
    static let canvas = Color(light: 0xF5F6FB, dark: 0x080A14)
    /// Cards, list rows and the floating bars.
    static let surface = Color(light: 0xFFFFFF, dark: 0x131725)
    /// Controls that sit on a surface: round buttons, the selected tab, secondary buttons.
    static let surfaceRaised = Color(light: 0xE6E9F3, dark: 0x1E2335)
    /// Separators, outlines and empty progress tracks.
    static let hairline = Color(light: 0xD5DAE8, dark: 0x333A52)
    /// Supporting text. At least 4.5:1 on `canvas`, `surface` and `surfaceRaised`.
    static let inkSecondary = Color(light: 0x525A73, dark: 0xA3AABF)
    /// Text and icons on a `Color.onAir` fill.
    static let onAccent = Color(light: 0xFFFFFF, dark: 0x1B0B00)

    init(light: UInt32, dark: UInt32) {
        self.init(uiColor: UIColor { $0.userInterfaceStyle == .dark ? UIColor(hex: dark) : UIColor(hex: light) })
    }
}

extension UIColor {
    convenience init(hex: UInt32) {
        self.init(red: CGFloat(hex >> 16 & 0xFF) / 255, green: CGFloat(hex >> 8 & 0xFF) / 255,
                  blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
    }
}

// MARK: - Type

extension Font {
    /// The wide, heavy voice of the app, for titles and big numbers. Scales with Dynamic Type.
    static func display(_ style: Font.TextStyle, weight: Font.Weight = .heavy) -> Font {
        .system(style, design: .default, weight: weight).width(.expanded)
    }
}

// MARK: - Shape

enum Radius {
    /// Corner radius that keeps artwork looking the same at any size.
    static func artwork(_ side: CGFloat) -> CGFloat { min(max(side * 0.13, 8), 32) }
    static let card: CGFloat = 22
    static let bar: CGFloat = 32
}

extension View {
    /// A filled card, the standard container for grouped content.
    func surfaceCard(padding: CGFloat = 14, cornerRadius: CGFloat = Radius.card) -> some View {
        self.padding(padding)
            .background(Color.surface, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
    }

    /// Paints a scrolling screen or list with the app's canvas color.
    func canvasBackground() -> some View {
        scrollContentBackground(.hidden)
            .background(Color.canvas.ignoresSafeArea())
    }
}

extension View {
    /// Keeps iOS 26's top blur off artwork that runs under the navigation bar.
    @ViewBuilder func topScrollEdgeEffectHidden(_ isHidden: Bool) -> some View {
        if #available(iOS 26, *) {
            scrollEdgeEffectHidden(isHidden, for: .top)
        } else {
            self
        }
    }
}

enum OnAirAppearance {
    /// Gives system navigation bars the display typeface. Call once at launch.
    @MainActor static func configureNavigationBars() {
        let bar = UINavigationBar.appearance()
        bar.largeTitleTextAttributes = [.font: displayFont(.largeTitle, size: 32, weight: .heavy)]
        bar.titleTextAttributes = [.font: displayFont(.headline, size: 16, weight: .bold)]
    }

    private static func displayFont(_ style: UIFont.TextStyle, size: CGFloat, weight: UIFont.Weight) -> UIFont {
        // Navigation bar titles don't grow without limit; the cap keeps long titles on one line.
        UIFontMetrics(forTextStyle: style).scaledFont(for: .systemFont(ofSize: size, weight: weight, width: .expanded),
                                                      maximumPointSize: size * 1.15)
    }
}
