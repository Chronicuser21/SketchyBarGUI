import Foundation
import SwiftUI

// MARK: - Core Data Models
struct SketchyBarConfig: Codable {
    var bar: BarConfiguration
    var items: [SketchyBarItem]
    var defaults: DefaultItemProperties?
    var plugins: [Plugin]
    
    static let `default` = SketchyBarConfig(
        bar: BarConfiguration(
            height: 30,
            position: .top,
            sticky: true,
            shadow: true,
            margin: 5
        ),
        items: [],
        plugins: PluginRegistry.allPlugins
    )
}

struct BarConfiguration: Codable {
    var height: Int
    var position: BarPosition
    var sticky: Bool
    var shadow: Bool
    var margin: Int
    var color: String?
    var font: String?
    var blurRadius: Int?
    
    enum BarPosition: String, Codable, CaseIterable {
        case top = "top"
        case bottom = "bottom"
        case left = "left"
        case right = "right"
    }
}

struct SketchyBarItem: Codable, Identifiable {
    var id = UUID()
    var name: String
    var type: ItemType
    var position: ItemPosition
    var properties: ItemProperties
    var plugin: PluginReference?
    
    enum ItemType: String, Codable, CaseIterable {
        case item = "item"
        case space = "space"
        case bracket = "bracket"
        case alias = "alias"
        case slider = "slider"
        case graph = "graph"
        case popup = "popup"
    }
    
    enum ItemPosition: String, Codable, CaseIterable {
        case left = "left"
        case center = "center"
        case right = "right"
    }
}

struct ItemProperties: Codable {
    var icon: String?
    var label: String?
    var script: String?
    var clickScript: String?
    var updateFreq: Int?
    var color: String?
    var backgroundColor: String?
    var font: String?
    var width: Int?
    var drawing: Bool = true
    var padding: Int?
    
    // Advanced properties
    var iconColor: String?
    var labelColor: String?
    var iconFont: String?
    var labelFont: String?
    var align: String?
    var scrollText: Bool?
    var associatedDisplay: Int?
    var associatedSpace: Int?
}

struct PluginReference: Codable {
    var name: String
    var version: String
    var enabled: Bool
}

// MARK: - Plugin Definitions
struct Plugin: Codable, Identifiable {
    var id = UUID()
    var name: String
    var category: PluginCategory
    var description: String
    var version: String
    var author: String
    var repository: String?
    var dependencies: [String]
    var configuration: PluginConfiguration
    var enabled: Bool = true
    
    enum PluginCategory: String, Codable, CaseIterable {
        case system = "System"
        case windowManagement = "Window Management"
        case media = "Media & Music"
        case communication = "Communication"
        case productivity = "Productivity"
        case financial = "Financial"
        case customization = "Customization"
        case integration = "Integration"
        case network = "Network"
        case audio = "Audio"
    }
}

struct PluginConfiguration: Codable {
    var scriptTemplate: String
    var parameters: [PluginParameter]
    var events: [String]
    var requiredPermissions: [String]
}

struct PluginParameter: Codable, Identifiable {
    var id = UUID()
    var name: String
    var type: ParameterType
    var defaultValue: String?
    var description: String
    var required: Bool = false
    var options: [String]? // For select/enum types
    
    enum ParameterType: String, Codable, CaseIterable {
        case string = "string"
        case integer = "integer"
        case boolean = "boolean"
        case color = "color"
        case file = "file"
        case select = "select"
        case script = "script"
    }
}

// MARK: - Plugin Registry
enum PluginRegistry {
    static let allPlugins: [Plugin] = [
        // System Monitoring
        Plugin(
            name: "Battery Status",
            category: .system,
            description: "Displays current battery percentage and charging status with dynamic icons",
            version: "1.0.0",
            author: "FelixKratz",
            repository: "https://github.com/FelixKratz/SketchyBar",
            dependencies: ["pmset"],
            configuration: PluginConfiguration(
                scriptTemplate: """
                #!/bin/bash
                # Battery plugin
                PERCENTAGE=$(pmset -g batt | grep -Eo '[0-9]{1,3}%' | head -n1)
                CHARGING=$(pmset -g batt | grep 'AC Power')
                
                if [ -n "$CHARGING" ]; then
                    ICON=""
                    COLOR="$GREEN"
                else
                    ICON=""
                    if [ "${PERCENTAGE%?}" -lt 20 ]; then
                        COLOR="$RED"
                    elif [ "${PERCENTAGE%?}" -lt 50 ]; then
                        COLOR="$ORANGE"
                    else
                        COLOR="$WHITE"
                    fi
                fi
                
                sketchybar -m --set "$NAME" icon="$ICON" label="$PERCENTAGE" icon.color="$COLOR"
                """,
                parameters: [
                    PluginParameter(name: "update_freq", type: .integer, defaultValue: "30", description: "Update frequency in seconds"),
                    PluginParameter(name: "low_battery_color", type: .color, defaultValue: "#ff5555", description: "Color for low battery"),
                    PluginParameter(name: "charging_color", type: .color, defaultValue: "#50fa7b", description: "Color when charging")
                ],
                events: ["power_source_change"],
                requiredPermissions: []
            )
        ),
        
        Plugin(
            name: "CPU Monitor",
            category: .system,
            description: "Displays real-time CPU usage with graph visualization",
            version: "1.0.0",
            author: "Community",
            dependencies: ["top"],
            configuration: PluginConfiguration(
                scriptTemplate: """
                #!/bin/bash
                # CPU usage plugin
                CPU_USAGE=$(top -l 1 | grep "CPU usage" | awk '{print $3}' | sed 's/%//')
                sketchybar -m --set "$NAME" label="${CPU_USAGE}%" icon=""
                """,
                parameters: [
                    PluginParameter(name: "update_freq", type: .integer, defaultValue: "2", description: "Update frequency in seconds"),
                    PluginParameter(name: "show_graph", type: .boolean, defaultValue: "true", description: "Show CPU graph")
                ],
                events: [],
                requiredPermissions: []
            )
        ),
        
        Plugin(
            name: "Memory Usage",
            category: .system,
            description: "Shows current memory usage and available memory",
            version: "1.0.0",
            author: "Community",
            dependencies: ["vm_stat"],
            configuration: PluginConfiguration(
                scriptTemplate: """
                #!/bin/bash
                # Memory plugin
                FREE_MEM=$(vm_stat | grep 'Pages free' | awk '{print $3}' | sed 's/\.//')
                INACTIVE_MEM=$(vm_stat | grep 'Pages inactive' | awk '{print $3}' | sed 's/\.//')
                WIRED_MEM=$(vm_stat | grep 'Pages wired down' | awk '{print $4}' | sed 's/\.//')
                ACTIVE_MEM=$(vm_stat | grep 'Pages active' | awk '{print $3}' | sed 's/\.//')
                
                TOTAL_MEM=$((FREE_MEM + INACTIVE_MEM + WIRED_MEM + ACTIVE_MEM))
                USED_MEM=$((WIRED_MEM + ACTIVE_MEM))
                USED_PERCENT=$((USED_MEM * 100 / TOTAL_MEM))
                
                sketchybar -m --set "$NAME" label="${USED_PERCENT}%" icon=""
                """,
                parameters: [
                    PluginParameter(name: "update_freq", type: .integer, defaultValue: "5", description: "Update frequency in seconds")
                ],
                events: [],
                requiredPermissions: []
            )
        ),
        
        // Network
        Plugin(
            name: "WiFi Status",
            category: .network,
            description: "Shows WiFi network name and connection status",
            version: "1.0.0",
            author: "Community",
            dependencies: ["airport"],
            configuration: PluginConfiguration(
                scriptTemplate: """
                #!/bin/bash
                # WiFi plugin
                WIFI_STATUS=$(/System/Library/PrivateFrameworks/Apple80211.framework/Versions/Current/Resources/airport -I | awk -F' SSID: ' '/ SSID: / {print $2}')
                
                if [ -z "$WIFI_STATUS" ]; then
                    ICON="󰖪"
                    LABEL="Offline"
                    COLOR="$RED"
                else
                    ICON="󰖩"
                    LABEL="$WIFI_STATUS"
                    COLOR="$WHITE"
                fi
                
                sketchybar -m --set "$NAME" icon="$ICON" label="$LABEL" icon.color="$COLOR"
                """,
                parameters: [
                    PluginParameter(name: "update_freq", type: .integer, defaultValue: "10", description: "Update frequency in seconds"),
                    PluginParameter(name: "show_ssid", type: .boolean, defaultValue: "true", description: "Show network name")
                ],
                events: [],
                requiredPermissions: []
            )
        ),
        
        // Window Management
        Plugin(
            name: "Window Title",
            category: .windowManagement,
            description: "Displays current focused window title",
            version: "1.0.0",
            author: "FelixKratz",
            dependencies: ["yabai"],
            configuration: PluginConfiguration(
                scriptTemplate: """
                #!/bin/bash
                # Window title plugin
                if [ "$SENDER" = "forced" ]; then
                    sketchybar -m --set "$NAME" drawing=off
                    sleep 5
                    sketchybar -m --set "$NAME" drawing=on
                fi
                
                WINDOW=$(yabai -m query --windows --window | jq -r '.title')
                if [ "${#WINDOW}" -gt 30 ]; then
                    WINDOW="${WINDOW:0:27}..."
                fi
                
                sketchybar -m --set "$NAME" label="$WINDOW"
                """,
                parameters: [
                    PluginParameter(name: "max_length", type: .integer, defaultValue: "30", description: "Maximum title length"),
                    PluginParameter(name: "show_app_icon", type: .boolean, defaultValue: "false", description: "Show application icon")
                ],
                events: ["window_focus", "front_app_switched", "space_change", "title_change"],
                requiredPermissions: ["yabai"]
            )
        ),
        
        Plugin(
            name: "Space Indicator",
            category: .windowManagement,
            description: "Shows current space and window count for each space",
            version: "1.0.0",
            author: "Community",
            dependencies: ["yabai"],
            configuration: PluginConfiguration(
                scriptTemplate: """
                #!/bin/bash
                # Space indicator plugin
                YABAI_SPACES=$(yabai -m query --spaces)
                CURRENT_SPACE=$(yabai -m query --spaces --space | jq '.index')
                
                while IFS= read -r line; do
                    if [ "$(echo "$line" | jq '.index')" -eq "$CURRENT_SPACE" ]; then
                        sketchybar -m --set "space_$line" icon.highlight=true
                    else
                        sketchybar -m --set "space_$line" icon.highlight=false
                    fi
                done <<< "$YABAI_SPACES"
                """,
                parameters: [
                    PluginParameter(name: "show_window_count", type: .boolean, defaultValue: "true", description: "Show number of windows in each space")
                ],
                events: ["space_change", "space_windows_change"],
                requiredPermissions: ["yabai"]
            )
        ),
        
        // Media & Music
        Plugin(
            name: "Music Player",
            category: .media,
            description: "Displays current track information from Music.app/Spotify",
            version: "1.0.0",
            author: "FelixKratz",
            dependencies: ["osascript"],
            configuration: PluginConfiguration(
                scriptTemplate: """
                #!/bin/bash
                # Music plugin for Apple Music
                CURRENT_TRACK=$(osascript -e 'tell application "Music" to get name of current track as string')
                CURRENT_ARTIST=$(osascript -e 'tell application "Music" to get artist of current track as string')
                PLAYER_STATE=$(osascript -e 'tell application "Music" to get player state as string')
                
                if [ "$PLAYER_STATE" = "playing" ]; then
                    ICON="▶"
                elif [ "$PLAYER_STATE" = "paused" ]; then
                    ICON="⏸"
                else
                    ICON="⏹"
                fi
                
                sketchybar -m --set "$NAME" icon="$ICON" label="$CURRENT_ARTIST - $CURRENT_TRACK"
                """,
                parameters: [
                    PluginParameter(name: "max_length", type: .integer, defaultValue: "40", description: "Maximum track title length"),
                    PluginParameter(name: "show_artist", type: .boolean, defaultValue: "true", description: "Show artist name"),
                    PluginParameter(name: "music_app", type: .select, defaultValue: "Music", options: ["Music", "Spotify"], description: "Music application to use")
                ],
                events: ["com.apple.iTunes.playerInfo", "com.spotify.client.PlaybackStateChanged"],
                requiredPermissions: []
            )
        ),
        
        // Audio
        Plugin(
            name: "Volume Control",
            category: .audio,
            description: "Displays current volume level with mute indicator",
            version: "1.0.0",
            author: "Community",
            dependencies: ["osascript"],
            configuration: PluginConfiguration(
                scriptTemplate: """
                #!/bin/bash
                # Volume plugin
                VOLUME=$(osascript -e 'output volume of (get volume settings)')
                MUTED=$(osascript -e 'output muted of (get volume settings)')
                
                if [ "$MUTED" = "true" ]; then
                    ICON="🔇"
                    COLOR="$RED"
                elif [ "$VOLUME" -gt 66 ]; then
                    ICON="🔊"
                    COLOR="$WHITE"
                elif [ "$VOLUME" -gt 33 ]; then
                    ICON="🔉"
                    COLOR="$WHITE"
                else
                    ICON="🔈"
                    COLOR="$WHITE"
                fi
                
                sketchybar -m --set "$NAME" icon="$ICON" label="${VOLUME}%" icon.color="$COLOR"
                """,
                parameters: [
                    PluginParameter(name: "show_slider", type: .boolean, defaultValue: "false", description: "Show volume slider")
                ],
                events: ["volume_change"],
                requiredPermissions: []
            )
        ),
        
        Plugin(
            name: "Microphone Status",
            category: .audio,
            description: "Shows microphone mute status with visual indicator",
            version: "1.0.0",
            author: "Community",
            dependencies: ["osascript"],
            configuration: PluginConfiguration(
                scriptTemplate: """
                #!/bin/bash
                # Microphone plugin
                MIC_STATE=$(osascript -e 'input volume of (get volume settings)')
                
                if [ "$MIC_STATE" -eq 0 ]; then
                    ICON="🎤"
                    COLOR="$RED"
                    LABEL="Muted"
                else
                    ICON="🎙"
                    COLOR="$GREEN"
                    LABEL="Active"
                fi
                
                sketchybar -m --set "$NAME" icon="$ICON" label="$LABEL" icon.color="$COLOR"
                """,
                parameters: [
                    PluginParameter(name: "device_name", type: .string, defaultValue: "Built-in Microphone", description: "Microphone device name")
                ],
                events: [],
                requiredPermissions: []
            )
        ),
        
        // Productivity
        Plugin(
            name: "Calendar Events",
            category: .productivity,
            description: "Shows upcoming calendar events and meetings",
            version: "1.0.0",
            author: "Community",
            dependencies: ["icalBuddy"],
            configuration: PluginConfiguration(
                scriptTemplate: """
                #!/bin/bash
                # Calendar plugin
                if ! command -v icalBuddy &> /dev/null; then
                    sketchybar -m --set "$NAME" label="Install icalBuddy"
                    exit 0
                fi
                
                NEXT_EVENT=$(icalBuddy -np -b -np -nc -iep "title,datetime" eventsToday | head -n1)
                sketchybar -m --set "$NAME" label="$NEXT_EVENT" icon="📅"
                """,
                parameters: [
                    PluginParameter(name: "hours_ahead", type: .integer, defaultValue: "24", description: "Hours ahead to look for events"),
                    PluginParameter(name: "calendar_names", type: .string, defaultValue: "", description: "Specific calendar names (comma-separated)")
                ],
                events: [],
                requiredPermissions: []
            )
        ),
        
        Plugin(
            name: "Pomodoro Timer",
            category: .productivity,
            description: "Pomodoro timer with work/break indicators",
            version: "1.0.0",
            author: "Community",
            dependencies: [],
            configuration: PluginConfiguration(
                scriptTemplate: """
                #!/bin/bash
                # Pomodoro timer plugin
                TIMER_FILE="/tmp/sketchybar_pomodoro"
                
                if [ "$1" = "toggle" ]; then
                    if [ -f "$TIMER_FILE" ]; then
                        rm "$TIMER_FILE"
                        sketchybar -m --set "$NAME" label="Timer Stopped"
                    else
                        echo "$(date +%s)" > "$TIMER_FILE"
                        sketchybar -m --set "$NAME" label="25:00"
                    fi
                elif [ -f "$TIMER_FILE" ]; then
                    START_TIME=$(cat "$TIMER_FILE")
                    CURRENT_TIME=$(date +%s)
                    ELAPSED=$((CURRENT_TIME - START_TIME))
                    REMAINING=$((1500 - ELAPSED))
                    
                    if [ "$REMAINING" -le 0 ]; then
                        rm "$TIMER_FILE"
                        sketchybar -m --set "$NAME" label="Break Time!"
                    else
                        MINUTES=$((REMAINING / 60))
                        SECONDS=$((REMAINING % 60))
                        sketchybar -m --set "$NAME" label="$(printf "%02d:%02d" $MINUTES $SECONDS)"
                    fi
                fi
                """,
                parameters: [
                    PluginParameter(name: "work_duration", type: .integer, defaultValue: "25", description: "Work duration in minutes"),
                    PluginParameter(name: "break_duration", type: .integer, defaultValue: "5", description: "Break duration in minutes")
                ],
                events: [],
                requiredPermissions: []
            )
        ),
        
        // Financial
        Plugin(
            name: "Bitcoin Price",
            category: .financial,
            description: "Shows Bitcoin price with 24hr change",
            version: "1.0.0",
            author: "Community",
            dependencies: ["curl", "jq"],
            configuration: PluginConfiguration(
                scriptTemplate: """
                #!/bin/bash
                # Bitcoin price plugin
                API_URL="https://api.gemini.com/v1/pubticker/btcusd"
                DATA=$(curl -s "$API_URL")
                PRICE=$(echo "$DATA" | jq -r '.last')
                CHANGE=$(echo "$DATA" | jq -r '.change')
                
                if [ "${CHANGE:0:1}" = "-" ]; then
                    COLOR="$RED"
                else
                    COLOR="$GREEN"
                fi
                
                sketchybar -m --set "$NAME" label="BTC: $${PRICE}" icon.color="$COLOR"
                """,
                parameters: [
                    PluginParameter(name: "update_freq", type: .integer, defaultValue: "300", description: "Update frequency in seconds"),
                    PluginParameter(name: "currency", type: .select, defaultValue: "USD", options: ["USD", "EUR", "GBP"], description: "Display currency")
                ],
                events: [],
                requiredPermissions: []
            )
        ),
        
        // Customization
        Plugin(
            name: "Theme Switcher",
            category: .customization,
            description: "Toggle between light and dark appearance",
            version: "1.0.0",
            author: "Community",
            dependencies: ["osascript"],
            configuration: PluginConfiguration(
                scriptTemplate: """
                #!/bin/bash
                # Theme switcher plugin
                CURRENT_THEME=$(osascript -e 'tell application "System Events" to tell appearance preferences to get dark mode')
                
                if [ "$CURRENT_THEME" = "true" ]; then
                    ICON="🌙"
                    LABEL="Dark"
                else
                    ICON="☀️"
                    LABEL="Light"
                fi
                
                sketchybar -m --set "$NAME" icon="$ICON" label="$LABEL"
                """,
                parameters: [
                    PluginParameter(name: "auto_switch", type: .boolean, defaultValue: "false", description: "Auto-switch with time of day")
                ],
                events: [],
                requiredPermissions: []
            )
        ),
        
        // Communication
        Plugin(
            name: "Slack Notifications",
            category: .communication,
            description: "Shows unread Slack message count",
            version: "1.0.0",
            author: "Community",
            dependencies: ["osascript"],
            configuration: PluginConfiguration(
                scriptTemplate: """
                #!/bin/bash
                # Slack notifications plugin
                if ! pgrep -x "Slack" > /dev/null; then
                    sketchybar -m --set "$NAME" drawing=off
                    exit 0
                fi
                
                UNREAD_COUNT=$(osascript -e 'tell application "Slack" to get unreadCount')
                
                if [ "$UNREAD_COUNT" -gt 0 ]; then
                    sketchybar -m --set "$NAME" label="$UNREAD_COUNT" icon="💬" icon.color="$RED"
                else
                    sketchybar -m --set "$NAME" label="" icon="💬" icon.color="$WHITE"
                fi
                """,
                parameters: [
                    PluginParameter(name: "workspace", type: .string, defaultValue: "", description: "Specific Slack workspace")
                ],
                events: [],
                requiredPermissions: []
            )
        ),
        
        // Integration
        Plugin(
            name: "Hammerspoon Control",
            category: .integration,
            description: "Control Hammerspoon automation from the bar",
            version: "1.0.0",
            author: "Community",
            dependencies: ["hs"],
            configuration: PluginConfiguration(
                scriptTemplate: """
                #!/bin/bash
                # Hammerspoon integration plugin
                STATUS=$(osascript -e 'tell application "Hammerspoon" to executeLua code "hs.application.runningApplications()"')
                
                if [ -n "$STATUS" ]; then
                    sketchybar -m --set "$NAME" label="HS Active" icon="🔨" icon.color="$GREEN"
                else
                    sketchybar -m --set "$NAME" label="HS Inactive" icon="🔨" icon.color="$RED"
                fi
                """,
                parameters: [
                    PluginParameter(name: "show_indicators", type: .boolean, defaultValue: "true", description: "Show Hammerspoon indicators")
                ],
                events: [],
                requiredPermissions: []
            )
        ),
        
        Plugin(
            name: "Tmux Status",
            category: .integration,
            description: "Shows current tmux session and git branch",
            version: "1.0.0",
            author: "Community",
            dependencies: ["tmux"],
            configuration: PluginConfiguration(
                scriptTemplate: """
                #!/bin/bash
                # Tmux status plugin
                if [ -n "$TMUX" ]; then
                    SESSION=$(tmux display-message -p '#S')
                    WINDOW=$(tmux display-message -p '#W')
                    sketchybar -m --set "$NAME" label="$SESSION: $WINDOW" icon=""
                else
                    sketchybar -m --set "$NAME" label="No Tmux" icon=""
                fi
                """,
                parameters: [
                    PluginParameter(name: "show_git_branch", type: .boolean, defaultValue: "true", description: "Show git branch in tmux sessions")
                ],
                events: [],
                requiredPermissions: []
            )
        )
    ]
    
    static func plugin(byName name: String) -> Plugin? {
        return allPlugins.first { $0.name == name }
    }
    
    static func plugins(in category: Plugin.PluginCategory) -> [Plugin] {
        return allPlugins.filter { $0.category == category }
    }
}

// MARK: - View Models
class SketchyBarViewModel: ObservableObject {
    @Published var config: SketchyBarConfig = .default
    @Published var selectedPlugin: Plugin?
    @Published var isGeneratingConfig = false
    @Published var generatedConfigScript = ""
    
    func addItem(_ item: SketchyBarItem) {
        config.items.append(item)
    }
    
    func removeItem(at offsets: IndexSet) {
        config.items.remove(atOffsets: offsets)
    }
    
    func moveItem(from source: IndexSet, to destination: Int) {
        config.items.move(fromOffsets: source, toOffset: destination)
    }
    
    func generateConfigScript() -> String {
        var script = "#!/bin/bash\n"
        script += "# Generated by SketchyBar GUI\n\n"
        
        // Bar configuration
        script += "# Bar configuration\n"
        script += "sketchybar --bar height=\(config.bar.height) position=\(config.bar.position.rawValue)"
        if config.bar.sticky { script += " sticky=on" }
        if config.bar.shadow { script += " shadow=on" }
        script += " margin=\(config.bar.margin)\n\n"
        
        // Add items
        for item in config.items {
            script += "# Add \(item.name)\n"
            script += "sketchybar --add \(item.type.rawValue) \(item.name) \(item.position.rawValue)"
            
            if let plugin = item.plugin {
                script += " \\n"
                script += "  --set \(item.name) script=\"$CONFIG_DIR/plugins/\(plugin.name.lowercased().replacingOccurrences(of: " ", with: "_")).sh\""
            }
            
            // Apply properties
            if let icon = item.properties.icon {
                script += " \\n  --set \(item.name) icon=\"\(icon)\""
            }
            if let label = item.properties.label {
                script += " \\n  --set \(item.name) label=\"\(label)\""
            }
            if let updateFreq = item.properties.updateFreq {
                script += " \\n  --set \(item.name) update_freq=\(updateFreq)"
            }
            
            script += "\n\n"
        }
        
        // Subscribe to events
        script += "# Subscribe to events\n"
        for item in config.items {
            if let plugin = item.plugin {
                for event in plugin.configuration.events {
                    script += "sketchybar --subscribe \(item.name) \(event)\n"
                }
            }
        }
        
        return script
    }
    
    func exportConfig(to url: URL) {
        let script = generateConfigScript()
        do {
            try script.write(to: url, atomically: true, encoding: .utf8)
        } catch {
            print("Failed to export config: \(error)")
        }
    }
}

// MARK: - Color Theme
struct ColorTheme: Codable, Identifiable {
    var id = UUID()
    var name: String
    var isDark: Bool
    var colors: [String: String]
    
    static let `default` = ColorTheme(
        name: "Default",
        isDark: true,
        colors: [
            "background": "#1e1e2e",
            "foreground": "#cdd6f4",
            "accent": "#f38ba8",
            "success": "#50fa7b",
            "warning": "#f1fa8c",
            "error": "#ff5555",
            "info": "#8be9fd"
        ]
    )
    
    static let light = ColorTheme(
        name: "Light",
        isDark: false,
        colors: [
            "background": "#ffffff",
            "foreground": "#1e1e2e",
            "accent": "#007aff",
            "success": "#34c759",
            "warning": "#ff9500",
            "error": "#ff3b30",
            "info": "#5ac8fa"
        ]
    )
    
    static let allThemes: [ColorTheme] = [.default, .light]
}