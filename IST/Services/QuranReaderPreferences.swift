//
//  QuranReaderPreferences.swift
//  IST
//
//  Created by hamzamac on 4/28/26.
//

import Foundation
import CoreGraphics

final class QuranReaderPreferences {
    static let shared = QuranReaderPreferences()

    private let arabicFontSizeKey = "quran_arabic_font_size"
    private let defaultArabicFontSize: CGFloat = 24

    private init() {}

    func getArabicFontSize() -> CGFloat {
        let saved = UserDefaults.standard.double(forKey: arabicFontSizeKey)

        if saved > 0 {
            return CGFloat(saved)
        }

        return defaultArabicFontSize
    }

    func saveArabicFontSize(_ size: CGFloat) {
        UserDefaults.standard.set(Double(size), forKey: arabicFontSizeKey)
    }
}
