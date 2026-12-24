import SwiftUI
import UIKit

extension EpisodeViewModel: Identifiable {
    /// Episodes are identified by their stream URL everywhere in the app.
    var id: String { streamUrl }
}

/// Full show notes for an episode, with a button to play or resume it.
struct EpisodeDetailsSheet: View {
    @Environment(PlayerViewModel.self) private var player
    @Environment(DownloadsViewModel.self) private var downloads
    @Environment(\.dismiss) private var dismiss
    let episode: EpisodeViewModel
    /// Artwork to fall back on when the episode has none of its own.
    var fallbackImageUrl: String?
    let play: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    header
                    playButton
                    downloadControl
                    Divider()
                    SectionHeader("Show Notes")
                    Text(showNotes)
                        .font(.body)
                        .foregroundStyle(showNotesAreEmpty ? .secondary : .primary)
                        .textSelection(.enabled)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(20)
            }
            .canvasBackground()
            .navigationTitle("Episode")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 14) {
            ArtworkTile(urlString: episode.imageUrl ?? fallbackImageUrl, side: 96)
            VStack(alignment: .leading, spacing: 4) {
                Text(episode.title)
                    .font(.display(.headline))
                    .fixedSize(horizontal: false, vertical: true)
                if !episode.author.isEmpty {
                    Text(episode.author)
                        .font(.subheadline)
                        .foregroundStyle(Color.inkSecondary)
                        .lineLimit(2)
                }
                Text(episode.formattedDateString)
                    .font(.caption)
                    .foregroundStyle(Color.inkSecondary)
                if let progress, progress > 0 {
                    HStack(spacing: 8) {
                        PlaybackProgressBar(value: progress)
                        Text(player.progressText(for: episode) ?? "")
                            .font(.caption2.monospacedDigit())
                            .foregroundStyle(Color.inkSecondary)
                            .fixedSize()
                    }
                    .padding(.top, 2)
                }
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var playButton: some View {
        Button {
            dismiss()
            play()
        } label: {
            Label(playTitle, systemImage: isCurrentAndPlaying ? "waveform" : "play.fill")
        }
        .buttonStyle(.onAirPrimary)
    }

    @ViewBuilder private var downloadControl: some View {
        switch downloads.state(for: episode) {
        case .notDownloaded:
            secondaryButton("Download", systemImage: "arrow.down.to.line") { downloads.download(episode) }
        case .downloading(let fraction):
            HStack(spacing: 12) {
                ProgressView(value: fraction).tint(Color.onAir)
                Text("\(Int(fraction * 100))%")
                    .font(.subheadline.monospacedDigit())
                    .foregroundStyle(Color.inkSecondary)
                Button("Cancel") { downloads.cancel(episode) }
                    .font(.subheadline.weight(.semibold))
            }
            .frame(minHeight: 44)
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Downloading")
            .accessibilityValue("\(Int(fraction * 100)) percent")
        case .downloaded:
            HStack {
                Label("Downloaded for offline listening", systemImage: "arrow.down.circle.fill")
                    .font(.subheadline)
                    .foregroundStyle(Color.onAir)
                Spacer(minLength: 8)
                Button("Remove", role: .destructive) { downloads.remove(episode) }
                    .font(.subheadline.weight(.semibold))
            }
            .frame(minHeight: 44)
        case .failed(let message):
            VStack(alignment: .leading, spacing: 6) {
                Text(message)
                    .font(.footnote)
                    .foregroundStyle(Color.inkSecondary)
                secondaryButton("Try Again", systemImage: "arrow.clockwise") { downloads.download(episode) }
            }
        }
    }

    private func secondaryButton(_ title: String, systemImage: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
        }
        .buttonStyle(.onAirSecondary)
    }

    private var progress: Double? { player.progress(for: episode) }

    private var isCurrentAndPlaying: Bool { player.isOnAir(episode) }

    private var playTitle: String {
        if isCurrentAndPlaying { return "Now Playing" }
        if let progress, progress > 0, progress < 0.99 { return "Resume" }
        return "Play"
    }

    private var showNotes: String {
        showNotesAreEmpty ? "This episode has no show notes." : episode.description.htmlToPlainText()
    }

    private var showNotesAreEmpty: Bool {
        episode.description.htmlToPlainText().isEmpty
    }
}

extension View {
    /// Tap plays the episode; long-press shows its details. VoiceOver gets both as actions.
    func episodeRowActions(play: @escaping () -> Void, showDetails: @escaping () -> Void) -> some View {
        contentShape(Rectangle())
            .onTapGesture(perform: play)
            .onLongPressGesture(minimumDuration: 0.4) {
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                showDetails()
            }
            .accessibilityAction { play() }
            .accessibilityAction(named: "Show Details", showDetails)
    }
}
