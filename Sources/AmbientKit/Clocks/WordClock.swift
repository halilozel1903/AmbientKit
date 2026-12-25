import SwiftUI

/// The time as a sentence, lit up in a field of letters. It is in English and moves on every five minutes.
public struct WordClock: View {
    private let size: CGFloat
    private let unlitOpacity: Double

    @Environment(\.timeZone) private var timeZone

    /// - Parameters:
    ///   - size: The size of the letters.
    ///   - unlitOpacity: How visible the other letters are, from 0 to 1.
    public init(size: CGFloat = 64, unlitOpacity: Double = 0.16) {
        self.size = size
        self.unlitOpacity = unlitOpacity
    }

    public var body: some View {
        ClockTimeline(interval: .minute) { date in
            let sentence = WordSentence(date: date, timeZone: timeZone)
            VStack(spacing: size * 0.42) {
                ForEach(WordSentence.letters.indices, id: \.self) { row in
                    HStack(spacing: size * 0.42) {
                        ForEach(WordSentence.letters[row].indices, id: \.self) { column in
                            let isLit = sentence.isLit(row: row, column: column)
                            Text(String(WordSentence.letters[row][column]))
                                .font(.system(size: size, weight: isLit ? .bold : .medium, design: .rounded))
                                .opacity(isLit ? 1 : unlitOpacity)
                                .frame(width: size * 0.92, height: size)
                        }
                    }
                }
            }
            .animation(.easeInOut(duration: 1.5), value: sentence)
            .accessibilityElement()
            .accessibilityLabel(sentence.text)
        }
        .environment(\.layoutDirection, .leftToRight)
    }
}

/// The words that are lit at a time.
struct WordSentence: Equatable {
    let words: [Word]

    var text: String {
        words.map(\.text).joined(separator: " ")
    }

    init(date: Date, timeZone: TimeZone) {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let parts = calendar.dateComponents([.hour, .minute], from: date)
        self.init(hour: parts.hour ?? 0, minute: parts.minute ?? 0)
    }

    init(hour: Int, minute: Int) {
        let step = minute / 5
        // From twenty-five to on, the sentence names the next hour.
        let named = Word.hours[(step > 6 ? hour + 1 : hour) % 12]
        words = [.it, .is] + Self.minutes[step] + [named] + (step == 0 ? [.oClock] : [])
    }

    func isLit(row: Int, column: Int) -> Bool {
        words.contains { $0.row == row && $0.columns.contains(column) }
    }

    /// What comes before the hour, for every five minutes.
    private static let minutes: [[Word]] = [
        [],
        [.five, .minutes, .past],
        [.ten, .minutes, .past],
        [.quarter, .past],
        [.twenty, .minutes, .past],
        [.twenty, .five, .minutes, .past],
        [.half, .past],
        [.twenty, .five, .minutes, .to],
        [.twenty, .minutes, .to],
        [.quarter, .to],
        [.ten, .minutes, .to],
        [.five, .minutes, .to]
    ]

    static let letters: [[Character]] = [
        "ITLISAHALFTEN",
        "QUARTERTWENTY",
        "FIVEMINUTESTO",
        "PASTSEVENFOUR",
        "THREEEIGHTSIX",
        "TWELVEKELEVEN",
        "NINEBTWOAFIVE",
        "ONETENSOCLOCK"
    ].map(Array.init)

    /// A word and its place in the field.
    struct Word: Equatable {
        let text: String
        let row: Int
        let columns: Range<Int>

        /// The length is only needed where the field leaves something out, like the apostrophe.
        private init(_ text: String, row: Int, column: Int, length: Int? = nil) {
            self.text = text
            self.row = row
            columns = column..<column + (length ?? text.count)
        }

        static let it = Word("It", row: 0, column: 0)
        static let `is` = Word("is", row: 0, column: 3)
        static let half = Word("half", row: 0, column: 6)
        static let ten = Word("ten", row: 0, column: 10)
        static let quarter = Word("quarter", row: 1, column: 0)
        static let twenty = Word("twenty", row: 1, column: 7)
        static let five = Word("five", row: 2, column: 0)
        static let minutes = Word("minutes", row: 2, column: 4)
        static let to = Word("to", row: 2, column: 11)
        static let past = Word("past", row: 3, column: 0)
        static let oClock = Word("o'clock", row: 7, column: 7, length: 6)

        /// From twelve to eleven.
        static let hours = [
            Word("twelve", row: 5, column: 0),
            Word("one", row: 7, column: 0),
            Word("two", row: 6, column: 5),
            Word("three", row: 4, column: 0),
            Word("four", row: 3, column: 9),
            Word("five", row: 6, column: 9),
            Word("six", row: 4, column: 10),
            Word("seven", row: 3, column: 4),
            Word("eight", row: 4, column: 5),
            Word("nine", row: 6, column: 0),
            Word("ten", row: 7, column: 3),
            Word("eleven", row: 5, column: 7)
        ]
    }
}
