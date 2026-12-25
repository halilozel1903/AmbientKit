import Foundation
import SwiftUI
import Testing
@testable import AmbientKit

private let utc = TimeZone(secondsFromGMT: 0)!

private func time(_ hour: Int, _ minute: Int, _ second: Int = 0) -> Date {
    // The reference date is a midnight in UTC.
    Date(timeIntervalSinceReferenceDate: 86_400 * 9_000 + Double(hour * 3_600 + minute * 60 + second))
}

struct ClockHandsTests {
    @Test func pointWhereTheyShould() {
        let hands = ClockHands(date: time(15, 30, 15), timeZone: utc)
        #expect(abs(hands.hour.degrees - 105.125) < 0.001)
        #expect(abs(hands.minute.degrees - 181.5) < 0.001)
        #expect(abs(hands.second.degrees - 90) < 0.001)
    }

    @Test func followTheTimeZone() throws {
        let hands = ClockHands(date: time(0, 0), timeZone: try #require(TimeZone(secondsFromGMT: 3 * 3_600)))
        #expect(abs(hands.hour.degrees - 90) < 0.001)
    }

    @Test func tickOnceASecond() {
        let date = time(10, 0, 20).addingTimeInterval(0.7)
        let hands = ClockHands(date: date, timeZone: utc)
        #expect(abs(hands.wholeSecond.degrees - 120) < 0.001)
        #expect(hands.second.degrees > 124)
    }
}

struct ClockDigitsTests {
    @Test(arguments: [("en_GB", 0, "00"), ("en_GB", 15, "15"), ("en_US", 0, "12"), ("en_US", 12, "12"), ("en_US", 15, "03")])
    func hourFollowsTheLocale(locale: String, hour: Int, expected: String) {
        let digits = ClockDigits(date: time(hour, 5, 9), locale: Locale(identifier: locale), timeZone: utc)
        #expect(digits.hour == expected)
        #expect(digits.minute == "05")
        #expect(digits.second == "09")
    }
}

struct WordSentenceTests {
    @Test(arguments: [
        (9, 0, "It is nine o'clock"),
        (9, 4, "It is nine o'clock"),
        (9, 5, "It is five minutes past nine"),
        (9, 17, "It is quarter past nine"),
        (9, 25, "It is twenty five minutes past nine"),
        (9, 30, "It is half past nine"),
        (9, 35, "It is twenty five minutes to ten"),
        (12, 45, "It is quarter to one"),
        (23, 59, "It is five minutes to twelve"),
        (0, 10, "It is ten minutes past twelve")
    ])
    func saysTheTime(hour: Int, minute: Int, expected: String) {
        #expect(WordSentence(hour: hour, minute: minute).text == expected)
    }

    @Test func theLitLettersSpellTheSentence() {
        for hour in 0..<24 {
            for minute in 0..<60 {
                let sentence = WordSentence(hour: hour, minute: minute)
                var lit = ""
                for (row, letters) in WordSentence.letters.enumerated() {
                    for (column, letter) in letters.enumerated() where sentence.isLit(row: row, column: column) {
                        lit.append(letter)
                    }
                }
                let text = sentence.text.uppercased().filter(\.isLetter)
                #expect(lit == text, "\(hour):\(minute)")
            }
        }
    }

    @Test func allRowsAreEquallyLong() {
        #expect(Set(WordSentence.letters.map(\.count)) == [13])
    }
}
