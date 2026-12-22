//
//  Persistence.swift
//  Bartender
//
//  Created by Tanner on 4/8/21.
//

import CoreData

struct PersistenceController {
    static let shared = PersistenceController()

    static var preview: PersistenceController = {
        let result = PersistenceController(inMemory: true)
        let viewContext = result.container.viewContext
        for _ in 0..<10 {
            let newCocktail = Cocktail(context: viewContext)
            newCocktail.name = "Preview Cocktail"
            newCocktail.createdAt = Date()
        }
        do {
            try viewContext.save()
        } catch {
            print("Preview: could not seed Core Data: \(error.localizedDescription)")
        }
        return result
    }()

    let container: NSPersistentContainer

    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "Bartender")
        if inMemory {
            container.persistentStoreDescriptions.first!.url = URL(fileURLWithPath: "/dev/null")
        }
        // Capture the view context to avoid closure capture issues
        let context = container.viewContext
        container.loadPersistentStores(completionHandler: { (storeDescription, error) in
            if let error = error as NSError? {
                /*
                Typical reasons for an error here include:
                * The parent directory does not exist, cannot be created, or disallows writing.
                * The persistent store is not accessible, due to permissions or data protection when the device is locked.
                * The device is out of space.
                * The store could not be migrated to the current model version.
                Check the error message to determine what the actual problem was.
                */
                print("Bartender: failed to load Core Data store: \(error), \(error.userInfo)")
            } else {
                // Seed default data on first launch
                SeedManager.seedCocktails(into: context)
            }
        })
    }
}
