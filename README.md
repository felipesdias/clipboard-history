# 📋 Clipboard History for macOS

A lightweight and efficient macOS application that brings the clipboard history experience (similar to the famous `Windows + V` on Windows) directly to the Apple ecosystem. It sits discreetly in your Menu Bar and allows you to quickly retrieve your latest copied texts.

## 🎯 Objective

The goal of this project is to provide a robust productivity tool that automatically logs all text copied on your Mac. It allows you to access older items without needing to search or copy them again, saving time and increasing efficiency in your workflow.

## ✨ Features (What does it do?)

- **Persistent History:** Automatically saves what you copy to the clipboard (texts).
- **Customizable Global Shortcut:** Opens and closes the floating interface (popover) via a configurable global shortcut.
- **Pin Items:** Pin very important texts to the top so they never get cleared from the history.
- **History Limit:** Configure the maximum number of items you want to keep tracked.
- **Start at Login:** Can be configured to launch automatically when you start your Mac.
- **Auto-paste:** Click on an old item, and it's sent straight to your clipboard for quick pasting.

## 🛠 Tech Stack (What does it use?)

The application was built entirely using modern technologies from the Apple ecosystem:

- **Main Language:** [Swift 5.9](https://swift.org/)
- **Graphical Interface (UI):** SwiftUI (for components) and AppKit (for managing the NSStatusItem and NSPopover in the Menu Bar).
- **System Integration:** Extensive use of `NSPasteboard` to monitor texts, `NSWorkspace`, and `AppDelegate`.
- **Data Persistence:** Uses `UserDefaults`, encoding the Structs to JSON via Encoder/Decoder.
- **External Dependencies:** 
  - [`sindresorhus/KeyboardShortcuts`](https://github.com/sindresorhus/KeyboardShortcuts) - A consolidated library for safely registering global keyboard shortcuts on macOS.

## 📦 How to build the project

The project does not explicitly require you to open the Xcode IDE to compile it (only its console tools). We use the Swift Package Manager (`swift build`) combined with a custom shell packaging script.

To quickly compile locally and generate the executable in `.app` extension:

1. Make sure you have Xcode Command Line Tools installed.
2. Grant execution permission (if it's the first time):
   ```bash
   chmod +x build.sh
   ```
3. Run the native script:
   ```bash
   ./build.sh
   ```
4. The final packaged application (`ClipboardHistory.app`) will be created in the root folder!

---

📖 **SHARING THE APP (INTEL & APPLE SILICON):** 
We have prepared a document to teach you how to compile the final multi-platform version and install it.

👉 **[Read the Full Build and Installation Guide (docs/BUILD_AND_INSTALL.md)](docs/BUILD_AND_INSTALL.md)**

## 🤝 How to Contribute

Any and all contributions are extremely welcome (whether UI tweaks, code refactoring, documentation, or new features).

1. **Fork** this repository.
2. Create a branch for your feature: `git checkout -b my-feature`
3. Save your changes in the history with clean commits: `git commit -m "feat: added item search filter"`
4. Push to your branch: `git push origin my-feature`
5. Finally, open a **Pull Request**.

Thanks for your interest, and see you in the PRs! 🚀
