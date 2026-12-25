import SwiftUI

/// A bar split into colored parts, one per amount, such as the space each download uses.
struct ShareBar: View {
    let amounts: [Double]

    /// Bright colors that sit well together on the canvas, reused in order.
    private static let colors = [0x2FA7A6, 0xE0A500, 0x7B6BE0, 0xFF7657, 0x6BB03A, 0x3F7BFF].map {
        Color(uiColor: UIColor(hex: $0))
    }
    private let gap: CGFloat = 3

    var body: some View {
        GeometryReader { proxy in
            HStack(spacing: gap) {
                ForEach(Array(Self.widths(for: amounts, in: proxy.size.width, gap: gap).enumerated()), id: \.offset) {
                    index, width in
                    RoundedRectangle(cornerRadius: 3, style: .continuous)
                        .fill(Self.colors[index % Self.colors.count])
                        .frame(width: width)
                }
            }
        }
        .frame(height: 14)
        .clipShape(Capsule())
        .accessibilityHidden(true)
    }

    /// Each part's width. Parts share the space in proportion, but none is too thin to see. The smallest are
    /// merged into the last part when there are more than fit.
    static func widths(for amounts: [Double], in width: CGFloat, gap: CGFloat, minimum: CGFloat = 4) -> [CGFloat] {
        var amounts = amounts.filter { $0 > 0 }.sorted(by: >)
        let limit = max(Int((width + gap) / (minimum + gap)), 0)
        guard limit > 0, !amounts.isEmpty else { return [] }
        if amounts.count > limit {
            amounts = Array(amounts.prefix(limit - 1)) + [amounts.dropFirst(limit - 1).reduce(0, +)]
        }
        let available = width - gap * CGFloat(amounts.count - 1)
        let shared = available - minimum * CGFloat(amounts.count)
        let total = amounts.reduce(0, +)
        return amounts.map { minimum + shared * CGFloat($0 / total) }
    }
}
