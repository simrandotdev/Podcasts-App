import SwiftUI
import UIKit

/// Picks a deep background color out of a podcast's artwork, dark enough for white text.
enum ArtworkTint {
    /// The app icon's navy, used until artwork loads or when it has no color of its own.
    static let fallback = Color(uiColor: UIColor(hex: 0x11163F))

    private static let cache = NSCache<NSString, UIColor>()

    static func cached(_ urlString: String?) -> Color? {
        urlString.flatMap { cache.object(forKey: $0 as NSString) }.map { Color(uiColor: $0) }
    }

    /// Loads artwork through the shared URL cache, which `AsyncImage` also uses. Nil if it can't be loaded.
    static func load(_ urlString: String?) async -> Color? {
        if let cached = cached(urlString) { return cached }
        guard let urlString, let url = URL(string: urlString),
              let (data, _) = try? await URLSession.shared.data(from: url),
              let color = await Task.detached(operation: { UIImage(data: data).flatMap(color(from:)) }).value
        else { return nil }
        cache.setObject(color, forKey: urlString as NSString)
        return Color(uiColor: color)
    }

    /// The image's most common strong hue at a fixed low brightness, or nil if the image is nearly gray.
    static func color(from image: UIImage) -> UIColor? {
        guard let source = image.cgImage else { return nil }
        let side = 24
        var pixels = [UInt8](repeating: 0, count: side * side * 4)
        let drawn = pixels.withUnsafeMutableBytes { buffer -> Bool in
            guard let context = CGContext(data: buffer.baseAddress, width: side, height: side, bitsPerComponent: 8,
                                          bytesPerRow: side * 4, space: CGColorSpaceCreateDeviceRGB(),
                                          bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
            context.draw(source, in: CGRect(x: 0, y: 0, width: side, height: side))
            return true
        }
        guard drawn else { return nil }

        // Vote for one of 12 hues, weighted by how colorful each pixel is.
        var weights = [CGFloat](repeating: 0, count: 12)
        var hues = weights, saturations = weights
        for index in stride(from: 0, to: pixels.count, by: 4) {
            var hue: CGFloat = 0, saturation: CGFloat = 0, brightness: CGFloat = 0
            UIColor(red: CGFloat(pixels[index]) / 255, green: CGFloat(pixels[index + 1]) / 255,
                    blue: CGFloat(pixels[index + 2]) / 255, alpha: 1)
                .getHue(&hue, saturation: &saturation, brightness: &brightness, alpha: nil)
            let weight = saturation * brightness
            let bucket = min(Int(hue * 12), 11)
            weights[bucket] += weight
            hues[bucket] += hue * weight
            saturations[bucket] += saturation * weight
        }
        guard let best = weights.indices.max(by: { weights[$0] < weights[$1] }),
              weights[best] / CGFloat(side * side) > 0.02 else { return nil }
        return UIColor(hue: hues[best] / weights[best],
                       saturation: min(max(saturations[best] / weights[best], 0.45), 0.75),
                       brightness: 0.27, alpha: 1)
    }
}

/// Fills behind its content with the artwork's tint, and draws the content for a dark background.
private struct ArtworkTintedBackground: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let urlString: String?
    let cornerRadius: CGFloat
    let ignoresSafeArea: Bool
    @State private var loaded: Color?

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        content
            .environment(\.colorScheme, .dark)
            .background {
                shape.fill(loaded ?? ArtworkTint.cached(urlString) ?? ArtworkTint.fallback)
                    .ignoresSafeArea(edges: ignoresSafeArea ? .all : [])
            }
            .animation(reduceMotion ? nil : .easeInOut(duration: 0.4), value: loaded)
            .task(id: urlString) { loaded = await ArtworkTint.load(urlString) }
    }
}

extension View {
    func artworkTintedBackground(_ urlString: String?, cornerRadius: CGFloat = 0,
                                 ignoresSafeArea: Bool = false) -> some View {
        modifier(ArtworkTintedBackground(urlString: urlString, cornerRadius: cornerRadius,
                                         ignoresSafeArea: ignoresSafeArea))
    }
}
