//
//  SilentModeBanner.swift
//  IST
//
//  Created by hamzamac on 4/21/26.
//

import SwiftUI

struct SilentModeBanner: View {
    let text: String
    @EnvironmentObject var themeVM: ThemeViewModel

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "bell")
                .font(.system(size: 22))

            Text(text)
                .font(.system(size: 22, weight: .medium))
        }
        .foregroundColor(Color.primaryText(themeVM.isNightMode))
        .frame(maxWidth: .infinity)
        .padding(.vertical, 22)
        .background(themeVM.isNightMode ? Color.red.opacity(0.18) : Color(red: 0.96, green: 0.89, blue: 0.89))
        .clipShape(RoundedRectangle(cornerRadius: 22))
    }
}
