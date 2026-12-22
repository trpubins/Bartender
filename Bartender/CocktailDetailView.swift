//
//  CocktailDetailView.swift
//  Bartender
//
//  Created by jarvis-boi on 12/21/26.
//

import SwiftUI
import AudioToolbox

struct CocktailDetailView: View {
    let cocktail: Cocktail
    @Environment(\.managedObjectContext) private var viewContext
    
    @State private var showShareSheet = false
    @State private var isFavorite = false
    
    var body: some View {
        let ingredientsDict = parseIngredients(cocktail.ingredients ?? "")
        
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header with name and favorite toggle
                HStack {
                    Text(cocktail.name ?? "Untitled")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Spacer()
                    
                    Button(action: toggleFavorite) {
                        Image(systemName: isFavorite ? "star.fill" : "star")
                            .foregroundColor(isFavorite ? .yellow : .gray)
                            .font(.title2)
                    }
                }
                
                // Info row: category, spirit base, glass
                HStack {
                    if let category = cocktail.category {
                        Label(category, systemImage: "wineglass")
                            .font(.subheadline)
                            .padding(8)
                            .background(Color.blue.opacity(0.1))
                            .cornerRadius(8)
                    }
                    
                    if let spiritBase = cocktail.spiritBase {
                        Label(spiritBase, systemImage: "drop")
                            .font(.subheadline)
                            .padding(8)
                            .background(Color.green.opacity(0.1))
                            .cornerRadius(8)
                    }
                    
                    if let glass = cocktail.glass {
                        Label(glass, systemImage: "mug")
                            .font(.subheadline)
                            .padding(8)
                            .background(Color.orange.opacity(0.1))
                            .cornerRadius(8)
                    }
                }
                
                // Ingredients section
                Section(header: Text("Ingredients").font(.headline)) {
                    if ingredientsDict.isEmpty {
                        Text("No ingredients available")
                            .foregroundColor(.secondary)
                    } else {
                        VStack(alignment: .leading, spacing: 8) {
                            ForEach(ingredientsDict.keys.sorted(), id: \.self) { ingredient in
                                HStack {
                                    Text(ingredient.capitalized)
                                        .font(.subheadline)
                                    Spacer()
                                    Text(ingredientsDict[ingredient] ?? "")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                    }
                }
                
                // Instructions section
                Section(header: Text("Instructions").font(.headline)) {
                    Text(cocktail.instructions ?? "No instructions available")
                        .font(.body)
                        .lineSpacing(4)
                }
                
                // Share button
                Button(action: { showShareSheet = true }) {
                    Label("Share Recipe", systemImage: "square.and.arrow.up")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
            }
            .padding()
        }
        .navigationTitle(cocktail.name ?? "Cocktail")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            Button(action: { showShareSheet = true }) {
                Image(systemName: "square.and.arrow.up")
            }
        }
        .sheet(isPresented: $showShareSheet) {
            ShareSheet(items: [cocktail.shareText()])
        }
        .onAppear {
            // Log drink when view appears
            DrinkHistoryManager.logDrink(cocktail, to: viewContext)
        }
    }
    
    private func triggerHaptic() {
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
    }
    
    private func parseIngredients(_ jsonStr: String) -> [String: String] {
        guard let data = jsonStr.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: String] else {
            return [:]
        }
        return json
    }
    
    private func toggleFavorite() {
        triggerHaptic()
        isFavorite.toggle()
        cocktail.favorite = isFavorite
        
        do {
            try viewContext.save()
        } catch {
            print("Could not save favorite state: \(error.localizedDescription)")
        }
    }
}

extension Cocktail {
    func shareText() -> String {
        var text = " Cocktail: \(name ?? "Untitled")\n\n"
        
        if let category = category { text += "Category: \(category)\n" }
        if let spiritBase = spiritBase { text += "Spirit: \(spiritBase)\n" }
        if let glass = glass { text += "Glass: \(glass)\n" }
        
        if let ingredients = ingredients, !ingredients.isEmpty {
            text += "\nIngredients:\n"
            if let data = ingredients.data(using: .utf8),
               let json = try? JSONSerialization.jsonObject(with: data) as? [String: String] {
                for (ingredient, amount) in json {
                    text += "  - \(ingredient): \(amount)\n"
                }
            }
        }
        
        if let instructions = instructions { text += "\nInstructions:\n\(instructions)" }
        
        return text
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

struct CocktailDetailView_Previews: PreviewProvider {
    static var previews: some View {
        let context = PersistenceController.preview.container.viewContext
        let cocktail = Cocktail(context: context)
        cocktail.name = "Test Cocktail"
        cocktail.category = "Shaken"
        cocktail.spiritBase = "Gin"
        cocktail.glass = "Cocktail glass"
        cocktail.ingredients = "{\"gin\": \"2 oz\", \"vermouth\": \"0.5 oz\"}"
        cocktail.instructions = "Stir with ice and serve."
        
        return NavigationView {
            CocktailDetailView(cocktail: cocktail)
        }
    }
}
