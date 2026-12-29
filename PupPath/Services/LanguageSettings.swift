import Foundation
import SwiftUI

enum AppLanguage: String, CaseIterable, Identifiable {
    case system
    case english
    case arabic

    var id: String { rawValue }

    var localeIdentifier: String? {
        switch self {
        case .system: return nil
        case .english: return "en"
        case .arabic: return "ar"
        }
    }
}

enum LanguageSettings {
    static let storageKey = "poppypup.language"

    static func apply(_ language: AppLanguage) {
        if let code = language.localeIdentifier {
            UserDefaults.standard.set([code], forKey: "AppleLanguages")
        } else {
            UserDefaults.standard.removeObject(forKey: "AppleLanguages")
        }
        UserDefaults.standard.set(language.rawValue, forKey: storageKey)
    }

    static func current() -> AppLanguage {
        let raw = UserDefaults.standard.string(forKey: storageKey) ?? AppLanguage.system.rawValue
        return AppLanguage(rawValue: raw) ?? .system
    }

    static func resolvedCode() -> String {
        if let code = current().localeIdentifier {
            return code
        }
        return Locale.current.language.languageCode?.identifier ?? "en"
    }

    static var isRTL: Bool {
        resolvedCode().hasPrefix("ar")
    }
}
