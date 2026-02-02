import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = SketchyBarViewModel()
    @State private var selectedSidebarItem: SidebarItem? = .visualEditor
    @State private var showingExportDialog = false
    
    enum SidebarItem: String, CaseIterable, Identifiable {
        case visualEditor = "Visual Editor"
        case components = "Components"
        case codeEditor = "Code Editor"
        case themes = "Themes"
        case plugins = "Plugin Manager"
        case export = "Export"
        
        var id: String { rawValue }
        
        var icon: String {
            switch self {
            case .visualEditor: return "square.grid.2x2"
            case .components: return "puzzlepiece"
            case .codeEditor: return "doc.text"
            case .themes: return "paintbrush"
            case .plugins: return "plug"
            case .export: return "square.and.arrow.up"
            }
        }
    }
    
    var body: some View {
        NavigationSplitView {
            // Sidebar
            List(SidebarItem.allCases, id: \.id, selection: $selectedSidebarItem) { item in
                Label(item.rawValue, systemImage: item.icon)
            }
            .navigationTitle("SketchyBar GUI")
            .listStyle(.sidebar)
        } detail: {
            // Main content
            Group {
                switch selectedSidebarItem {
                case .visualEditor:
                    VisualEditorView(viewModel: viewModel)
                case .components:
                    ComponentPaletteView(viewModel: viewModel)
                case .codeEditor:
                    CodeEditorView(viewModel: viewModel)
                case .themes:
                    ThemeManagerView(viewModel: viewModel)
                case .plugins:
                    PluginManagerView(viewModel: viewModel)
                case .export:
                    ExportView(viewModel: viewModel)
                case .none:
                    Text("Select an item from the sidebar")
                }
            }
        }
        .frame(minWidth: 1200, minHeight: 800)
    }
}

// MARK: - Visual Editor View
struct VisualEditorView: View {
    @ObservedObject var viewModel: SketchyBarViewModel
    @State private var showingAddItem = false
    @State private var draggingItem: SketchyBarItem?
    
    var body: some View {
        VStack(spacing: 0) {
            // Bar configuration header
            HStack {
                Text("Visual Editor")
                    .font(.title)
                    .fontWeight(.bold)
                
                Spacer()
                
                Button(action: { showingAddItem = true }) {
                    Label("Add Item", systemImage: "plus")
                }
                .buttonStyle(.borderedProminent)
            }
            .padding()
            
            Divider()
            
            // Main editor area
            HSplitView {
                // Left side - Bar preview
                VStack {
                    Text("Bar Preview")
                        .font(.headline)
                        .padding(.top)
                    
                    // Simulated menu bar
                    barPreview
                        .frame(height: 50)
                        .background(Color(NSColor.controlBackgroundColor))
                        .border(Color.secondary, width: 1)
                        .padding()
                    
                    Spacer()
                    
                    // Bar settings
                    GroupBox("Bar Settings") {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Text("Height:")
                                TextField("Height", value: .init(get: { viewModel.config.bar.height }, set: { viewModel.config.bar.height = $0 }), format: .number)
                                    .textFieldStyle(.roundedBorder)
                                    .frame(width: 80)
                                
                                Text("px")
                            }
                            
                            Picker("Position", selection: .init(get: { viewModel.config.bar.position }, set: { viewModel.config.bar.position = $0 })) {
                                ForEach(BarConfiguration.BarPosition.allCases, id: \.self) { position in
                                    Text(position.rawValue.capitalized).tag(position)
                                }
                            }
                            .pickerStyle(.segmented)
                            
                            Toggle("Sticky", isOn: .init(get: { viewModel.config.bar.sticky }, set: { viewModel.config.bar.sticky = $0 }))
                            Toggle("Shadow", isOn: .init(get: { viewModel.config.bar.shadow }, set: { viewModel.config.bar.shadow = $0 }))
                        }
                        .padding()
                    }
                    .padding()
                    
                    Spacer()
                }
                .frame(minWidth: 400)
                
                // Right side - Item list
                VStack {
                    Text("Bar Items")
                        .font(.headline)
                        .padding(.top)
                    
                    List {
                        Section("Left Side") {
                            ForEach(viewModel.config.items.filter { $0.position == .left }) { item in
                                ItemRowView(item: item, viewModel: viewModel)
                            }
                            .onMove { from, to in
                                viewModel.moveItem(from: from, to: to)
                            }
                        }
                        
                        Section("Center") {
                            ForEach(viewModel.config.items.filter { $0.position == .center }) { item in
                                ItemRowView(item: item, viewModel: viewModel)
                            }
                            .onMove { from, to in
                                viewModel.moveItem(from: from, to: to)
                            }
                        }
                        
                        Section("Right Side") {
                            ForEach(viewModel.config.items.filter { $0.position == .right }) { item in
                                ItemRowView(item: item, viewModel: viewModel)
                            }
                            .onMove { from, to in
                                viewModel.moveItem(from: from, to: to)
                            }
                        }
                    }
                    .listStyle(.inset(alternatesRowBackgrounds: true))
                    .onDelete(perform: viewModel.removeItem)
                }
                .frame(minWidth: 300)
            }
        }
        .sheet(isPresented: $showingAddItem) {
            AddItemSheet(viewModel: viewModel)
        }
    }
    
    private var barPreview: some View {
        HStack(spacing: 8) {
            // Left items
            HStack(spacing: 12) {
                ForEach(viewModel.config.items.filter { $0.position == .left }) { item in
                    ItemPreviewView(item: item)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            // Center items
            HStack(spacing: 12) {
                ForEach(viewModel.config.items.filter { $0.position == .center }) { item in
                    ItemPreviewView(item: item)
                }
            }
            .frame(maxWidth: .infinity, alignment: .center)
            
            // Right items
            HStack(spacing: 12) {
                ForEach(viewModel.config.items.filter { $0.position == .right }) { item in
                    ItemPreviewView(item: item)
                }
            }
            .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .padding(.horizontal, 12)
    }
}

// MARK: - Item Preview View
struct ItemPreviewView: View {
    let item: SketchyBarItem
    
    var body: some View {
        HStack(spacing: 4) {
            if let icon = item.properties.icon {
                Text(icon)
                    .font(.system(size: 14))
            }
            if let label = item.properties.label {
                Text(label)
                    .font(.system(size: 12))
                    .lineLimit(1)
            }
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 3)
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(4)
    }
}

// MARK: - Item Row View
struct ItemRowView: View {
    let item: SketchyBarItem
    @ObservedObject var viewModel: SketchyBarViewModel
    
    var body: some View {
        HStack {
            // Icon and label
            HStack(spacing: 8) {
                if let icon = item.properties.icon {
                    Text(icon)
                        .font(.system(size: 16))
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.name)
                        .font(.body)
                        .fontWeight(.medium)
                    if let plugin = item.plugin {
                        Text("Plugin: \(plugin.name)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            Spacer()
            
            // Type badge
            Text(item.type.rawValue.capitalized)
                .font(.caption)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(Color.blue.opacity(0.2))
                .cornerRadius(4)
            
            // Position badge
            Text(item.position.rawValue.capitalized)
                .font(.caption)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(Color.green.opacity(0.2))
                .cornerRadius(4)
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
        .contextMenu {
            Button("Edit") {
                // TODO: Edit item
            }
            Button("Duplicate") {
                // TODO: Duplicate item
            }
            Divider()
            Button("Delete", role: .destructive) {
                if let index = viewModel.config.items.firstIndex(where: { $0.id == item.id }) {
                    viewModel.config.items.remove(at: index)
                }
            }
        }
    }
}

// MARK: - Add Item Sheet
struct AddItemSheet: View {
    @ObservedObject var viewModel: SketchyBarViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var selectedItemType = SketchyBarItem.ItemType.item
    @State private var selectedPosition = SketchyBarItem.ItemPosition.left
    @State private var itemName = ""
    @State private var selectedPlugin: Plugin?
    @State private var pluginSearchText = ""
    
    var filteredPlugins: [Plugin] {
        if pluginSearchText.isEmpty {
            PluginRegistry.allPlugins
        } else {
            PluginRegistry.allPlugins.filter { $0.name.localizedCaseInsensitiveContains(pluginSearchText) }
        }
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section("Basic Settings") {
                    TextField("Item Name", text: $itemName)
                    
                    Picker("Type", selection: $selectedItemType) {
                        ForEach(SketchyBarItem.ItemType.allCases, id: \.self) { type in
                            Text(type.rawValue.capitalized).tag(type)
                        }
                    }
                    .pickerStyle(.menu)
                    
                    Picker("Position", selection: $selectedPosition) {
                        ForEach(SketchyBarItem.ItemPosition.allCases, id: \.self) { position in
                            Text(position.rawValue.capitalized).tag(position)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                
                if selectedItemType == .item {
                    Section("Plugin") {
                        Toggle("Use Plugin", isOn: .init(get: { selectedPlugin != nil }, set: { isOn in
                            if !isOn {
                                selectedPlugin = nil
                            }
                        }))
                        
                        if selectedPlugin != nil || true { // Always show plugin selection
                            TextField("Search plugins...", text: $pluginSearchText)
                                .textFieldStyle(.roundedBorder)
                            
                            List(filteredPlugins, id: \.id) { plugin in
                                Button(action: {
                                    selectedPlugin = plugin
                                    if itemName.isEmpty {
                                        itemName = plugin.name
                                    }
                                }) {
                                    VStack(alignment: .leading, spacing: 4) {
                                        HStack {
                                            Text(plugin.name)
                                                .fontWeight(.medium)
                                            Spacer()
                                            Text(plugin.category.rawValue)
                                                .font(.caption)
                                                .padding(.horizontal, 6)
                                                .padding(.vertical, 2)
                                                .background(Color.blue.opacity(0.2))
                                                .cornerRadius(4)
                                        }
                                        
                                        Text(plugin.description)
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                        
                                        HStack {
                                            Text("v\(plugin.version)")
                                                .font(.caption2)
                                                .foregroundColor(.secondary)
                                            Spacer()
                                            Text("by \(plugin.author)")
                                                .font(.caption2)
                                                .foregroundColor(.secondary)
                                        }
                                    }
                                }
                                .buttonStyle(.plain)
                                .background(selectedPlugin?.id == plugin.id ? Color.blue.opacity(0.1) : Color.clear)
                                .cornerRadius(6)
                            }
                            .frame(height: 300)
                        }
                    }
                }
                
                // Basic item properties
                Section("Appearance") {
                    TextField("Icon", text: .init(get: { "" }, set: { _ in }))
                        .overlay(
                            Text("Enter icon or emoji")
                                .foregroundColor(.secondary)
                                .font(.caption),
                            alignment: .leading
                        )
                    
                    TextField("Label", text: .init(get: { "" }, set: { _ in }))
                        .overlay(
                            Text("Static label text")
                                .foregroundColor(.secondary)
                                .font(.caption),
                            alignment: .leading
                        )
                }
            }
            .navigationTitle("Add Item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add") {
                        let newItem = SketchyBarItem(
                            name: itemName.isEmpty ? "New Item" : itemName,
                            type: selectedItemType,
                            position: selectedPosition,
                            properties: ItemProperties(),
                            plugin: selectedPlugin != nil ? PluginReference(
                                name: selectedPlugin!.name,
                                version: selectedPlugin!.version,
                                enabled: true
                            ) : nil
                        )
                        
                        viewModel.addItem(newItem)
                        dismiss()
                    }
                    .disabled(itemName.isEmpty)
                }
            }
        }
        .frame(width: 600, height: 500)
    }
}

// MARK: - Component Palette View
struct ComponentPaletteView: View {
    @ObservedObject var viewModel: SketchyBarViewModel
    
    var body: some View {
        ScrollView {
            LazyVGrid(columns: [
                GridItem(.adaptive(minimum: 200))
            ], spacing: 16) {
                ForEach(Plugin.PluginCategory.allCases, id: \.self) { category in
                    Section(header: Text(category.rawValue)
                        .font(.title2)
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity, alignment: .leading)) {
                        
                        ForEach(PluginRegistry.plugins(in: category)) { plugin in
                            PluginCard(plugin: plugin, viewModel: viewModel)
                        }
                    }
                }
            }
            .padding()
        }
        .navigationTitle("Component Palette")
    }
}

// MARK: - Plugin Card
struct PluginCard: View {
    let plugin: Plugin
    @ObservedObject var viewModel: SketchyBarViewModel
    @State private var isHovered = false
    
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
    }
}

// MARK: - Other Views (Placeholders for now)
struct CodeEditorView: View {
    @ObservedObject var viewModel: SketchyBarViewModel
    
    var body: some View {
        VStack {
            Text("Code Editor")
                .font(.title)
                .padding()
            
            TextEditor(text: .init(get: { viewModel.generateConfigScript() }, set: { _ in }))
                .font(.system(.body, design: .monospaced))
                .padding()
        }
        .navigationTitle("Code Editor")
    }
}

struct ThemeManagerView: View {
    @ObservedObject var viewModel: SketchyBarViewModel
    
    var body: some View {
        Text("Theme Manager")
            .navigationTitle("Themes")
    }
}

struct PluginManagerView: View {
    @ObservedObject var viewModel: SketchyBarViewModel
    
    var body: some View {
        Text("Plugin Manager")
            .navigationTitle("Plugin Manager")
    }
}

struct ExportView: View {
    @ObservedObject var viewModel: SketchyBarViewModel
    @State private var showingFileExporter = false
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Export Configuration")
                .font(.title)
            
            Text("Export your SketchyBar configuration as a bash script that can be run to set up your bar.")
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
            
            Button(action: { showingFileExporter = true }) {
                Label("Export Script", systemImage: "square.and.arrow.up")
            }
            .buttonStyle(.borderedProminent)
            
            // Preview of generated script
            GroupBox("Preview") {
                ScrollView {
                    Text(viewModel.generateConfigScript())
                        .font(.system(.caption, design: .monospaced))
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(height: 300)
            }
        }
        .padding()
        .navigationTitle("Export")
        .fileExporter(
            isPresented: $showingFileExporter,
            document: ConfigurationDocument(text: viewModel.generateConfigScript()),
            contentType: .plainText,
            defaultFilename: "sketchybar_config.sh"
        ) { _ in }
    }
}

// MARK: - File Export Document
struct ConfigurationDocument: FileDocument {
    var text: String
    
    init(text: String) {
        self.text = text
    }
    
    static var readableContentTypes: [UTType] { [.plainText] }
    
    init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents,
              let string = String(data: data, encoding: .utf8) else {
                throw CocoaError(.fileReadCorruptFile)
        }
        self.text = string
    }
    
    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        return FileWrapper(regularFileWithContents: text.data(using: .utf8)!)
    }
}