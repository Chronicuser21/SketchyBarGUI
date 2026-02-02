import SwiftUI

struct PluginManagerView: View {
    @ObservedObject var viewModel: SketchyBarViewModel
    @State private var searchText = ""
    @State private var selectedCategory: Plugin.PluginCategory? = nil
    @State private var showingPluginDetail = false
    @State private var selectedPlugin: Plugin?
    @State private var installingPlugin = false
    
    var filteredPlugins: [Plugin] {
        var plugins = PluginRegistry.allPlugins
        
        if let selectedCategory = selectedCategory {
            plugins = plugins.filter { $0.category == selectedCategory }
        }
        
        if !searchText.isEmpty {
            plugins = plugins.filter { plugin in
                plugin.name.localizedCaseInsensitiveContains(searchText) ||
                plugin.description.localizedCaseInsensitiveContains(searchText) ||
                plugin.author.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        return plugins
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("Plugin Manager")
                    .font(.title)
                    .fontWeight(.bold)
                
                Spacer()
                
                Button(action: {
                    // Refresh plugins from repository
                }) {
                    Image(systemName: "arrow.clockwise")
                }
                .help("Refresh Plugins")
            }
            .padding()
            
            Divider()
            
            // Search and filter
            VStack(spacing: 12) {
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.secondary)
                    
                    TextField("Search plugins...", text: $searchText)
                        .textFieldStyle(.roundedBorder)
                }
                
                // Category filter
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        Button(action: { selectedCategory = nil }) {
                            Text("All")
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(selectedCategory == nil ? Color.accentColor : Color(NSColor.controlBackgroundColor))
                                .cornerRadius(16)
                                .foregroundColor(selectedCategory == nil ? .white : .primary)
                        }
                        .buttonStyle(.plain)
                        
                        ForEach(Plugin.PluginCategory.allCases, id: \.self) { category in
                            Button(action: { selectedCategory = category }) {
                                Text(category.rawValue)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(selectedCategory == category ? Color.accentColor : Color(NSColor.controlBackgroundColor))
                                    .cornerRadius(16)
                                    .foregroundColor(selectedCategory == category ? .white : .primary)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal)
                }
            }
            .padding()
            
            // Plugin grid
            ScrollView {
                LazyVGrid(columns: [
                    GridItem(.adaptive(minimum: 350))
                ], spacing: 16) {
                    ForEach(filteredPlugins) { plugin in
                        PluginManagerCard(
                            plugin: plugin,
                            onInstall: { installPlugin(plugin) },
                            onConfigure: { configurePlugin(plugin) },
                            onToggle: { togglePlugin(plugin) }
                        )
                    }
                }
                .padding()
            }
        }
        .navigationTitle("Plugin Manager")
        .sheet(item: $selectedPlugin) { plugin in
            PluginDetailView(plugin: plugin, viewModel: viewModel)
        }
        .alert("Install Plugin", isPresented: $installingPlugin) {
            Button("Cancel", role: .cancel) { }
            Button("Install") {
                // Install plugin logic
            }
            .buttonStyle(.borderedProminent)
        } message: {
            Text("This will download and install the selected plugin.")
        }
    }
    
    private func installPlugin(_ plugin: Plugin) {
        // Install plugin logic
        installingPlugin = true
    }
    
    private func configurePlugin(_ plugin: Plugin) {
        selectedPlugin = plugin
    }
    
    private func togglePlugin(_ plugin: Plugin) {
        // Enable/disable plugin
        if let index = viewModel.config.plugins.firstIndex(where: { $0.name == plugin.name }) {
            viewModel.config.plugins[index].enabled.toggle()
        }
    }
}

struct PluginManagerCard: View {
    let plugin: Plugin
    let onInstall: () -> Void
    let onConfigure: () -> Void
    let onToggle: () -> Void
    
    @State private var isHovered = false
    @State private var isEnabled = true
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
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
                
                // Category badge
                Text(plugin.category.rawValue)
                    .font(.caption2)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.blue.opacity(0.2))
                    .cornerRadius(8)
            }
            
            // Metadata
            HStack {
                Label(plugin.version, systemImage: "tag")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                Text("by \(plugin.author)")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            
            // Dependencies
            if !plugin.dependencies.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Dependencies:")
                        .font(.caption2)
                        .fontWeight(.medium)
                    
                    Text(plugin.dependencies.joined(separator: ", "))
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
            }
            
            // Actions
            HStack(spacing: 8) {
                Button("Configure") {
                    onConfigure()
                }
                .controlSize(.small)
                
                Spacer()
                
                Toggle("", isOn: .init(get: { isEnabled }, set: { _ in
                    onToggle()
                    isEnabled.toggle()
                }))
                .controlSize(.mini)
                .help(isEnabled ? "Disable Plugin" : "Enable Plugin")
            }
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
        .scaleEffect(isHovered ? 1.02 : 1.0)
        .animation(.easeInOut(duration: 0.2), value: isHovered)
        .onHover { hovering in
            isHovered = hovering
        }
    }
}

struct PluginDetailView: View {
    let plugin: Plugin
    @ObservedObject var viewModel: SketchyBarViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var parameterValues: [String: String] = [:]
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Plugin header
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(plugin.name)
                                    .font(.title)
                                    .fontWeight(.bold)
                                
                                Text(plugin.description)
                                    .font(.body)
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                            
                            Text(plugin.category.rawValue)
                                .font(.caption)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.blue.opacity(0.2))
                                .cornerRadius(12)
                        }
                        
                        HStack {
                            Label("v\(plugin.version)", systemImage: "tag")
                            Text("•")
                            Label("by \(plugin.author)", systemImage: "person")
                            if let repo = plugin.repository {
                                Link("Repository", destination: URL(string: repo)!)
                            }
                        }
                        .font(.caption)
                        .foregroundColor(.secondary)
                    }
                    
                    Divider()
                    
                    // Configuration parameters
                    if !plugin.configuration.parameters.isEmpty {
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Configuration")
                                .font(.title2)
                                .fontWeight(.semibold)
                            
                            VStack(alignment: .leading, spacing: 12) {
                                ForEach(plugin.configuration.parameters) { parameter in
                                    ParameterInputView(
                                        parameter: parameter,
                                        value: parameterValues[parameter.name] ?? parameter.defaultValue ?? ""
                                    ) { newValue in
                                        parameterValues[parameter.name] = newValue
                                    }
                                }
                            }
                        }
                    }
                    
                    Divider()
                    
                    // Script template
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Script Template")
                            .font(.title2)
                            .fontWeight(.semibold)
                        
                        Text(plugin.configuration.scriptTemplate)
                            .font(.system(.caption, design: .monospaced))
                            .padding()
                            .background(Color(NSColor.textBackgroundColor))
                            .cornerRadius(8)
                    }
                    
                    Divider()
                    
                    // Events
                    if !plugin.configuration.events.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Events")
                                .font(.title2)
                                .fontWeight(.semibold)
                            
                            LazyVGrid(columns: [
                                GridItem(.adaptive(minimum: 120))
                            ], spacing: 8) {
                                ForEach(plugin.configuration.events, id: \.self) { event in
                                    Text(event)
                                        .font(.caption)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(Color.gray.opacity(0.2))
                                        .cornerRadius(6)
                                }
                            }
                        }
                    }
                    
                    // Actions
                    HStack {
                        Button("Cancel") {
                            dismiss()
                        }
                        
                        Spacer()
                        
                        Button("Add to Bar") {
                            let newItem = SketchyBarItem(
                                name: plugin.name,
                                type: .item,
                                position: .right,
                                properties: createPropertiesFromParameters(),
                                plugin: PluginReference(
                                    name: plugin.name,
                                    version: plugin.version,
                                    enabled: true
                                )
                            )
                            viewModel.addItem(newItem)
                            dismiss()
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .padding(.top)
                }
                .padding()
            }
            .navigationTitle("Plugin Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
        .frame(width: 700, height: 800)
    }
    
    private func createPropertiesFromParameters() -> ItemProperties {
        var properties = ItemProperties()
        
        // Apply parameter values to properties
        for parameter in plugin.configuration.parameters {
            let value = parameterValues[parameter.name] ?? parameter.defaultValue ?? ""
            
            switch parameter.name {
            case "update_freq":
                properties.updateFreq = Int(value)
            case "icon":
                properties.icon = value
            case "label":
                properties.label = value
            case "color":
                properties.color = value
            case "background_color":
                properties.backgroundColor = value
            default:
                break
            }
        }
        
        return properties
    }
}

struct ParameterInputView: View {
    let parameter: PluginParameter
    let value: String
    let onChange: (String) -> Void
    
    @State private var isColorPickerPresented = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(parameter.name.replacingOccurrences(of: "_", with: " ").capitalized)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                if parameter.required {
                    Text("*")
                        .foregroundColor(.red)
                }
            }
            
            parameterInput
        }
        .padding(.vertical, 4)
    }
    
    @ViewBuilder
    private var parameterInput: some View {
        switch parameter.type {
        case .string:
            TextField("Enter \(parameter.name)", text: .init(get: { value }, set: onChange))
                .textFieldStyle(.roundedBorder)
            
        case .integer:
            TextField("Enter number", value: .init(get: { Int(value) ?? 0 }, set: { onChange("\($0)") }), format: .number)
                .textFieldStyle(.roundedBorder)
            
        case .boolean:
            Toggle("", isOn: .init(get: { value.lowercased() == "true" }, set: { onChange($0 ? "true" : "false") }))
            
        case .color:
            HStack {
                Rectangle()
                    .fill(Color(hex: value.isEmpty ? "#000000" : value))
                    .frame(width: 40, height: 24)
                    .border(Color.secondary, width: 1)
                    .cornerRadius(4)
                    .onTapGesture {
                        isColorPickerPresented = true
                    }
                
                TextField("#000000", text: .init(get: { value }, set: onChange))
                    .textFieldStyle(.roundedBorder)
            }
            .sheet(isPresented: $isColorPickerPresented) {
                ColorPickerView(
                    selectedColor: value.isEmpty ? "#000000" : value,
                    onColorSelected: { onChange($0) }
                )
            }
            
        case .select:
            if let options = parameter.options {
                Picker(parameter.name, selection: .init(get: { value }, set: onChange)) {
                    ForEach(options, id: \.self) { option in
                        Text(option).tag(option)
                    }
                }
                .pickerStyle(.menu)
            }
            
        case .file:
            HStack {
                TextField("Select file...", text: .init(get: { value }, set: onChange))
                    .textFieldStyle(.roundedBorder)
                
                Button("Browse") {
                    let panel = NSOpenPanel()
                    panel.allowsMultipleSelection = false
                    panel.canChooseDirectories = false
                    panel.canChooseFiles = true
                    if panel.runModal() == .OK {
                        onChange(panel.url?.path ?? "")
                    }
                }
                .buttonStyle(.bordered)
            }
            
        case .script:
            VStack(alignment: .leading, spacing: 4) {
                Text("Script content:")
                    .font(.caption)
                
                TextEditor(text: .init(get: { value }, set: onChange))
                    .font(.system(.caption, design: .monospaced))
                    .frame(height: 80)
                    .overlay(
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(Color.secondary, lineWidth: 1)
                    )
            }
        }
    }
}