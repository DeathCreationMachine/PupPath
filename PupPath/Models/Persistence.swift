import Foundation
import SwiftData

@Model
final class DogRecord {
    var id: UUID
    var name: String
    var photoFilename: String?
    var ageRaw: String
    var sizeRaw: String
    var goalsCSV: String
    var createdAt: Date
    var planStart: Date
    var isActive: Bool

    init(
        id: UUID = UUID(),
        name: String,
        photoFilename: String? = nil,
        age: DogAge,
        size: DogSize,
        goals: [TrainingGoal],
        createdAt: Date = Date(),
        planStart: Date = Date(),
        isActive: Bool = true
    ) {
        self.id = id
        self.name = name
        self.photoFilename = photoFilename
        self.ageRaw = age.rawValue
        self.sizeRaw = size.rawValue
        self.goalsCSV = goals.map(\.rawValue).joined(separator: ",")
        self.createdAt = createdAt
        self.planStart = planStart
        self.isActive = isActive
    }

    var age: DogAge { DogAge(rawValue: ageRaw) ?? .puppy }
    var size: DogSize { DogSize(rawValue: sizeRaw) ?? .medium }
    var goals: [TrainingGoal] {
        goalsCSV.split(separator: ",").compactMap { TrainingGoal(rawValue: String($0)) }
    }
}

@Model
final class LessonCompletion {
    var dogID: UUID
    var lessonID: String
    var dayIndex: Int
    var completedAt: Date

    init(dogID: UUID, lessonID: String, dayIndex: Int, completedAt: Date = Date()) {
        self.dogID = dogID
        self.lessonID = lessonID
        self.dayIndex = dayIndex
        self.completedAt = completedAt
    }
}

@Model
final class PottyRecord {
    var id: UUID
    var dogID: UUID
    var kindRaw: String
    var timestamp: Date

    init(id: UUID = UUID(), dogID: UUID, kind: PottyKind, timestamp: Date = Date()) {
        self.id = id
        self.dogID = dogID
        self.kindRaw = kind.rawValue
        self.timestamp = timestamp
    }

    var kind: PottyKind { PottyKind(rawValue: kindRaw) ?? .pee }

    var entry: PottyEntry {
        PottyEntry(id: id, kind: kind, date: timestamp)
    }
}
