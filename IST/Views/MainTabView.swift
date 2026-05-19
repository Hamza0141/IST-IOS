//
//  MainTabView.swift
//  IST
//
//  Created by hamzamac on 4/21/26.
//

import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var themeVM: ThemeViewModel
    @State private var selectedTab: AppTab = .home
    @State private var showMenu = false

    var body: some View {
        ZStack(alignment: .bottom) {
            currentPage
                .preferredColorScheme(themeVM.isNightMode ? .dark : .light)

            VStack {
                HStack {
                    Spacer()

                    AppBurgerButton(showMenu: $showMenu)
                        .padding(.trailing, 16)
                        .padding(.top, 10)
                }

                Spacer()
            }

            CustomBottomBar(
                selectedTab: $selectedTab,
                isNightMode: themeVM.isNightMode,
                onToggleTheme: {
                    themeVM.isNightMode.toggle()
                }
            )

            if showMenu {
                AppBurgerMenuOverlay(
                    showMenu: $showMenu,
                    selectedTab: $selectedTab
                )
                .environmentObject(themeVM)
            }
        }
    }

    @ViewBuilder
    private var currentPage: some View {
        switch selectedTab {
        case .home:
            NavigationStack { HomeView() }
        case .qibla:
            NavigationStack { QiblaView() }
        case .quran:
            NavigationStack { QuranHomeView() }
        }
    }
}

enum AppTab {
    case home
    case qibla
    case quran
}
