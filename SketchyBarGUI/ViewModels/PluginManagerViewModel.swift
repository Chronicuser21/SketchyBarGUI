import Foundation
import SwiftUI

// MARK: - Plugin Manager View Model
class PluginManagerViewModel: ObservableObject {
    @Published var installedPlugins: [Plugin] = []
    @Published var availablePlugins: [Plugin] = []
    @Published var downloadingPlugins: Set<String> = []
    @Published var pluginSearchQuery = ""
    
    init() {
        installedPlugins = PluginRegistry.allPlugins
        availablePlugins = [] // Would normally fetch from remote registry
    }
    
    func searchPlugins(query: String) -> [Plugin] {
        if query.isEmpty {
            return installedPlugins
        }
        
        return installedPlugins.filter { plugin in
            plugin.name.localizedCaseInsensitiveContains(query) ||
            plugin.description.localizedCaseInsensitiveContains(query) ||
            plugin.category.rawValue.localizedCaseInsensitiveContains(query)
        }
    }
    
    func installPlugin(_ plugin: Plugin) {
        if !installedPlugins.contains(where: { $0.id == plugin.id }) {
            downloadingPlugins.insert(plugin.id.uuidString)
            
            // Simulate download/install process
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                self.installedPlugins.append(plugin)
                self.downloadingPlugins.remove(plugin.id.uuidString)
            }
        }
    }
    
    func uninstallPlugin(_ plugin: Plugin) {
        installedPlugins.removeAll { $0.id == plugin.id }
    }
    
    func togglePluginEnabled(_ plugin: Plugin) {
        if let index = installedPlugins.firstIndex(where: { $0.id == plugin.id }) {
            installedPlugins[index].enabled.toggle()
        }
    }
    
    func refreshAvailablePlugins() {
        // In a real implementation, this would fetch from a remote registry
        // For now, we'll just use the same plugins
        availablePlugins = PluginRegistry.allPlugins.filter { plugin in
            !installedPlugins.contains { $0.id == plugin.id }
        }
    }
}