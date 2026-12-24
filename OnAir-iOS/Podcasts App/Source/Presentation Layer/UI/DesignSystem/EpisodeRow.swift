import SwiftUI

/// Title of a section within a screen, with an optional detail on the trailing edge.
struct SectionHeader: View {
    let title: String
    var detail: String?

    init(_ title: String, detail: String? = nil) {
        self.title = title
        self.detail = detail
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(.display(.title3, weight: .bold))
                .foregroundStyle(Color.primary)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 8)
            if let detail {
                Text(detail)
                    .font(.subheadline)
                    .foregroundStyle(Color.inkSecondary)
            }
        }
        .textCase(nil)
    }
}

/// Thin capsule showing how much of an episode or download is done.
struct PlaybackProgressBar: View {
    /// 0...1
    let value: Double

    var body: some View {
        Capsule()
            .fill(Color.hairline)
            .overlay(alignment: .leading) {
                GeometryReader { proxy in
                    Capsule()
                        .fill(Color.onAir)
                        .frame(width: proxy.size.width * min(max(value, 0), 1))
                }
            }
            .clipShape(Capsule())
            .frame(height: 4)
            .accessibilityHidden(true)
    }
}

/// An episode in a list: artwork, title, one line of detail, optional progress, and a trailing control.
struct EpisodeRow<Trailing: View>: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    let title: String
    let detail: String
    let imageUrl: String?
    /// Shows a progress bar when set.
    var progress: Double?
    var isOnAir = false
    var artworkSide: CGFloat = 60
    @ViewBuilder var trailing: Trailing

    var body: some View {
        HStack(spacing: 14) {
            ArtworkTile(urlString: imageUrl, side: artworkSide)
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.callout.weight(.semibold))
                    .lineLimit(2)
                Text(detail)
                    .font(.footnote.monospacedDigit())
                    .foregroundStyle(Color.inkSecondary)
                    .lineLimit(dynamicTypeSize.isAccessibilitySize ? 2 : 1)
                if let progress {
                    PlaybackProgressBar(value: progress)
                        .padding(.top, 5)
                }
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            if isOnAir { LevelMeter() }
            trailing
        }
        .contentShape(Rectangle())
    }
}

/// Icon, message and explanation for a screen with nothing to show yet.
struct EmptyStateView: View {
    let systemImage: String
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: systemImage)
                .font(.largeTitle.weight(.semibold))
                .foregroundStyle(Color.onAir)
                .padding(24)
                .background(Color.surface, in: Circle())
                .padding(.bottom, 8)
                .accessibilityHidden(true)
            Text(title)
                .font(.display(.title3, weight: .bold))
            Text(message)
                .font(.callout)
                .foregroundStyle(Color.inkSecondary)
        }
        .multilineTextAlignment(.center)
        .padding(32)
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}

/// One oversized figure with its unit, such as "486 MB" or "4,812 minutes in the last year".
struct BigNumber: View {
    let value: String
    let unit: String
    @ScaledMetric(relativeTo: .largeTitle) private var size: CGFloat = 52

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline, spacing: 8) { content }
            VStack(alignment: .leading, spacing: 2) { content }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(value) \(unit)")
    }

    @ViewBuilder private var content: some View {
        Text(value)
            .font(.system(size: size, weight: .heavy).width(.expanded))
            .monospacedDigit()
            .lineLimit(1)
            .minimumScaleFactor(0.5)
        Text(unit)
            .font(.callout.weight(.semibold))
            .foregroundStyle(Color.inkSecondary)
    }
}
