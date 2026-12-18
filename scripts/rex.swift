#!/usr/bin/swift
// Rex 1.0 stores its Mac appearance in UserDefaults, separately from init.lua.
import CoreText
import Foundation

func fail(_ message: String) -> Never {
    FileHandle.standardError.write(Data("Rex: \(message)\n".utf8))
    exit(1)
}

// Homebrew can finish copying the fonts before macOS has registered them.
let fontName = "JetBrainsMono Nerd Font Mono"
let fonts = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Fonts")
let files = (try? FileManager.default.contentsOfDirectory(at: fonts, includingPropertiesForKeys: nil)) ?? []
for file in files where file.lastPathComponent.hasPrefix("JetBrainsMonoNerdFontMono-") && file.pathExtension == "ttf" {
    var error: Unmanaged<CFError>?
    if !CTFontManagerRegisterFontsForURL(file as CFURL, .user, &error),
       let reason = error?.takeRetainedValue(),
       CFErrorGetCode(reason) != CTFontManagerError.alreadyRegistered.rawValue {
        print("Rex: could not register \(file.lastPathComponent): \(reason)")
    }
}
guard (CTFontManagerCopyAvailableFontFamilyNames() as! [String]).contains(fontName) else {
    fail("Install font-jetbrains-mono-nerd-font with Homebrew first.")
}

typealias Object = [String: Any]
func color(_ hex: Int) -> Object {
    ["colorSpace": "srgb", "alpha": 1, "red": Double(hex >> 16) / 255,
     "green": Double((hex >> 8) & 255) / 255, "blue": Double(hex & 255) / 255]
}

// Rex's Ghostty importer expands the 16 ANSI colors with the xterm cube and grayscale.
var base: Object = [:]
let levels = [0, 95, 135, 175, 215, 255]
for i in 0..<216 {
    base[String(16 + i)] = color(levels[i / 36] << 16 | levels[i / 6 % 6] << 8 | levels[i % 6])
}
for i in 0..<24 {
    base[String(232 + i)] = color((8 + 10 * i) * 0x010101)
}
let palette: Object = [
    "ansi": [
        0x45475a, 0xf38ba8, 0xa6e3a1, 0xf9e2af, 0x89b4fa, 0xf5c2e7, 0x94e2d5, 0xa6adc8,
        0x585b70, 0xf37799, 0x89d88b, 0xebd391, 0x74a8fc, 0xf2aede, 0x6bd7ca, 0xbac2de
    ].map(color),
    "background": color(0x1e1e2e), "foreground": color(0xcdd6f4),
    "cursor": color(0xf5e0dc), "cursorText": color(0x1e1e2e),
    "selectionBackground": color(0x585b70), "selectionForeground": color(0xcdd6f4),
    "paletteBase": base, "paletteGenerate": false, "paletteHarmonious": false, "paletteOverrides": Object()
]

let prefs = UserDefaults(suiteName: "com.superlogical.rex")!
let key = "Workspace.customThemes"
let name = "Catppuccin Mocha"
var themes: [Object] = []
if let existing = prefs.object(forKey: key) {
    guard let data = existing as? Data,
          let saved = try? JSONSerialization.jsonObject(with: data) as? [Object] else {
        fail("Unknown theme format. Existing preferences left unchanged.")
    }
    themes = saved
}

// Compare both Rex's native colors and the JSON round trip. Foundation can
// decode long decimal components as NSDecimalNumber rather than Double.
let encoded = try JSONSerialization.data(withJSONObject: palette)
let decoded = try JSONSerialization.jsonObject(with: encoded) as! NSDictionary
let match = themes.first { theme in
    guard theme["name"] as? String == name, let saved = theme["palette"] as? NSDictionary else { return false }
    return saved.isEqual(to: palette) || saved.isEqual(decoded)
}
let id: String
if let existingID = match?["id"] as? String {
    id = existingID
} else {
    id = "custom-" + UUID().uuidString
    themes.append(["name": name, "id": id, "appearance": "dark", "palette": palette,
                   "createdAt": Date.timeIntervalSinceReferenceDate,
                   "source": ["ghosttyFile": ["fileName": name]]])
    prefs.set(try JSONSerialization.data(withJSONObject: themes), forKey: key)
}
prefs.set(id, forKey: "Workspace.darkThemeID")
prefs.set("dark", forKey: "Workspace.appearance")
prefs.set(fontName, forKey: "Workspace.terminalFontName")
prefs.set(15.0, forKey: "Workspace.terminalFontPointSize")
prefs.set(8.0, forKey: "Workspace.terminalCellHeightPercent")
print("Rex configured with \(name) and \(fontName). Reopen Rex if it was running.")
