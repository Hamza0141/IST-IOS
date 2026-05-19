//
//  AdhanSettings.swift
//  IST
//
//  Created by hamzamac on 4/28/26.
//

import Foundation
import Combine

@MainActor
final class AdhanSettings: ObservableObject {
    static let shared = AdhanSettings()

    @Published var fajrEnabled: Bool {
        didSet { UserDefaults.standard.set(fajrEnabled, forKey: Keys.fajr) }
    }

    @Published var dhuhrEnabled: Bool {
        didSet { UserDefaults.standard.set(dhuhrEnabled, forKey: Keys.dhuhr) }
    }

    @Published var asrEnabled: Bool {
        didSet { UserDefaults.standard.set(asrEnabled, forKey: Keys.asr) }
    }

    @Published var maghribEnabled: Bool {
        didSet { UserDefaults.standard.set(maghribEnabled, forKey: Keys.maghrib) }
    }

    @Published var ishaEnabled: Bool {
        didSet { UserDefaults.standard.set(ishaEnabled, forKey: Keys.isha) }
    }

    private init() {
        self.fajrEnabled = UserDefaults.standard.object(forKey: Keys.fajr) as? Bool ?? true
        self.dhuhrEnabled = UserDefaults.standard.object(forKey: Keys.dhuhr) as? Bool ?? true
        self.asrEnabled = UserDefaults.standard.object(forKey: Keys.asr) as? Bool ?? true
        self.maghribEnabled = UserDefaults.standard.object(forKey: Keys.maghrib) as? Bool ?? true
        self.ishaEnabled = UserDefaults.standard.object(forKey: Keys.isha) as? Bool ?? true
    }

    func isEnabled(for prayer: PrayerName) -> Bool {
        switch prayer {
        case .fajr:
            return fajrEnabled
        case .dhuhr:
            return dhuhrEnabled
        case .asr:
            return asrEnabled
        case .maghrib:
            return maghribEnabled
        case .isha:
            return ishaEnabled
        }
    }

    private enum Keys {
        static let fajr = "adhan_fajr_enabled"
        static let dhuhr = "adhan_dhuhr_enabled"
        static let asr = "adhan_asr_enabled"
        static let maghrib = "adhan_maghrib_enabled"
        static let isha = "adhan_isha_enabled"
    }
}
