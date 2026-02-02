import SwiftUI

struct ColorPickerView: View {
    @Binding var selectedColor: String
    let onColorSelected: (String) -> Void
    @Environment(\.dismiss) private var dismiss
    
    @State private var color = Color.black
    
    init(selectedColor: String, onColorSelected: @escaping (String) -> Void) {
        self._selectedColor = Binding(
            get: { selectedColor },
            set: { onColorSelected($0) }
        )
        self.onColorSelected = onColorSelected
    }
    
    var body: some View {
        NavigationView {
            VStack {
                ColorPicker("Pick a color", selection: $color)
                    .padding()
                
                Rectangle()
                    .fill(color)
                    .frame(height: 50)
                    .border(Color.secondary, width: 1)
                    .padding()
                
                Text(color.toHex())
                    .font(.system(.body, design: .monospaced))
                    .padding()
                
                Spacer()
            }
            .navigationTitle("Color Picker")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        let hexColor = color.toHex()
                        onColorSelected(hexColor)
                        dismiss()
                    }
                }
            }
        }
        .frame(width: 400, height: 400)
    }
}

extension Color {
    func toHex() -> String {
        let components = self.cgColor?.components
        let r: Double = components?[0] ?? 0.0
        let g: Double = components?[1] ?? 0.0
        let b: Double = components?[2] ?? 0.0
        
        return String(format: "#%02lX%02lX%02lX", lround(r * 255), lround(g * 255), lround(b * 255))
    }
}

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
}