import SwiftUI

struct PodcastsScreen: View {
    @Environment(HomeViewModel.self) private var viewModel
    @Environment(HistoryViewModel.self) private var history
    @Environment(PlayerViewModel.self) private var player
    @Environment(NewEpisodesViewModel.self) private var newEpisodes
    let maximizePlayerView: (EpisodeViewModel?, [EpisodeViewModel]?) -> Void
    @State private var isSearchPresented = false

    private let columns = [GridItem(.adaptive(minimum: 150), spacing: 16, alignment: .top)]

    var body: some View {
        @Bindable var viewModel = viewModel
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 30) {
                if !viewModel.isSearching && !newEpisodes.freshEpisodes.isEmpty {
                    VStack(alignment: .leading, spacing: 14) {
                        SectionHeader("Fresh on Air", detail: "\(newEpisodes.freshEpisodes.count) new")
                            .padding(.horizontal)
                        FreshOnAirRow(maximizePlayerView: maximizePlayerView)
                    }
                }
                if !viewModel.isSearching && !history.recentEpisodes.isEmpty {
                    VStack(alignment: .leading, spacing: 14) {
                        SectionHeader("Recently Played")
                            .padding(.horizontal)
                        RecentlyPlayedRow(episodes: history.recentEpisodes, maximizePlayerView: maximizePlayerView)
                    }
                }
                VStack(alignment: .leading, spacing: 14) {
                    if !viewModel.isSearching {
                        SectionHeader("Trending")
                            .padding(.horizontal)
                    }
                    if let error = viewModel.errorMessage {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(error).foregroundStyle(Color.inkSecondary)
                            Button("Retry") { Task { await viewModel.fetchPodcasts() } }
                        }
                        .padding(.horizontal)
                    }
                    stationGrid
                }
            }
            .padding(.vertical)
        }
        .canvasBackground()
        // The dock stays put behind the keyboard, so scrolling results puts the keyboard away.
        .scrollDismissesKeyboard(.immediately)
        .navigationTitle("On Air")
        .navigationBarTitleDisplayMode(.large)
        // In the title's drawer on every iOS version. iOS 26 would otherwise put it at the bottom, behind the dock.
        .searchable(text: $viewModel.searchText, isPresented: $isSearchPresented,
                    placement: .navigationBarDrawer(displayMode: .automatic))
        .toolbar {
            // The drawer can start out hidden, so search always has a button too.
            ToolbarItem(placement: .topBarTrailing) {
                Button("Search", systemImage: "magnifyingglass") { isSearchPresented = true }
            }
        }
        .task { await viewModel.loadIfNeeded() }
        .task { await history.fetchHistory() }
        .refreshable {
            await viewModel.fetchPodcasts()
            await history.fetchHistory()
            await newEpisodes.refresh()
        }
    }

    private var stationGrid: some View {
        LazyVGrid(columns: columns, spacing: 22) {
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
}
