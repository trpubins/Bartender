//
//  ThemeManager.swift
//  Bartender
//
//  Created by jarvis-boi on 12/22/26.
//

import SwiftUI
import Foundation

enum Theme: String, CaseIterable {
    case light = "Light"
    case dark = "Dark"
    case system = "System"
}

struct ThemeManager {
    static var current: Theme = .system
    
    static func applyTheme() -> ColorScheme? {
        switch current {
        case .light:
            return .light
        case .dark:
            return .dark
        case .system:
            return nil
        }
    }
    
    static func toggleTheme() {
        let themes = Theme.allCases
        let currentIndex = themes.firstIndex(of: current) ?? 0
        let nextIndex = (currentIndex + 1) % themes.count
        current = themes[nextIndex]
    }
}
