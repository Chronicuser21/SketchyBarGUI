import SwiftUI

struct ThemeManagerView: View {
    @ObservedObject var viewModel: SketchyBarViewModel
    @State private var selectedTheme: ColorTheme = .default
    @State private var customThemeName = ""
    @State private var showingNewThemeDialog = false
    @State private var isEditingCustomColors = false
    @State private var customColors: [String: String] = [:]
    
    var body: some View {
        VStack(spacing: 20) {
            // Theme selection
            HStack {
                Text("Theme Manager")
                    .font(.title)
                    .fontWeight(.bold)
                
                Spacer()
                
                Button(action: { showingNewThemeDialog = true }) {
                    Label("New Theme", systemImage: "plus.circle")
                }
                .buttonStyle(.borderedProminent)
            }
            .padding(.horizontal)
            
            // Theme grid
            ScrollView {
                LazyVGrid(columns: [
                    GridItem(.adaptive(minimum: 250))
                ], spacing: 16) {
                    ForEach(ColorTheme.allThemes + [customTheme].compactMap { $0 }) { theme in
                        ThemeCard(
                            theme: theme,
                            isSelected: selectedTheme.id == theme.id,
                            onSelect: { selectedTheme = theme },
                            onEdit: theme != .default && theme != .light ? { editTheme(theme) } : nil,
                            onDelete: theme != .default && theme != .light ? { deleteTheme(theme) } : nil
                        )
                    }
                }
                .padding()
            }
            
            Divider()
            
            // Color editor
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("Theme Colors")
                        .font(.headline)
                    
                    Spacer()
                    
                    Toggle("Edit Colors", isOn: $isEditingCustomColors)
                }
                
                LazyVGrid(columns: [
                    GridItem(.adaptive(minimum: 200))
                ], spacing: 16) {
                    ForEach(Array(selectedTheme.colors.keys), id: \.self) { colorKey in
                        ColorInputRow(
                            name: colorKey.capitalized.replacingOccurrences(of: "_", with: " "),
                            color: selectedTheme.colors[colorKey] ?? "#000000",
                            isEditing: isEditingCustomColors,
                            onColorChange: { newColor in
                                if isEditingCustomColors {
                                    if selectedTheme.id == customTheme?.id {
                                        customColors[colorKey] = newColor
                                    } else {
                                        // Create custom theme copy
                                        customColors = selectedTheme.colors
                                        customColors[colorKey] = newColor
                                        selectedTheme = customTheme ?? ColorTheme(
                                            name: "Custom",
                                            isDark: selectedTheme.isDark,
                                            colors: customColors
                                        )
                                    }
                                }
                            }
                        )
                    }
                }
            }
            .padding()
        }
        .navigationTitle("Themes")
        .sheet(isPresented: $showingNewThemeDialog) {
            NewThemeDialog(
                themeName: $customThemeName,
                onCreate: { name in
                    // Create new theme
                }
            )
        }
    }
    
    private var customTheme: ColorTheme? {
        if customColors.isEmpty {
            return nil
        }
        return ColorTheme(
            name: "Custom",
            isDark: selectedTheme.isDark,
            colors: customColors
        )
    }
    
    private func editTheme(_ theme: ColorTheme) {
        customColors = theme.colors
        selectedTheme = theme
        isEditingCustomColors = true
    }
    
    private func deleteTheme(_ theme: ColorTheme) {
        // Remove theme from collection
    }
}

struct ThemeCard: View {
    let theme: ColorTheme
    let isSelected: Bool
    let onSelect: () -> Void
    let onEdit: (() -> Void)?
    let onDelete: (() -> Void)?
    
    @State private var isHovered = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Theme preview
            HStack(spacing: 8) {
                ForEach(Array(theme.colors.prefix(4)), id: \.key) { colorKey, colorValue in
                    Rectangle()
                        .fill(Color(hex: colorValue))
                        .frame(width: 30, height: 30)
                        .cornerRadius(4)
                }
            }
            
            // Theme info
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(theme.name)
                        .font(.headline)
                    
                    if theme.isDark {
                        Image(systemName: "moon.fill")
                            .font(.caption)
                    } else {
                        Image(systemName: "sun.max.fill")
                            .font(.caption)
                    }
                }
                
                Text("\(theme.colors.count) colors")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(8)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(isSelected ? Color.accentColor : Color.clear, lineWidth: 2)
        )
        .scaleEffect(isHovered ? 1.02 : 1.0)
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
        .onHover { hovering in
            isHovered = hovering
        }
        .onTapGesture {
            onSelect()
        }
        .contextMenu {
            if let onEdit = onEdit {
                Button("Edit") {
                    onEdit()
                }
            }
            if let onDelete = onDelete {
                Button("Delete", role: .destructive) {
                    onDelete()
                }
            }
        }
    }
}

struct ColorInputRow: View {
    let name: String
    let color: String
    let isEditing: Bool
    let onColorChange: (String) -> Void
    
    @State private var isShowingPicker = false
    @State private var tempColor: String
    
    init(name: String, color: String, isEditing: Bool, onColorChange: @escaping (String) -> Void) {
        self.name = name
        self.color = color
        self.isEditing = isEditing
        self.onColorChange = onColorChange
        self._tempColor = State(initialValue: color)
    }
    
    var body: some View {
        HStack {
            Text(name)
                .font(.body)
            
            Spacer()
            
            HStack(spacing: 8) {
                Rectangle()
                    .fill(Color(hex: color))
                    .frame(width: 30, height: 20)
                    .cornerRadius(4)
                    .border(Color.secondary, width: 1)
                
                if isEditing {
                    TextField("#000000", text: $tempColor)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 100)
                        .onChange(of: tempColor) { newValue in
                            if isValidHex(newValue) {
                                onColorChange(newValue)
                            }
                        }
                    
                    Button(action: { isShowingPicker = true }) {
                        Image(systemName: "eyedropper")
                    }
                    .buttonStyle(.bordered)
                } else {
                    Text(color)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .frame(width: 100, alignment: .leading)
                }
            }
        }
        .sheet(isPresented: $isShowingPicker) {
            ColorPickerView(
                selectedColor: tempColor,
                onColorSelected: { newColor in
                    tempColor = newColor
                    onColorChange(newColor)
                }
            )
        }
    }
    
    private func isValidHex(_ hex: String) -> Bool {
        let pattern = "^#[0-9A-Fa-f]{6}$"
        return hex.range(of: pattern, options: .regularExpression) != nil
    }
}

struct ColorPickerView: NSViewControllerRepresentable {
    let selectedColor: String
    let onColorSelected: (String) -> Void
    
    func makeNSViewController(context: Context) -> NSViewController {
        let controller = NSViewController()
        
        DispatchQueue.main.async {
            let panel = NSColorPanel.shared
            panel.color = Color(hex: selectedColor).nsColor
            panel.isContinuous = true
            panel.target = context.coordinator
            panel.action = #selector(Coordinator.colorChanged(_:))
            panel.makeKeyAndOrderFront(nil)
            
            // Setup window closing handling
            context.coordinator.panel = panel
            context.coordinator.controller = controller
        }
        
        return controller
    }
    
    func updateNSViewController(_ nsViewController: NSViewController, context: Context) {
        // Update if needed
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(onColorSelected: onColorSelected)
    }
    
    class Coordinator: NSObject {
        let onColorSelected: (String) -> Void
        var panel: NSColorPanel?
        var controller: NSViewController?
        
        init(onColorSelected: @escaping (String) -> Void) {
            self.onColorSelected = onColorSelected
        }
        
        @objc func colorChanged(_ sender: NSColorPanel) {
            let color = sender.color
            let hexColor = color.toHex()
            onColorSelected(hexColor)
        }
        
        deinit {
            panel?.close()
        }
    }
}

struct NewThemeDialog: View {
    @Binding var themeName: String
    let onCreate: (String) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var baseTheme: ColorTheme = .default
    @State private var themeType: String = "dark"
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Create New Theme")
                .font(.title2)
                .fontWeight(.bold)
            
            VStack(alignment: .leading, spacing: 16) {
                TextField("Theme Name", text: $themeName)
                    .textFieldStyle(.roundedBorder)
                
                Picker("Base Theme", selection: $baseTheme) {
                    ForEach(ColorTheme.allThemes, id: \.id) { theme in
                        Text(theme.name).tag(theme)
                    }
                }
                .pickerStyle(.menu)
                
                Picker("Theme Type", selection: $themeType) {
                    Text("Dark").tag("dark")
                    Text("Light").tag("light")
                }
                .pickerStyle(.segmented)
            }
            
            HStack {
                Button("Cancel") {
                    dismiss()
                }
                
                Spacer()
                
                Button("Create") {
                    onCreate(themeName.isEmpty ? "Custom Theme" : themeName)
                    dismiss()
                }
                .disabled(themeName.isEmpty)
                .buttonStyle(.borderedProminent)
            }
        }
        .padding(20)
        .frame(width: 400)
    }
}

// MARK: - Color Extensions
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
    
    var nsColor: NSColor {
        #if canImport(AppKit)
        return NSColor(self)
        #else
        return UIColor(self).nsColor
        #endif
    }
}

extension NSColor {
    func toHex() -> String {
        let red = Int(round(redComponent * 0xFF))
        let green = Int(round(greenComponent * 0xFF))
        let blue = Int(round(blueComponent * 0xFF))
        return String(format: "#%02X%02X%02X", red, green, blue)
    }
}