//
//  MosquePresenceNotificationManager.swift
//  IST
//
//  Created by hamzamac on 5/4/26.
//

import Foundation
import UserNotifications

@MainActor
final class MosquePresenceNotificationManager {
    static let shared = MosquePresenceNotificationManager()

    private var lastReminderDate: Date?

    private init() {}

    func showEnteredMosqueNotification() {
        // Prevent notification spam if beacon is repeatedly detected
        if let lastReminderDate,
           Date().timeIntervalSince(lastReminderDate) < 300 {
            print("🔕 Mosque reminder skipped: recently shown")
            return
        }

        lastReminderDate = Date()

        let content = UNMutableNotificationContent()
        content.title = "Mosque Silent Reminder"
        content.body = "You are inside the mosque. Please silence your phone."
        content.sound = .default

        let request = UNNotificationRequest(
            identifier: "mosque_silent_reminder_\(UUID().uuidString)",
            content: content,
            trigger: UNTimeIntervalNotificationTrigger(
                timeInterval: 1,
                repeats: false
            )
        )

        UNUserNotificationCenter.current().add(request) { error in
            if let error {
                print("❌ Mosque reminder notification failed:", error.localizedDescription)
            } else {
                print("✅ Mosque silent reminder notification requested")
            }
        }
    }
}
