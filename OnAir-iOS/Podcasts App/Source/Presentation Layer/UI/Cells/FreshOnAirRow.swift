import SwiftUI

/// Horizontally scrolling cards for new episodes of the user's presets. Playing one takes it off the
/// shelf; opening its podcast clears all of that podcast's new episodes.
struct FreshOnAirRow: View {
    @Environment(PlayerViewModel.self) private var player
    @Environment(DownloadsViewModel.self) private var downloads
    @Environment(NewEpisodesViewModel.self) private var newEpisodes
    let maximizePlayerView: (EpisodeViewModel?, [EpisodeViewModel]?) -> Void
    @State private var detailsEpisode: EpisodeViewModel?

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(alignment: .top, spacing: 16) {
                ForEach(newEpisodes.freshEpisodes) { fresh in
                    FreshEpisodeCard(fresh: fresh)
                        .episodeRowActions(play: { play(fresh.episode) }, showDetails: { detailsEpisode = fresh.episode })
                }
            }
            .padding(.horizontal)
        }
        .sheet(item: $detailsEpisode) { episode in
            EpisodeDetailsSheet(episode: episode) { play(episode) }
                .environment(player)
                .environment(downloads)
        }
    }

    private func play(_ episode: EpisodeViewModel) {
        let queue = newEpisodes.freshEpisodes.map(\.episode)
        newEpisodes.markPlayed(episode)
        maximizePlayerView(episode, queue)
    }
}

private struct FreshEpisodeCard: View {
    @Environment(DownloadsViewModel.self) private var downloads
    @ScaledMetric(relativeTo: .caption) private var width: CGFloat = 230
    let fresh: NewEpisodesViewModel.Item

    private var episode: EpisodeViewModel { fresh.episode }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            ArtworkTile(urlString: episode.imageUrl ?? fresh.podcastImage, cornerRadius: 26)
                .overlay(alignment: .bottomTrailing) { DownloadButton(episode: episode, onArtwork: true).padding(6) }
                .padding(.bottom, 8)
            Text(episode.title)
                .font(.callout.weight(.semibold))
                .lineLimit(2)
            Text("\(fresh.podcastTitle) · \(publishedAt.formatted(.relative(presentation: .named)))")
                .font(.footnote)
                .foregroundStyle(Color.inkSecondary)
                .lineLimit(1)
        }
        .multilineTextAlignment(.leading)
        .frame(width: min(width, 300))
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("New from \(fresh.podcastTitle): \(episode.title)")
        .accessibilityValue([publishedAt.formatted(.relative(presentation: .named)),
                             downloads.state(for: episode).statusDescription].compactMap { $0 }.joined(separator: ", "))
        .accessibilityHint("Plays this episode")
        .accessibilityAddTraits(.isButton)
        .downloadAccessibilityActions(episode, downloads: downloads)
    }

    /// Some feeds publish slightly ahead of time; show those as "now" rather than "in 2 hours".
    private var publishedAt: Date { min(episode.pubDate, Date()) }
}
