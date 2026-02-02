import SwiftUI

struct SettingsView: View {
    @StateObject private var settingsVM = SettingsViewModel()
    
    var body: some View {
        NavigationView {
            Form {
                Section("General") {
                    Toggle("Automatically save configuration", isOn: $settingsVM.autoSaveConfig)
                    Toggle("Check for updates", isOn: $settingsVM.checkForUpdates)
                    
                    Picker("Theme", selection: $settingsVM.theme) {
                        Text("System").tag("system")
                        Text("Light").tag("light")
                        Text("Dark").tag("dark")
                    }
                    .pickerStyle(.radioGroup)
                }
                
                Section("Defaults") {
                    Stepper("Default bar height: \(settingsVM.defaultBarHeight)", value: $settingsVM.defaultBarHeight, in: 20...60)
                    Stepper("Default update frequency: \(settingsVM.defaultUpdateFrequency)s", value: $settingsVM.defaultUpdateFrequency, in: 1...60)
                    
                    HStack {
                        Text("Export path:")
                        TextField("Config export path", text: $settingsVM.configExportPath)
                            .textFieldStyle(.roundedBorder)
                    }
                }
                
                Section("Advanced Options") {
                    Toggle("Show advanced options", isOn: $settingsVM.showAdvancedOptions)
                    
                    if settingsVM.showAdvancedOptions {
                        VStack(alignment: .leading) {
                            Text("Advanced settings enabled")
                                .foregroundColor(.secondary)
                                .font(.caption)
                            
                            Button("Reset to Defaults") {
                                settingsVM.resetToDefaults()
                            }
                            .buttonStyle(.borderless)
                            .foregroundColor(.red)
                        }
                    }
                }
            }
            .padding()
            .navigationTitle("Settings")
        }
        .frame(width: 600, height: 500)
    }
}