import SwiftUI

/// Square artwork with the app's rounded corners and, while it's playing, the orange ON AIR ring.
struct ArtworkTile: View {
    let urlString: String?
    /// Fixed side length, or nil to fill the available width.
    var side: CGFloat?
    var cornerRadius: CGFloat?
    var isOnAir = false

    var body: some View {
        let radius = cornerRadius ?? Radius.artwork(side ?? 170)
        Color.surfaceRaised
            .aspectRatio(1, contentMode: .fit)
            .frame(width: side, height: side)
            .overlay { PodcastArtwork(urlString: urlString) }
            .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
            .overlay {
                if isOnAir {
                    // Outside the artwork, with a gap, so it never covers the cover.
                    RoundedRectangle(cornerRadius: radius + 5, style: .continuous)
                        .strokeBorder(Color.onAir, lineWidth: 3)
                        .padding(-6)
                }
            }
    }
}

/// A podcast in a grid: artwork with its badges, then the name underneath where it stays readable.
struct StationTile: View {
    let title: String
    let author: String
    let imageUrl: String
    let isOnAir: Bool
    /// Preset number, shown large beside the name like a radio's preset buttons.
    var preset: Int?
    /// Episodes published since the user last opened this podcast.
    var newCount = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ArtworkTile(urlString: imageUrl, isOnAir: isOnAir)
                .overlay(alignment: .bottomLeading) {
                    VStack(alignment: .leading, spacing: 4) {
                        if newCount > 0 { NewBadge(count: newCount) }
                        if isOnAir { OnAirBadge() }
                    }
                    .padding(10)
                }
            HStack(alignment: .top, spacing: 10) {
                if let preset {
                    Text("\(preset)")
                        .font(.display(.title))
                        .foregroundStyle(isOnAir ? Color.onAir : Color.primary)
                        .fixedSize()
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.subheadline.weight(.semibold))
                        .lineLimit(preset == nil ? 2 : 1)
                    if !author.isEmpty {
                        Text(author)
                            .font(.footnote)
                            .foregroundStyle(Color.inkSecondary)
                            .lineLimit(1)
                    }
                }
                .multilineTextAlignment(.leading)
            }
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityTitle)
        .accessibilityValue(accessibilityStatus)
    }

    private var accessibilityStatus: String {
        let new = newCount == 0 ? nil : (newCount == 1 ? "1 new episode" : "\(newCount) new episodes")
        return [isOnAir ? "On air" : nil, new].compactMap { $0 }.joined(separator: ", ")
    }

    private var accessibilityTitle: String {
        let name = author.isEmpty ? title : "\(title), \(author)"
        return preset.map { "Preset \($0), \(name)" } ?? name
    }
}
