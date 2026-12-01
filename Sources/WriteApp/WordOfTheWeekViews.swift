import SwiftUI
import WriteCore

/// A calendar month, counted as year × 12 + month − 1 so months can be stepped through by adding one.
struct CalendarMonth: Hashable {
    let index: Int

    var year: Int { index / 12 }
    var month: Int { index % 12 + 1 }
    var firstDay: Int { AnalysisSnapshot.dayNumber(year: year, month: month, day: 1) ?? 0 }
    var lastDay: Int { CalendarMonth(index: index + 1).firstDay - 1 }
    /// The Mondays of every week with a day in this month.
    var mondays: [Int] { Array(stride(from: WordCalendar.monday(of: firstDay), through: lastDay, by: 7)) }
    var title: String { "\(Calendar.current.monthSymbols[month - 1]) \(year)" }

    static func containing(_ day: Int) -> CalendarMonth {
        let date = WordCalendar.date(of: day)
        return CalendarMonth(index: date.year * 12 + date.month - 1)
    }

    /// "Mar 2, 2026".
    static func label(_ day: Int) -> String {
        let date = WordCalendar.date(of: day)
        return "\(Calendar.current.shortMonthSymbols[date.month - 1]) \(date.day), \(date.year)"
    }

    static var today: Int {
        let parts = Calendar.current.dateComponents([.year, .month, .day], from: Date())
        return AnalysisSnapshot.dayNumber(year: parts.year ?? 1970, month: parts.month ?? 1, day: parts.day ?? 1) ?? 0
    }
}

extension AppModel {
    /// The month the calendar shows: the one chosen, or else the latest written in.
    var shownWordMonth: CalendarMonth? {
        if let index = wordCalendarMonth { return CalendarMonth(index: index) }
        return wordCalendar?.lastDay.map(CalendarMonth.containing)
    }
}

/// The middle column for Word of the Week: the months written in, newest first, with their words.
public struct WordOfTheWeekMonths: View {
    @EnvironmentObject private var model: AppModel

    public init() {}

    private var months: [CalendarMonth] {
        guard let calendar = model.wordCalendar, let first = calendar.firstDay, let last = calendar.lastDay else { return [] }
        let written = Set(calendar.entriesByDay.keys.map { CalendarMonth.containing($0).index })
        return (CalendarMonth.containing(first).index...CalendarMonth.containing(last).index).reversed()
            .filter(written.contains)
            .map(CalendarMonth.init)
    }

    private var selection: Binding<CalendarMonth?> {
        Binding(get: { model.shownWordMonth }, set: { model.wordCalendarMonth = $0?.index })
    }

    public var body: some View {
        Group {
            if model.wordCalendar == nil {
                ProgressView().frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if months.isEmpty {
                Text("Months show here once entries have a full date.")
                    .foregroundStyle(.secondary)
                    .padding(14)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            } else {
                List(months, id: \.self, selection: selection) { month in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(month.title)
                        let words = wordsIn(month)
                        if !words.isEmpty {
                            Text(words.joined(separator: " · "))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .lineLimit(2)
                        }
                    }
                    .padding(.vertical, 2)
                    .tag(month)
                }
            }
        }
        .navigationTitle("Word of the Week")
    }

    /// The words of the weeks starting in the month, in order.
    private func wordsIn(_ month: CalendarMonth) -> [String] {
        month.mondays.filter { $0 >= month.firstDay }.compactMap { model.wordCalendar?.weeks[$0]?.display }
    }
}

/// A calendar of months, each week showing the word used most in it.
public struct WordOfTheWeekDetail: View {
    @EnvironmentObject private var model: AppModel

    public init() {}

    private struct Key: Hashable {
        let version: Int
        let hidden: Set<String>
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Word of the Week")
                        .font(.system(size: 28, weight: .semibold, design: .serif))
                    Text("The word you used most each week, Monday to Sunday")
                        .foregroundStyle(.secondary)
                }
                if let calendar = model.wordCalendar {
                    if let month = model.shownWordMonth, let first = calendar.firstDay, let last = calendar.lastDay {
                        monthBar(month, first: CalendarMonth.containing(first), last: CalendarMonth.containing(last))
                        MonthGrid(month: month, calendar: calendar)
                        note
                    } else {
                        Text("None of the entries has a full date yet, year included, so there's nothing to put on the calendar.")
                            .foregroundStyle(.secondary)
                    }
                } else {
                    ProgressView()
                }
            }
            .padding(24)
            .frame(maxWidth: 1000, alignment: .leading)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(Theme.card.ignoresSafeArea())
        .task(id: Key(version: model.contentVersion, hidden: model.hiddenWords)) {
            let made = await model.makeWordCalendar()
            guard !Task.isCancelled else { return }
            model.wordCalendar = made
        }
    }

    private func monthBar(_ month: CalendarMonth, first: CalendarMonth, last: CalendarMonth) -> some View {
        HStack(spacing: 10) {
            Button { model.wordCalendarMonth = month.index - 1 } label: {
                Image(systemName: "chevron.backward")
            }
            .disabled(month.index <= first.index)
            .help("Previous month")
            Text(month.title)
                .font(.system(size: 20, weight: .semibold, design: .serif))
                .frame(minWidth: 170)
            Button { model.wordCalendarMonth = month.index + 1 } label: {
                Image(systemName: "chevron.forward")
            }
            .disabled(month.index >= last.index)
            .help("Next month")
            Spacer()
            Button("Latest") { model.wordCalendarMonth = nil }
                .disabled(month == last)
                .help("Go to the latest month with an entry")
        }
    }

    private var note: some View {
        let hidden = model.hiddenWords.count
        let hiddenNote = hidden == 0 ? "" : " and the \(hidden == 1 ? "word" : "\(hidden) words") you've hidden in Analysis"
        return Text("Common words like “the” are left out\(hiddenNote), and a word has to come up at least twice. "
                    + "Only entries with a full date are on the calendar. Click a day to read its entries, or a word to "
                    + "read the entries that use it.")
            .font(.caption)
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
    }
}

private struct MonthGrid: View {
    let month: CalendarMonth
    let calendar: WordCalendar

    var body: some View {
        let today = CalendarMonth.today
        VStack(spacing: 8) {
            HStack(spacing: 6) {
                ForEach(["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"], id: \.self) { name in
                    Text(name)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.leading, 8)
                }
            }
            .padding(.horizontal, 8)
            ForEach(month.mondays, id: \.self) { monday in
                WeekRow(monday: monday, month: month, week: calendar.weeks[monday],
                        entriesByDay: calendar.entriesByDay, today: today)
            }
        }
    }
}

/// One week of the calendar: its seven days, and its word written across them.
private struct WeekRow: View {
    @EnvironmentObject private var model: AppModel
    let monday: Int
    let month: CalendarMonth
    let week: WeekWord?
    let entriesByDay: [Int: [String]]
    let today: Int

    var body: some View {
        VStack(spacing: 6) {
            HStack(spacing: 6) {
                ForEach(0..<7, id: \.self) { offset in
                    dayCell(monday + offset)
                }
            }
            word
                .frame(height: 38)
        }
        .padding(8)
        .background(Theme.paper, in: RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(Theme.line.opacity(0.6)))
    }

    @ViewBuilder
    private func dayCell(_ day: Int) -> some View {
        let ids = entriesByDay[day] ?? []
        let inMonth = day >= month.firstDay && day <= month.lastDay
        let cell = VStack(alignment: .leading, spacing: 0) {
            Text("\(WordCalendar.date(of: day).day)")
                .font(.callout.monospacedDigit().weight(day == today ? .bold : .regular))
                .foregroundStyle(inMonth ? AnyShapeStyle(.primary) : AnyShapeStyle(.tertiary))
            Spacer(minLength: 0)
            HStack(spacing: 3) {
                ForEach(0..<min(ids.count, 4), id: \.self) { _ in
                    Circle().fill(Theme.chart.opacity(inMonth ? 1 : 0.45)).frame(width: 6, height: 6)
                }
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 5)
        .frame(maxWidth: .infinity, minHeight: 46, maxHeight: 46, alignment: .topLeading)
        .background(ids.isEmpty ? Color.clear : Theme.card, in: RoundedRectangle(cornerRadius: 7))
        .overlay {
            if day == today { RoundedRectangle(cornerRadius: 7).strokeBorder(Theme.accent.opacity(0.7)) }
        }
        .contentShape(Rectangle())

        if ids.isEmpty {
            cell.accessibilityLabel(CalendarMonth.label(day))
        } else {
            Button { model.showEntries(ids, label: CalendarMonth.label(day)) } label: { cell }
                .buttonStyle(.plain)
                .pointerStyle(.link)
                .help("Read \(ids.count == 1 ? "the entry" : "the \(ids.count) entries") from \(CalendarMonth.label(day))")
                .accessibilityLabel("\(CalendarMonth.label(day)), \(ids.count) \(ids.count == 1 ? "entry" : "entries")")
        }
    }

    @ViewBuilder
    private var word: some View {
        if let week, let display = week.display, let key = week.key {
            Button {
                model.showEntries(week.wordEntryIDs, label: "“\(display)”, week of \(CalendarMonth.label(monday))")
            } label: {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(display)
                        .font(.system(size: 21, weight: .semibold, design: .serif))
                        .foregroundStyle(Theme.accent)
                        .lineLimit(1)
                    Text("\(week.count) times")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Theme.accent.opacity(0.10), in: RoundedRectangle(cornerRadius: 7))
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .pointerStyle(.link)
            .help(help(week, display))
            .contextMenu {
                Button("Look Up in Analysis") {
                    model.analysisTerm = display
                    model.analysisPage = .overview
                }
                Button("Hide “\(display)” from Word Counts") { model.hideWord(key) }
            }
            .accessibilityLabel("Word of the week of \(CalendarMonth.label(monday)): \(display), \(week.count) times")
        } else if week != nil {
            Text("No word came up twice")
                .font(.caption)
                .foregroundStyle(.tertiary)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            Color.clear
        }
    }

    private func help(_ week: WeekWord, _ display: String) -> String {
        let entries = week.wordEntryIDs.count
        var text = "Used \(week.count) times in \(entries == 1 ? "1 entry" : "\(entries) entries")"
        if !week.runnersUp.isEmpty { text += "; then \(week.runnersUp.joined(separator: ", "))" }
        return text + ". Click to read the entries that use it."
    }
}
