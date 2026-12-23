#!/bin/bash
#
# build-and-deploy.sh
# Build, install, and launch Bartender app on connected iPhone
#
# Usage: ./build-and-deploy.sh [device-id]
#
# Requirements:
# - Xcode 15+ installed
# - iPhone paired with Mac (USB or Wi-Fi)
# - Developer Mode enabled on iPhone
# - Xcode signed in to Apple ID
#

set -e

echo "=== Bartender Build and Deploy ==="
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Project settings
PROJECT_DIR="Bartender"
PROJECT_FILE="Bartender.xcodeproj"
SCHEME="Bartender"
BUNDLE_ID="com.TPubins.Bartender"

# Check if xcrun devicectl is available
if ! command -v xcrun &> /dev/null; then
    echo -e "${RED}Error: xcrun not found. Please install Xcode.${NC}"
    exit 1
fi

# Check if devicectl supports device commands
if ! xcrun devicectl list devices &> /dev/null; then
    echo -e "${RED}Error: devicectl not available. Please use Xcode 15+ with iOS 17+ device.${NC}"
    echo ""
    echo "Alternative: Use xcodebuild to build and install via Xcode UI"
    exit 1
fi

# Get device list
echo "=== Checking for connected devices ==="
DEVICES=$(xcrun devicectl list devices 2>&1)

if [ -z "$DEVICES" ] || echo "$DEVICES" | grep -q "No devices"; then
    echo -e "${YELLOW}No devices found. Please connect your iPhone or pair over Wi-Fi.${NC}"
    echo ""
    echo "To pair over Wi-Fi:"
    echo "1. Connect iPhone via USB first"
    echo "2. Open Xcode → Window → Devices and Simulators"
    echo "3. Control-click device → 'Connect via IP Address'"
    echo ""
    echo "Or connect via USB and trust the computer."
    exit 1
fi

# Parse device list
echo "$DEVICES"

# Extract device ID from devicectl output
# The output format is:
# IDENTIFIER      NAME            PLATFORM    CONNECTION    STATE
# ABC123...       My iPhone       iOS         wired         connected (paired)

if [ -n "$1" ]; then
    # Use provided device ID
    DEVICE_ID="$1"
    echo ""
    echo "Using provided device ID: $DEVICE_ID"
else
    # Find device ID (first available device)
    DEVICE_ID=$(echo "$DEVICES" | awk 'NR>1 && /paired/ {print $1}' | head -1)
    
    if [ -z "$DEVICE_ID" ]; then
        echo ""
        echo -e "${RED}Could not find a paired device. Please pair your device first.${NC}"
        exit 1
    fi
fi

echo ""
echo "=== Building for device ==="
echo "Device ID: $DEVICE_ID"

# Build the app for iOS device
cd "$PROJECT_DIR"

# Clean previous builds
echo "Cleaning..."
xcodebuild clean -project "$PROJECT_FILE" -scheme "$SCHEME" > /dev/null

# Build for device (generic platform)
echo "Building..."
xcodebuild build \
    -project "$PROJECT_FILE" \
    -scheme "$SCHEME" \
    -destination "generic/platform=iOS" \
    -allowProvisioningUpdates \
    -configuration Debug

if [ $? -ne 0 ]; then
    echo -e "${RED}Build failed!${NC}"
    exit 1
fi

echo -e "${GREEN}Build succeeded!${NC}"

# Find the built app
echo ""
echo "=== Locating built app ==="

# Get build settings to find the app path
BUILD_SETTINGS=$(xcodebuild -project "$PROJECT_FILE" -scheme "$SCHEME" -showBuildSettings 2>/dev/null)

TARGET_BUILD_DIR=$(echo "$BUILD_SETTINGS" | awk -F' = ' '/TARGET_BUILD_DIR =/ {print $2}')
FULL_PRODUCT_NAME=$(echo "$BUILD_SETTINGS" | awk -F' = ' '/FULL_PRODUCT_NAME =/ {print $2}')

APP_PATH="$TARGET_BUILD_DIR/$FULL_PRODUCT_NAME"

if [ ! -d "$APP_PATH" ]; then
    echo -e "${RED}App not found at: $APP_PATH${NC}"
    echo "Searching for app in DerivedData..."
    APP_PATH=$(find ~/Library/Developer/Xcode/DerivedData -name "Bartender.app" -path "*/Debug-iphoneos/*" 2>/dev/null | head -1)
    
    if [ -z "$APP_PATH" ]; then
        echo -e "${RED}Could not find the built app. Please check the build output.${NC}"
        exit 1
    fi
fi

echo "App found at: $APP_PATH"
echo "Bundle ID: $BUNDLE_ID"

# Install to device
echo ""
echo "=== Installing to device ==="
echo "This may prompt for device trust if not already paired."

xcrun devicectl device install app \
    --device "$DEVICE_ID" \
    "$APP_PATH"

if [ $? -ne 0 ]; then
    echo -e "${RED}Installation failed!${NC}"
    echo ""
    echo "Common issues:"
    echo "- Device not paired or disconnected"
    echo "- Developer Mode not enabled on iPhone"
    echo "- First install may require trust confirmation on iPhone"
    exit 1
fi

echo -e "${GREEN}Installation successful!${NC}"

# Launch the app
echo ""
echo "=== Launching app on device ==="
xcrun devicectl device process launch \
    --device "$DEVICE_ID" \
    "$BUNDLE_ID"

if [ $? -eq 0 ]; then
    echo -e "${GREEN}App launched successfully!${NC}"
    echo ""
    echo "=== Summary ==="
    echo "Device ID: $DEVICE_ID"
    echo "App: $APP_PATH"
    echo "Bundle ID: $BUNDLE_ID"
    echo ""
    echo "To run again, use: ./build-and-deploy.sh"
    echo "To specify device: ./build-and-deploy.sh <device-id>"
else
    echo -e "${RED}Launch failed, but app is installed.${NC}"
    echo "Please launch manually on the device."
fi
