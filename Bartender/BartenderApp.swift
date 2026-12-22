//
//  BartenderApp.swift
//  Bartender
//
//  Created by Tanner on 4/8/21.
//

import SwiftUI

@main
struct BartenderApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
                .preferredColorScheme(ThemeManager.applyTheme())
        }
    }
}
