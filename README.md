# SketchyBarGUI

SketchyBarGUI is a SwiftUI-based graphical user interface for configuring [sketchybar](https://github.com/FelixKratz/SketchyBar), a highly customizable macOS status bar replacement.

## Overview

SketchyBarGUI provides a visual way to:
- Design your macOS menu bar layout
- Configure various system monitors (CPU, memory, battery, etc.)
- Manage plugins for different functionalities
- Export configurations as executable bash scripts
- Customize themes and appearance

## Features

- **Visual Editor**: Drag-and-drop interface to design menu bar items
- **Component Palette**: Library of pre-built plugins for common functionality
- **Code Editor**: View and edit the underlying configuration code
- **Theme Manager**: Support for custom themes
- **Plugin Manager**: Extensible plugin system for various functions
- **Export Functionality**: Generate and export bash configuration scripts

## Requirements

- macOS 13.0 or later
- Xcode 14.0 or later
- sketchybar installed on your system (optional, but recommended)

## Building

1. Clone this repository
2. Open `SketchyBarGUI.xcodeproj` in Xcode
3. Build and run the project

## Usage

Once the application is running, you can:

1. Use the Visual Editor to add and arrange menu bar items
2. Browse the Component Palette for different plugins
3. Configure individual items in the Properties panel
4. Adjust bar-wide settings in the Bar Settings panel
5. Export your configuration using the Export tab

## Architecture

The application is structured as follows:

- `Models/`: Data structures and configuration models
- `Views/`: SwiftUI views for the user interface
- `ViewModels/`: State management and business logic
- `Utils/`: Helper functions and extensions

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Acknowledgments

- [FelixKratz](https://github.com/FelixKratz) for creating sketchybar
- All contributors to the sketchybar ecosystem