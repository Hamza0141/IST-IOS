//
//  ThemeViewModel.swift
//  IST
//
//  Created by hamzamac on 4/21/26.
//

import Foundation
import SwiftUI
import Combine

@MainActor
final class ThemeViewModel: ObservableObject {
    @Published var isNightMode: Bool = false
}
