import SwiftUI

/// A podcast presented as a radio station: a station header, then its episodes as the schedule.
struct EpisodesScreen: View {
    @Environment(PlayerViewModel.self) private var player
    @Environment(DownloadsViewModel.self) private var downloads
    @State private var viewModel: PodcastDetailViewModel
    @State private var detailsEpisode: EpisodeViewModel?
    /// Whether the podcast's name has scrolled away, so the navigation bar should show it.
    @State private var showsBarTitle = false
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    let maximizePlayerView: (EpisodeViewModel?, [EpisodeViewModel]?) -> Void

    init(podcast: PodcastViewModel, maximizePlayerView: @escaping (EpisodeViewModel?, [EpisodeViewModel]?) -> Void) {
        _viewModel = State(initialValue: PodcastDetailViewModel(podcast: podcast))
        self.maximizePlayerView = maximizePlayerView
    }

    private var podcast: PodcastViewModel { viewModel.podcast }

    var body: some View {
        ScrollView {
            if !isWide { hero }
            LazyVStack(alignment: .leading, spacing: 0) {
                stationHeader
                    .padding(.bottom, 26)

                SectionHeader("Schedule")
                    .padding(.bottom, 12)

                if let error = viewModel.errorMessage {
                    Text(error).foregroundStyle(Color.inkSecondary)
                    Button("Retry") { Task { await viewModel.load() } }
                        .frame(minHeight: 44)
                }
                if viewModel.isLoading && viewModel.episodes.isEmpty {
                    ForEach(0..<8, id: \.self) { _ in
                        ScheduleRow(date: .now, title: "Episode title placeholder",
                                    summary: "A short description of the episode goes here.",
                                    isOnAir: false, progress: nil, status: nil)
                    }
                    .redacted(reason: .placeholder)
                    .accessibilityHidden(true)
                }
                ForEach(viewModel.episodes, id: \.streamUrl) { episode in
                    ScheduleRow(date: episode.pubDate, title: episode.title, summary: episode.shortDescription,
                                isOnAir: player.isOnAir(episode), progress: player.progress(for: episode),
                                status: player.progressText(for: episode),
                                episode: episode)
                        .episodeRowActions(play: { play(episode) }, showDetails: { detailsEpisode = episode })
                }
            }
            .padding(.horizontal)
            .padding(.vertical)
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
        .ignoresSafeArea(edges: isWide ? [] : .top)
        .canvasBackground()
        .topScrollEdgeEffectHidden(!isWide && !showsBarTitle)
        .onScrollGeometryChange(for: Bool.self) { geometry in
            geometry.contentOffset.y > (isWide ? 80 : Self.heroHeight - 40)
        } action: { _, hasPassedTitle in
            showsBarTitle = hasPassedTitle
        }
        .navigationTitle(podcast.title)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text(podcast.title)
                    .font(.display(.headline, weight: .bold))
                    .lineLimit(1)
                    .opacity(showsBarTitle ? 1 : 0)
                    .animation(.easeInOut(duration: 0.2), value: showsBarTitle)
                    .accessibilityHidden(!showsBarTitle)
            }
        }
        // Over the artwork the bar is clear; once it scrolls away the bar needs a background.
        .toolbarBackgroundVisibility(showsBarTitle ? .automatic : .hidden, for: .navigationBar)
        .sheet(item: $detailsEpisode) { episode in
            EpisodeDetailsSheet(episode: episode, fallbackImageUrl: podcast.image) { play(episode) }
                .environment(player)
                .environment(downloads)
        }
        .navigationBarTitleDisplayMode(.inline)
        .task(id: podcast.rssFeedUrl) { await viewModel.load() }
        .refreshable { await viewModel.load() }
    }

    private static let heroHeight: CGFloat = 320

    /// The sidebar layout has room to put the artwork beside the name instead of filling the width.
    private var isWide: Bool { horizontalSizeClass == .regular }

    /// Artwork across the top of the screen, darkened behind the status bar and Back button.
    private var hero: some View {
        Color.surfaceRaised
            .frame(height: Self.heroHeight)
            .frame(maxWidth: .infinity)
            .overlay { PodcastArtwork(urlString: podcast.image) }
            .overlay(alignment: .top) {
                LinearGradient(colors: [.black.opacity(0.55), .clear], startPoint: .top, endPoint: .bottom)
                    .frame(height: 130)
            }
            .clipped()
    }

    private var stationHeader: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .center, spacing: 24) {
                if isWide { ArtworkTile(urlString: podcast.image, side: 180, isOnAir: isStationOnAir) }
                VStack(alignment: .leading, spacing: 6) {
                    if isStationOnAir { OnAirBadge() }
                    Text(podcast.title)
                        .font(.display(.title))
                        .lineLimit(3)
                        .accessibilityAddTraits(.isHeader)
                    Text([podcast.author, podcast.numberOfEpisodes].filter { !$0.isEmpty }.joined(separator: " · "))
                        .font(.subheadline)
                        .foregroundStyle(Color.inkSecondary)
                        .lineLimit(2)
                }
            }

            // Side by side when the labels fit on one line; stacked at large text sizes.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 10) { headerButtons }
                VStack(spacing: 10) { headerButtons }
            }
        }
    }

    @ViewBuilder private var headerButtons: some View {
        Button { tuneIn() } label: {
            Label("Tune In", systemImage: "play.fill").lineLimit(1).fixedSize()
        }
        .buttonStyle(.onAirPrimary)
        .disabled(viewModel.episodes.isEmpty)
        .accessibilityHint("Plays the latest episode")

        Button { Task { await viewModel.toggleFavorite() } } label: {
            Label(viewModel.isFavorite ? "Saved Preset" : "Save Preset",
                  systemImage: viewModel.isFavorite ? "star.fill" : "star")
                .lineLimit(1)
                .fixedSize()
        }
        .buttonStyle(.onAirSecondary)
        .disabled(viewModel.isUpdatingFavorite)
        .accessibilityLabel(viewModel.isFavorite ? "Remove from favorites" : "Add to favorites")
    }

    /// The playing episode belongs to this podcast's schedule.
    private var isStationOnAir: Bool {
        player.isOnAir(podcast, episodes: viewModel.episodes)
    }

    private func tuneIn() {
        guard let latest = viewModel.latestEpisode else { return }
        play(latest)
    }

    private func play(_ episode: EpisodeViewModel) {
        maximizePlayerView(episode, viewModel.episodes)
    }
}

/// One slot in the station schedule: its date, the episode, and how much was heard.
private struct ScheduleRow: View {
    @Environment(DownloadsViewModel.self) private var downloads
    @ScaledMetric(relativeTo: .title2) private var dateWidth: CGFloat = 42
    let date: Date
    let title: String
    let summary: String
    let isOnAir: Bool
    let progress: Double?
    let status: String?
    /// Shows the download control when set; nil for loading placeholders.
    var episode: EpisodeViewModel?

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            VStack(spacing: 1) {
                Text(date.formatted(.dateTime.day()))
                    .font(.display(.title2))
                    .monospacedDigit()
                    .foregroundStyle(isOnAir ? Color.onAir : Color.primary)
                Text(date.formatted(.dateTime.month(.abbreviated)))
                    .foregroundStyle(Color.inkSecondary)
                // The year matters only for older episodes.
                if !Calendar.current.isDate(date, equalTo: .now, toGranularity: .year) {
                    Text(date.formatted(.dateTime.year()))
                        .foregroundStyle(Color.inkSecondary)
                }
            }
            .font(.caption.monospacedDigit())
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .frame(width: dateWidth)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.callout.weight(.semibold))
                    .lineLimit(2)
                if !summary.isEmpty {
                    Text(summary)
                        .font(.footnote)
                        .foregroundStyle(Color.inkSecondary)
                        .lineLimit(2)
                }
                if let progress, let status {
                    HStack(spacing: 10) {
                        if progress < 0.99 { PlaybackProgressBar(value: progress) }
                        Text(status)
                            .font(.caption.monospacedDigit())
                            .foregroundStyle(Color.inkSecondary)
                            .fixedSize()
                    }
                    .padding(.top, 4)
                }
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)

            VStack(spacing: 4) {
                if let episode { DownloadButton(episode: episode) }
                if isOnAir { LevelMeter() }
            }
        }
        .padding(.vertical, 14)
        .overlay(alignment: .top) { Color.hairline.opacity(0.7).frame(height: 1) }
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title), \(date.formatted(date: .long, time: .omitted))")
        .accessibilityValue(accessibilityStatus)
        .accessibilityHint("Plays this episode")
        .accessibilityAddTraits(.isButton)
        .modifier(DownloadActions(episode: episode, downloads: downloads))
    }

    private var accessibilityStatus: String {
        let download = episode.flatMap { downloads.state(for: $0).statusDescription }
        return [isOnAir ? "On air" : nil, status, download].compactMap { $0 }.joined(separator: ", ")
    }
}

/// Adds download VoiceOver actions only for rows that have an episode.
private struct DownloadActions: ViewModifier {
    let episode: EpisodeViewModel?
    let downloads: DownloadsViewModel

    func body(content: Content) -> some View {
        if let episode {
            content.downloadAccessibilityActions(episode, downloads: downloads)
        } else {
            content
        }
    }
}
