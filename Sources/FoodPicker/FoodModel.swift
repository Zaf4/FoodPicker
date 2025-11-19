import Foundation
import SwiftUI

struct FoodItem: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let category: String
}

class FoodModel: ObservableObject {
    @Published var categories: [String] = []
    @Published var foodItems: [String: [String]] = [:] // Category -> [Food Names]
    @Published var selectedResult: [String: String] = [:] // Category -> Selected Food Name
    @Published var lastSelection: [String: String] = [:] // Category -> Last Selected Food Name
    @Published var errorMessage: String?
    
    private let historyKey = "FoodPickerLastSelection"
    private let bookmarkKey = "FoodPickerLastFileBookmark"
    
    init() {
        loadHistory()
        loadLastFile()
    }
    
    func loadFile(at url: URL) {
        do {
            // Save bookmark
            let bookmarkData = try url.bookmarkData(options: .securityScopeAllowOnlyReadAccess, includingResourceValuesForKeys: nil, relativeTo: nil)
            UserDefaults.standard.set(bookmarkData, forKey: bookmarkKey)
            
            let content = try String(contentsOf: url, encoding: .utf8)
            parseContent(content)
            errorMessage = nil
        } catch {
            errorMessage = "Failed to load file: \(error.localizedDescription)"
        }
    }
    
    private func loadLastFile() {
        guard let bookmarkData = UserDefaults.standard.data(forKey: bookmarkKey) else { return }
        
        var isStale = false
        do {
            let url = try URL(resolvingBookmarkData: bookmarkData, options: .withSecurityScope, relativeTo: nil, bookmarkDataIsStale: &isStale)
            
            if isStale {
                // Bookmark is stale, try to recreate it
                let newBookmarkData = try url.bookmarkData(options: .securityScopeAllowOnlyReadAccess, includingResourceValuesForKeys: nil, relativeTo: nil)
                UserDefaults.standard.set(newBookmarkData, forKey: bookmarkKey)
            }
            
            if url.startAccessingSecurityScopedResource() {
                defer { url.stopAccessingSecurityScopedResource() }
                let content = try String(contentsOf: url, encoding: .utf8)
                parseContent(content)
            }
        } catch {
            print("Failed to load last file: \(error.localizedDescription)")
            // Clear invalid bookmark
            UserDefaults.standard.removeObject(forKey: bookmarkKey)
        }
    }
    
    private func parseContent(_ content: String) {
        let lines = content.components(separatedBy: .newlines).filter { !$0.isEmpty }
        guard !lines.isEmpty else { return }
        
        // Detect delimiter (comma or tab)
        let firstLine = lines[0]
        let separator: Character = firstLine.contains("\t") ? "\t" : ","
        
        let headers = firstLine.split(separator: separator).map { String($0).trimmingCharacters(in: .whitespacesAndNewlines) }
        
        var newFoodItems: [String: [String]] = [:]
        for header in headers {
            newFoodItems[header] = []
        }
        
        // Parse rows
        for i in 1..<lines.count {
            let line = lines[i]
            let values = line.split(separator: separator, omittingEmptySubsequences: false).map { String($0).trimmingCharacters(in: .whitespacesAndNewlines) }
            
            for (index, value) in values.enumerated() {
                if index < headers.count && !value.isEmpty {
                    let category = headers[index]
                    newFoodItems[category]?.append(value)
                }
            }
        }
        
        DispatchQueue.main.async {
            self.categories = headers
            self.foodItems = newFoodItems
            // Only clear selection if categories changed significantly or it's a fresh load
            if self.selectedResult.isEmpty {
                self.selectedResult = [:]
            }
        }
    }
    
    func pickRandomMeal() {
        var newSelection: [String: String] = [:]
        
        for category in categories {
            guard let items = foodItems[category], !items.isEmpty else { continue }
            
            let availableItems: [String]
            if let last = lastSelection[category], items.count > 1 {
                availableItems = items.filter { $0 != last }
            } else {
                availableItems = items
            }
            
            if let picked = availableItems.randomElement() {
                newSelection[category] = picked
            }
        }
        
        selectedResult = newSelection
        lastSelection = newSelection
        saveHistory()
    }
    
    private func saveHistory() {
        if let data = try? JSONEncoder().encode(lastSelection) {
            UserDefaults.standard.set(data, forKey: historyKey)
        }
    }
    
    private func loadHistory() {
        if let data = UserDefaults.standard.data(forKey: historyKey),
           let decoded = try? JSONDecoder().decode([String: String].self, from: data) {
            lastSelection = decoded
        }
    }
}
