import AppKit
import Combine

class ClipboardManager: ObservableObject {
    @Published var history: [ClipboardItem] = [] {
        didSet {
            saveHistory()
        }
    }
    
    @Published var historyLimit: Int {
        didSet {
            UserDefaults.standard.set(historyLimit, forKey: "historyLimit")
            enforceLimit()
        }
    }
    
    private let pasteboard = NSPasteboard.general
    private var timer: Timer?
    private var lastChangeCount: Int = 0
    private let historyKey = "clipboardHistory"
    
    init() {
        let savedLimit = UserDefaults.standard.integer(forKey: "historyLimit")
        self.historyLimit = savedLimit > 0 ? savedLimit : 20
        
        loadHistory()
        lastChangeCount = pasteboard.changeCount
        startMonitoring()
    }
    
    private func loadHistory() {
        if let data = UserDefaults.standard.data(forKey: historyKey) {
            do {
                let items = try JSONDecoder().decode([ClipboardItem].self, from: data)
                self.history = items
            } catch {
                print("Failed to load history: \(error)")
            }
        }
    }
    
    private func saveHistory() {
        do {
            let data = try JSONEncoder().encode(history)
            UserDefaults.standard.set(data, forKey: historyKey)
        } catch {
            print("Failed to save history: \(error)")
        }
    }
    
    private func startMonitoring() {
        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            self?.checkForChanges()
        }
    }
    
    private func checkForChanges() {
        guard pasteboard.changeCount != lastChangeCount else { return }
        lastChangeCount = pasteboard.changeCount
        
        if let string = pasteboard.string(forType: .string), !string.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            let item = ClipboardItem(text: string, date: Date())
            DispatchQueue.main.async {
                self.addItem(item)
            }
        }
    }
    
    private func addItem(_ item: ClipboardItem) {
        // Remove duplicate if it exists to move it to the top
        if let existingIndex = history.firstIndex(where: { $0.text == item.text }) {
            history.remove(at: existingIndex)
        }
        
        history.insert(item, at: 0)
        
        enforceLimit()
    }
    
    private func enforceLimit() {
        while history.count > historyLimit {
            if let lastUnpinnedIndex = history.lastIndex(where: { !$0.isPinned }) {
                history.remove(at: lastUnpinnedIndex)
            } else {
                // If every single item is pinned, we can't remove anything
                break
            }
        }
    }
    
    func clearHistory() {
        history = history.filter { $0.isPinned }
    }
    
    func togglePin(for id: UUID) {
        if let index = history.firstIndex(where: { $0.id == id }) {
            history[index].isPinned.toggle()
        }
    }
    
    func paste(item: ClipboardItem) {
        // 1. Copy item back to pasteboard
        pasteboard.clearContents()
        pasteboard.setString(item.text, forType: .string)
        lastChangeCount = pasteboard.changeCount // avoid re-adding to history immediately
        
        // 2. Hide our window
        if let appDelegate = NSApplication.shared.delegate as? AppDelegate {
            appDelegate.popover.performClose(nil)
        }
    }
}
