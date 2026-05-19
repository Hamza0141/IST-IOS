//
//  AdhanTriggerManager.swift
//  IST
//

import Foundation
import Combine

struct ScheduledAdhan {
    let prayer: PrayerName
    let time: Date
}

@MainActor
final class AdhanTriggerManager: ObservableObject {
    static let shared = AdhanTriggerManager()

    private var schedule: [ScheduledAdhan] = []
    private var triggeredIDs = Set<String>()
    private var timer: Timer?

    private let settings = AdhanSettings.shared
    private let audioManager = AdhanAudioManager.shared
    private let notificationManager = AdhanNotificationManager.shared
    private let bleManager = MosqueBLEManager.shared

    private init() {}

    func updateSchedule(_ newSchedule: [ScheduledAdhan]) {
        schedule = newSchedule.sorted { $0.time < $1.time }
        removeOldTriggeredIDs()
        startTimerIfNeeded()

       

        for item in schedule {
            
        }
    }

    func resetTodayAdhanTriggers() {
        triggeredIDs.removeAll()
       
    }

    private func startTimerIfNeeded() {
        guard timer == nil else { return }

        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            Task { @MainActor in
                self.tick()
            }
        }

        if let timer {
            RunLoop.main.add(timer, forMode: .common)
        }

       
    }

    private func tick() {
        let now = Date()

        checkSchedule(
            currentDate: now,
            isInsideMosque: bleManager.isInsideMosque
        )

        bleManager.updateScanningWindow(
            schedule: schedule,
            currentDate: now
        )
    }

    private func checkSchedule(currentDate: Date, isInsideMosque: Bool) {
        guard !schedule.isEmpty else { return }

        for item in schedule {
            let id = triggerID(for: item)

            guard !triggeredIDs.contains(id) else { continue }

            let secondsUntilPrayer = item.time.timeIntervalSince(currentDate)

            if secondsUntilPrayer <= 0 && secondsUntilPrayer >= -90 {
                triggeredIDs.insert(id)

               

                let shouldPlayAudio = settings.isEnabled(for: item.prayer)
               

                if shouldPlayAudio {
                    audioManager.playAdhan(for: item.prayer)
                    
                } else {
                    
                }

                notificationManager.showPrayerNotificationNow(for: item.prayer)
            }
        }
    }

    private func removeOldTriggeredIDs() {
        let todayPrefix = todayString()

        triggeredIDs = triggeredIDs.filter { id in
            id.contains(todayPrefix)
        }
    }

    private func todayString() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: Date())
    }

    private func triggerID(for item: ScheduledAdhan) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd-HH-mm"

        return "\(item.prayer.rawValue)_\(formatter.string(from: item.time))"
    }
}
