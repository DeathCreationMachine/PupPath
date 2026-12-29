import Foundation

enum StreakCalculator {
    static func dayKey(for date: Date, calendar: Calendar = .current) -> String {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        let year = parts.year ?? 0
        let month = parts.month ?? 0
        let day = parts.day ?? 0
        return String(format: "%04d-%02d-%02d", year, month, day)
    }

    static func uniqueDays(from dates: [Date], calendar: Calendar = .current) -> [String] {
        Array(Set(dates.map { dayKey(for: $0, calendar: calendar) })).sorted()
    }

    /// Current streak counts consecutive practice days ending today or yesterday.
    static func currentStreak(
        completionDates: [Date],
        today: Date = Date(),
        calendar: Calendar = .current
    ) -> Int {
        let days = Set(completionDates.map { dayKey(for: $0, calendar: calendar) })
        guard !days.isEmpty else { return 0 }

        let todayKey = dayKey(for: today, calendar: calendar)
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today) ?? today
        let yesterdayKey = dayKey(for: yesterday, calendar: calendar)

        var cursor: Date
        if days.contains(todayKey) {
            cursor = today
        } else if days.contains(yesterdayKey) {
            cursor = yesterday
        } else {
            return 0
        }

        var streak = 0
        while days.contains(dayKey(for: cursor, calendar: calendar)) {
            streak += 1
            guard let previous = calendar.date(byAdding: .day, value: -1, to: cursor) else { break }
            cursor = previous
        }
        return streak
    }

    static func bestStreak(completionDates: [Date], calendar: Calendar = .current) -> Int {
        let keys = uniqueDays(from: completionDates, calendar: calendar)
        guard !keys.isEmpty else { return 0 }
        var best = 1
        var run = 1
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        for index in 1..<keys.count {
            guard
                let previous = formatter.date(from: keys[index - 1]),
                let current = formatter.date(from: keys[index]),
                let next = calendar.date(byAdding: .day, value: 1, to: previous)
            else { continue }
            if dayKey(for: next, calendar: calendar) == dayKey(for: current, calendar: calendar) {
                run += 1
                best = max(best, run)
            } else {
                run = 1
            }
        }
        return best
    }
}
