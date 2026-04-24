import Foundation
import AppKit
import Combine

class ClipboardManager: ObservableObject {
    @Published var items: [ClipboardItem] = []
    @Published var searchText: String = ""
    
    private let maxItems = 100
    private let pasteboard = NSPasteboard.general
    private var lastChangeCount: Int = 0
    private var timer: Timer?
    private let itemsKey = "clipboard_history_items"
    
    var filteredItems: [ClipboardItem] {
        let sortedItems = items.sorted { (lhs, rhs) -> Bool in
            if lhs.isPinned && rhs.isPinned {
                return lhs.timestamp > rhs.timestamp
            }
            if lhs.isPinned {
                return true
            }
            if rhs.isPinned {
                return false
            }
            return lhs.timestamp > rhs.timestamp
        }
        
        if searchText.isEmpty {
            return sortedItems
        }
        
        return sortedItems.filter { item in
            item.text.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    var favorites: [ClipboardItem] {
        items.filter { $0.isFavorite }.sorted { $0.timestamp > $1.timestamp }
    }
    
    init() {
        loadItems()
        lastChangeCount = pasteboard.changeCount
    }
    
    func startMonitoring() {
        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            self?.checkClipboard()
        }
    }
    
    func stopMonitoring() {
        timer?.invalidate()
        timer = nil
    }
    
    private func checkClipboard() {
        let currentChangeCount = pasteboard.changeCount
        
        if currentChangeCount != lastChangeCount {
            lastChangeCount = currentChangeCount
            
            if let text = pasteboard.string(forType: .string) {
                let trimmedText = text.trimmingCharacters(in: .whitespacesAndNewlines)
                if !trimmedText.isEmpty {
                    addItem(text: text)
                }
            }
        }
    }
    
    private func addItem(text: String) {
        if let existingIndex = items.firstIndex(where: { $0.text == text }) {
            var updatedItem = items[existingIndex]
            items.remove(at: existingIndex)
            items.insert(updatedItem, at: 0)
        } else {
            let newItem = ClipboardItem(text: text)
            items.insert(newItem, at: 0)
            
            if items.count > maxItems {
                let nonPinnedItems = items.filter { !$0.isPinned }
                if nonPinnedItems.count > 0 {
                    items.removeAll { $0.id == nonPinnedItems.last!.id }
                }
            }
        }
        
        saveItems()
    }
    
    func copyToClipboard(item: ClipboardItem) {
        pasteboard.clearContents()
        pasteboard.setString(item.text, forType: .string)
        
        if let index = items.firstIndex(where: { $0.id == item.id }) {
            var updatedItem = items[index]
            items.remove(at: index)
            items.insert(updatedItem, at: 0)
            saveItems()
        }
    }
    
    func togglePin(item: ClipboardItem) {
        if let index = items.firstIndex(where: { $0.id == item.id }) {
            items[index].isPinned.toggle()
            saveItems()
        }
    }
    
    func toggleFavorite(item: ClipboardItem) {
        if let index = items.firstIndex(where: { $0.id == item.id }) {
            items[index].isFavorite.toggle()
            saveItems()
        }
    }
    
    func deleteItem(item: ClipboardItem) {
        items.removeAll { $0.id == item.id }
        saveItems()
    }
    
    func clearAll() {
        let pinnedItems = items.filter { $0.isPinned }
        items = pinnedItems
        saveItems()
    }
    
    func clearNonPinned() {
        items = items.filter { $0.isPinned }
        saveItems()
    }
    
    private func saveItems() {
        if let encoded = try? JSONEncoder().encode(items) {
            UserDefaults.standard.set(encoded, forKey: itemsKey)
        }
    }
    
    private func loadItems() {
        if let data = UserDefaults.standard.data(forKey: itemsKey),
           let decoded = try? JSONDecoder().decode([ClipboardItem].self, from: data) {
            items = decoded
        }
    }
}
