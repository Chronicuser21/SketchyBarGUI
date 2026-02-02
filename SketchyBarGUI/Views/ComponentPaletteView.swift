import SwiftUI

// MARK: - Component Palette View
struct ComponentPaletteView: View {
    @ObservedObject var viewModel: SketchyBarViewModel
    @State private var searchText = ""
    @State private var selectedCategory: Plugin.PluginCategory? = nil
    @State private var selectedPlugin: Plugin?
    
    var filteredPlugins: [Plugin] {
        var plugins = PluginRegistry.allPlugins
        
        if let selectedCategory = selectedCategory {
            plugins = plugins.filter { $0.category == selectedCategory }
        }
        
        if !searchText.isEmpty {
            plugins = plugins.filter { plugin in
                plugin.name.localizedCaseInsensitiveContains(searchText) ||
                plugin.description.localizedCaseInsensitiveContains(searchText) ||
                plugin.category.rawValue.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        return plugins
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("Component Palette")
                    .font(.title)
                    .fontWeight(.bold)
                
                Spacer()
                
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.secondary)
                    
                    TextField("Search components...", text: $searchText)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 200)
                }
            }
            .padding()
            
            Divider()
            
            // Category filter
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    FilterButton(
                        title: "All",
                        isActive: selectedCategory == nil,
                        action: { selectedCategory = nil }
                    )
                    
                    ForEach(Plugin.PluginCategory.allCases, id: \.self) { category in
                        FilterButton(
                            title: category.rawValue,
                            isActive: selectedCategory == category,
                            action: { selectedCategory = category }
                        )
                    }
                }
                .padding(.horizontal)
            }
            
            // Plugin grid
            ScrollView {
                LazyVGrid(columns: [
                    GridItem(.adaptive(minimum: 200))
                ], spacing: 16) {
                    ForEach(filteredPlugins) { plugin in
                        PluginCard(plugin: plugin, viewModel: viewModel)
                    }
                }
                .padding()
            }
        }
        .navigationTitle("Component Palette")
    }
}

struct FilterButton: View {
    let title: String
    let isActive: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isActive ? Color.accentColor : Color(NSColor.controlBackgroundColor))
                .foregroundColor(isActive ? .white : .primary)
                .cornerRadius(16)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Plugin Card
struct PluginCard: View {
    let plugin: Plugin
    @ObservedObject var viewModel: SketchyBarViewModel
    @State private var isHovered = false
    @State private var showingDetail = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(plugin.name)
                        .font(.headline)
                        .lineLimit(1)
                    
                    Text(plugin.description)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
                
                Spacer()
                
                if !plugin.dependencies.isEmpty {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(.orange)
                        .help("Dependencies: \(plugin.dependencies.joined(separator: ", "))")
                }
            }
            
            HStack {
                Label(plugin.version, systemImage: "tag")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                Text("by \(plugin.author)")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            
            Button(action: {
                // Add this plugin to the bar
                let newItem = SketchyBarItem(
                    name: plugin.name,
                    type: .item,
                    position: .right,
                    properties: ItemProperties(),
                    plugin: PluginReference(
                        name: plugin.name,
                        version: plugin.version,
                        enabled: true
                    )
                )
                viewModel.addItem(newItem)
            }) {
                HStack {
                    Spacer()
                    Image(systemName: "plus.circle.fill")
                    Text("Add to Bar")
                    Spacer()
                }
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.small)
            
            Button("Details") {
                showingDetail = true
            }
            .buttonStyle(.borderless)
            .foregroundColor(.accentColor)
            .font(.caption)
            .sheet(isPresented: $showingDetail) {
                PluginDetailView(plugin: plugin, viewModel: viewModel)
            }
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(8)
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
        .scaleEffect(isHovered ? 1.02 : 1.0)
        .animation(.easeInOut(duration: 0.2), value: isHovered)
        .onHover { hovering in
            isHovered = hovering
        }
        .contextMenu {
            Button("Add to Left") {
                let newItem = SketchyBarItem(
                    name: plugin.name,
                    type: .item,
                    position: .left,
                    properties: ItemProperties(),
                    plugin: PluginReference(
                        name: plugin.name,
                        version: plugin.version,
                        enabled: true
                    )
                )
                viewModel.addItem(newItem)
            }
            
            Button("Add to Center") {
                let newItem = SketchyBarItem(
                    name: plugin.name,
                    type: .item,
                    position: .center,
                    properties: ItemProperties(),
                    plugin: PluginReference(
                        name: plugin.name,
                        version: plugin.version,
                        enabled: true
                    )
                )
                viewModel.addItem(newItem)
            }
            
            Button("Add to Right") {
                let newItem = SketchyBarItem(
                    name: plugin.name,
                    type: .item,
                    position: .right,
                    properties: ItemProperties(),
                    plugin: PluginReference(
                        name: plugin.name,
                        version: plugin.version,
                        enabled: true
                    )
                )
                viewModel.addItem(newItem)
            }
            
            Divider()
            
            Button("View Details") {
                showingDetail = true
            }
        }
    }
}