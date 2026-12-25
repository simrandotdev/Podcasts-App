import XCTest
@testable import Podcasts_Bin

@MainActor
final class HistoryViewModelTests: XCTestCase {
    private var isolated: IsolatedManagers!

    override func setUp() async throws {
        isolated = IsolatedManagers()
    }

    override func tearDown() async throws {
        isolated.tearDown()
    }

    func test_fetchHistory_listsNewestFirstAndLimitsTheShelf() async {
        let manager = MockEpisodesManager()
        manager.history = (1...12).map { makeEpisode("\($0)") }
        let sut = HistoryViewModel(episodesManager: manager, downloadManager: isolated.downloadManager())

        await sut.fetchHistory()

        XCTAssertEqual(sut.episodes.first?.title, "Episode 1")
        XCTAssertEqual(sut.episodes.count, 12)
        XCTAssertEqual(sut.recentEpisodes.count, 10)
    }

    func test_playingAnEpisode_reloadsHistory() async throws {
        let manager = MockEpisodesManager()
        let sut = HistoryViewModel(episodesManager: manager, downloadManager: isolated.downloadManager())
        await sut.fetchHistory()

        try await manager.saveInHistory(episode: makeEpisode("played"))

        let reloaded = await waitUntil { sut.episodes.map(\.title) == ["Episode played"] }
        XCTAssertTrue(reloaded)
    }

    func test_failedFetch_exposesError() async {
        let manager = MockEpisodesManager()
        manager.shouldFail = true
        let sut = HistoryViewModel(episodesManager: manager, downloadManager: isolated.downloadManager())

        await sut.fetchHistory()

        XCTAssertNotNil(sut.errorMessage)
    }

    func test_fetchHistory_identifiesEarlierDownloads() async throws {
        let episode = makeEpisode("downloaded")
        try isolated.storeUnidentifiedDownload(for: episode.streamUrl)
        let downloads = isolated.downloadManager()
        let manager = MockEpisodesManager()
        manager.history = [episode]

        await HistoryViewModel(episodesManager: manager, downloadManager: downloads).fetchHistory()

        XCTAssertEqual(downloads.unidentifiedCount, 0)
        XCTAssertEqual(downloads.library.map(\.episode.title), ["Episode downloaded"])
    }

    func test_sections_groupEpisodesByWhenTheyWerePlayed() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "America/New_York"))
        // Just after midnight, so hours alone would put "yesterday" in the wrong section.
        let now = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 12, day: 24, minute: 30)))
        func played(_ id: String, hoursAgo: Double?) -> EpisodeViewModel {
            var episode = makeEpisode(id)
            episode.lastPlayedAt = hoursAgo.map { now.addingTimeInterval(-$0 * 3600) }
            return EpisodeViewModel(episode: episode)
        }

        let sections = HistoryViewModel.sections([
            played("now", hoursAgo: 0), played("an hour ago", hoursAgo: 1), played("last week", hoursAgo: 24 * 7),
            played("undated", hoursAgo: nil),
        ], now: now, calendar: calendar)

        XCTAssertEqual(sections.map(\.title), ["Today", "Yesterday", "Earlier"])
        XCTAssertEqual(sections.last?.episodes.map(\.title), ["Episode last week", "Episode undated"])
    }
}
