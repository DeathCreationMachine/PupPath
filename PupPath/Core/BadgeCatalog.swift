import Foundation

struct Badge: Identifiable, Hashable {
    var id: String
    var titleKey: String
    var symbol: String
}

enum BadgeCatalog {
    static let all: [Badge] = [
        Badge(id: "first-paw", titleKey: "badge.first", symbol: "pawprint.fill"),
        Badge(id: "day-three", titleKey: "badge.day3", symbol: "star.fill"),
        Badge(id: "week-one", titleKey: "badge.week", symbol: "flame.fill"),
        Badge(id: "halfway", titleKey: "badge.halfway", symbol: "map.fill"),
        Badge(id: "graduate", titleKey: "badge.graduate", symbol: "rosette"),
        Badge(id: "potty-pro", titleKey: "badge.potty", symbol: "drop.fill"),
        Badge(id: "click-happy", titleKey: "badge.clicker", symbol: "hand.tap.fill"),
        Badge(id: "trickster", titleKey: "badge.tricks", symbol: "sparkles")
    ]

    static func earned(
        completedDays: Int,
        streak: Int,
        pottySuccesses: Int,
        clickCount: Int,
        tricksCompleted: Int
    ) -> Set<String> {
        var ids: Set<String> = []
        if completedDays >= 1 { ids.insert("first-paw") }
        if completedDays >= 3 { ids.insert("day-three") }
        if streak >= 7 { ids.insert("week-one") }
        if completedDays >= 15 { ids.insert("halfway") }
        if completedDays >= 30 { ids.insert("graduate") }
        if pottySuccesses >= 10 { ids.insert("potty-pro") }
        if clickCount >= 20 { ids.insert("click-happy") }
        if tricksCompleted >= 5 { ids.insert("trickster") }
        return ids
    }
}
