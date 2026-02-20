import SwiftUI
import KeyboardShortcuts

struct ContentView: View {
    @ObservedObject var clipboardManager: ClipboardManager
    weak var appDelegate: AppDelegate?
    @State private var hoveredItem: UUID? = nil
    @State private var launchAtLogin: Bool = false
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("Clipboard History")
                    .font(.headline)
                    .padding(.leading)
                
                Spacer()
                
                Button(action: {
                    clipboardManager.clearHistory()
                }) {
                    Image(systemName: "trash")
                }
                .buttonStyle(PlainButtonStyle())
                .padding(.trailing)
            }
            .padding(.vertical, 10)
            .background(Color(NSColor.windowBackgroundColor))
            
            Divider()
            
            // List of items
            if clipboardManager.history.isEmpty {
                VStack {
                    Spacer()
                    Image(systemName: "doc.on.clipboard")
                        .font(.system(size: 40))
                        .foregroundColor(.secondary)
                    Text("Your clipboard history is empty")
                        .foregroundColor(.secondary)
                        .padding(.top, 8)
                    Spacer()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(clipboardManager.history) { item in
                            ClipboardItemRow(
                                item: item,
                                isHovered: hoveredItem == item.id,
                                onSelect: {
                                    handleSelection(item)
                                },
                                onTogglePin: {
                                    clipboardManager.togglePin(for: item.id)
                                }
                            )
                            .onHover { hovering in
                                if hovering {
                                    hoveredItem = item.id
                                } else if hoveredItem == item.id {
                                    hoveredItem = nil
                                }
                            }
                        }
                    }
                }
            }
            
            Divider()
            
            // Footer
            VStack(spacing: 8) {
                HStack {
                    Text("Shortcut:")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    KeyboardShortcuts.Recorder(for: .toggleHistory)
                    
                    Spacer()
                    
                    Toggle("Launch at Login", isOn: Binding(
                        get: { launchAtLogin },
                        set: { newValue in
                            launchAtLogin = newValue
                            appDelegate?.setLaunchAtLogin(enabled: newValue)
                            launchAtLogin = appDelegate?.isLaunchAtLoginEnabled ?? false
                        }
                    ))
                    .toggleStyle(SwitchToggleStyle(tint: .accentColor))
                    .font(.caption)
                }
                
                HStack {
                    Text("Limit:")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Picker("", selection: $clipboardManager.historyLimit) {
                        Text("10").tag(10)
                        Text("20").tag(20)
                        Text("50").tag(50)
                        Text("100").tag(100)
                    }
                    .labelsHidden()
                    .frame(width: 60)
                    
                    Spacer()
                    Button("Quit") {
                        NSApplication.shared.terminate(nil)
                    }
                    .buttonStyle(PlainButtonStyle())
                    .font(.caption)
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
            .background(Color(NSColor.windowBackgroundColor))
        }
        .frame(width: 350, height: 450)
        .onAppear {
            launchAtLogin = appDelegate?.isLaunchAtLoginEnabled ?? false
        }
        .onReceive(NotificationCenter.default.publisher(for: NSPopover.willShowNotification)) { _ in
            launchAtLogin = appDelegate?.isLaunchAtLoginEnabled ?? false
        }
    }
    
    private func handleSelection(_ item: ClipboardItem) {
        clipboardManager.paste(item: item)
        // Close popover
        appDelegate?.popover.performClose(nil)
    }
}

struct ClipboardItemRow: View {
    let item: ClipboardItem
    let isHovered: Bool
    let onSelect: () -> Void
    let onTogglePin: () -> Void
    
    var body: some View {
        Button(action: onSelect) {
            HStack {
                Text(item.text)
                    .lineLimit(3)
                    .font(.system(.body, design: .monospaced))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 8)
                    .padding(.leading, 12)
                
                if item.isPinned || isHovered {
                    Button(action: onTogglePin) {
                        Image(systemName: item.isPinned ? "pin.fill" : "pin")
                            .foregroundColor(item.isPinned ? .accentColor : .secondary)
                            .padding(.trailing, 12)
                            .imageScale(.medium)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .background(isHovered ? Color.accentColor.opacity(0.2) : Color.clear)
            .contentShape(Rectangle())
        }
        .buttonStyle(PlainButtonStyle())
        
        Divider()
            .padding(.leading, 12)
    }
}
