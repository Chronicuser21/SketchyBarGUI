import Foundation

class FileManagerHelper: ObservableObject {
    static let shared = FileManagerHelper()
    
    private init() {}
    
    func saveConfigToFile(config: String, fileName: String) -> Result<URL, Error> {
        do {
            let urls = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)
            let documentDirectory = urls[0]
            let fileURL = documentDirectory.appendingPathComponent(fileName)
            
            try config.write(to: fileURL, atomically: true, encoding: .utf8)
            return .success(fileURL)
        } catch {
            return .failure(error)
        }
    }
    
    func loadConfigFromFile(fileURL: URL) -> Result<String, Error> {
        do {
            let config = try String(contentsOf: fileURL, encoding: .utf8)
            return .success(config)
        } catch {
            return .failure(error)
        }
    }
    
    func getConfigFiles() -> [URL] {
        do {
            let urls = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)
            let documentDirectory = urls[0]
            let fileURLs = try FileManager.default.contentsOfDirectory(
                at: documentDirectory,
                includingPropertiesForKeys: [.contentModificationDateKey],
                options: .skipsHiddenFiles
            ).filter { $0.pathExtension == "sh" || $0.lastPathComponent.contains("sketchybar") }
            
            return fileURLs.sorted { url1, url2 in
                guard let date1 = try? url1.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate,
                      let date2 = try? url2.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate else {
                    return url1.lastPathComponent < url2.lastPathComponent
                }
                return date1 > date2
            }
        } catch {
            print("Error getting config files: \(error)")
            return []
        }
    }
    
    func createSketchyBarConfigDirectory() -> URL? {
        do {
            let homeDir = FileManager.default.homeDirectoryForCurrentUser
            let configDir = homeDir.appendingPathComponent(".config/sketchybar")
            
            if !FileManager.default.fileExists(atPath: configDir.path) {
                try FileManager.default.createDirectory(
                    at: configDir,
                    withIntermediateDirectories: true,
                    attributes: nil
                )
            }
            
            return configDir
        } catch {
            print("Error creating sketchybar config directory: \(error)")
            return nil
        }
    }
    
    func exportConfigToSketchyBar(config: String) -> Result<Bool, Error> {
        guard let configDir = createSketchyBarConfigDirectory() else {
            return .failure(NSError(domain: "ConfigError", code: 1, userInfo: [NSLocalizedDescriptionKey: "Could not create config directory"]))
        }
        
        let configFile = configDir.appendingPathComponent("config.sh")
        
        do {
            try config.write(to: configFile, atomically: true, encoding: .utf8)
            return .success(true)
        } catch {
            return .failure(error)
        }
    }
}