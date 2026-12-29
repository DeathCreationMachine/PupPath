import Foundation

enum DogAge: String, Codable, CaseIterable, Identifiable {
    case puppy, adult, senior
    var id: String { rawValue }
}

enum DogSize: String, Codable, CaseIterable, Identifiable {
    case small, medium, large
    var id: String { rawValue }
}

enum TrainingGoal: String, Codable, CaseIterable, Identifiable {
    case potty
    case sitStayCome
    case leash
    case biting
    case crate
    case barking
    case tricks

    var id: String { rawValue }
}

struct LocalizedText: Codable, Hashable {
    var en: String
    var ar: String

    func resolved(languageCode: String) -> String {
        languageCode.hasPrefix("ar") ? ar : en
    }
}

struct LocalizedList: Codable, Hashable {
    var en: [String]
    var ar: [String]

    func resolved(languageCode: String) -> [String] {
        languageCode.hasPrefix("ar") ? ar : en
    }
}

struct Lesson: Codable, Identifiable, Hashable {
    var id: String
    var category: String
    var goals: [String]
    var ages: [String]
    var minutes: Int
    var advanced: Bool
    var trick: Bool
    var title: LocalizedText
    var summary: LocalizedText
    var steps: LocalizedList
    var tips: LocalizedList
    var mistakes: LocalizedList
}

struct LessonCatalogFile: Codable {
    var version: Int
    var lessons: [Lesson]
}

struct PlanDay: Codable, Hashable, Identifiable {
    var day: Int
    var lessonIDs: [String]
    var id: Int { day }
}

struct TrainingPlan: Codable, Hashable {
    var days: [PlanDay]
}

enum PottyKind: String, Codable, CaseIterable, Identifiable {
    case pee
    case poop
    case accident
    var id: String { rawValue }

    var isSuccess: Bool { self != .accident }
}

struct PottyEntry: Codable, Hashable, Identifiable {
    var id: UUID
    var kind: PottyKind
    var date: Date
}

struct PottyInsight: Equatable {
    var successCount: Int
    var accidentCount: Int
    var busiestHour: Int?
    var typicalGapMinutes: Int?
    var successRate: Double
}
