import Foundation
import SwiftUI

// MARK: - Settings View Model
class SettingsViewModel: ObservableObject {
    @AppStorage("autoSaveConfig") var autoSaveConfig = true
    @AppStorage("checkForUpdates") var checkForUpdates = true
    @AppStorage("theme") var theme = "system"
    @AppStorage("showAdvancedOptions") var showAdvancedOptions = false
    @AppStorage("defaultBarHeight") var defaultBarHeight = 30
    @AppStorage("defaultUpdateFrequency") var defaultUpdateFrequency = 5
    @AppStorage("configExportPath") var configExportPath = "~/sketchybar_configs/"
    
    func resetToDefaults() {
        autoSaveConfig = true
        checkForUpdates = true
        theme = "system"
        showAdvancedOptions = false
        defaultBarHeight = 30
        defaultUpdateFrequency = 5
        configExportPath = "~/sketchybar_configs/"
    }
}