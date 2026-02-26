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
    
    private var imagesDirectory: URL {
        let paths = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)
        let appSupportDir = paths[0].appendingPathComponent("ClipboardHistory/Images")
        if !FileManager.default.fileExists(atPath: appSupportDir.path) {
            try? FileManager.default.createDirectory(at: appSupportDir, withIntermediateDirectories: true)
        }
        return appSupportDir
    }
    
    private func deleteImage(for path: String?) {
        guard let path = path else { return }
        let url = URL(fileURLWithPath: path)
        try? FileManager.default.removeItem(at: url)
    }
    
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
        
        var textToSave = ""
        var imagePathToSave: String? = nil
        
        if let image = pasteboard.readObjects(forClasses: [NSImage.self], options: nil)?.first as? NSImage {
            if let tiffData = image.tiffRepresentation, 
               let bitmapImage = NSBitmapImageRep(data: tiffData), 
               let pngData = bitmapImage.representation(using: .png, properties: [:]) {
                let filename = UUID().uuidString + ".png"
                let fileURL = imagesDirectory.appendingPathComponent(filename)
                do {
                    try pngData.write(to: fileURL)
                    imagePathToSave = fileURL.path
                } catch {
                    print("Could not save image: \(error)")
                }
            }
        }
        
        if let string = pasteboard.string(forType: .string), !string.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            textToSave = string
        }
        
        if !textToSave.isEmpty || imagePathToSave != nil {
            let item = ClipboardItem(text: textToSave, date: Date(), imagePath: imagePathToSave)
            DispatchQueue.main.async {
                self.addItem(item)
            }
        }
    }
    
    private func addItem(_ item: ClipboardItem) {
        // Remove duplicate if it exists to move it to the top
        if !item.text.isEmpty, let existingIndex = history.firstIndex(where: { $0.text == item.text }) {
            let removed = history.remove(at: existingIndex)
            deleteImage(for: removed.imagePath)
        }
        
        history.insert(item, at: 0)
        
        enforceLimit()
    }
    
    private func enforceLimit() {
        while history.count > historyLimit {
            if let lastUnpinnedIndex = history.lastIndex(where: { !$0.isPinned }) {
                let removed = history.remove(at: lastUnpinnedIndex)
                deleteImage(for: removed.imagePath)
            } else {
                // If every single item is pinned, we can't remove anything
                break
            }
        }
    }
    
    func clearHistory() {
        for item in history where !item.isPinned {
            deleteImage(for: item.imagePath)
        }
        history = history.filter { $0.isPinned }
    }
    
    func togglePin(for id: UUID, isHidden: Bool = false, customLabel: String? = nil) {
        if let index = history.firstIndex(where: { $0.id == id }) {
            history[index].isPinned.toggle()
            if history[index].isPinned {
                history[index].isHidden = isHidden
                history[index].customLabel = customLabel
            } else {
                history[index].isHidden = false
                history[index].customLabel = nil
            }
        }
    }
    
    func paste(item: ClipboardItem) {
        // 1. Copy item back to pasteboard
        pasteboard.clearContents()
        
        if let path = item.imagePath, let image = NSImage(contentsOfFile: path) {
            pasteboard.writeObjects([image])
            if !item.text.isEmpty {
                pasteboard.setString(item.text, forType: .string)
            }
        } else if !item.text.isEmpty {
            pasteboard.setString(item.text, forType: .string)
        }
        
        lastChangeCount = pasteboard.changeCount // avoid re-adding to history immediately
        
        // 2. Hide our window
        if let appDelegate = NSApplication.shared.delegate as? AppDelegate {
            appDelegate.popover.performClose(nil)
        }
    }
}
