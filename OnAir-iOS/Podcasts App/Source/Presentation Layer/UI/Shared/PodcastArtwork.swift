import SwiftUI

struct PodcastArtwork: View {
    let urlString: String?

    var body: some View {
        AsyncImage(url: URL(string: urlString ?? "")) { phase in
            if let image = phase.image {
                image.resizable().scaledToFill()
            } else {
                ZStack {
                    Color.surfaceRaised
                    GeometryReader { proxy in
                        Image(systemName: "mic.fill")
                            .resizable()
                            .scaledToFit()
                            .frame(width: proxy.size.width * 0.34, height: proxy.size.height * 0.34)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .foregroundStyle(Color.inkSecondary.opacity(0.6))
                    }
                }
            }
        }
        .accessibilityHidden(true)
    }
}
