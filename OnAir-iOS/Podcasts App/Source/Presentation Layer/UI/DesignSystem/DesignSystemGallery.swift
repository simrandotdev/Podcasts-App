#if DEBUG
import SwiftUI

/// Every design system component on one page, for Xcode previews.
private struct DesignSystemGallery: View {
    @State private var position = 1446.0
    @State private var rate = 1.25
    @State private var preset = 0
    @State private var tab = "Home"

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                Text("On Air").font(.display(.largeTitle))
                HStack {
                    OnAirBadge()
                    OnAirBadge(text: "PAUSED", isLive: false)
                    NewBadge()
                    NewBadge(count: 3)
                    LevelMeter()
                }
                HStack {
                    Button("Tune In", systemImage: "play.fill") {}.buttonStyle(.onAirPrimary)
                    Button("Preset 1", systemImage: "star.fill") {}.buttonStyle(.onAirSecondary)
                }
                HStack {
                    Button("Pause", systemImage: "pause.fill") {}.buttonStyle(.circle(.accent, diameter: 64))
                    Button("Download", systemImage: "arrow.down") {}.buttonStyle(.circle())
                    Button("Next", systemImage: "forward.end.fill") {}.buttonStyle(.circle(.plain))
                }
                TunerDial(value: position, total: 3435, label: "Playback position", describe: { "\(Int($0)) seconds" },
                          onScrub: { position = $0 }, onCommit: { position = $0 })
                PillPicker(options: [1, 1.25, 1.5, 2], selection: rate, title: { "\($0.formatted())×" },
                           accessibilityTitle: { "\($0.formatted()) times speed" }, onSelect: { rate = $0 })
                PresetDial(names: ["One", "Two", "Three", "Four"], selection: preset) { preset = $0 }
                    .surfaceCard()
                SectionHeader("Recently Played", detail: "3 new")
                EpisodeRow(title: "The Numbers Station", detail: "Night Signal · 33 min left", imageUrl: nil,
                           progress: 0.42, isOnAir: true) { EmptyView() }
                HStack(spacing: 16) {
                    StationTile(title: "Night Signal", author: "Mara Quill", imageUrl: "", isOnAir: true, preset: 1)
                    StationTile(title: "Small Machines", author: "Teo Lindqvist", imageUrl: "", isOnAir: false,
                                preset: 2, newCount: 2)
                }
                BigNumber(value: "486", unit: "MB")
                ShareBar(amounts: [142, 118, 96, 74, 56])
                EmptyStateView(systemImage: "radio", title: "No presets yet", message: "Saved shows appear here.")
                FloatingTabBar(items: [.init(tab: "Home", title: "Home", systemImage: "house"),
                                       .init(tab: "Favorites", title: "Favorites", systemImage: "heart")],
                               selection: tab) { tab = $0 }
            }
            .padding(24)
        }
        .canvasBackground()
    }
}

#Preview("Dark") { DesignSystemGallery().preferredColorScheme(.dark) }
#Preview("Light") { DesignSystemGallery().preferredColorScheme(.light) }
#Preview("Large text") { DesignSystemGallery().dynamicTypeSize(.accessibility2) }
#endif
