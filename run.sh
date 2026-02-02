#!/bin/bash

# Simple script to run SketchyBarGUI after building

set -e

echo "Running SketchyBarGUI..."

# Determine the project directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$SCRIPT_DIR"

# Check if the app exists in the build directory
APP_PATH="$PROJECT_DIR/build/Build/Products/Release/SketchyBarGUI.app"

if [ ! -d "$APP_PATH" ]; then
    echo "Application not found in build directory."
    echo "Attempting to build the application first..."
    ./build.sh
    
    # Check again after building
    if [ ! -d "$APP_PATH" ]; then
        echo "Build failed. Application not found."
        exit 1
    fi
fi

echo "Found application at: $APP_PATH"
echo "Launching SketchyBarGUI..."

open "$APP_PATH"
echo "SketchyBarGUI launched successfully!"