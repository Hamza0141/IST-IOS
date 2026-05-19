//
//  ISTApp.swift
//  IST
//
//  Created by hamzamac on 4/21/26.
//

import SwiftUI

@main
struct ISTApp: App {
    @StateObject private var themeVM = ThemeViewModel()

    init() {
        AdhanNotificationManager.shared.configure()
        AdhanNotificationManager.shared.requestPermission()
    }

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(themeVM)
        }
    }
}
