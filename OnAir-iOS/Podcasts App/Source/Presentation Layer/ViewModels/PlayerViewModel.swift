import Foundation
import Observation

/// Playback state and controls for every view that shows or starts playback: the player, the mini
/// player, and episode rows (progress and ON AIR). Wraps the app's `PlaybackManager`.
@MainActor
@Observable
final class PlayerViewModel {
    static let playbackRates = PlaybackManager.playbackRates

    /// The loaded episode. Views that read it update when `PlaybackManager` changes episode.
    var episode: EpisodeViewModel? { playback.episode.map(EpisodeViewModel.init(episode:)) }
    var queue: [EpisodeViewModel] { playback.queue.map(EpisodeViewModel.init(episode:)) }

    private let playback: PlaybackManager

    /// - Parameter playback: Defaults to the app's shared player.
    init(playback: PlaybackManager? = nil) {
        // Every property below reads PlaybackManager, which is observable, so views update as it changes.
        self.playback = playback ?? .shared
    }

    // MARK: - State

    var isPlaying: Bool { playback.isPlaying }
    var isBuffering: Bool { playback.isBuffering }
    var currentTime: Double { playback.currentTime }
    var duration: Double { playback.duration }
    var playbackRate: Float { playback.playbackRate }
    var canPlayPrevious: Bool { playback.canPlayPrevious }
    var canPlayNext: Bool { playback.canPlayNext }

    var errorMessage: String? {
        get { playback.errorMessage }
        set { playback.errorMessage = newValue }
    }

    /// The episode after the current one in the queue.
    var upNext: EpisodeViewModel? {
        guard let index = playback.currentIndex, index + 1 < playback.queue.count else { return nil }
        return EpisodeViewModel(episode: playback.queue[index + 1])
    }

    // MARK: - Controls

    /// Plays `episode` with `queue` as what comes next. An episode that's already loaded resumes where
    /// it is instead of reloading.
    func play(_ episode: EpisodeViewModel, queue: [EpisodeViewModel]) {
        if playback.episode?.streamUrl == episode.streamUrl {
            playback.play()
        } else {
            playback.load(Episode(episodeViewModel: episode), queue: queue.map(Episode.init(episodeViewModel:)))
        }
    }

    func play() { playback.play() }
    func pause() { playback.pause() }
    func togglePlayback() { playback.togglePlayback() }
    func seek(to seconds: Double) { playback.seek(to: seconds) }
    func skip(by seconds: Double) { playback.skip(by: seconds) }
    func next() { playback.next() }
    func previous() { playback.previous() }
    func close() { playback.close() }
    func setPlaybackRate(_ rate: Float) { playback.setPlaybackRate(rate) }
    func saveProgress() { playback.saveProgress() }

    // MARK: - Episodes and podcasts

    /// Fraction of an episode played (0...1), or nil if its length has never been loaded.
    func progress(for episode: EpisodeViewModel) -> Double? {
        playback.progress(for: episode.streamUrl)
    }

    /// "Finished", "42% played", or nil if the episode's length has never been loaded.
    func progressText(for episode: EpisodeViewModel) -> String? {
        progress(for: episode).map { $0 >= 0.99 ? "Finished" : "\(Int($0 * 100))% played" }
    }

    func isOnAir(_ episode: EpisodeViewModel) -> Bool {
        playback.isPlaying && playback.episode?.streamUrl == episode.streamUrl
    }

    /// Whether one of this podcast's episodes is playing, matched by the podcast's feed URL.
    /// History entries saved before feed URLs were recorded never match.
    func isOnAir(_ podcast: PodcastViewModel) -> Bool {
        guard playback.isPlaying, let feedUrl = playback.episode?.podcastFeedUrl, !feedUrl.isEmpty else { return false }
        return feedUrl == podcast.rssFeedUrl
    }

    /// Like `isOnAir(_:)`, but also matches the podcast's own episodes by stream URL, which covers
    /// history entries saved before feed URLs were recorded.
    func isOnAir(_ podcast: PodcastViewModel, episodes: [EpisodeViewModel]) -> Bool {
        guard playback.isPlaying, let current = playback.episode?.streamUrl else { return false }
        return isOnAir(podcast) || episodes.contains { $0.streamUrl == current }
    }

    static func validTime(_ seconds: Double) -> Double {
        PlaybackManager.validTime(seconds)
    }
}
