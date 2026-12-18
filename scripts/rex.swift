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

// Merino Dark ships with Rex. Leave imported themes and other preferences intact.
let prefs = UserDefaults(suiteName: "com.superlogical.rex")!
prefs.set("merino-dark", forKey: "Workspace.darkThemeID")
prefs.set("dark", forKey: "Workspace.appearance")
prefs.set(fontName, forKey: "Workspace.terminalFontName")
prefs.set(12.0, forKey: "Workspace.terminalFontPointSize")
prefs.set(0.0, forKey: "Workspace.terminalCellHeightPercent")
print("Rex configured with Merino Dark and \(fontName) at 12 pt. Reopen Rex if it was running.")
