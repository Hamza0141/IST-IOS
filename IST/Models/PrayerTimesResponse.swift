//
//  PrayerTimesResponse.swift
//  IST
//
//  Created by hamzamac on 4/21/26.
//

import Foundation

struct PrayerTimesResponse: Decodable {
    let code: Int
    let status: String
    let data: PrayerData
}

struct PrayerData: Decodable {
    let timings: PrayerTimings
    let date: PrayerDate
}

struct PrayerTimings: Decodable {
    let Fajr: String
    let Sunrise: String
    let Dhuhr: String
    let Asr: String
    let Sunset: String
    let Maghrib: String
    let Isha: String
    let Imsak: String?
    let Midnight: String?
    let Firstthird: String?
    let Lastthird: String?
}

struct PrayerDate: Decodable {
    let readable: String
    let hijri: HijriDate
}

struct HijriDate: Decodable {
    let date: String
    let month: HijriMonth
}

struct HijriMonth: Decodable {
    let en: String
}
