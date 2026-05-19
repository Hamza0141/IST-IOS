//
//  Color+Theme.swift
//  IST
//
//  Created by hamzamac on 4/21/26.
//

import SwiftUI

extension Color {
    static func cardBackground(_ isNightMode: Bool) -> Color {
        isNightMode ? Color(red: 0.10, green: 0.10, blue: 0.11) : .white
    }

    static func borderColor(_ isNightMode: Bool) -> Color {
        isNightMode ? Color.white.opacity(0.08) : Color.black.opacity(0.06)
    }

    static func primaryText(_ isNightMode: Bool) -> Color {
        isNightMode ? .white : Color(red: 0.08, green: 0.11, blue: 0.19)
    }

    static func secondaryText(_ isNightMode: Bool) -> Color {
        isNightMode ? Color.white.opacity(0.65) : Color(red: 0.44, green: 0.47, blue: 0.55)
    }
}
