import SwiftUI

/// The app's signature control: a radio tuner that scrubs. Drag anywhere on it to move the needle by that
/// distance, or tap to jump. VoiceOver gets an ordinary slider.
struct TunerDial: View {
    /// The position to show, in the same unit as `total`.
    let value: Double
    let total: Double
    let label: String
    /// Reads a position aloud, such as "12 minutes".
    let describe: (Double) -> String
    /// Called while dragging, before anything is committed.
    let onScrub: (Double) -> Void
    /// Called when the finger lifts, on a tap, and for each VoiceOver adjustment.
    let onCommit: (Double) -> Void

    @Environment(\.isEnabled) private var isEnabled
    @State private var dragStart: Double?
    @GestureState private var isTouching = false

    var body: some View {
        GeometryReader { proxy in
            TunerTicks(fraction: fraction)
                .contentShape(Rectangle())
                .gesture(
                    SpatialTapGesture()
                        .onEnded { onCommit(Self.position(at: $0.location.x, width: proxy.size.width, total: total)) }
                )
                .simultaneousGesture(
                    DragGesture(minimumDistance: 8)
                        .updating($isTouching) { _, state, _ in state = true }
                        .onChanged { drag in
                            guard dragStart != nil || abs(drag.translation.width) > abs(drag.translation.height) else { return }
                            let start = dragStart ?? value
                            dragStart = start
                            onScrub(Self.position(from: start, moved: drag.translation.width,
                                                  width: proxy.size.width, total: total))
                        }
                        .onEnded { drag in
                            guard let start = dragStart else { return }
                            dragStart = nil
                            onCommit(Self.position(from: start, moved: drag.translation.width,
                                                   width: proxy.size.width, total: total))
                        }
                )
        }
        .frame(height: 56)
        // The system can cancel a drag without ending it; settle where the needle is.
        .onChange(of: isTouching) { _, isTouching in
            guard !isTouching, dragStart != nil else { return }
            dragStart = nil
            onCommit(value)
        }
        .opacity(isEnabled ? 1 : 0.5)
        // Media timelines run left to right in every language.
        .environment(\.layoutDirection, .leftToRight)
        .sensoryFeedback(.selection, trigger: Int(fraction * 20)) { _, _ in dragStart != nil }
        .accessibilityRepresentation {
            Slider(value: Binding(get: { min(max(value, 0), max(total, 1)) }, set: onCommit),
                   in: 0...max(total, 1), step: max(total / 20, 1)) { Text(label) }
                .accessibilityValue(describe(value))
        }
    }

    private var fraction: Double { total > 0 ? min(max(value / total, 0), 1) : 0 }

    static func position(at x: CGFloat, width: CGFloat, total: Double) -> Double {
        guard width > 0, total > 0 else { return 0 }
        return min(max(Double(x / width), 0), 1) * total
    }

    static func position(from start: Double, moved distance: CGFloat, width: CGFloat, total: Double) -> Double {
        guard width > 0, total > 0 else { return 0 }
        return min(max(start + Double(distance / width) * total, 0), total)
    }
}

/// The dial's face: tick marks that light up behind the needle and fade at both ends.
struct TunerTicks: View {
    /// Needle position, 0...1, or nil for a dial with no needle.
    let fraction: Double?

    var body: some View {
        Canvas { context, size in
            let spacing: CGFloat = 6
            let count = max(Int(size.width / spacing), 1)
            for index in 0..<count {
                let position = (CGFloat(index) + 0.5) / CGFloat(count)
                let height = size.height * (index % 5 == 0 ? 0.62 : 0.34)
                let tick = CGRect(x: position * size.width - 1, y: (size.height - height) / 2, width: 2, height: height)
                let isPassed = fraction.map { Double(position) < $0 } ?? false
                let edgeFade = min(1, 0.25 + min(position, 1 - position) * 5)
                context.opacity = Double(edgeFade) * (isPassed ? 1 : 0.55)
                context.fill(Path(roundedRect: tick, cornerRadius: 1),
                             with: .color(isPassed ? .onAir : .inkSecondary))
            }
            if let fraction {
                context.opacity = 1
                let x = min(max(CGFloat(fraction) * size.width, 2), size.width - 2)
                context.fill(Path(roundedRect: CGRect(x: x - 2, y: 0, width: 4, height: size.height), cornerRadius: 2),
                             with: .color(.primary))
            }
        }
        .accessibilityHidden(true)
    }
}

/// Numbered presets along a tuner. Tapping a number moves the needle to it.
struct PresetDial: View {
    /// Preset names in order, read by VoiceOver.
    let names: [String]
    let selection: Int?
    let onSelect: (Int) -> Void
    private let slotWidth: CGFloat = 48

    var body: some View {
        GeometryReader { proxy in
            let width = max(proxy.size.width, CGFloat(names.count) * slotWidth)
            ScrollView(.horizontal, showsIndicators: false) {
                VStack(spacing: 0) {
                    TunerTicks(fraction: selection.map { (Double($0) + 0.5) / Double(max(names.count, 1)) })
                        .frame(height: 38)
                    HStack(spacing: 0) {
                        ForEach(names.indices, id: \.self) { index in
                            Button { onSelect(index) } label: {
                                Text("\(index + 1)")
                                    .font(.display(.subheadline, weight: .bold))
                                    .foregroundStyle(index == selection ? Color.onAir : Color.inkSecondary)
                                    .frame(maxWidth: .infinity, minHeight: 44)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Preset \(index + 1), \(names[index])")
                            .accessibilityHint("Scrolls to this preset")
                            .accessibilityAddTraits(index == selection ? .isSelected : [])
                        }
                    }
                }
                .frame(width: width)
            }
            .scrollBounceBehavior(.basedOnSize, axes: .horizontal)
        }
        .frame(height: 82)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }
}
