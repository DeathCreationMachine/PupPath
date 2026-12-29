import Foundation

/// Single Swift source for the user-facing app name and store links.
/// Keep `project.yml` / Info.plist `CFBundleDisplayName` in sync when renaming.
enum AppBrand {
    /// Localized: "PoppyPup" in English, "بوبي بوب" in Arabic.
    static var displayName: String { String(localized: "app.name") }
    static let mascotName = "Poppy"
    static let supportEmail = "squidsaifsupport@gmail.com"
    static let copyright = "© SQUiDSAiF"
    static let privacyURL = URL(string: "https://deathcreationmachine.github.io/PupPath/privacy.html")!
    static let supportURL = URL(string: "https://deathcreationmachine.github.io/PupPath/support.html")!
    static let termsURL = URL(string: "https://deathcreationmachine.github.io/PupPath/terms.html")!
    static let eulaURL = URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!
    static let weeklyProductID = "com.khalidsaif.puppath.pro.weekly"
    static let yearlyProductID = "com.khalidsaif.puppath.pro.yearly"
    static let lifetimeProductID = "com.khalidsaif.puppath.pro.lifetime"
    static let entitlementID = "pro"
    static let freePlanDays = 3
}
