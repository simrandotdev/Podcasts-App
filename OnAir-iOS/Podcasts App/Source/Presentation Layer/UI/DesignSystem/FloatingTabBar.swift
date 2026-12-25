import SwiftUI

/// Background shared by the bars that float over content: the tab bar and the mini player.
private struct FloatingBar: ViewModifier {
    let cornerRadius: CGFloat

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        content
            .background(Color.surface, in: shape)
            .overlay { shape.strokeBorder(Color.hairline.opacity(0.7), lineWidth: 1) }
            .shadow(color: .black.opacity(0.22), radius: 14, y: 8)
    }
}

extension View {
    func floatingBar(cornerRadius: CGFloat = Radius.bar) -> some View {
        modifier(FloatingBar(cornerRadius: cornerRadius))
    }
}

/// A rounded tab bar that floats above the content.
struct FloatingTabBar<Tab: Hashable>: View {
    struct Item {
        let tab: Tab
        let title: String
        let systemImage: String
    }

    let items: [Item]
    let selection: Tab
    /// Called for every tap, including on the tab that's already selected.
    let onSelect: (Tab) -> Void

    var body: some View {
        HStack(spacing: 0) {
            ForEach(items, id: \.tab) { item in
                let isSelected = item.tab == selection
                Button { onSelect(item.tab) } label: {
                    VStack(spacing: 3) {
                        Image(systemName: item.systemImage)
                            .font(.system(size: 20, weight: .semibold))
                            .frame(height: 24)
                        Text(item.title)
                            .font(.caption2.weight(.semibold))
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .foregroundStyle(isSelected ? Color.onAir : Color.inkSecondary)
                    .frame(maxWidth: .infinity, minHeight: 54)
                    .background(isSelected ? Color.surfaceRaised : Color.clear, in: Capsule())
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(item.title)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
                .accessibilityShowsLargeContentViewer {
                    Label(item.title, systemImage: item.systemImage)
                }
            }
        }
        .padding(5)
        // Like the system tab bar, labels don't grow; a long press shows them large instead.
        .dynamicTypeSize(...DynamicTypeSize.large)
        .floatingBar()
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isTabBar)
    }
}
