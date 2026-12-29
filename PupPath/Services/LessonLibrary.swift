import Foundation

enum LessonLibrary {
    static func load() -> [Lesson] {
        guard let url = Bundle.main.url(forResource: "lessons", withExtension: "json") else {
            return []
        }
        do {
            let data = try Data(contentsOf: url)
            let file = try JSONDecoder().decode(LessonCatalogFile.self, from: data)
            return file.lessons
        } catch {
            return []
        }
    }

    static func lesson(id: String, in lessons: [Lesson]) -> Lesson? {
        lessons.first { $0.id == id }
    }
}
