//
//  AppHeader.swift
//  IST
//
//  Created by hamzamac on 4/21/26.
//

import SwiftUI

struct AppHeader: View {
    let title: String
    let subtitle: String

    var body: some View {
        HStack(spacing: 10) {
            Image("app_logo")
                .resizable()
                .scaledToFit()
                .frame(width: 34, height: 34)
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headline)

                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()
        }
    }
}
