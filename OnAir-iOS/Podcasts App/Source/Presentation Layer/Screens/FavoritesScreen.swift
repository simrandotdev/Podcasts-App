import SwiftUI

/// Favorites shown as numbered presets, like the preset buttons on a radio.
struct FavoritesScreen: View {
    @Environment(FavoritesViewModel.self) private var viewModel
    @Environment(PlayerViewModel.self) private var player
    @Environment(NewEpisodesViewModel.self) private var newEpisodes
    let maximizePlayerView: (EpisodeViewModel?, [EpisodeViewModel]?) -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// The preset last picked on the dial. Until then, the needle rests on the one that's playing.
    @State private var dialSelection: Int?

    private let columns = [GridItem(.adaptive(minimum: 150), spacing: 16, alignment: .top)]

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                if viewModel.isEmpty {
                    EmptyStateView(systemImage: "radio", title: "No presets yet",
                                   message: "Favorite a podcast from its episode list to save it as a preset here.")
                } else {
                    VStack(alignment: .leading, spacing: 22) {
                        if let error = viewModel.errorMessage {
                            Text(error).foregroundStyle(Color.inkSecondary)
                        }
                        if viewModel.favorites.count > 1 {
                            PresetDial(names: viewModel.favorites.map(\.title), selection: needle) { index in
                                withAnimation(reduceMotion ? nil : .snappy) {
                                    dialSelection = index
                                    proxy.scrollTo(viewModel.favorites[index].rssFeedUrl, anchor: .center)
                                }
                            }
                            .surfaceCard()
                        }
                        presetGrid
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical)
                }
            }
            .canvasBackground()
        }
        .navigationTitle("Favorites")
        .task { await viewModel.fetchFavorites() }
        .refreshable {
            await viewModel.fetchFavorites()
            await newEpisodes.refresh()
        }
    }

    private var presetGrid: some View {
        LazyVGrid(columns: columns, spacing: 24) {
            ForEach(Array(viewModel.favorites.enumerated()), id: \.element.rssFeedUrl) { index, podcast in
                NavigationLink {
                    EpisodesScreen(podcast: podcast, maximizePlayerView: maximizePlayerView)
                } label: {
                    StationTile(title: podcast.title, author: podcast.author, imageUrl: podcast.image,
                                isOnAir: player.isOnAir(podcast), preset: index + 1,
                                newCount: newEpisodes.newCount(for: podcast))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var needle: Int? {
        // Removing a preset can leave the last pick past the end.
        if let dialSelection, viewModel.favorites.indices.contains(dialSelection) { return dialSelection }
        return viewModel.favorites.firstIndex { player.isOnAir($0) }
    }
}
