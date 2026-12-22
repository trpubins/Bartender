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

    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Cocktail.name, ascending: true)],
        animation: .default)
    private var cocktails: FetchedResults<Cocktail>

    var body: some View {
        List {
            ForEach(cocktails) { cocktail in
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
            .onDelete(perform: deleteCocktails)
        }
        .toolbar {
            #if os(iOS)
            EditButton()
            #endif

            Button(action: addCocktail) {
                Label("Add Cocktail", systemImage: "plus")
            }
        }
        .alert("Error", isPresented: $didFailWithError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(errorMessage)
        }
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
            offsets.map { cocktails[$0] }.forEach(viewContext.delete)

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
        ContentView().environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
    }
}
