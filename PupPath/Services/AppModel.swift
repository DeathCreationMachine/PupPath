import Foundation
import SwiftData
import SwiftUI
import UIKit

@MainActor
@Observable
final class AppModel {
    var lessons: [Lesson] = []
    var showPaywall = false
    var celebration: CelebrationState?
    var language: AppLanguage = LanguageSettings.current()
    var appearance: AppearanceMode = AppearanceMode.stored()
    var soundsEnabled: Bool = UserDefaults.standard.object(forKey: "poppypup.sounds") as? Bool ?? true
    var hapticsEnabled: Bool = UserDefaults.standard.object(forKey: "poppypup.haptics") as? Bool ?? true
    var treatCount: Int = UserDefaults.standard.integer(forKey: "poppypup.treats")
    var clickCount: Int = UserDefaults.standard.integer(forKey: "poppypup.clicks")
    var lessonReminderOn: Bool = UserDefaults.standard.bool(forKey: "poppypup.lessonReminder")
    var pottyReminderOn: Bool = UserDefaults.standard.bool(forKey: "poppypup.pottyReminder")
    var lessonHour: Int = UserDefaults.standard.object(forKey: "poppypup.lessonHour") as? Int ?? 18
    var lessonMinute: Int = UserDefaults.standard.object(forKey: "poppypup.lessonMinute") as? Int ?? 0
    var didFinishOnboarding: Bool = UserDefaults.standard.bool(forKey: "poppypup.onboarded")
    var pendingRating = false

    let purchases = PurchaseService()
    let isDemo: Bool

    init() {
        isDemo = ProcessInfo.processInfo.arguments.contains("-demo")
        lessons = LessonLibrary.load()
        if isDemo {
            didFinishOnboarding = true
        }
    }

    var languageCode: String { LanguageSettings.resolvedCode() }

    func bootstrap(context: ModelContext) async {
        await purchases.start()
        if isDemo {
            seedDemo(context: context)
        }
    }

    func activeDog(in dogs: [DogRecord]) -> DogRecord? {
        dogs.first(where: \.isActive) ?? dogs.first
    }

    func plan(for dog: DogRecord) -> TrainingPlan {
        PlanGenerator.makePlan(age: dog.age, size: dog.size, goals: dog.goals, lessons: lessons)
    }

    func completions(for dog: DogRecord, in items: [LessonCompletion]) -> [LessonCompletion] {
        items.filter { $0.dogID == dog.id }
    }

    func completedDayCount(for dog: DogRecord, completions: [LessonCompletion]) -> Int {
        let plan = plan(for: dog)
        let done = Set(completions.filter { $0.dogID == dog.id }.map(\.lessonID))
        return plan.days.filter { day in
            day.lessonIDs.allSatisfy { done.contains($0) }
        }.count
    }

    func isDayComplete(_ day: PlanDay, dog: DogRecord, completions: [LessonCompletion]) -> Bool {
        let done = Set(completions.filter { $0.dogID == dog.id }.map(\.lessonID))
        return day.lessonIDs.allSatisfy { done.contains($0) }
    }

    func markLessonDone(
        lesson: Lesson,
        day: Int,
        dog: DogRecord,
        context: ModelContext,
        existing: [LessonCompletion]
    ) {
        if existing.contains(where: { $0.dogID == dog.id && $0.lessonID == lesson.id && $0.dayIndex == day }) {
            return
        }
        context.insert(LessonCompletion(dogID: dog.id, lessonID: lesson.id, dayIndex: day))
        try? context.save()
        celebration = CelebrationState(dogName: dog.name, lessonTitle: lesson.title.resolved(languageCode: languageCode), day: day)
        if soundsEnabled { AudioService.shared.play("success", enabled: true) }
        if hapticsEnabled { UINotificationFeedbackGenerator().notificationOccurred(.success) }
        treatCount += 1
        persistCounters()
        maybeAskForRating(day: day)
    }

    func logPotty(kind: PottyKind, dog: DogRecord, context: ModelContext) {
        context.insert(PottyRecord(dogID: dog.id, kind: kind))
        try? context.save()
        if hapticsEnabled { UIImpactFeedbackGenerator(style: .medium).impactOccurred() }
        if soundsEnabled { AudioService.shared.play("treat", enabled: true) }
    }

    func tapClicker() {
        clickCount += 1
        persistCounters()
        if soundsEnabled { AudioService.shared.play("click", enabled: true) }
        if hapticsEnabled { UIImpactFeedbackGenerator(style: .rigid).impactOccurred(intensity: 1) }
    }

    func addTreat() {
        treatCount += 1
        persistCounters()
        if soundsEnabled { AudioService.shared.play("treat", enabled: true) }
        if hapticsEnabled { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
    }

    func resetTreats() {
        treatCount = 0
        persistCounters()
    }

    func finishOnboarding(dog: DogRecord, context: ModelContext) {
        context.insert(dog)
        try? context.save()
        didFinishOnboarding = true
        UserDefaults.standard.set(true, forKey: "poppypup.onboarded")
        showPaywall = true
    }

    func setActiveDog(_ dog: DogRecord, dogs: [DogRecord], context: ModelContext) {
        for item in dogs { item.isActive = item.id == dog.id }
        try? context.save()
    }

    func persistSettings() {
        UserDefaults.standard.set(soundsEnabled, forKey: "poppypup.sounds")
        UserDefaults.standard.set(hapticsEnabled, forKey: "poppypup.haptics")
        UserDefaults.standard.set(lessonReminderOn, forKey: "poppypup.lessonReminder")
        UserDefaults.standard.set(pottyReminderOn, forKey: "poppypup.pottyReminder")
        UserDefaults.standard.set(lessonHour, forKey: "poppypup.lessonHour")
        UserDefaults.standard.set(lessonMinute, forKey: "poppypup.lessonMinute")
        appearance.store()
    }

    func applyLanguage(_ newValue: AppLanguage) {
        language = newValue
        LanguageSettings.apply(newValue)
    }

    func refreshReminders(dogName: String) {
        persistSettings()
        NotificationService.reschedule(
            lessonEnabled: lessonReminderOn,
            lessonHour: lessonHour,
            lessonMinute: lessonMinute,
            pottyEnabled: pottyReminderOn,
            dogName: dogName
        )
    }

    private func persistCounters() {
        UserDefaults.standard.set(treatCount, forKey: "poppypup.treats")
        UserDefaults.standard.set(clickCount, forKey: "poppypup.clicks")
    }

    private func maybeAskForRating(day: Int) {
        guard !isDemo else { return }
        guard day >= 3 else { return }
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1"
        let key = "poppypup.rated.\(version)"
        guard !UserDefaults.standard.bool(forKey: key) else { return }
        UserDefaults.standard.set(true, forKey: key)
        pendingRating = true
    }

    private func seedDemo(context: ModelContext) {
        let descriptor = FetchDescriptor<DogRecord>()
        let existing = (try? context.fetch(descriptor)) ?? []
        guard existing.isEmpty else { return }
        let dog = DogRecord(name: "Mochi", age: .puppy, size: .small, goals: [.potty, .sitStayCome, .tricks])
        context.insert(dog)
        let plan = plan(for: dog)
        for day in plan.days.prefix(4) {
            for lessonID in day.lessonIDs {
                context.insert(LessonCompletion(dogID: dog.id, lessonID: lessonID, dayIndex: day.day, completedAt: Date().addingTimeInterval(Double(-day.day) * 3600)))
            }
        }
        context.insert(PottyRecord(dogID: dog.id, kind: .pee, timestamp: Date().addingTimeInterval(-3600)))
        context.insert(PottyRecord(dogID: dog.id, kind: .poop, timestamp: Date().addingTimeInterval(-7200)))
        try? context.save()
    }
}

struct CelebrationState: Identifiable {
    var id = UUID()
    var dogName: String
    var lessonTitle: String
    var day: Int
}

enum AppearanceMode: String, CaseIterable, Identifiable {
    case system, light, dark
    var id: String { rawValue }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }

    static func stored() -> AppearanceMode {
        AppearanceMode(rawValue: UserDefaults.standard.string(forKey: "poppypup.appearance") ?? "system") ?? .system
    }

    func store() {
        UserDefaults.standard.set(rawValue, forKey: "poppypup.appearance")
    }
}
