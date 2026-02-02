import SwiftUI

struct EnhancedCodeEditorView: View {
    @ObservedObject var viewModel: SketchyBarViewModel
    @State private var searchText = ""
    @State private var replaceText = ""
    @State private var showingFind = false
    @State private var showingReplace = false
    
    var body: some View {
        VStack(spacing: 0) {
            // Toolbar
            HStack {
                Text("Configuration Script")
                    .font(.headline)
                
                Spacer()
                
                HStack(spacing: 8) {
                    Button(action: { showingFind = true }) {
                        Image(systemName: "magnifyingglass")
                    }
                    .help("Find")
                    
                    Button(action: { 
                        copyToClipboard()
                    }) {
                        Image(systemName: "doc.on.clipboard")
                    }
                    .help("Copy to Clipboard")
                    
                    Button(action: {
                        let script = viewModel.generateConfigScript()
                        NSPasteboard.general.clearContents()
                        NSPasteboard.general.setString(script, forType: .string)
                    }) {
                        Image(systemName: "square.and.arrow.down")
                    }
                    .help("Export Script")
                    
                    Button(action: {
                        applyConfiguration()
                    }) {
                        Image(systemName: "play.fill")
                    }
                    .help("Apply Configuration")
                }
            }
            .padding()
            
            // Find/Replace bar
            if showingFind {
                VStack(spacing: 0) {
                    Divider()
                    HStack {
                        HStack {
                            Image(systemName: "magnifyingglass")
                            TextField("Find", text: $searchText)
                                .textFieldStyle(.roundedBorder)
                            
                            Button("Previous") {
                                // Find previous
                            }
                            .disabled(searchText.isEmpty)
                            
                            Button("Next") {
                                // Find next
                            }
                            .disabled(searchText.isEmpty)
                            
                            Button("Done") {
                                showingFind = false
                                searchText = ""
                            }
                        }
                        
                        if showingReplace {
                            Divider()
                                .frame(height: 20)
                            
                            HStack {
                                Image(systemName: "arrow.left.arrow.right")
                                TextField("Replace", text: $replaceText)
                                    .textFieldStyle(.roundedBorder)
                                
                                Button("Replace") {
                                    // Replace current
                                }
                                .disabled(replaceText.isEmpty)
                                
                                Button("All") {
                                    // Replace all
                                }
                                .disabled(replaceText.isEmpty)
                            }
                        }
                        
                        Spacer()
                        
                        if !showingReplace {
                            Button("Replace") {
                                showingReplace = true
                            }
                        }
                    }
                    .padding()
                    
                    Divider()
                }
            }
            
            // Code editor
            CodeEditorWithSyntax(
                text: .init(get: { viewModel.generateConfigScript() }, set: { _ in }),
                searchText: searchText
            )
        }
        .navigationTitle("Code Editor")
    }
    
    private func copyToClipboard() {
        let script = viewModel.generateConfigScript()
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(script, forType: .string)
    }
    
    private func applyConfiguration() {
        let alert = NSAlert()
        alert.messageText = "Apply Configuration"
        alert.informativeText = "This will apply the generated SketchyBar configuration. Make sure SketchyBar is installed and running."
        alert.alertStyle = .warning
        alert.addButton(withTitle: "Apply")
        alert.addButton(withTitle: "Cancel")
        
        if alert.runModal() == .alertFirstButtonReturn {
            let script = viewModel.generateConfigScript()
            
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

struct CodeEditorWithSyntax: NSViewRepresentable {
    @Binding var text: String
    let searchText: String
    
    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = NSScrollView()
        let textView = NSTextView()
        
        textView.string = text
        textView.font = NSFont.monospacedSystemFont(ofSize: 14, weight: .regular)
        textView.textColor = NSColor.textColor
        textView.backgroundColor = NSColor.textBackgroundColor
        textView.isAutomaticQuoteSubstitutionEnabled = false
        textView.isAutomaticDashSubstitutionEnabled = false
        textView.isRichText = false
        
        textView.delegate = context.coordinator
        
        scrollView.documentView = textView
        scrollView.hasVerticalScroller = true
        scrollView.hasHorizontalScroller = true
        scrollView.autohidesScrollers = false
        
        return scrollView
    }
    
    func updateNSView(_ nsView: NSScrollView, context: Context) {
        guard let textView = nsView.documentView as? NSTextView else { return }
        
        if textView.string != text {
            textView.string = text
            highlightSyntax(in: textView)
        }
        
        if !searchText.isEmpty {
            highlightSearchResults(in: textView, searchText: searchText)
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    private func highlightSyntax(in textView: NSTextView) {
        let text = textView.string
        let range = NSRange(location: 0, length: text.count)
        textView.textStorage?.removeAttribute(.backgroundColor, range: range)
        textView.textStorage?.removeAttribute(.foregroundColor, range: range)
        
        // Highlight comments
        let commentPattern = #"#.*"#
        highlightPattern(in: textView, pattern: commentPattern, color: NSColor.systemGreen)
        
        // Highlight strings
        let stringPattern = #""[^"]*""#
        highlightPattern(in: textView, pattern: stringPattern, color: NSColor.systemTeal)
        
        // Highlight commands
        let commandPattern = #"sketchybar\s+-[a-z-]+"#
        highlightPattern(in: textView, pattern: commandPattern, color: NSColor.systemBlue)
        
        // Highlight options
        let optionPattern = #"--[a-z-]+"#
        highlightPattern(in: textView, pattern: optionPattern, color: NSColor.systemPurple)
    }
    
    private func highlightPattern(in textView: NSTextView, pattern: String, color: NSColor) {
        guard let text = textView.string as NSString? else { return }
        
        let regex = try? NSRegularExpression(pattern: pattern, options: [])
        let range = NSRange(location: 0, length: text.length)
        
        regex?.enumerateMatches(in: text as String, options: [], range: range) { match, _, _ in
            if let matchRange = match?.range {
                textView.textStorage?.addAttribute(.foregroundColor, value: color, range: matchRange)
            }
        }
    }
    
    private func highlightSearchResults(in textView: NSTextView, searchText: String) {
        guard let text = textView.string as NSString? else { return }
        
        let range = NSRange(location: 0, length: text.length)
        let searchRange = text.range(of: searchText, options: .caseInsensitive)
        
        if let searchRange = searchRange {
            textView.textStorage?.addAttribute(.backgroundColor, value: NSColor.systemYellow, range: searchRange)
        }
    }
    
    class Coordinator: NSObject, NSTextViewDelegate {
        let parent: CodeEditorWithSyntax
        
        init(_ parent: CodeEditorWithSyntax) {
            self.parent = parent
        }
        
        func textDidChange(_ notification: Notification) {
            guard let textView = notification.object as? NSTextView else { return }
            parent.text = textView.string
        }
    }
}