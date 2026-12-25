import SwiftUI

/// Radio-style status capsule: ON AIR in orange, or a quieter status such as PAUSED.
struct OnAirBadge: View {
    var text = "ON AIR"
    var isLive = true

    var body: some View {
        HStack(spacing: 5) {
            Circle().frame(width: 6, height: 6)
            Text(text).font(.caption2.weight(.heavy))
        }
        .lineLimit(1)
        .fixedSize()
        .foregroundStyle(isLive ? Color.onAccent : Color.primary)
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(isLive ? Color.onAir : Color.surfaceRaised, in: Capsule())
    }
}

/// "New" or "3 new", in white so it reads on any artwork.
struct NewBadge: View {
    var count = 1

    var body: some View {
        Text(count > 1 ? "\(count) new" : "New")
            .font(.caption2.weight(.heavy).monospacedDigit())
            .lineLimit(1)
            .fixedSize()
            .foregroundStyle(.black)
            .padding(.horizontal, 9)
            .padding(.vertical, 5)
            .background(.white, in: Capsule())
            .accessibilityHidden(true)
    }
}

/// Bouncing equalizer bars that sit still while paused.
struct LevelMeter: View {
    var isActive = true
    private let barCount = 4

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(minimumInterval: 0.15, paused: !isMoving)) { context in
            HStack(spacing: 3) {
                ForEach(0..<barCount, id: \.self) { bar in
                    Capsule()
                        .fill(Color.onAir)
                        .frame(width: 3, height: barHeight(bar, date: context.date))
                }
            }
            .frame(width: 21, height: 22)
            .animation(.easeInOut(duration: 0.15), value: context.date)
        }
        .accessibilityHidden(true)
    }

    private var isMoving: Bool { isActive && !reduceMotion }

    private func barHeight(_ bar: Int, date: Date) -> CGFloat {
        guard isActive else { return 5 }
        guard isMoving else { return [9, 18, 13, 20][bar] }
        let t = date.timeIntervalSinceReferenceDate * Double(bar + 3)
        return 6 + 16 * CGFloat(abs(sin(t)))
    }
}
