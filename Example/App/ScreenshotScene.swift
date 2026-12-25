import Foundation

/// Scenes that CI captures for the README, opened with `-screenshot <scene>`. They are the app's own screens with
/// the current time. Normal launches are not affected.
enum ScreenshotScene: String {
    case home, aurora, rain, snow, stars, slideshow, wall

    var backdrop: Backdrop {
        Backdrop(rawValue: rawValue) ?? .aurora
    }

    var clock: ClockStyle {
        switch self {
        case .rain: .flip
        case .snow: .analog
        case .stars: .words
        default: .digital
        }
    }

    var needsPhotos: Bool {
        Backdrop.photos.contains(backdrop)
    }

    static var current: ScreenshotScene? {
        let arguments = ProcessInfo.processInfo.arguments
        guard let index = arguments.firstIndex(of: "-screenshot"), arguments.indices.contains(index + 1) else { return nil }
        return ScreenshotScene(rawValue: arguments[index + 1])
    }

    /// Tells scripts/screenshots.sh that the scene is on screen.
    func report() async {
        try? await Task.sleep(for: .seconds(4))
        let marker = URL(filePath: NSTemporaryDirectory()).appending(path: "screenshot-ready")
        try? rawValue.write(to: marker, atomically: true, encoding: .utf8)
    }
}
