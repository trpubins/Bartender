#!/bin/bash
# Quick deploy - uses first available paired device
# Usage: deploy [-r] (rebuild) or just deploy (quick launch)

cd Bartender

# Get device ID
DEVICE_ID=$(xcrun devicectl list devices 2>/dev/null | awk 'NR>1 {print $1}' | head -1)

if [ -z "$DEVICE_ID" ]; then
    echo "No device found. Run 'xcrun devicectl list devices' to see available devices."
    exit 1
fi

# Check if rebuild requested
if [ "$1" == "-r" ] || [ "$1" == "--rebuild" ]; then
    echo "Rebuilding..."
    xcodebuild clean -project Bartender.xcodeproj -scheme Bartender > /dev/null
    xcodebuild build -project Bartender.xcodeproj -scheme Bartender -destination 'generic/platform=iOS' -allowProvisioningUpdates
fi

# Find app path
APP_PATH=$(find ~/Library/Developer/Xcode/DerivedData -name "Bartender.app" -path "*/Debug-iphoneos/*" 2>/dev/null | head -1)

# Install
xcrun devicectl device install app --device "$DEVICE_ID" "$APP_PATH"

# Launch
xcrun devicectl device process launch --device "$DEVICE_ID" com.TPubins.Bartender
