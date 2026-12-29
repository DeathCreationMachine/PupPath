import Foundation

enum PlanGenerator {
    static let dayCount = 30

    static func makePlan(
        age: DogAge,
        size: DogSize,
        goals: [TrainingGoal],
        lessons: [Lesson]
    ) -> TrainingPlan {
        let selected = goals.isEmpty ? TrainingGoal.allCases : goals
        let goalKeys = Set(selected.map(\.rawValue))
        let ageKey = age.rawValue

        let eligible = lessons.filter { lesson in
            guard lesson.ages.contains(ageKey), !lesson.advanced else { return false }
            if age == .senior && ["jump", "roll-over", "sit-pretty", "crawl"].contains(lesson.id) {
                return false
            }
            return true
        }

        var pool: [Lesson] = []
        for lesson in eligible {
            let matchesGoal = lesson.goals.contains(where: { goalKeys.contains($0) })
            let isFoundation = lesson.category == "foundation"
            if matchesGoal || isFoundation {
                pool.append(lesson)
            }
        }
        if pool.isEmpty {
            pool = eligible
        }

        pool.sort { lhs, rhs in
            rank(lhs, goals: goalKeys, age: age, size: size) < rank(rhs, goals: goalKeys, age: age, size: size)
        }

        var days: [PlanDay] = []
        var cursor = 0
        for day in 1...dayCount {
            var ids: [String] = []
            var minutes = 0
            let targetLessons = day <= 3 ? 1 : 2
            while ids.count < targetLessons && !pool.isEmpty {
                let lesson = pool[cursor % pool.count]
                cursor += 1
                if ids.contains(lesson.id) { continue }
                if minutes + lesson.minutes > 10 && !ids.isEmpty { break }
                ids.append(lesson.id)
                minutes += lesson.minutes
                if minutes >= 8 && ids.count >= 1 && day <= 3 { break }
            }
            if ids.isEmpty, let fallback = pool.first {
                ids = [fallback.id]
            }
            days.append(PlanDay(day: day, lessonIDs: ids))
        }
        return TrainingPlan(days: days)
    }

    private static func rank(_ lesson: Lesson, goals: Set<String>, age: DogAge, size: DogSize) -> Int {
        var score = 50
        if lesson.category == "foundation" { score -= 20 }
        if lesson.goals.contains(where: { goals.contains($0) }) { score -= 15 }
        if age == .puppy && (lesson.category == "potty" || lesson.category == "biting" || lesson.category == "crate") {
            score -= 10
        }
        if age == .senior && (lesson.id == "jump" || lesson.id == "roll-over" || lesson.id == "sit-pretty") {
            score += 30
        }
        if size == .large && lesson.category == "leash" { score -= 4 }
        if lesson.trick { score += 8 }
        return score
    }
}
