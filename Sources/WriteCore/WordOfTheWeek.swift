import Foundation

/// The word used most in one week, Monday to Sunday.
public struct WeekWord: Identifiable, Hashable, Sendable {
    /// The Monday that starts the week, in days since January 1, 1970.
    public let monday: Int
    public var id: Int { monday }
    /// The word, by `WordTokenizer.key` and as usually written; nil when no word came up often enough.
    public let key: String?
    public let display: String?
    public let count: Int
    /// The next most used words, as written, for a hint.
    public let runnersUp: [String]
    /// Every entry dated in the week, in date order.
    public let entryIDs: [String]
    /// The entries that use the word, in date order.
    public let wordEntryIDs: [String]
}

/// Words of the week across every dated entry, and which days have entries, for a calendar.
public struct WordCalendar: Sendable {
    /// By the Monday that starts each week; only weeks with a dated entry.
    public let weeks: [Int: WeekWord]
    /// Entries dated on each day, in the order they're written.
    public let entriesByDay: [Int: [String]]
    public let firstDay: Int?
    public let lastDay: Int?

    public static let empty = WordCalendar(weeks: [:], entriesByDay: [:], firstDay: nil, lastDay: nil)

    /// The Monday on or before `day`. Day 0, January 1, 1970, was a Thursday.
    public static func monday(of day: Int) -> Int {
        day - ((day + 3) % 7 + 7) % 7
    }

    /// Year, month, and day of the month for a day number.
    public static func date(of day: Int) -> (year: Int, month: Int, day: Int) {
        AnalysisSnapshot.components(day: day)
    }

    public func week(containing day: Int) -> WeekWord? {
        weeks[Self.monday(of: day)]
    }
}

extension AnalysisSnapshot {
    /// Each week's most used word, leaving out common words and `hidden` ones. A word has to come up at least
    /// `minimumCount` times in the week. Ties go to the word used less across everything chosen, the one more
    /// particular to that week, then alphabetically. An entry over several pages counts on its date; entries
    /// without a full date, year included, aren't on the calendar.
    public func wordCalendar(hidden: Set<String>, minimumCount: Int = 2) -> WordCalendar {
        let overall = Dictionary(uniqueKeysWithValues: words.map { ($0.key, $0) })
        var counts: [Int: [String: Int]] = [:]
        var entryKeys: [String: Set<String>] = [:]
        var entriesByDay: [Int: [String]] = [:]
        var entryDay: [String: Int] = [:]

        for unit in units {
            guard let day = Self.dayNumber(unit) else { continue }
            if entryDay[unit.entryID] == nil {
                entryDay[unit.entryID] = day
                entriesByDay[day, default: []].append(unit.entryID)
            }
            let monday = WordCalendar.monday(of: day)
            for key in unit.keys where !CommonWords.all.contains(key) && !hidden.contains(key) {
                counts[monday, default: [:]][key, default: 0] += 1
                entryKeys[unit.entryID, default: []].insert(key)
            }
        }

        var weeks: [Int: WeekWord] = [:]
        let byWeek = Dictionary(grouping: entryDay.keys) { WordCalendar.monday(of: entryDay[$0] ?? 0) }
        for (monday, ids) in byWeek {
            let entries = ids.sorted { (entryDay[$0] ?? 0, $0) < (entryDay[$1] ?? 0, $1) }
            let ranked = (counts[monday] ?? [:])
                .filter { $0.value >= minimumCount }
                .sorted { left, right in
                    let a = overall[left.key]?.count ?? 0, b = overall[right.key]?.count ?? 0
                    return (right.value, a, left.key) < (left.value, b, right.key)
                }
            let top = ranked.first
            weeks[monday] = WeekWord(
                monday: monday,
                key: top?.key,
                display: top.map { overall[$0.key]?.display ?? $0.key },
                count: top?.value ?? 0,
                runnersUp: ranked.dropFirst().prefix(2).map { overall[$0.key]?.display ?? $0.key },
                entryIDs: entries,
                wordEntryIDs: top.map { word in entries.filter { entryKeys[$0]?.contains(word.key) == true } } ?? []
            )
        }
        return WordCalendar(weeks: weeks, entriesByDay: entriesByDay,
                            firstDay: entryDay.values.min(), lastDay: entryDay.values.max())
    }
}
