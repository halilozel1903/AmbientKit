import SwiftUI

/// One photo after the other on the whole screen. The camera drifts slowly over each of them while the next one fades in.
///
/// ```swift
/// PhotoSlideshow(photos: [Image("lake"), Image("dunes"), Image("coast")])
/// ```
public struct PhotoSlideshow<Photo: View>: View {
    private let timeline: SlideshowTimeline
    private let photo: (Int) -> Photo

    @State private var start = Date.now
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Shows your own views, for photos from the network for example.
    ///
    /// - Parameters:
    ///   - count: How many photos there are.
    ///   - interval: How long each of them stays, in seconds.
    ///   - photo: The photo at an index. It should fill the space it gets.
    public init(count: Int, interval: TimeInterval = 12, @ViewBuilder photo: @escaping (Int) -> Photo) {
        timeline = SlideshowTimeline(count: count, interval: interval)
        self.photo = photo
    }

    public var body: some View {
        TimelineView(.animation) { context in
            let slides = timeline.slides(at: context.date.timeIntervalSince(start))
            GeometryReader { geometry in
                ZStack {
                    ForEach(slides) { slide in
                        let camera = reduceMotion ? .still : Camera(slide: slide.number, progress: slide.progress)
                        photo(slide.photo)
                            .frame(width: geometry.size.width, height: geometry.size.height)
                            .scaleEffect(camera.zoom)
                            .offset(x: camera.x * geometry.size.width, y: camera.y * geometry.size.height)
                            .opacity(slide.opacity)
                    }
                }
            }
        }
        .background(.black)
        .clipped()
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}

extension PhotoSlideshow where Photo == FilledPhoto {
    /// - Parameters:
    ///   - photos: The photos, in the order in which they are shown.
    ///   - interval: How long each of them stays, in seconds.
    public init(photos: [Image], interval: TimeInterval = 12) {
        self.init(count: photos.count, interval: interval) { FilledPhoto(photos[$0]) }
    }
}

/// Which photos are up at a time.
struct SlideshowTimeline {
    struct Slide: Identifiable, Equatable {
        /// Counts on when the photos start again.
        let number: Int
        let photo: Int
        let opacity: Double
        /// From 0 when it starts to fade in, to 1 when the next one covers it.
        let progress: Double

        var id: Int { number }
    }

    let count: Int
    let interval: TimeInterval
    var fade: TimeInterval { min(2, interval / 3) }

    /// One slide, or two while the second fades in over the first.
    func slides(at time: TimeInterval) -> [Slide] {
        guard count > 0 else { return [] }
        let number = max(0, Int((time / interval).rounded(.down)))
        let age = max(0, time - Double(number) * interval)
        guard count > 1, number > 0 else {
            return [slide(number, age: age, opacity: 1)]
        }
        guard age < fade else {
            return [slide(number, age: age, opacity: 1)]
        }
        return [slide(number - 1, age: age + interval, opacity: 1), slide(number, age: age, opacity: age / fade)]
    }

    private func slide(_ number: Int, age: TimeInterval, opacity: Double) -> Slide {
        // A single photo goes on forever, so its camera stops at the end.
        Slide(number: count > 1 ? number : 0, photo: number % count, opacity: opacity, progress: min(1, age / (interval + fade)))
    }
}

/// How the photo is moved, so that it always covers the screen.
struct Camera: Equatable {
    let zoom: Double
    /// As parts of the width and the height.
    let x: Double
    let y: Double

    static let still = Camera(zoom: 1, x: 0, y: 0)

    private init(zoom: Double, x: Double, y: Double) {
        self.zoom = zoom
        self.x = x
        self.y = y
    }

    /// Goes in on one photo and out on the next, each time toward another corner.
    init(slide: Int, progress: Double) {
        let amount = slide.isMultiple(of: 2) ? progress : 1 - progress
        zoom = 1.02 + 0.12 * amount
        // Half of what the zoom leaves over on each side, at most.
        let room = (zoom - 1) / 2 * 0.9
        let angle = Double(slide) * 2.4
        x = cos(angle) * room
        y = sin(angle) * room
    }
}
