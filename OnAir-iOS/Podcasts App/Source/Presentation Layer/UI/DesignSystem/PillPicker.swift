import SwiftUI

/// A row of choices in a capsule, with the selected one filled. Becomes a two-column grid when large text
/// doesn't fit on one row.
struct PillPicker<Value: Hashable>: View {
    let options: [Value]
    let selection: Value
    let title: (Value) -> String
    let accessibilityTitle: (Value) -> String
    let onSelect: (Value) -> Void

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 0) {
                ForEach(options, id: \.self) { button($0) }
            }
            Grid(horizontalSpacing: 0, verticalSpacing: 4) {
                ForEach(Array(stride(from: 0, to: options.count, by: 2)), id: \.self) { start in
                    GridRow {
                        ForEach(options[start..<min(start + 2, options.count)], id: \.self) { button($0) }
                    }
                }
            }
        }
        .padding(4)
        .background(Color.primary.opacity(0.09), in: RoundedRectangle(cornerRadius: 26, style: .continuous))
        .accessibilityElement(children: .contain)
    }

    private func button(_ option: Value) -> some View {
        let isSelected = option == selection
        return Button { onSelect(option) } label: {
            Text(title(option))
                .font(.subheadline.weight(.bold).monospacedDigit())
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .padding(.horizontal, 6)
                .foregroundStyle(isSelected ? Color.canvas : Color.primary)
                .frame(maxWidth: .infinity, minHeight: 44)
                .background(isSelected ? Color.primary : Color.clear, in: Capsule())
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityTitle(option))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
