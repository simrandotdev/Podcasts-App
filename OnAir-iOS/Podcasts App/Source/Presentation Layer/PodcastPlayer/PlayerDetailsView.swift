import SwiftUI

struct PlayerDetailsView: View {
    @Environment(PlayerViewModel.self) private var player
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let minimize: () -> Void
    @State private var scrubTime = 0.0
    @State private var isScrubbing = false
    /// How far the player has been dragged down from its resting position.
    @State private var dragOffset: CGFloat = 0

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button(action: minimize) {
                    Label("Minimize player", systemImage: "chevron.down")
                }
                Spacer()
                statusBadge
                Spacer()
                Button { player.close() } label: {
                    Label("Close player", systemImage: "xmark")
                }
            }
            .font(.body.weight(.semibold))
            .buttonStyle(PlayerCircleStyle())
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
            // Like a navigation bar, the top bar's chrome stops growing at the largest text sizes
            // so it always fits the screen.
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .contentShape(Rectangle())
            .gesture(dismissDrag)

            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    ArtworkTile(urlString: player.episode?.imageUrl, cornerRadius: 32)
                        .frame(maxWidth: 290)
                        .shadow(color: .black.opacity(0.35), radius: 24, y: 14)
                        .scaleEffect(player.isPlaying || reduceMotion ? 1 : 0.88)
                        .animation(reduceMotion ? nil : .spring(response: 0.5, dampingFraction: 0.75),
                                   value: player.isPlaying)
                        // The artwork is the biggest grab target; the rest of the player still scrolls.
                        .gesture(dismissDrag)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 12)

                    VStack(alignment: .leading, spacing: 5) {
                        Text(player.episode?.title ?? "")
                            .font(.display(.title2))
                            .lineLimit(3)
                        Text(player.episode?.author ?? "")
                            .font(.callout)
                            .foregroundStyle(.white.opacity(0.78))
                            .lineLimit(1)
                    }
                    .accessibilityElement(children: .combine)

                    VStack(spacing: 8) {
                        TunerDial(value: shownTime, total: player.duration, label: "Playback position",
                                  describe: Self.spokenTime, onScrub: { time in
                            isScrubbing = true
                            scrubTime = time
                        }, onCommit: { time in
                            isScrubbing = false
                            player.seek(to: time)
                        })
                        .disabled(player.duration <= 0)
                        timeReadout
                    }

                    transportControls

                    PillPicker(options: PlayerViewModel.playbackRates, selection: player.playbackRate,
                               title: Self.rateLabel, accessibilityTitle: { "\(Self.rateLabel($0)) speed" },
                               onSelect: player.setPlaybackRate)
                        .accessibilityLabel("Playback speed")

                    if let upNext = player.upNext { upNextButton(upNext) }
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
                .frame(maxWidth: 440)
                .frame(maxWidth: .infinity)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .artworkTintedBackground(player.episode?.imageUrl, cornerRadius: dragOffset > 0 ? 40 : 0,
                                 ignoresSafeArea: true)
        .offset(y: dragOffset)
        .onChange(of: player.episode?.streamUrl) { isScrubbing = false }
        .accessibilityAction(.escape, minimize)
    }

    private var shownTime: Double { isScrubbing ? scrubTime : player.currentTime }

    // One row when it fits; at the largest text sizes, play/pause sits above the rest.
    private var transportControls: some View {
        ViewThatFits(in: .horizontal) {
            HStack {
                previousButton
                Spacer(minLength: 0)
                rewindButton
                Spacer(minLength: 0)
                playPauseButton
                Spacer(minLength: 0)
                forwardButton
                Spacer(minLength: 0)
                nextButton
            }
            VStack(spacing: 12) {
                playPauseButton
                HStack {
                    previousButton
                    Spacer(minLength: 0)
                    rewindButton
                    Spacer(minLength: 0)
                    forwardButton
                    Spacer(minLength: 0)
                    nextButton
                }
            }
        }
        .font(.title2)
        .buttonStyle(.circle(.plain, diameter: 52))
    }

    private func upNextButton(_ episode: EpisodeViewModel) -> some View {
        Button { player.next() } label: {
            HStack(spacing: 12) {
                ArtworkTile(urlString: episode.imageUrl, side: 48)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Up next").font(.footnote).foregroundStyle(.white.opacity(0.78))
                    Text(episode.title).font(.subheadline.weight(.semibold)).lineLimit(1)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.78))
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Up next: \(episode.title)")
        .accessibilityHint("Plays the next episode")
    }

    /// The grab handle and top bar follow the finger; the player minimizes when released far or fast enough.
    private var dismissDrag: some Gesture {
        // Global coordinates, because the dragged view itself moves under the finger.
        DragGesture(minimumDistance: 4, coordinateSpace: .global)
            .onChanged { value in
                dragOffset = max(0, value.translation.height)
            }
            .onEnded { value in
                let distance = value.translation.height
                let projected = value.predictedEndTranslation.height
                if distance > 140 || (distance > 20 && projected > 400) {
                    minimize()
                } else {
                    withAnimation(reduceMotion ? .easeOut(duration: 0.2) : .spring(response: 0.35, dampingFraction: 0.8)) {
                        dragOffset = 0
                    }
                }
            }
    }

    private var previousButton: some View {
        Button { player.previous() } label: {
            Label("Previous episode", systemImage: "backward.end.fill")
        }
        .disabled(!player.canPlayPrevious)
    }

    private var rewindButton: some View {
        Button { player.skip(by: -15) } label: {
            Label("Rewind 15 seconds", systemImage: "gobackward.15")
        }
    }

    private var playPauseButton: some View {
        Button { player.togglePlayback() } label: {
            Label(player.isPlaying ? "Pause" : "Play",
                  systemImage: player.isPlaying ? "pause.fill" : "play.fill")
                .font(.largeTitle)
        }
        .buttonStyle(.circle(.accent, diameter: 80))
    }

    private var forwardButton: some View {
        Button { player.skip(by: 15) } label: {
            Label("Forward 15 seconds", systemImage: "goforward.15")
        }
    }

    private var nextButton: some View {
        Button { player.next() } label: {
            Label("Next episode", systemImage: "forward.end.fill")
        }
        .disabled(!player.canPlayNext)
    }

    @ViewBuilder private var statusBadge: some View {
        if player.isBuffering {
            OnAirBadge(text: "TUNING IN…", isLive: false)
        } else if player.isPlaying {
            OnAirBadge()
        } else {
            OnAirBadge(text: "PAUSED", isLive: false)
        }
    }

    /// "1×", "1.25×", "1.5×", "2×".
    static func rateLabel(_ rate: Float) -> String {
        rate.formatted(.number.precision(.fractionLength(0...2))) + "×"
    }

    /// Elapsed, total and remaining time under the dial.
    private var timeReadout: some View {
        let hasDuration = player.duration > 0
        let elapsed = Self.timeString(shownTime)
        let total = hasDuration ? Self.timeString(player.duration) : "--:--"
        let remaining = hasDuration ? "-" + Self.timeString(player.duration - shownTime) : "--:--"
        // One row when it fits; labelled rows at large text sizes so the player never widens.
        return ViewThatFits(in: .horizontal) {
            HStack {
                Text(elapsed)
                Spacer(minLength: 8)
                Text(total).foregroundStyle(.white.opacity(0.78))
                Spacer(minLength: 8)
                Text(remaining)
            }
            VStack(spacing: 6) {
                timeRow("Elapsed", value: elapsed)
                timeRow("Length", value: total)
                timeRow("Remaining", value: remaining)
            }
        }
        .font(.subheadline.weight(.semibold).monospacedDigit())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Time")
        .accessibilityValue(hasDuration
            ? "\(Self.spokenTime(shownTime)) of \(Self.spokenTime(player.duration))" : "Unknown length")
    }

    private func timeRow(_ label: String, value: String) -> some View {
        HStack {
            Text(label).foregroundStyle(.white.opacity(0.78))
            Spacer(minLength: 8)
            Text(value)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
    }

    /// "24:06", or "1:02:09" from an hour up.
    static func timeString(_ seconds: Double) -> String {
        let total = Int(PlayerViewModel.validTime(seconds))
        let hours = total / 3600, minutes = total / 60 % 60, seconds = total % 60
        return hours > 0 ? String(format: "%d:%02d:%02d", hours, minutes, seconds)
            : String(format: "%d:%02d", minutes, seconds)
    }

    private static func spokenTime(_ seconds: Double) -> String {
        Duration.seconds(Int(PlayerViewModel.validTime(seconds)))
            .formatted(.units(allowed: [.hours, .minutes, .seconds], width: .wide))
    }
}

/// Top bar buttons, as a light wash over the artwork's color.
private struct PlayerCircleStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .labelStyle(.iconOnly)
            .foregroundStyle(.white)
            .frame(width: 44, height: 44)
            .background(.white.opacity(0.13), in: Circle())
            .contentShape(Circle())
            .opacity(configuration.isPressed ? 0.5 : 1)
    }
}

/// The floating bar above the tabs while an episode is loaded. Tap or swipe up to open the player;
/// touch and hold for more controls.
struct MiniPlayerView: View {
    @Environment(PlayerViewModel.self) private var player
    let expand: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Button(action: expand) {
                HStack(spacing: 12) {
                    ArtworkTile(urlString: player.episode?.imageUrl, side: 46, cornerRadius: 14)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(player.episode?.title ?? "")
                            .font(.subheadline.weight(.semibold))
                        if !detail.isEmpty {
                            Text(detail)
                                .font(.footnote)
                                .foregroundStyle(Color.inkSecondary)
                        }
                    }
                    .lineLimit(1)
                    Spacer(minLength: 0)
                    LevelMeter(isActive: player.isPlaying && !player.isBuffering)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Expand player: \(player.episode?.title ?? "")")
            .accessibilityValue(status)
            .accessibilityAction(named: "Forward 15 Seconds") { player.skip(by: 15) }
            .accessibilityAction(named: "Close Player") { player.close() }

            Button { player.togglePlayback() } label: {
                Label(player.isPlaying ? "Pause" : "Play", systemImage: player.isPlaying ? "pause.fill" : "play.fill")
            }
            .buttonStyle(.circle(.accent))
        }
        .padding(8)
        // Bar chrome stops growing before it would crowd out the screen.
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .floatingBar(cornerRadius: Radius.card)
        .contextMenu {
            Button("Forward 15 Seconds", systemImage: "goforward.15") { player.skip(by: 15) }
            Button("Back 15 Seconds", systemImage: "gobackward.15") { player.skip(by: -15) }
            Button("Close Player", systemImage: "xmark", role: .destructive) { player.close() }
        }
        .simultaneousGesture(DragGesture().onEnded { value in
            if value.translation.height < -50 { expand() }
        })
    }

    private var status: String {
        if player.isBuffering { return "Tuning in…" }
        return player.isPlaying ? "On air" : "Paused"
    }

    /// The show, or what the player is doing when it isn't simply playing.
    private var detail: String {
        player.isPlaying && !player.isBuffering ? player.episode?.author ?? "" : status
    }
}
