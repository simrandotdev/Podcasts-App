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
                    Image(systemName: "mic.fill")
                        .resizable()
                        .scaledToFit()
                        .padding(20)
                        .foregroundStyle(Color.inkSecondary)
                }
            }
        }
        .accessibilityHidden(true)
    }
}
