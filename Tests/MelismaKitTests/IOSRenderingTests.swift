#if os(iOS)
import ImageIO
import UIKit
import UniformTypeIdentifiers
import XCTest
@testable import MelismaKit

/// iOS has no live layer filters, so blur is always baked and emphasis glow is
/// a layer shadow. These tests drive the renderer frame by frame and, when
/// `MELISMA_PREVIEW_DIR` is set (`TEST_RUNNER_MELISMA_PREVIEW_DIR` through
/// xcodebuild), write what the screen shows to PNG files for review.
@MainActor
final class IOSRenderingTests: XCTestCase {
    private func makeView(_ resource: String, time: Double, playing: Bool) throws -> LyricsView {
        let data = try Data(contentsOf: repositoryFile("Sources/MelismaKitDemo/Resources/\(resource)"))
        let view = LyricsView(frame: CGRect(x: 0, y: 0, width: 393, height: 760))
        view.automaticDisplayUpdates = false
        var configuration = view.configuration
        configuration.backdropColor = LyricsColor(0.07, 0.08, 0.12)
        view.configuration = configuration
        try view.load(ttml: data, time: time, playing: playing, hostTime: 0)
        return view
    }

    /// Render at 60 Hz from host time 0, letting background bakes land, for
    /// `seconds` of host time or until `done` holds.
    @discardableResult
    private func play(_ view: LyricsView, seconds: Double, until done: () -> Bool = { false }) -> Double {
        for frame in 0...Int(seconds * 60) {
            let host = Double(frame) / 60
            view.render(at: host)
            RunLoop.main.run(until: Date().addingTimeInterval(0.003))
            if done() { return host }
        }
        return seconds
    }

    private func writePreview(_ view: LyricsView, name: String) throws {
        guard let directory = ProcessInfo.processInfo.environment["MELISMA_PREVIEW_DIR"] else { return }
        let scale = 3.0
        let width = Int(view.bounds.width * scale), height = Int(view.bounds.height * scale)
        let context = try XCTUnwrap(CGContext(
            data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        context.translateBy(x: 0, y: CGFloat(height)); context.scaleBy(x: CGFloat(scale), y: -CGFloat(scale))
        view.layer.render(in: context)
        let image = try XCTUnwrap(context.makeImage())
        let url = URL(fileURLWithPath: directory).appendingPathComponent("\(name).png")
        let destination = try XCTUnwrap(CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil))
        CGImageDestinationAddImage(destination, image, nil)
        XCTAssertTrue(CGImageDestinationFinalize(destination))
    }

    func testBlurredRowsAreBakedDuringPlayback() throws {
        let view = try makeView("complex.ttml", time: 12, playing: true)
        let firstBake = play(view, seconds: 3) { !view.blurBakedGroupIndices.isEmpty }
        // Visible rows settle about a second into the entry animation.
        XCTAssertLessThan(firstBake, 2, "Blurred rows should start baking soon after load")
        play(view, seconds: 0.5)
        let frame = try XCTUnwrap(view.lastFrame)
        let blurred = frame.groups.filter { $0.blur > 0.01 && !$0.active }.map(\.index)
        XCTAssertFalse(blurred.isEmpty, "Expected inactive rows to carry blur")
        XCTAssertFalse(view.blurBakedGroupIndices.isEmpty, "Blurred rows must be baked while playing on iOS")
        XCTAssertTrue(Set(view.blurBakedGroupIndices).isSubset(of: Set(frame.groups.filter { !$0.active }.map(\.index))))
        try writePreview(view, name: "complex-playing")
    }

    func testEmphasisGlowUsesLayerShadow() throws {
        let view = try makeView("glow-showcase.ttml", time: 0, playing: true)
        play(view, seconds: 2.2)
        XCTAssertGreaterThan(view.shadowGlowGlyphCount, 0, "A long emphasized word should cast a shadow glow")
        try writePreview(view, name: "glow-emphasis")
    }

    func testPausedSurfaceSettlesIntoBakedRows() throws {
        let view = try makeView("complex.ttml", time: 20, playing: false)
        play(view, seconds: 3) { view.blurBakedGroupIndices.count >= 3 }
        XCTAssertFalse(view.blurBakedGroupIndices.isEmpty)
        try writePreview(view, name: "complex-paused")
    }
}
#endif
