import SwiftUI

/// Downloaded episodes and downloads in progress. Storage and the Wi-Fi only setting live in Settings.
struct DownloadsScreen: View {
    @Environment(DownloadsViewModel.self) private var downloads
    @Environment(PlayerViewModel.self) private var player
    @Environment(HistoryViewModel.self) private var history
    let maximizePlayerView: (EpisodeViewModel?, [EpisodeViewModel]?) -> Void
    @State private var detailsEpisode: EpisodeViewModel?
    @State private var isConfirmingRemoveAll = false

    var body: some View {
        List {
            if !downloads.library.isEmpty {
                storageSummary
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: 4, leading: 0, bottom: 8, trailing: 0))
                    .listRowSeparator(.hidden)
            }

            if !downloads.activeDownloads.isEmpty {
                Section {
                    ForEach(downloads.activeDownloads, id: \.episode.streamUrl) { item in
                        ActiveDownloadRow(episode: item.episode, state: item.state,
                                          isWaitingForWiFi: downloads.isWaitingForWiFi)
                    }
                    .listRowBackground(Color.surface)
                } header: {
                    SectionHeader("Downloading")
                }
            }

            Section {
                if downloads.library.isEmpty {
                    EmptyStateView(systemImage: "arrow.down.to.line", title: "No downloads yet",
                                   message: "Tap the download button on any episode to listen without a connection.")
                        .listRowBackground(Color.clear)
                } else {
                    ForEach(downloads.library) { item in
                        DownloadedRow(episode: item.episode, fileSize: item.fileSize,
                                      isOnAir: player.isOnAir(item.episode))
                            .episodeRowActions(play: { play(item.episode) }, showDetails: { detailsEpisode = item.episode })
                            .listRowBackground(Color.surface)
                    }
                    .onDelete { offsets in
                        let library = downloads.library
                        for index in offsets { downloads.remove(library[index].episode) }
                    }
                }
            } header: {
                if !downloads.library.isEmpty { SectionHeader("On Your Device") }
            }

            if downloads.unidentifiedCount > 0 {
                Section {
                    HStack {
                        Label(downloads.unidentifiedCount == 1 ? "1 episode" : "\(downloads.unidentifiedCount) episodes",
                              systemImage: "questionmark.circle")
                        Spacer()
                        Text(Self.formattedSize(downloads.unidentifiedBytes))
                            .monospacedDigit()
                            .foregroundStyle(Color.inkSecondary)
                    }
                    .accessibilityElement(children: .combine)
                    .listRowBackground(Color.surface)
                    Button("Remove Earlier Downloads", role: .destructive) {
                        downloads.removeUnidentified()
                    }
                    .listRowBackground(Color.surface)
                } header: {
                    SectionHeader("Earlier Downloads")
                } footer: {
                    Text("These were downloaded before episode details were saved. Open each episode's podcast and they'll move to On Your Device automatically.")
                }
            }
        }
        .listStyle(.insetGrouped)
        .canvasBackground()
        .navigationTitle("Downloads")
        // Loading the listening history identifies downloads saved before episode details were recorded.
        .task { await history.fetchHistory() }
        .toolbar {
            if !downloads.library.isEmpty {
                ToolbarItem(placement: .primaryAction) {
                    Button("Remove All", role: .destructive) { isConfirmingRemoveAll = true }
                }
            }
        }
        .confirmationDialog("Remove all downloaded episodes?", isPresented: $isConfirmingRemoveAll,
                            titleVisibility: .visible) {
            Button("Remove \(downloads.library.count) Episodes", role: .destructive) {
                downloads.removeAll()
            }
        } message: {
            Text("This frees \(Self.formattedSize(downloads.totalBytes)). You can download them again later.")
        }
        .sheet(item: $detailsEpisode) { episode in
            EpisodeDetailsSheet(episode: episode) { play(episode) }
                .environment(player)
                .environment(downloads)
        }
    }

    /// How much space downloads use, and each episode's share of it.
    private var storageSummary: some View {
        let size = Self.formattedSize(downloads.totalBytes).split(separator: " ", maxSplits: 1).map(String.init)
        let count = downloads.library.count
        return VStack(alignment: .leading, spacing: 14) {
            BigNumber(value: size.first ?? "", unit: size.count > 1 ? size[1] : "")
            ShareBar(amounts: downloads.library.map { Double($0.fileSize) })
            Text(count == 1 ? "1 episode" : "\(count) episodes")
                .font(.subheadline)
                .foregroundStyle(Color.inkSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Plays (or resumes) the episode, with the other downloads as the queue.
    private func play(_ episode: EpisodeViewModel) {
        maximizePlayerView(episode, downloads.library.map(\.episode))
    }

    static func formattedSize(_ bytes: Int64) -> String {
        ByteCountFormatter.string(fromByteCount: bytes, countStyle: .file)
    }
}

private struct DownloadedRow: View {
    let episode: EpisodeViewModel
    let fileSize: Int64
    let isOnAir: Bool

    var body: some View {
        EpisodeRow(title: episode.title,
                   detail: [episode.author, DownloadsScreen.formattedSize(fileSize)].filter { !$0.isEmpty }
                       .joined(separator: " · "),
                   imageUrl: episode.imageUrl, isOnAir: isOnAir) { EmptyView() }
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(episode.title), \(episode.author)")
        .accessibilityValue([isOnAir ? "On air" : nil, DownloadsScreen.formattedSize(fileSize)]
            .compactMap { $0 }.joined(separator: ", "))
        .accessibilityHint("Plays this episode")
        .accessibilityAddTraits(.isButton)
    }
}

private struct ActiveDownloadRow: View {
    @Environment(DownloadsViewModel.self) private var downloads
    let episode: EpisodeViewModel
    let state: DownloadState
    let isWaitingForWiFi: Bool

    var body: some View {
        HStack(spacing: 14) {
            ArtworkTile(urlString: episode.imageUrl, side: 56)
            VStack(alignment: .leading, spacing: 6) {
                Text(episode.title)
                    .font(.callout.weight(.semibold))
                    .lineLimit(2)
                switch state {
                case .downloading(let progress):
                    if isWaitingForWiFi && progress == 0 {
                        Label("Waiting for Wi-Fi", systemImage: "wifi.exclamationmark")
                            .font(.caption)
                            .foregroundStyle(Color.inkSecondary)
                    } else {
                        PlaybackProgressBar(value: progress)
                        Text("\(Int(progress * 100))%")
                            .font(.footnote.monospacedDigit())
                            .foregroundStyle(Color.inkSecondary)
                    }
                case .failed(let message):
                    Text(message)
                        .font(.caption)
                        .foregroundStyle(Color.inkSecondary)
                case .notDownloaded, .downloaded:
                    EmptyView()
                }
            }
            Spacer(minLength: 8)
            switch state {
            case .failed:
                Button("Retry") { downloads.download(episode) }
                    .font(.subheadline.weight(.semibold))
            default:
                Button("Cancel") { downloads.cancel(episode) }
                    .font(.subheadline.weight(.semibold))
            }
        }
        .buttonStyle(.borderless)
        .padding(.vertical, 2)
    }
}
