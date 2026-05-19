//
//  PrayerName.swift
//  IST
//
//  Created by hamzamac on 4/28/26.
//

import Foundation

enum PrayerName: String, CaseIterable, Identifiable {
    case fajr = "Fajr"
    case dhuhr = "Dhuhr"
    case asr = "Asr"
    case maghrib = "Maghrib"
    case isha = "Isha"

    var id: String { rawValue }
}
