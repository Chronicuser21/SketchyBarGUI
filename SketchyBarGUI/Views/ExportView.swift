import SwiftUI

struct ExportView: View {
    @ObservedObject var viewModel: SketchyBarViewModel
    @State private var showingFileExporter = false
    @State private var showingApplyAlert = false
    @State private var selectedExportFormat = ExportFormat.bash
    @State private var includeComments = true
    @State private var minimizeOutput = false
    
    enum ExportFormat: String, CaseIterable {
        case bash = "Bash Script"
        case json = "JSON Config"
        case yaml = "YAML Config"
        case lua = "Lua Script"
    }
    
    var body: some View {
        VStack(spacing: 24) {
            // Header
            VStack(spacing: 8) {
                Text("Export Configuration")
                    .font(.title)
                    .fontWeight(.bold)
                
                Text("Export your SketchyBar configuration in various formats")
                    .font(.body)
                    .foregroundColor(.secondary)
            }
            
            // Export options
            GroupBox("Export Settings") {
                VStack(alignment: .leading, spacing: 16) {
                    // Format selection
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Format")
                            .font(.subheadline)
                            .fontWeight(.medium)
                        
                        Picker("Export Format", selection: $selectedExportFormat) {
                            ForEach(ExportFormat.allCases, id: \.self) { format in
                                Text(format.rawValue).tag(format)
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                    
                    // Additional options
                    VStack(alignment: .leading, spacing: 12) {
                        Toggle("Include comments", isOn: $includeComments)
                        Toggle("Minimize output", isOn: $minimizeOutput)
                    }
                }
                .padding()
            }
            
            // Preview
            GroupBox("Preview") {
                ScrollView {
                    Text(getFormattedOutput())
                        .font(.system(.caption, design: .monospaced))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .textSelection(.enabled)
                }
                .frame(height: 300)
                .background(Color(NSColor.textBackgroundColor))
                .cornerRadius(6)
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(Color.secondary, lineWidth: 1)
                )
            }
            
            // Statistics
            HStack(spacing: 32) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Items")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("\(viewModel.config.items.count)")
                        .font(.title2)
                        .fontWeight(.semibold)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Plugins")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("\(viewModel.config.items.filter { $0.plugin != nil }.count)")
                        .font(.title2)
                        .fontWeight(.semibold)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Events")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("\(viewModel.config.items.flatMap { item in
                        item.plugin?.configuration.events ?? []
                    }.count)")
                        .font(.title2)
                        .fontWeight(.semibold)
                }
                
                Spacer()
            }
            .padding()
            .background(Color(NSColor.controlBackgroundColor))
            .cornerRadius(8)
            
            // Actions
            HStack(spacing: 16) {
                Button(action: { copyToClipboard() }) {
                    Label("Copy to Clipboard", systemImage: "doc.on.clipboard")
                }
                
                Spacer()
                
                Button(action: { showingApplyAlert = true }) {
                    Label("Apply Configuration", systemImage: "play.fill")
                }
                .buttonStyle(.bordered)
                
                Button(action: { showingFileExporter = true }) {
                    Label("Export File", systemImage: "square.and.arrow.up")
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding()
        .navigationTitle("Export")
        .fileExporter(
            isPresented: $showingFileExporter,
            document: ConfigurationDocument(text: getFormattedOutput()),
            contentType: .plainText,
            defaultFilename: getExportFileName()
        ) { result in
            switch result {
            case .success(let url):
                print("File exported to: \(url)")
            case .failure(let error):
                print("Export failed: \(error)")
            }
        }
        .alert("Apply Configuration", isPresented: $showingApplyAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Apply") {
                applyConfiguration()
            }
            .buttonStyle(.borderedProminent)
        } message: {
            Text("This will apply the exported configuration to SketchyBar. Make sure SketchyBar is installed and running.")
        }
    }
    
    private func getFormattedOutput() -> String {
        switch selectedExportFormat {
        case .bash:
            return generateBashScript()
        case .json:
            return generateJSONConfig()
        case .yaml:
            return generateYAMLConfig()
        case .lua:
            return generateLuaScript()
        }
    }
    
    private func generateBashScript() -> String {
        var script = ""
        
        if includeComments {
            script += "#!/bin/bash\n"
            script += "# SketchyBar Configuration\n"
            script += "# Generated by SketchyBar GUI\n"
            script += "# Date: \(DateFormatter.short.string(from: Date()))\n\n"
        }
        
        script += "# Bar configuration\n"
        script += "sketchybar --bar height=\(viewModel.config.bar.height) position=\(viewModel.config.bar.position.rawValue)"
        if viewModel.config.bar.sticky { script += " sticky=on" }
        if viewModel.config.bar.shadow { script += " shadow=on" }
        script += " margin=\(viewModel.config.bar.margin)\n\n"
        
        script += "# Clear existing configuration\n"
        script += "sketchybar --query bar | xargs -I {} sketchybar --remove {}\n\n"
        
        if !minimizeOutput {
            script += "# Add items\n"
        }
        
        for item in viewModel.config.items {
            script += "sketchybar --add \(item.type.rawValue) \(item.name) \(item.position.rawValue)"
            
            if let plugin = item.plugin {
                script += " \\\n"
                script += "  --set \(item.name) script=\"$CONFIG_DIR/plugins/\(plugin.name.lowercased().replacingOccurrences(of: " ", with: "_")).sh\""
            }
            
            // Apply properties
            if !minimizeOutput {
                let properties = item.properties
                if let icon = properties.icon, includeComments {
                    script += " \\\n  # Icon and label"
                }
                if let icon = properties.icon {
                    script += " \\\n  --set \(item.name) icon=\"\(icon)\""
                }
                if let label = properties.label {
                    script += " \\\n  --set \(item.name) label=\"\(label)\""
                }
                if let updateFreq = properties.updateFreq {
                    script += " \\\n  --set \(item.name) update_freq=\(updateFreq)"
                }
                if let color = properties.color {
                    script += " \\\n  --set \(item.name) color=\"\(color)\""
                }
            } else {
                script += " --set \(item.name)"
                if let icon = properties.icon {
                    script += " icon=\"\(icon)\""
                }
                if let label = properties.label {
                    script += " label=\"\(label)\""
                }
                if let updateFreq = properties.updateFreq {
                    script += " update_freq=\(updateFreq)"
                }
            }
            
            script += "\n\n"
        }
        
        if !minimizeOutput && includeComments {
            script += "# Subscribe to events\n"
        }
        
        var hasEvents = false
        for item in viewModel.config.items {
            if let plugin = item.plugin, !plugin.configuration.events.isEmpty {
                hasEvents = true
                break
            }
        }
        
        if hasEvents {
            for item in viewModel.config.items {
                if let plugin = item.plugin {
                    for event in plugin.configuration.events {
                        script += "sketchybar --subscribe \(item.name) \(event)\n"
                    }
                }
            }
            script += "\n"
        }
        
        if includeComments {
            script += "# Apply configuration\n"
        }
        script += "sketchybar --reload\n"
        
        return script
    }
    
    private func generateJSONConfig() -> String {
        // This would generate a JSON representation
        return """
        {
          "bar": {
            "height": \(viewModel.config.bar.height),
            "position": "\(viewModel.config.bar.position.rawValue)",
            "sticky": \(viewModel.config.bar.sticky),
            "shadow": \(viewModel.config.bar.shadow),
            "margin": \(viewModel.config.bar.margin)
          },
          "items": [
        \(viewModel.config.items.map { item in
            """
            {
              "name": "\(item.name)",
              "type": "\(item.type.rawValue)",
              "position": "\(item.position.rawValue)",
              "properties": {
        \(item.properties.icon != nil ? "\"icon\": \"\(item.properties.icon!)\"," : "")
        \(item.properties.label != nil ? "\"label\": \"\(item.properties.label!)\"," : "")
        \(item.properties.updateFreq != nil ? "\"update_freq\": \(item.properties.updateFreq!)," : "")
                "drawing": \(item.properties.drawing)
              }
            }"""
        }.joined(separator: ",\n"))
          ]
        }
        """
    }
    
    private func generateYAMLConfig() -> String {
        // This would generate a YAML representation
        return """
        bar:
          height: \(viewModel.config.bar.height)
          position: \(viewModel.config.bar.position.rawValue)
          sticky: \(viewModel.config.bar.sticky)
          shadow: \(viewModel.config.bar.shadow)
          margin: \(viewModel.config.bar.margin)
        
        items:
        \(viewModel.config.items.map { item in
            """
          - name: \(item.name)
            type: \(item.type.rawValue)
            position: \(item.position.rawValue)
            properties:
        \(item.properties.icon != nil ? "    icon: \(item.properties.icon!)" : "")
        \(item.properties.label != nil ? "    label: \(item.properties.label!)" : "")
        \(item.properties.updateFreq != nil ? "    update_freq: \(item.properties.updateFreq!)" : "")
              drawing: \(item.properties.drawing)"""
        }.joined(separator: "\n"))
        """
    }
    
    private func generateLuaScript() -> String {
        if includeComments {
            return """
            -- SketchyBar Configuration
            -- Generated by SketchyBar GUI
            -- Date: \(DateFormatter.short.string(from: Date()))
            
            require('hs.sketchybar')
            
            -- Bar configuration
            hs.sketchybar({
                height = \(viewModel.config.bar.height),
                position = '\(viewModel.config.bar.position.rawValue)',
                sticky = \(viewModel.config.bar.sticky),
                shadow = \(viewModel.config.bar.shadow),
                margin = \(viewModel.config.bar.margin)
            })
            
            -- Add items
        \(viewModel.config.items.map { item in
            """
            hs.sketchybar({
                name = '\(item.name)',
                type = '\(item.type.rawValue)',
                position = '\(item.position.rawValue)',
                \(item.properties.icon != nil ? "icon = '\(item.properties.icon!)'," : "")
                \(item.properties.label != nil ? "label = '\(item.properties.label!)'," : "")
                \(item.properties.updateFreq != nil ? "update_freq = \(item.properties.updateFreq!)," : "")
                drawing = \(item.properties.drawing)
            })"""
        }.joined(separator: "\n\n"))
            
            -- Subscribe to events
        \(viewModel.config.items.compactMap { item in
            guard let plugin = item.plugin, !plugin.configuration.events.isEmpty else { return nil }
            return plugin.configuration.events.map { event in
                "hs.sketchybar.subscribe('\(item.name)', '\(event)')"
            }.joined(separator: "\n")
        }.joined(separator: "\n"))
            """
        } else {
            return """
            require('hs.sketchybar')
            
            hs.sketchybar({
                height = \(viewModel.config.bar.height),
                position = '\(viewModel.config.bar.position.rawValue)',
                sticky = \(viewModel.config.bar.sticky),
                shadow = \(viewModel.config.bar.shadow),
                margin = \(viewModel.config.bar.margin)
            })
        \(viewModel.config.items.map { item in
            """
            hs.sketchybar({
                name = '\(item.name)',
                type = '\(item.type.rawValue)',
                position = '\(item.position.rawValue)',
                \(item.properties.icon != nil ? "icon = '\(item.properties.icon!)'," : "")
                \(item.properties.label != nil ? "label = '\(item.properties.label!)'," : "")
                \(item.properties.updateFreq != nil ? "update_freq = \(item.properties.updateFreq!)," : "")
                drawing = \(item.properties.drawing)
            })"""
        }.joined(separator: "\n\n"))
            """
        }
    }
    
    private func getExportFileName() -> String {
        switch selectedExportFormat {
        case .bash:
            return "sketchybar_config.sh"
        case .json:
            return "sketchybar_config.json"
        case .yaml:
            return "sketchybar_config.yaml"
        case .lua:
            return "sketchybar_config.lua"
        }
    }
    
    private func copyToClipboard() {
        let output = getFormattedOutput()
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(output, forType: .string)
        
        // Show success notification
        let alert = NSAlert()
        alert.messageText = "Copied to Clipboard"
        alert.informativeText = "Configuration has been copied to clipboard."
        alert.alertStyle = .informational
        alert.addButton(withTitle: "OK")
        alert.runModal()
    }
    
    private func applyConfiguration() {
        let script = generateBashScript()
        
        do {
            try shell(script)
            
            let successAlert = NSAlert()
            successAlert.messageText = "Configuration Applied"
            successAlert.informativeText = "The configuration has been applied to SketchyBar."
            successAlert.alertStyle = .informational
            successAlert.addButton(withTitle: "OK")
            successAlert.runModal()
        } catch {
            let errorAlert = NSAlert()
            errorAlert.messageText = "Error Applying Configuration"
            errorAlert.informativeText = "Failed to apply configuration: \(error.localizedDescription)"
            errorAlert.alertStyle = .critical
            errorAlert.addButton(withTitle: "OK")
            errorAlert.runModal()
        }
    }
    
    private func shell(_ command: String) throws {
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/bin/bash")
        task.arguments = ["-c", command]
        
        let pipe = Pipe()
        task.standardOutput = pipe
        task.standardError = pipe
        
        try task.run()
        task.waitUntilExit()
        
        if task.terminationStatus != 0 {
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            let output = String(data: data, encoding: .utf8) ?? "Unknown error"
            throw NSError(domain: "ShellError", code: task.terminationStatus, userInfo: [NSLocalizedDescriptionKey: output])
        }
    }
}

// MARK: - Extensions
extension DateFormatter {
    static let short: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        return formatter
    }()
}