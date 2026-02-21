# 📦 Build and Installation Guide (macOS)

This document was created to help you compile your **Clipboard History** application for sharing, ensuring the `.app` works correctly on any Mac, whether they are machines with an Intel board or newer processors with Apple Silicon chips.

## 1. Prerequisites and Basic Dependencies

- macOS (preferably an updated system).
- Xcode Command Line Tools installed. 
To install them, open your terminal application and type:
```bash
xcode-select --install
```

## 2. Generating the Universal Build (Intel & Apple Silicon)

To cleanly compile an executable package for both Apple base architectures — allowing interoperability between M1, M2 Macs, and processors from the x86_64 family — your build needs to use what they call a **Universal Binary (or Fat Binary)**.

The provided script, `build.sh`, is already configured to invoke the universal tool by supplying the architecture arguments.

### Step-by-Step Compilation Execution

1. Open the Terminal and go to the folder where you cloned or downloaded the repository:
```bash
cd /path/to/clipboard-history
```

2. Make sure the shell script is executable (you only need to do this the first time):
```bash
chmod +x build.sh
```

3. Simply trigger the build! This step will do everything behind the scenes (compiling native arm64/x86_64 releases, creating the paths in _App Bundle_ format, and adding the global icon and the local `Info.plist` key without the weight of an Xcode project package):
```bash
./build.sh
```

4. After the success message (`App bundle created at ClipboardHistory.app`), wonderful! You have produced your complete packaged application.

## 3. Where is it and how to Install "ClipboardHistory.app"?

This script will deliver a ready interactive application directly in the root partition/folder of the repository, named **`ClipboardHistory.app`**. 

**How to install this build:**

The standard for installing ad-hoc applications in the macOS environment works by _drag-and-drop_ (dragging the encapsulated entity). 

1. Locate `ClipboardHistory.app` in the folder using your Finder ("Reveal in Finder").
2. Drag this same package and drop it into the global applications shortcut: the **Applications** folder!
3. After pasting, open it for the first time.

### ⚠️ Important — Accessibility Permissions:
Since we are in a shortcuts and global listening application that scans and stacks texts from the native clipboard: The system will not allow it to lurk without guaranteeing explicit administrative privileges.
As soon as it is activated it will require:

- Go to the Apple menu > **System Settings**.
- Navigate to **Privacy & Security** > **Accessibility**.
- Toggle/enable the switch next to the "ClipboardHistory" label.

Once this authorization is granted, Clipboard History has administrative freedom and the magic shortcuts (`Windows + V / Local Modifier`) will conjure the popover bars from the Menu Bar.

## 4. How to share this executable?

The build script will now automatically generate three formats for you in the root folder:

1. **`ClipboardHistory.app`**: The raw application bundle.
2. **`ClipboardHistory.zip` (Quick ZIP):** A super compact archive ready to be thrown into Slack/Email.
3. **`ClipboardHistory.dmg` (Disk Image):** The most official App Store format for an installer delivery bundle on Apple. 

### How to Install using the .dmg (Disk Image)

If you send the `.dmg` file to a friend or coworker, here is how they install it:

1. **Double-click** the `ClipboardHistory.dmg` file to mount it. A small window will pop up showing the App.
2. Inside that window, simply **drag and drop** the `ClipboardHistory.app` icon directly into your **Applications** folder (or the Applications shortcut icon usually provided in standard DMG layouts).
3. Once copied, you can eject the mounted disk image on your Desktop.
4. Open it from your Applications folder for the first time.
**Note: Apple Gatekeeper Issue — Unsigned App / Unidentified Developer**
People who will receive and download your app (on their local private machine) might not pay for the annual Development Subscription plan licenses ($99.00 Apple dev). In the final step of the shell script, we only use a _Temporary Local Deep Signature_ (`codesign -`).

To bypass the Apple security block on your Mac or whoever tries to open it: 
- Always LEFT/RIGHT-click (or hold _Control + Click_).
- Select the "Open" item in the Context Menu Options.
- It will ask for authorization confirmation and will be released from the temporary block infinitely.

Ready! Your App is universal and shareable.
