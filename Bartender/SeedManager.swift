//
//  SeedManager.swift
//  Bartender
//
//  Created by Tanner on 12/20/26.
//

import Foundation
import CoreData

struct SeedManager {
    static func seedCocktails(into context: NSManagedObjectContext) {
        guard shouldSeed(context) else { return }
        
        guard let path = Bundle.main.path(forResource: "cocktails", ofType: "json"),
              let data = try? Data(contentsOf: URL(fileURLWithPath: path)),
              let json = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]] else {
            print("Seed: could not load cocktails.json")
            return
        }
        
        for cocktailData in json {
            let cocktail = Cocktail(context: context)
            cocktail.name = cocktailData["name"] as? String ?? "Untitled"
            cocktail.spiritBase = cocktailData["spiritBase"] as? String
            cocktail.category = cocktailData["category"] as? String
            cocktail.glass = cocktailData["glass"] as? String
            cocktail.instructions = cocktailData["instructions"] as? String
            cocktail.ingredients = cocktailData["ingredients"] as? String
            cocktail.favorite = cocktailData["favorite"] as? Bool ?? false
            cocktail.createdAt = Date()
        }
        
        do {
            try context.save()
            print("Seed: saved \(json.count) cocktails")
        } catch {
            print("Seed: could not save - \(error.localizedDescription)")
        }
    }
    
    private static func shouldSeed(_ context: NSManagedObjectContext) -> Bool {
        let request: NSFetchRequest<Cocktail> = Cocktail.fetchRequest()
        let count = (try? context.fetch(request))?.count ?? 0
        return count == 0
    }
}
