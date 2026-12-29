import Foundation

enum AccessControl {
    static func isPlanDayLocked(day: Int, isPro: Bool) -> Bool {
        if isPro { return false }
        return day > AppBrand.freePlanDays
    }

    static func isTrickLocked(isPro: Bool) -> Bool {
        !isPro
    }

    static func canAddDog(currentCount: Int, isPro: Bool) -> Bool {
        if isPro { return currentCount < 8 }
        return currentCount < 1
    }

    static func isAdvancedLocked(isPro: Bool) -> Bool {
        !isPro
    }
}
