//
//  ExportManager.swift
//  Bartender
//
//  Created by jarvis-boi on 12/21/26.
//

import Foundation
import SwiftUI
import CoreData

struct ExportManager {
    static func exportCocktails(to context: NSManagedObjectContext) -> String? {
        let request: NSFetchRequest<Cocktail> = Cocktail.fetchRequest()
        
        do {
            let cocktails = try context.fetch(request)
            var exportData: [[String: Any]] = []
            
            for cocktail in cocktails {
                let entry: [String: Any] = [
                    "name": cocktail.name ?? "",
                    "spiritBase": cocktail.spiritBase ?? "",
                    "category": cocktail.category ?? "",
                    "glass": cocktail.glass ?? "",
                    "instructions": cocktail.instructions ?? "",
                    "ingredients": cocktail.ingredients ?? "",
                    "favorite": cocktail.favorite,
                    "createdAt": cocktail.createdAt?.description ?? ""
                ]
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
}

struct ExportButton: View {
    let context: NSManagedObjectContext
    @State private var showShareSheet = false
    @State private var exportText = ""
    
    var body: some View {
        Button(action: exportAndShare) {
            Label("Export Cocktails", systemImage: "square.and.arrow.up")
        }
        .sheet(isPresented: $showShareSheet) {
            ShareSheet(items: [exportText])
        }
    }
    
    private func exportAndShare() {
        if let jsonStr = ExportManager.exportCocktails(to: context) {
            exportText = jsonStr
            showShareSheet = true
        }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: items, applicationActivities: nil)
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
