import AmbientKit
import SwiftUI

/// What is on the whole screen.
enum Backdrop: String, CaseIterable, Identifiable {
    case aurora, ocean, rain, snow, fireflies, stars, slideshow, wall

    var id: Self { self }

    static let scenes: [Backdrop] = [.aurora, .ocean, .rain, .snow, .fireflies, .stars]
    static let photos: [Backdrop] = [.slideshow, .wall]

    var title: String {
        switch self {
        case .aurora: "Northern lights"
        case .ocean: "Open sea"
        case .rain: "Rainy city"
        case .snow: "First snow"
        case .fireflies: "Fireflies"
        case .stars: "Milky Way"
        case .slideshow: "Slideshow"
        case .wall: "Photo wall"
        }
    }
}

struct BackdropView: View {
    let backdrop: Backdrop
    let photos: [Image]

    var body: some View {
        switch backdrop {
        case .aurora: AuroraScene()
        case .ocean: OceanScene()
        case .rain: RainScene()
        case .snow: SnowScene()
        case .fireflies: FirefliesScene()
        case .stars: StarsScene()
        case .slideshow: PhotoSlideshow(photos: photos)
        case .wall: PhotoWall(photos: photos)
        }
    }
}

/// What is in front of it.
enum ClockStyle: String, CaseIterable, Identifiable {
    case digital, flip, analog, words, none

    var id: Self { self }

    var title: String {
        switch self {
        case .digital: "Digital"
        case .flip: "Flip cards"
        case .analog: "Hands"
        case .words: "Words"
        case .none: "No clock"
        }
    }
}

struct ClockView: View {
    let style: ClockStyle
    /// 1 on the whole screen, less on a card.
    var scale: Double = 1

    var body: some View {
        switch style {
        case .digital: DigitalClock(size: 240 * scale)
        case .flip: FlipClock(size: 340 * scale)
        case .analog: AnalogClock().frame(width: 560 * scale, height: 560 * scale)
        case .words: WordClock(size: 58 * scale)
        case .none: Image(systemName: "eye.slash").font(.system(size: 160 * scale)).opacity(0.6)
        }
    }
}
