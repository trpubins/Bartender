//
//  DrinkHistoryManager.swift
//  Bartender
//
//  Created by jarvis-boi on 12/22/26.
//

import SwiftUI
import Foundation
import CoreData

struct DrinkHistoryManager {
    static func logDrink(_ cocktail: Cocktail, to context: NSManagedObjectContext) {
        let log = DrinkLog(context: context)
        log.cocktailName = cocktail.name
        log.timestamp = Date()
        log.cocktailId = cocktail.objectID.uriRepresentation().absoluteString
        
        do {
            try context.save()
        } catch {
            print("Could not log drink: \(error.localizedDescription)")
        }
    }
    
    static func getRecentDrinks(from context: NSManagedObjectContext) -> [DrinkLog] {
        let request: NSFetchRequest<DrinkLog> = DrinkLog.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \DrinkLog.timestamp, ascending: false)]
        request.fetchLimit = 50
        
        do {
            return try context.fetch(request)
        } catch {
            print("Could not fetch drinks: \(error.localizedDescription)")
            return []
        }
    }
}

struct DrinkHistoryView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.presentationMode) private var presentationMode
    
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \DrinkLog.timestamp, ascending: false)],
        animation: .default)
    private var drinkLogs: FetchedResults<DrinkLog>
    
    var body: some View {
        NavigationView {
            List {
                if drinkLogs.isEmpty {
                    VStack(spacing: 20) {
                        Image(systemName: "chart.bar.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)
                        Text("No drink history yet")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        Text("Your recently viewed cocktails will appear here")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                    .padding()
                } else {
                    ForEach(drinkLogs) { log in
                        HStack {
                            Image(systemName: "wineglass.fill")
                                .foregroundColor(.blue)
                            VStack(alignment: .leading) {
                                Text(log.cocktailName ?? "Unknown Cocktail")
                                    .font(.headline)
                                Text(log.timestamp?.formatted(date: .abbreviated, time: .shortened) ?? "")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            Button("View") {
                                // In a real app, this would navigate back to the cocktail
                                presentationMode.wrappedValue.dismiss()
                            }
                        }
                    }
                    .onDelete(perform: deleteLogs)
                }
            }
            .navigationTitle("Drink History")
            .toolbar {
                Button(action: clearHistory) {
                    Image(systemName: "trash")
                }
            }
        }
    }
    
    private func deleteLogs(offsets: IndexSet) {
        withAnimation {
            offsets.map { drinkLogs[$0] }.forEach(viewContext.delete)
            
            do {
                try viewContext.save()
            } catch {
                print("Could not delete logs: \(error.localizedDescription)")
            }
        }
    }
    
    private func clearHistory() {
        withAnimation {
            drinkLogs.forEach(viewContext.delete)
            
            do {
                try viewContext.save()
            } catch {
                print("Could not clear history: \(error.localizedDescription)")
            }
        }
    }
}
