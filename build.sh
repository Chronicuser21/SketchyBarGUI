#!/bin/bash

# Build script for SketchyBarGUI

set -e  # Exit immediately if a command exits with a non-zero status

echo "Building SketchyBarGUI..."

# Check if we're on macOS
if [[ "$OSTYPE" != "darwin"* ]]; then
    echo "Error: This application can only be built on macOS."
    exit 1
fi

# Check if Xcode is installed
if ! command -v xcodebuild &> /dev/null; then
    echo "Error: Xcode command line tools are required but not found."
    echo "Please install Xcode or run: xcode-select --install"
    exit 1
fi

# Determine the project directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$SCRIPT_DIR"

echo "Project directory: $PROJECT_DIR"

# Build the application
echo "Building SketchyBarGUI application..."
xcodebuild -project "$PROJECT_DIR/SketchyBarGUI.xcodeproj" \
           -scheme SketchyBarGUI \
           -configuration Release \
           -derivedDataPath "$PROJECT_DIR/build" \
           clean build

echo "Build completed successfully!"

# Path to the built app
APP_PATH="$PROJECT_DIR/build/Build/Products/Release/SketchyBarGUI.app"
echo "Application built at: $APP_PATH"

# Optionally copy to Applications folder
read -p "Do you want to copy the app to Applications folder? (y/n): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    cp -R "$APP_PATH" ~/Applications/
    echo "Application copied to ~/Applications/"
fi

echo "To run the application:"
echo "open ~/Applications/SketchyBarGUI.app  # if copied to Applications"
echo "or"
echo "open '$APP_PATH'"