import SwiftUI

/// One page of the welcome tour.
struct OnboardingPage: Identifiable {
    let id: Int
    /// An SF Symbol.
    let symbol: String
    let title: String
    let message: String

    static let all: [OnboardingPage] = [
        OnboardingPage(id: 0, symbol: "mic.fill", title: "Welcome to On Air",
                       message: "Podcasts that work like your favorite radio. Find a show, tune in, and listen."),
        OnboardingPage(id: 1, symbol: "dot.radiowaves.left.and.right", title: "Find Your Stations",
                       message: "Browse the podcasts trending right now, or search for any show by name."),
        OnboardingPage(id: 2, symbol: "star.fill", title: "Save Presets",
                       message: "Save the shows you love as presets. Each one gets a number, like the buttons on a car radio."),
        OnboardingPage(id: 3, symbol: "arrow.down.to.line", title: "Listen Anywhere",
                       message: "Download episodes to play offline. Every episode picks up where you left off, at up to 2× speed."),
        OnboardingPage(id: 4, symbol: "bell.badge.fill", title: "Never Miss an Episode",
                       message: "New episodes from your presets appear in Fresh on Air. Turn on alerts to hear about them first."),
    ]
}

/// The welcome tour shown on first launch: what On Air does, in five pages, ending with an optional
/// prompt to turn on New Episode Alerts. It always uses the dark appearance, in the app icon's colors.
struct OnboardingView: View {
    let onboarding: OnboardingViewModel

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var selection: Int
    @State private var alerts: AlertsState

    private let pages = OnboardingPage.all

    private enum AlertsState { case notAsked, asking, on, declined }

    /// - Parameter page: The page to start on; previews use it to show each page.
    init(onboarding: OnboardingViewModel, page: Int = 0) {
        self.onboarding = onboarding
        _selection = State(initialValue: page)
        _alerts = State(initialValue: onboarding.alertsEnabled ? .on : .notAsked)
    }

    private var isLastPage: Bool { selection == pages.count - 1 }

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $selection) {
                ForEach(pages) { page in
                    pageView(page)
                        .tag(page.id)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .ignoresSafeArea(edges: .top)

            footer
        }
        .overlay(alignment: .topTrailing) {
            if !isLastPage {
                Button("Skip") { onboarding.finish() }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 18)
                    .frame(minHeight: 44)
                    .background(Self.midnight, in: Capsule())
                    .padding(.horizontal, 20)
                    .accessibilityHint("Closes the welcome tour")
            }
        }
        .background {
            VStack(spacing: 0) {
                Self.midnight
                Self.panel
            }
            .ignoresSafeArea()
        }
        .tint(Color.onAir)
        .preferredColorScheme(.dark)
        .environment(\.colorScheme, .dark)
        .animation(reduceMotion ? nil : .smooth, value: selection)
        .animation(reduceMotion ? nil : .smooth, value: alerts)
    }

    /// The app icon's navy, behind the artwork.
    private static let midnight = Color(uiColor: UIColor(hex: 0x0A1140))
    /// A lighter navy, behind the words.
    private static let panel = Color(uiColor: UIColor(hex: 0x161E5C))

    // MARK: - Pages

    private func pageView(_ page: OnboardingPage) -> some View {
        // The artwork takes whatever height the words leave. When large text needs more room, the page scrolls.
        GeometryReader { proxy in
            ScrollView {
                VStack(spacing: 0) {
                    artwork(for: page)
                        .frame(minHeight: dynamicTypeSize.isAccessibilitySize ? 220 : 280, maxHeight: .infinity)
                    words(for: page)
                }
                .frame(minHeight: proxy.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
            .topScrollEdgeEffectHidden(true)
            .ignoresSafeArea(edges: .top)
        }
        .ignoresSafeArea(edges: .top)
    }

    private func words(for page: OnboardingPage) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(page.title)
                .font(.display(.largeTitle))
                .accessibilityAddTraits(.isHeader)
            Text(page.message)
                .font(.body)
                .foregroundStyle(.white.opacity(0.8))
        }
        .foregroundStyle(.white)
        // Wrap onto as many lines as needed rather than truncating.
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: 560, alignment: .leading)
        .padding(.horizontal, 28)
        .padding(.top, 32)
        .padding(.bottom, 20)
        .frame(maxWidth: .infinity)
        .background(Self.panel, in: UnevenRoundedRectangle(topLeadingRadius: 40, topTrailingRadius: 40,
                                                           style: .continuous))
        .background(alignment: .top) { Self.midnight.frame(height: 40) }
    }

    /// Bold radio waves around the page's symbol, in the app icon's colors.
    private func artwork(for page: OnboardingPage) -> some View {
        Self.midnight
            .overlay {
                ZStack {
                    ForEach(Array(Self.waveColors.enumerated()), id: \.offset) { index, color in
                        Circle()
                            .stroke(color, lineWidth: 26)
                            .frame(width: 236 + CGFloat(index) * 104, height: 236 + CGFloat(index) * 104)
                    }
                    Image(systemName: page.symbol)
                        .font(.system(size: 92, weight: .semibold))
                        .foregroundStyle(.white, Color.onAir)
                        .symbolEffect(.bounce, value: !reduceMotion && selection == page.id)
                }
                .scaleEffect(dynamicTypeSize.isAccessibilitySize ? 0.7 : 1)
            }
            .clipped()
            .accessibilityHidden(true)
    }

    private static let waveColors: [Color] = [0xFFA733, 0xFF7F1F, 0xF2542D, 0x8E2B45, 0x3A1C55].map {
        Color(uiColor: UIColor(hex: $0))
    }

    // MARK: - Buttons

    private var footer: some View {
        VStack(spacing: 14) {
            if isLastPage {
                alertsControl
            }
            HStack(spacing: 16) {
                if !isLastPage {
                    pageDots
                    Spacer(minLength: 0)
                }
                Button {
                    if isLastPage {
                        onboarding.finish()
                    } else {
                        selection += 1
                    }
                } label: {
                    Text(isLastPage ? "Start Listening" : "Continue")
                }
                .buttonStyle(OnAirButtonStyle(fillsWidth: isLastPage))
            }
        }
        .frame(maxWidth: 560)
        .padding(.horizontal, 28)
        .padding(.top, 8)
        .padding(.bottom, 16)
        .frame(maxWidth: .infinity)
    }

    private var pageDots: some View {
        HStack(spacing: 7) {
            ForEach(pages) { page in
                Capsule()
                    .fill(page.id == selection ? Color.onAir : .white.opacity(0.4))
                    .frame(width: page.id == selection ? 26 : 8, height: 8)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Page \(selection + 1) of \(pages.count)")
    }

    @ViewBuilder private var alertsControl: some View {
        switch alerts {
        case .on:
            Label("New Episode Alerts are on", systemImage: "checkmark.circle.fill")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.onAir)
                .frame(minHeight: 50)
        case .declined:
            Text("You can turn on alerts later in Settings.")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.75))
                .multilineTextAlignment(.center)
                .frame(minHeight: 50)
        case .notAsked, .asking:
            Button {
                Task { await turnOnAlerts() }
            } label: {
                Label("Turn On Alerts", systemImage: "bell.badge")
            }
            .buttonStyle(.onAirSecondary)
            .disabled(alerts == .asking)
        }
    }

    private func turnOnAlerts() async {
        alerts = .asking
        alerts = await onboarding.turnOnAlerts() ? .on : .declined
    }
}

#Preview("Welcome") {
    OnboardingView(onboarding: OnboardingViewModel(defaults: UserDefaults(suiteName: "OnboardingPreview")!))
}

#Preview("Alerts") {
    OnboardingView(onboarding: OnboardingViewModel(defaults: UserDefaults(suiteName: "OnboardingPreview")!), page: 4)
}
