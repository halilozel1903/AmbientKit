import SwiftUI

/// Many photos side by side, of which one changes at a time.
///
/// No photo is up twice, as long as there are more photos than places.
public struct PhotoWall<Photo: View>: View {
    private let layout: WallLayout
    private let count: Int
    private let interval: TimeInterval
    private let spacing: CGFloat
    private let photo: (Int) -> Photo

    @State private var start = Date.now

    /// Shows your own views, for photos from the network for example.
    ///
    /// - Parameters:
    ///   - count: How many photos there are.
    ///   - columns: How many columns the wall has. One photo takes up two of them, and two rows.
    ///   - rows: How many rows the wall has.
    ///   - interval: The time between two changes, in seconds.
    ///   - spacing: The space between the photos.
    ///   - photo: The photo at an index. It should fill the space it gets.
    public init(
        count: Int,
        columns: Int = 4,
        rows: Int = 3,
        interval: TimeInterval = 4,
        spacing: CGFloat = 10,
        @ViewBuilder photo: @escaping (Int) -> Photo
    ) {
        layout = WallLayout(columns: columns, rows: rows)
        self.count = count
        self.interval = interval
        self.spacing = spacing
        self.photo = photo
    }

    public var body: some View {
        TimelineView(.periodic(from: start, by: interval)) { context in
            // A little later than the tick, so that rounding can't take it back to the step before.
            let step = max(0, Int(((context.date.timeIntervalSince(start) + 0.05) / interval).rounded(.down)))
            GeometryReader { geometry in
                ZStack(alignment: .topLeading) {
                    if count > 0 {
                        ForEach(layout.tiles.indices, id: \.self) { index in
                            let frame = layout.frame(of: layout.tiles[index], in: geometry.size, spacing: spacing)
                            let number = layout.photo(in: index, at: step)
                            ZStack {
                                photo(number % count)
                                    .id(number)
                                    .transition(.opacity)
                            }
                            .frame(width: frame.width, height: frame.height)
                            .clipped()
                            .offset(x: frame.minX, y: frame.minY)
                        }
                    }
                }
                .animation(.easeInOut(duration: 1.4), value: step)
            }
        }
        .background(.black)
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}

extension PhotoWall where Photo == FilledPhoto {
    /// - Parameters:
    ///   - photos: The photos, in the order in which they come up.
    ///   - columns: How many columns the wall has. One photo takes up two of them, and two rows.
    ///   - rows: How many rows the wall has.
    ///   - interval: The time between two changes, in seconds.
    ///   - spacing: The space between the photos.
    public init(photos: [Image], columns: Int = 4, rows: Int = 3, interval: TimeInterval = 4, spacing: CGFloat = 10) {
        self.init(count: photos.count, columns: columns, rows: rows, interval: interval, spacing: spacing) {
            FilledPhoto(photos[$0])
        }
    }
}

/// The places on the wall, and which photo is in them.
struct WallLayout {
    struct Tile: Equatable {
        let column: Int
        let row: Int
        /// How many columns and rows it takes up.
        let span: Int
    }

    let columns: Int
    let rows: Int
    let tiles: [Tile]
    /// When it is the turn of each tile, all over the wall instead of one after the other.
    private let turns: [Int]

    init(columns: Int, rows: Int) {
        let columns = max(1, columns)
        let rows = max(1, rows)
        self.columns = columns
        self.rows = rows
        let large = columns > 2 && rows > 1 ? Tile(column: 1, row: 0, span: 2) : nil
        var tiles = large.map { [$0] } ?? []
        for row in 0..<rows {
            for column in 0..<columns {
                if let large, (large.column..<large.column + 2).contains(column), row < 2 { continue }
                tiles.append(Tile(column: column, row: row, span: 1))
            }
        }
        self.tiles = tiles
        var random = SeededRandom(seed: 17)
        let order = tiles.indices.map { (tile: $0, key: random.next()) }.sorted { $0.key < $1.key }.map(\.tile)
        var turns = Array(repeating: 0, count: tiles.count)
        for (turn, tile) in order.enumerated() { turns[tile] = turn }
        self.turns = turns
    }

    /// The number of the photo in a tile after some changes. All tiles together always hold numbers in a row, so none
    /// is there twice.
    func photo(in tile: Int, at step: Int) -> Int {
        let turn = turns[tile]
        let changes = step > turn ? (step - turn - 1) / tiles.count + 1 : 0
        return turn + changes * tiles.count
    }

    func frame(of tile: Tile, in size: CGSize, spacing: CGFloat) -> CGRect {
        let width = (size.width - spacing * CGFloat(columns - 1)) / CGFloat(columns)
        let height = (size.height - spacing * CGFloat(rows - 1)) / CGFloat(rows)
        let span = CGFloat(tile.span)
        return CGRect(
            x: CGFloat(tile.column) * (width + spacing),
            y: CGFloat(tile.row) * (height + spacing),
            width: width * span + spacing * (span - 1),
            height: height * span + spacing * (span - 1)
        )
    }
}
