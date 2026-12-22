//
//  ExportManager.swift
//  Bartender
//
//  Created by jarvis-boi on 12/21/26.
//  Updated by jarvis-boi on 12/22/26.

import Foundation
import CoreData

struct ExportManager {
    struct ExportCocktail: Codable {
        let name: String
        let spiritBase: String?
        let category: String?
        let glass: String?
        let instructions: String?
        let ingredients: String?
        let favorite: Bool
        let createdAt: String?
    }
    
    static func exportCocktails(to context: NSManagedObjectContext) -> String? {
        let request: NSFetchRequest<Cocktail> = Cocktail.fetchRequest()
        
        do {
            let cocktails = try context.fetch(request)
            var exportData: [ExportCocktail] = []
            
            for cocktail in cocktails {
                let entry = ExportCocktail(
                    name: cocktail.name ?? "",
                    spiritBase: cocktail.spiritBase,
                    category: cocktail.category,
                    glass: cocktail.glass,
                    instructions: cocktail.instructions,
                    ingredients: cocktail.ingredients,
                    favorite: cocktail.favorite,
                    createdAt: cocktail.createdAt?.description
                )
                exportData.append(entry)
            }
            
            let jsonEncoder = JSONEncoder()
            jsonEncoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            
            guard let jsonData = try? jsonEncoder.encode(exportData),
                  let jsonStr = String(data: jsonData, encoding: .utf8) else {
                return nil
            }
            
            return jsonStr
        } catch {
            print("Export error: \(error)")
            return nil
        }
    }
    
    static func importCocktails(from jsonStr: String, into context: NSManagedObjectContext) -> Bool {
        guard let data = jsonStr.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]] else {
            return false
        }
        
        for cocktailData in json {
            let cocktail = Cocktail(context: context)
            cocktail.name = cocktailData["name"] as? String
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
            return true
        } catch {
            print("Import error: \(error)")
            return false
        }
    }
}
