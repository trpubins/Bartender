//
//  SeedManagerTests.swift
//  BartenderTests
//
//  Created by jarvis-boi on 12/22/26.
//

import XCTest
import CoreData
@testable import Bartender

final class SeedManagerTests: XCTestCase {
    
    var persistentContainer: NSPersistentContainer!
    var context: NSManagedObjectContext!
    
    override func setUp() {
        super.setUp()
        
        // Set up an in-memory Core Data stack for testing
        persistentContainer = NSPersistentContainer(name: "Bartender")
        let description = NSPersistentStoreDescription()
        description.type = NSInMemoryStoreType
        persistentContainer.persistentStoreDescriptions = [description]
        
        persistentContainer.loadPersistentStores { _, error in
            XCTAssertNil(error, "Failed to load persistent stores: \(error!)")
        }
        
        context = persistentContainer.viewContext
    }
    
    override func tearDown() {
        persistentContainer = nil
        context = nil
        super.tearDown()
    }
    
    func testSeedManagerShouldSeedWhenEmpty() {
        let shouldSeed = SeedManager.shouldSeed(context)
        XCTAssertTrue(shouldSeed, "Should seed when store is empty")
    }
    
    func testSeedManagerShouldNotSeedWhenDataExists() {
        // Add a test cocktail
        let cocktail = Cocktail(context: context)
        cocktail.name = "Test Cocktail"
        
        do {
            try context.save()
        } catch {
            XCTFail("Failed to save test cocktail: \(error)")
        }
        
        let shouldSeed = SeedManager.shouldSeed(context)
        XCTAssertFalse(shouldSeed, "Should not seed when data already exists")
    }
    
    func testSeedManagerCreatesCocktails() {
        // First seed
        SeedManager.seedCocktails(into: context)
        
        // Verify cocktails were created
        let request: NSFetchRequest<Cocktail> = Cocktail.fetchRequest()
        let count = (try? context.fetch(request))?.count ?? 0
        XCTAssertGreaterThan(count, 0, "Cocktails should be created after seeding")
    }
    
    func testSeedManagerDoesNotDuplicate() {
        // First seed
        SeedManager.seedCocktails(into: context)
        let count1 = (try? context.fetch(Cocktail.fetchRequest()))?.count ?? 0
        
        // Second seed - should not duplicate
        SeedManager.seedCocktails(into: context)
        let count2 = (try? context.fetch(Cocktail.fetchRequest()))?.count ?? 0
        
        XCTAssertEqual(count1, count2, "Seeding twice should not duplicate data")
    }
}
