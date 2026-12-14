// Kullanım: ikon_uygula liste | uygula <png_klasörü> <app>...   |   ikon_uygula geri <app>...
import AppKit
let a = CommandLine.arguments
let mode = a[1]
// liste: Dock'taki uygulamalar (korumalı /System uygulamaları hariç)
if mode == "liste" {
    let items = UserDefaults(suiteName: "com.apple.dock")?.array(forKey: "persistent-apps") as? [[String: Any]] ?? []
    for item in items {
        guard let tile = item["tile-data"] as? [String: Any], let file = tile["file-data"] as? [String: Any],
              let str = file["_CFURLString"] as? String, let url = URL(string: str), url.isFileURL else { continue }
        let path = url.path
        if path.hasSuffix(".app") && !path.hasPrefix("/System/") && FileManager.default.fileExists(atPath: path) { print(path) }
    }
    exit(0)
}
let apps = mode == "uygula" ? Array(a.dropFirst(3)) : Array(a.dropFirst(2))
for app in apps {
    let name = (app as NSString).lastPathComponent.replacingOccurrences(of: ".app", with: "")
    var img: NSImage? = nil
    if mode == "uygula" { img = NSImage(contentsOfFile: "\(a[2])/\(name).png") }
    let ok = NSWorkspace.shared.setIcon(img, forFile: app, options: [])
    print("\(ok ? "✓" : "✗") \(name)")
}
