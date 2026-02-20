import Cocoa

guard CommandLine.arguments.count == 3 else {
    print("Usage: ./crop_icon.swift <input> <output>")
    exit(1)
}

let inPath = CommandLine.arguments[1]
let outPath = CommandLine.arguments[2]

guard let image = NSImage(contentsOfFile: inPath),
      let tiffData = image.tiffRepresentation,
      let bitmap = NSBitmapImageRep(data: tiffData) else {
    print("Cannot load image")
    exit(1)
}

let width = bitmap.pixelsWide
let height = bitmap.pixelsHigh

// Get typical background color from edge
let bgPixel = bitmap.colorAt(x: width / 2, y: 10)!
var minX = width
var maxX = 0
var minY = height
var maxY = 0

for y in 0..<height {
    for x in 0..<width {
        let p = bitmap.colorAt(x: x, y: y)!
        let dr = p.redComponent - bgPixel.redComponent
        let dg = p.greenComponent - bgPixel.greenComponent
        let db = p.blueComponent - bgPixel.blueComponent
        let dist = dr*dr + dg*dg + db*db
        
        // Threshold for difference
        if dist > 0.05 {
            if x < minX { minX = x }
            if x > maxX { maxX = x }
            if y < minY { minY = y }
            if y > maxY { maxY = y }
        }
    }
}

print("Original size: \(width)x\(height)")
print("Detected Bounds: \(minX) \(maxX) \(minY) \(maxY)")

// Ensure square crop
let cropWidth = maxX - minX
let cropHeight = maxY - minY

// If we couldn't detect properly, fallback
var size = max(cropWidth, cropHeight)
if size <= 0 || size > width {
    size = width
    minX = 0
    minY = 0
}

let cx = minX + cropWidth / 2
let cy = minY + cropHeight / 2

// Apple icons usually look better if we just give them a slight inner padding 
// or if we mask the exact detected size. We will use the detected size.
let finalSize = size

let rect = NSRect(x: cx - finalSize/2, y: height - cy - finalSize/2, width: finalSize, height: finalSize)

let croppedImage = NSImage(size: NSSize(width: finalSize, height: finalSize))
croppedImage.lockFocus()

NSColor.clear.set()
NSRect(origin: .zero, size: NSSize(width: finalSize, height: finalSize)).fill()

// Add standard macOS squircle mask (22.5%)
let maskPath = NSBezierPath(roundedRect: NSRect(origin: .zero, size: NSSize(width: finalSize, height: finalSize)), xRadius: CGFloat(finalSize) * 0.225, yRadius: CGFloat(finalSize) * 0.225)
maskPath.addClip()

image.draw(in: NSRect(origin: .zero, size: NSSize(width: finalSize, height: finalSize)), from: rect, operation: .sourceOver, fraction: 1.0)
croppedImage.unlockFocus()

guard let tiffDataOut = croppedImage.tiffRepresentation,
      let bitmapOut = NSBitmapImageRep(data: tiffDataOut),
      let pngData = bitmapOut.representation(using: .png, properties: [:]) else {
    print("Cannot create PNG")
    exit(1)
}

try! pngData.write(to: URL(fileURLWithPath: outPath))
print("Done!")
