import Foundation
import SwiftUI

class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        // Initialize application
        print("SketchyBar GUI started")
        
        // Check if sketchybar is installed
        if !isSketchyBarInstalled() {
            DispatchQueue.main.async {
                showInstallationAlert()
            }
        }
    }
    
    func applicationWillTerminate(_ notification: Notification) {
        // Cleanup before termination
        print("SketchyBar GUI terminating")
    }
    
    private func isSketchyBarInstalled() -> Bool {
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/bin/env")
        task.arguments = ["which", "sketchybar"]
        
        let pipe = Pipe()
        task.standardOutput = pipe
        
        do {
            try task.run()
            task.waitUntilExit()
            
            if task.terminationStatus == 0 {
                return true
            }
        } catch {
            print("Error checking for sketchybar: \(error)")
        }
        
        return false
    }
    
    private func showInstallationAlert() {
        let alert = NSAlert()
        alert.messageText = "sketchybar not found"
        alert.informativeText = "sketchybar is required to use this application. Would you like to install it?"
        alert.alertStyle = .warning
        alert.addButton(withTitle: "Install")
        alert.addButton(withTitle: "Cancel")
        
        let response = alert.runModal()
        if response == .alertFirstButtonReturn {
            // Open installation instructions in browser
            if let url = URL(string: "https://github.com/FelixKratz/SketchyBar") {
                NSWorkspace.shared.open(url)
            }
        }
    }
}