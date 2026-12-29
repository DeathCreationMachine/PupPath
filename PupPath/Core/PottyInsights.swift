import Foundation

enum PottyInsights {
    static func insight(from entries: [PottyEntry], calendar: Calendar = .current) -> PottyInsight {
        let successes = entries.filter(\.kind.isSuccess)
        let accidents = entries.filter { $0.kind == .accident }
        let total = entries.count
        let rate = total == 0 ? 0 : Double(successes.count) / Double(total)

        var hourCounts: [Int: Int] = [:]
        for entry in successes {
            let hour = calendar.component(.hour, from: entry.date)
            hourCounts[hour, default: 0] += 1
        }
        let busiest = hourCounts.max { lhs, rhs in
            if lhs.value == rhs.value { return lhs.key > rhs.key }
            return lhs.value < rhs.value
        }?.key

        let sorted = successes.map(\.date).sorted()
        var gaps: [Int] = []
        if sorted.count >= 2 {
            for index in 1..<sorted.count {
                let minutes = Int(sorted[index].timeIntervalSince(sorted[index - 1]) / 60)
                if minutes > 0 && minutes < 24 * 60 {
                    gaps.append(minutes)
                }
            }
        }
        let typical: Int?
        if gaps.isEmpty {
            typical = nil
        } else {
            let ordered = gaps.sorted()
            typical = ordered[ordered.count / 2]
        }

        return PottyInsight(
            successCount: successes.count,
            accidentCount: accidents.count,
            busiestHour: busiest,
            typicalGapMinutes: typical,
            successRate: rate
        )
    }
}
