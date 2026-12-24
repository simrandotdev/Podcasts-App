import SwiftUI

/// Horizontally scrolling cards for the most recently played episodes, each showing how much
/// has been listened to. Tapping a card resumes the episode from its saved position; long-pressing
/// shows its show notes.
struct RecentlyPlayedRow: View {
    @Environment(PlayerViewModel.self) private var player
    @Environment(DownloadsViewModel.self) private var downloads
    let episodes: [EpisodeViewModel]
    let maximizePlayerView: (EpisodeViewModel?, [EpisodeViewModel]?) -> Void
    @State private var detailsEpisode: EpisodeViewModel?

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(alignment: .top, spacing: 12) {
                ForEach(episodes, id: \.streamUrl) { episode in
                    RecentEpisodeCard(episode: episode, progress: player.progress(for: episode),
                                      status: player.progressText(for: episode) ?? "Not started")
                        .episodeRowActions(play: { resume(episode) }, showDetails: { detailsEpisode = episode })
                }
            }
            .padding(.horizontal)
        }
        .sheet(item: $detailsEpisode) { episode in
            EpisodeDetailsSheet(episode: episode) { resume(episode) }
                .environment(player)
                .environment(downloads)
        }
    }

    private func resume(_ episode: EpisodeViewModel) {
        maximizePlayerView(episode, episodes)
    }
}

struct RecentEpisodeCard: View {
    @Environment(DownloadsViewModel.self) private var downloads
    @ScaledMetric(relativeTo: .caption) private var width: CGFloat = 256
    let episode: EpisodeViewModel
    let progress: Double?
    let status: String

    var body: some View {
        HStack(spacing: 12) {
            ArtworkTile(urlString: episode.imageUrl, side: 60)
            VStack(alignment: .leading, spacing: 7) {
                Text(episode.title)
                    .font(.subheadline.weight(.semibold))
                PlaybackProgressBar(value: progress ?? 0)
                Text(status)
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(Color.inkSecondary)
            }
            .lineLimit(1)
        }
        .surfaceCard(padding: 10, cornerRadius: 20)
        .frame(width: min(width, 330))
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(episode.title)
        .accessibilityValue([status, downloads.state(for: episode).statusDescription]
            .compactMap { $0 }.joined(separator: ", "))
        .accessibilityHint("Resumes playback")
        .accessibilityAddTraits(.isButton)
        .downloadAccessibilityActions(episode, downloads: downloads)
    }
}
