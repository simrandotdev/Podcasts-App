import SwiftUI

/// Listening history grouped by day, newest first, led by the episode to pick up again.
struct RecentlyPlayedEpisodesScreen: View {
    @Environment(HistoryViewModel.self) private var history
    @Environment(PlayerViewModel.self) private var player
    @Environment(DownloadsViewModel.self) private var downloads
    let maximizePlayerView: (EpisodeViewModel?, [EpisodeViewModel]?) -> Void
    @State private var detailsEpisode: EpisodeViewModel?

    var body: some View {
        // Worked out once per update: both need progress for every episode.
        let resumable = resumableEpisode
        let sections = HistoryViewModel.sections(history.episodes.filter { $0.streamUrl != resumable?.streamUrl })
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 18) {
                if let error = history.errorMessage {
                    Text(error).foregroundStyle(Color.inkSecondary)
                }
                if history.episodes.isEmpty {
                    EmptyStateView(systemImage: "dot.radiowaves.left.and.right", title: "Nothing on the log yet",
                                   message: "Episodes you play will appear here.")
                }
                if let resumable {
                    ResumeCard(episode: resumable, status: player.progressText(for: resumable) ?? "") { resume(resumable) }
                        .onLongPressGesture(minimumDuration: 0.4) { detailsEpisode = resumable }
                        .accessibilityAction(named: "Show Details") { detailsEpisode = resumable }
                }
                ForEach(sections) { section in
                    SectionHeader(section.title)
                        .padding(.top, 10)
                    ForEach(section.episodes) { episode in
                        LogEntryRow(episode: episode, isOnAir: player.isOnAir(episode),
                                    progress: player.progress(for: episode),
                                    status: player.progressText(for: episode) ?? "Not started")
                            .episodeRowActions(play: { resume(episode) }, showDetails: { detailsEpisode = episode })
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical)
        }
        .canvasBackground()
        .navigationTitle("Recently Played")
        .sheet(item: $detailsEpisode) { episode in
            EpisodeDetailsSheet(episode: episode) { resume(episode) }
                .environment(player)
                .environment(downloads)
        }
        .task { await history.fetchHistory() }
        .refreshable { await history.fetchHistory() }
    }

    /// Resumes the episode from its saved position, with the rest of the history as the queue.
    private func resume(_ episode: EpisodeViewModel) {
        maximizePlayerView(episode, history.episodes)
    }

    /// The latest unfinished episode, unless it's already in the player.
    private var resumableEpisode: EpisodeViewModel? {
        history.episodes.first { episode in
            guard episode.streamUrl != player.episode?.streamUrl,
                  let progress = player.progress(for: episode) else { return false }
            return progress > 0 && progress < 0.99
        }
    }
}

/// The episode to pick up again, on a card in its artwork's color.
private struct ResumeCard: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    let episode: EpisodeViewModel
    let status: String
    let resume: () -> Void

    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 16)) : AnyLayout(HStackLayout(spacing: 16))
        layout {
            ArtworkTile(urlString: episode.imageUrl, side: 112)
            VStack(alignment: .leading, spacing: 4) {
                Text(status)
                    .font(.footnote.weight(.semibold).monospacedDigit())
                    .foregroundStyle(.white.opacity(0.78))
                Text(episode.title)
                    .font(.display(.headline))
                    .lineLimit(2)
                Button("Resume", systemImage: "play.fill", action: resume)
                    .buttonStyle(OnAirButtonStyle(fillsWidth: false))
                    .padding(.top, 8)
                    .accessibilityLabel("Resume \(episode.title)")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .foregroundStyle(.white)
        .padding(16)
        .artworkTintedBackground(episode.imageUrl, cornerRadius: 28)
    }
}

private struct LogEntryRow: View {
    @Environment(DownloadsViewModel.self) private var downloads
    let episode: EpisodeViewModel
    let isOnAir: Bool
    let progress: Double?
    let status: String

    var body: some View {
        EpisodeRow(title: episode.title,
                   detail: [episode.author, status].filter { !$0.isEmpty }.joined(separator: " · "),
                   imageUrl: episode.imageUrl, progress: isFinished ? nil : progress, isOnAir: isOnAir) {
            DownloadButton(episode: episode)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(episode.title), \(episode.author)")
        .accessibilityValue([isOnAir ? "On air" : nil, status, downloads.state(for: episode).statusDescription]
            .compactMap { $0 }.joined(separator: ", "))
        .accessibilityHint("Resumes playback")
        .accessibilityAddTraits(.isButton)
        .downloadAccessibilityActions(episode, downloads: downloads)
    }

    private var isFinished: Bool { (progress ?? 0) >= 0.99 }
}
