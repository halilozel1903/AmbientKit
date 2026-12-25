import CoreGraphics
import Testing
@testable import AmbientKit

struct SlideshowTimelineTests {
    private let timeline = SlideshowTimeline(count: 3, interval: 12)

    @Test func startsWithTheFirstPhotoInFull() {
        let slides = timeline.slides(at: 0)
        #expect(slides.map(\.photo) == [0])
        #expect(slides[0].opacity == 1)
    }

    @Test func fadesTheNextOneIn() {
        let slides = timeline.slides(at: 13)
        #expect(slides.map(\.photo) == [0, 1])
        #expect(slides[0].opacity == 1)
        #expect(slides[1].opacity == 0.5)
    }

    @Test func startsAgainAfterTheLast() {
        #expect(timeline.slides(at: 40).map(\.photo) == [0])
        #expect(timeline.slides(at: 40).map(\.number) == [3])
    }

    @Test func progressGoesOnWhileTheNextOneFadesIn() {
        let before = timeline.slides(at: 11.99)[0]
        let after = timeline.slides(at: 12.01)[0]
        #expect(before.number == after.number)
        #expect(after.progress > before.progress)
        #expect(after.progress - before.progress < 0.01)
        #expect(timeline.slides(at: 13.99)[0].progress <= 1)
    }

    @Test func aSinglePhotoStays() {
        let single = SlideshowTimeline(count: 1, interval: 12)
        #expect(single.slides(at: 500).map(\.id) == [0])
        #expect(single.slides(at: 12.5).count == 1)
    }

    @Test func noPhotosAreNoProblem() {
        #expect(SlideshowTimeline(count: 0, interval: 12).slides(at: 5).isEmpty)
    }

    @Test func theCameraNeverShowsAnEdge() {
        for slide in 0..<40 {
            for step in 0...20 {
                let camera = Camera(slide: slide, progress: Double(step) / 20)
                let room = (camera.zoom - 1) / 2
                #expect(abs(camera.x) <= room)
                #expect(abs(camera.y) <= room)
            }
        }
    }
}

struct WallLayoutTests {
    @Test func oneTileIsLarge() {
        let layout = WallLayout(columns: 4, rows: 3)
        #expect(layout.tiles.count == 9)
        #expect(layout.tiles.filter { $0.span == 2 }.count == 1)
    }

    @Test func aSmallWallHasEqualTiles() {
        #expect(WallLayout(columns: 2, rows: 2).tiles.allSatisfy { $0.span == 1 })
        #expect(WallLayout(columns: 0, rows: 0).tiles.count == 1)
    }

    @Test(arguments: [(4, 3), (3, 2), (6, 4), (2, 5)])
    func tilesCoverTheWallOnce(columns: Int, rows: Int) {
        let size = CGSize(width: 1920, height: 1080)
        let layout = WallLayout(columns: columns, rows: rows)
        let frames = layout.tiles.map { layout.frame(of: $0, in: size, spacing: 0) }
        let area = frames.reduce(0) { $0 + $1.width * $1.height }
        #expect(abs(area - size.width * size.height) < 1)
        for (index, frame) in frames.enumerated() {
            #expect(CGRect(origin: .zero, size: size).insetBy(dx: -0.01, dy: -0.01).contains(frame))
            for other in frames.dropFirst(index + 1) {
                #expect(!frame.insetBy(dx: 0.01, dy: 0.01).intersects(other))
            }
        }
    }

    @Test func onePhotoChangesAtATimeAndNoneIsThereTwice() {
        let layout = WallLayout(columns: 4, rows: 3)
        var before = layout.tiles.indices.map { layout.photo(in: $0, at: 0) }
        #expect(Set(before) == Set(0..<9))
        for step in 1..<100 {
            let after = layout.tiles.indices.map { layout.photo(in: $0, at: step) }
            #expect(zip(before, after).filter { $0 != $1 }.count == 1)
            #expect(Set(after) == Set(step..<step + 9))
            before = after
        }
    }
}
