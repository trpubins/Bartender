//
//  ContentView.swift
//  Bartender
//
//  Created by Tanner on 4/8/21.
//

import SwiftUI
import CoreData

struct ContentView: View {
    @Environment(\.managedObjectContext) private var viewContext

    @State private var didFailWithError = false
    @State private var errorMessage = ""
    
    @State private var searchTerm = ""
    @State private var selectedCategoryFilter = "All"
    @State private var selectedSpiritFilter = "All"
    @State private var showFavoritesOnly = false
    
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Cocktail.name, ascending: true)],
        animation: .default)
    private var allCocktails: FetchedResults<Cocktail>
    
    private var filteredCocktails: [Cocktail] {
        let cocktails = allCocktails
        
        return cocktails.filter { cocktail in
            // Favorite filter
            if showFavoritesOnly && !cocktail.favorite {
                return false
            }
            
            // Spirit base filter
            if selectedSpiritFilter != "All" {
                if cocktail.spiritBase != selectedSpiritFilter {
                    return false
                }
            }
            
            // Category filter
            if selectedCategoryFilter != "All" {
                if cocktail.category != selectedCategoryFilter {
                    return false
                }
            }
            
            // Search filter
            if !searchTerm.isEmpty {
                let nameMatches = cocktail.name?.lowercased().contains(searchTerm.lowercased()) ?? false
                let spiritMatches = cocktail.spiritBase?.lowercased().contains(searchTerm.lowercased()) ?? false
                
                let ingredientMatches = cocktail.ingredients?.lowercased().contains(searchTerm.lowercased()) ?? false
                
                if !nameMatches && !spiritMatches && !ingredientMatches {
                    return false
                }
            }
            
            return true
        }
    }

    var body: some View {
        NavigationView {
            List {
                ForEach(filteredCocktails) { cocktail in
                    NavigationLink(destination: CocktailDetailView(cocktail: cocktail)) {
                        VStack(alignment: .leading) {
                            Text(cocktail.name ?? "Untitled")
                                .font(.headline)
                            if let category = cocktail.category {
                                Text(category)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                }
                .onDelete(perform: deleteCocktails)
            }
            .navigationTitle("Bartender")
            .toolbar {
                #if os(iOS)
                EditButton()
                #endif

                Button(action: addCocktail) {
                    Label("Add Cocktail", systemImage: "plus")
                }
                
                // Theme toggle button
                Button(action: { ThemeManager.toggleTheme() }) {
                    Image(systemName: ThemeManager.current == .dark ? "moon.fill" : "sun.max.fill")
                }
            }
            .alert("Error", isPresented: $didFailWithError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(errorMessage)
            }
            .overlay {
                if filteredCocktails.isEmpty {
                    VStack(spacing: 20) {
                        Image(systemName: "martini")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)
                        Text("No cocktails found")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        if !searchTerm.isEmpty {
                            Text("Try adjusting your search or filters")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
        }
        .onAppear(perform: loadData)
    }
    
    private func loadData() {
        // Pre-populate filter options
        let spirits = Set(allCocktails.compactMap { $0.spiritBase }).sorted()
        let categories = Set(allCocktails.compactMap { $0.category }).sorted()
        
        // Store for future use if needed
        let _ = spirits
        let _ = categories
    }

    private func addCocktail() {
        withAnimation {
            let newCocktail = Cocktail(context: viewContext)
            newCocktail.name = "New Cocktail"
            newCocktail.createdAt = Date()

            do {
                try viewContext.save()
            } catch {
                errorMessage = "Could not add a new cocktail: \(error.localizedDescription)"
                didFailWithError = true
            }
        }
    }

    private func deleteCocktails(offsets: IndexSet) {
        withAnimation {
            offsets.map { filteredCocktails[$0] }.forEach(viewContext.delete)

            do {
                try viewContext.save()
            } catch {
                errorMessage = "Could not delete cocktails: \(error.localizedDescription)"
                didFailWithError = true
            }
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        let context = PersistenceController.preview.container.viewContext
        return ContentView().environment(\.managedObjectContext, context)
    }
}
