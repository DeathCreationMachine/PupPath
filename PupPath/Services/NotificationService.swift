import Foundation
import UserNotifications

enum NotificationService {
    static let lessonID = "poppypup.lesson"
    static let pottyPrefix = "poppypup.potty."

    static func requestPermission() async -> Bool {
        do {
            return try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
        } catch {
            return false
        }
    }

    static func reschedule(
        lessonEnabled: Bool,
        lessonHour: Int,
        lessonMinute: Int,
        pottyEnabled: Bool,
        dogName: String
    ) {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [lessonID] + (0..<6).map { pottyPrefix + "\($0)" })

        if lessonEnabled {
            var comps = DateComponents()
            comps.hour = lessonHour
            comps.minute = lessonMinute
            let content = UNMutableNotificationContent()
            content.title = AppBrand.displayName
            content.body = String(format: String(localized: "notify.lesson"), dogName)
            content.sound = .default
            let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)
            center.add(UNNotificationRequest(identifier: lessonID, content: content, trigger: trigger))
        }

        if pottyEnabled {
            let hours = [8, 11, 14, 17, 20]
            for (index, hour) in hours.enumerated() {
                var comps = DateComponents()
                comps.hour = hour
                comps.minute = 0
                let content = UNMutableNotificationContent()
                content.title = AppBrand.displayName
                content.body = String(format: String(localized: "notify.potty"), dogName)
                content.sound = .default
                let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)
                center.add(UNNotificationRequest(identifier: pottyPrefix + "\(index)", content: content, trigger: trigger))
            }
        }
    }
}
