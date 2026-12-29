import XCTest
@testable import PupPath

final class PlanAndStreakTests: XCTestCase {
    func testPlanHasThirtyDaysAndRespectsAge() {
        let lessons = sampleLessons()
        let plan = PlanGenerator.makePlan(age: .puppy, size: .small, goals: [.potty, .sitStayCome], lessons: lessons)
        XCTAssertEqual(plan.days.count, 30)
        XCTAssertEqual(plan.days.first?.day, 1)
        XCTAssertFalse(plan.days[0].lessonIDs.isEmpty)
        let senior = PlanGenerator.makePlan(age: .senior, size: .large, goals: [.leash], lessons: lessons)
        let seniorIDs = Set(senior.days.flatMap(\.lessonIDs))
        XCTAssertFalse(seniorIDs.contains("jump"))
    }

    func testFreeDaysLockAfterDayThree() {
        XCTAssertFalse(AccessControl.isPlanDayLocked(day: 3, isPro: false))
        XCTAssertTrue(AccessControl.isPlanDayLocked(day: 4, isPro: false))
        XCTAssertFalse(AccessControl.isPlanDayLocked(day: 12, isPro: true))
        XCTAssertFalse(AccessControl.canAddDog(currentCount: 1, isPro: false))
        XCTAssertTrue(AccessControl.canAddDog(currentCount: 1, isPro: true))
    }

    func testCurrentStreakCountsThroughYesterday() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        let today = calendar.date(from: DateComponents(year: 2026, month: 12, day: 29))!
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today)!
        let twoAgo = calendar.date(byAdding: .day, value: -2, to: today)!
        let streak = StreakCalculator.currentStreak(
            completionDates: [yesterday, twoAgo],
            today: today,
            calendar: calendar
        )
        XCTAssertEqual(streak, 2)
        let broken = StreakCalculator.currentStreak(
            completionDates: [twoAgo],
            today: today,
            calendar: calendar
        )
        XCTAssertEqual(broken, 0)
    }

    func testBestStreakFindsLongestRun() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        let start = calendar.date(from: DateComponents(year: 2026, month: 1, day: 1))!
        let dates = [0, 1, 2, 4, 5].compactMap { calendar.date(byAdding: .day, value: $0, to: start) }
        XCTAssertEqual(StreakCalculator.bestStreak(completionDates: dates, calendar: calendar), 3)
    }

    func testPottyInsightFindsBusiestHourAndGap() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        let morning = calendar.date(from: DateComponents(year: 2026, month: 6, day: 1, hour: 8))!
        let later = calendar.date(from: DateComponents(year: 2026, month: 6, day: 1, hour: 10))!
        let again = calendar.date(from: DateComponents(year: 2026, month: 6, day: 2, hour: 8))!
        let entries = [
            PottyEntry(id: UUID(), kind: .pee, date: morning),
            PottyEntry(id: UUID(), kind: .poop, date: later),
            PottyEntry(id: UUID(), kind: .accident, date: later.addingTimeInterval(600)),
            PottyEntry(id: UUID(), kind: .pee, date: again)
        ]
        let insight = PottyInsights.insight(from: entries, calendar: calendar)
        XCTAssertEqual(insight.successCount, 3)
        XCTAssertEqual(insight.accidentCount, 1)
        XCTAssertEqual(insight.busiestHour, 8)
        XCTAssertEqual(insight.typicalGapMinutes, 120)
        XCTAssertEqual(insight.successRate, 0.75, accuracy: 0.001)
    }

    private func sampleLessons() -> [Lesson] {
        [
            makeLesson(id: "sit", category: "foundation", goals: ["sitStayCome"], ages: ["puppy", "adult", "senior"], minutes: 5),
            makeLesson(id: "potty-schedule", category: "potty", goals: ["potty"], ages: ["puppy", "adult", "senior"], minutes: 5),
            makeLesson(id: "loose-leash", category: "leash", goals: ["leash"], ages: ["puppy", "adult", "senior"], minutes: 7),
            makeLesson(id: "jump", category: "tricks", goals: ["tricks"], ages: ["adult"], minutes: 5, trick: true)
        ]
    }

    private func makeLesson(
        id: String,
        category: String,
        goals: [String],
        ages: [String],
        minutes: Int,
        trick: Bool = false
    ) -> Lesson {
        Lesson(
            id: id,
            category: category,
            goals: goals,
            ages: ages,
            minutes: minutes,
            advanced: false,
            trick: trick,
            title: LocalizedText(en: id, ar: id),
            summary: LocalizedText(en: id, ar: id),
            steps: LocalizedList(en: ["a"], ar: ["a"]),
            tips: LocalizedList(en: ["b"], ar: ["b"]),
            mistakes: LocalizedList(en: ["c"], ar: ["c"])
        )
    }
}
