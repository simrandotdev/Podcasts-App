import SwiftUI
import UIKit
import XCTest
@testable import Podcasts_Bin

@MainActor
final class DesignSystemTests: XCTestCase {
    // MARK: - Tuner dial

    func test_tappingTheDial_mapsToTheTimelineAndStaysInRange() {
        XCTAssertEqual(TunerDial.position(at: 75, width: 300, total: 1000), 250)
        XCTAssertEqual(TunerDial.position(at: -20, width: 300, total: 1000), 0)
        XCTAssertEqual(TunerDial.position(at: 400, width: 300, total: 1000), 1000)
    }

    func test_draggingTheDial_movesFromWhereItWas() {
        XCTAssertEqual(TunerDial.position(from: 500, moved: 30, width: 300, total: 1000), 600)
        XCTAssertEqual(TunerDial.position(from: 500, moved: -300, width: 300, total: 1000), 0)
    }

    func test_dialWithoutADuration_staysAtZero() {
        XCTAssertEqual(TunerDial.position(at: 75, width: 300, total: 0), 0)
        XCTAssertEqual(TunerDial.position(from: 10, moved: 5, width: 0, total: 100), 0)
    }

    // MARK: - Time

    func test_timeString_showsHoursOnlyWhenNeeded() {
        XCTAssertEqual(PlayerDetailsView.timeString(1446), "24:06")
        XCTAssertEqual(PlayerDetailsView.timeString(3729), "1:02:09")
        XCTAssertEqual(PlayerDetailsView.timeString(.nan), "0:00")
    }

    // MARK: - Artwork tint

    private func image(_ color: UIColor, size: CGSize = CGSize(width: 40, height: 40)) -> UIImage {
        UIGraphicsImageRenderer(size: size).image { context in
            color.setFill()
            context.fill(CGRect(origin: .zero, size: size))
        }
    }

    func test_artworkTint_keepsTheHueAndIsDarkEnoughForWhiteText() throws {
        for color in [UIColor.yellow, .cyan, .orange, .systemPink, .blue, .green] {
            let tint = try XCTUnwrap(ArtworkTint.color(from: image(color)))
            var hue: CGFloat = 0, original: CGFloat = 0
            tint.getHue(&hue, saturation: nil, brightness: nil, alpha: nil)
            color.getHue(&original, saturation: nil, brightness: nil, alpha: nil)
            XCTAssertEqual(hue, original, accuracy: 0.03)
            XCTAssertGreaterThan(contrast(.white, tint), 7)
        }
    }

    func test_artworkTint_isNilForGrayArtwork() {
        XCTAssertNil(ArtworkTint.color(from: image(.gray)))
        XCTAssertNil(ArtworkTint.color(from: image(.white)))
    }

    // MARK: - Share bar

    func test_shareBarWidths_fillTheBarInProportion() {
        let widths = ShareBar.widths(for: [10, 30, 0], in: 203, gap: 3)
        XCTAssertEqual(widths.count, 2)
        XCTAssertEqual(widths.reduce(0, +) + 3, 203, accuracy: 0.01)
        XCTAssertEqual(widths[0], 148, accuracy: 0.01)
    }

    func test_shareBarWidths_whenPartsDontFit_mergesTheSmallest() {
        let widths = ShareBar.widths(for: Array(repeating: 1, count: 100), in: 67, gap: 3)
        XCTAssertEqual(widths.count, 10)
        XCTAssertEqual(widths.reduce(0, +) + 27, 67, accuracy: 0.01)
        XCTAssertTrue(widths.allSatisfy { $0 >= 4 })
    }

    func test_shareBarWidths_whenEmpty_isEmpty() {
        XCTAssertTrue(ShareBar.widths(for: [], in: 200, gap: 3).isEmpty)
        XCTAssertTrue(ShareBar.widths(for: [0], in: 200, gap: 3).isEmpty)
    }

    // MARK: - Contrast

    func test_textColors_areReadableInLightAndDark() {
        let pairs: [(String, Color, Color)] = [
            ("secondary on canvas", .inkSecondary, .canvas), ("secondary on surface", .inkSecondary, .surface),
            ("secondary on raised", .inkSecondary, .surfaceRaised), ("text on accent", .onAccent, .onAir),
        ]
        for style in [UIUserInterfaceStyle.light, .dark] {
            let traits = UITraitCollection(userInterfaceStyle: style)
            for (name, text, background) in pairs {
                let ratio = contrast(UIColor(text).resolvedColor(with: traits),
                                     UIColor(background).resolvedColor(with: traits))
                XCTAssertGreaterThanOrEqual(ratio, 4.5, "\(name), \(style == .dark ? "dark" : "light")")
            }
        }
    }

    /// WCAG contrast ratio.
    private func contrast(_ first: UIColor, _ second: UIColor) -> CGFloat {
        func luminance(_ color: UIColor) -> CGFloat {
            var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0
            color.getRed(&red, green: &green, blue: &blue, alpha: nil)
            let linear = [red, green, blue].map { $0 <= 0.03928 ? $0 / 12.92 : pow(($0 + 0.055) / 1.055, 2.4) }
            return 0.2126 * linear[0] + 0.7152 * linear[1] + 0.0722 * linear[2]
        }
        let values = [luminance(first), luminance(second)].sorted()
        return (values[1] + 0.05) / (values[0] + 0.05)
    }
}
