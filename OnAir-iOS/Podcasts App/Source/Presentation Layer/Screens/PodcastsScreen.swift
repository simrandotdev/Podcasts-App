import SwiftUI

struct PodcastsScreen: View {
    @Environment(HomeViewModel.self) private var viewModel
    @Environment(HistoryViewModel.self) private var history
    @Environment(PlayerViewModel.self) private var player
    @Environment(NewEpisodesViewModel.self) private var newEpisodes
    let maximizePlayerView: (EpisodeViewModel?, [EpisodeViewModel]?) -> Void

    private let columns = [GridItem(.adaptive(minimum: 150), spacing: 12)]

    var body: some View {
        @Bindable var viewModel = viewModel
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 24) {
                if !viewModel.isSearching && !newEpisodes.freshEpisodes.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        sectionHeader("Fresh on Air")
                        FreshOnAirRow(maximizePlayerView: maximizePlayerView)
                    }
                }
                if !viewModel.isSearching && !history.recentEpisodes.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        sectionHeader("Recently Played")
                        RecentlyPlayedRow(episodes: history.recentEpisodes, maximizePlayerView: maximizePlayerView)
                    }
                }
                VStack(alignment: .leading, spacing: 8) {
                    if let error = viewModel.errorMessage {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(error).foregroundStyle(.secondary)
                            Button("Retry") { Task { await viewModel.fetchPodcasts() } }
                        }
                        .padding(.horizontal)
                    }
                    stationGrid
                }
            }
            .padding(.vertical)
        }
        .navigationTitle("On Air")
        .searchable(text: $viewModel.searchText)
        .task { await viewModel.loadIfNeeded() }
        .task { await history.fetchHistory() }
        .refreshable {
            await viewModel.fetchPodcasts()
            await history.fetchHistory()
            await newEpisodes.refresh()
        }
    }

    private var stationGrid: some View {
        LazyVGrid(columns: columns, spacing: 12) {
            if viewModel.isLoading && viewModel.podcasts.isEmpty {
                ForEach(0..<8, id: \.self) { _ in
                    StationTile(title: "Podcast title", author: "Author", imageUrl: "", isOnAir: false)
                }
                .redacted(reason: .placeholder)
                .accessibilityHidden(true)
            }
            ForEach(viewModel.podcasts, id: \.rssFeedUrl) { podcast in
                NavigationLink {
                    EpisodesScreen(podcast: podcast, maximizePlayerView: maximizePlayerView)
                } label: {
                    StationTile(title: podcast.title, author: podcast.author,
                                imageUrl: podcast.image, isOnAir: player.isOnAir(podcast),
                                newCount: newEpisodes.newCount(for: podcast))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal)
    }

    private func sectionHeader(_ title: String) -> some View {
        Text(title)
            .font(.title2.bold())
            .padding(.horizontal)
            .accessibilityAddTraits(.isHeader)
    }
}
