# Quick Deploy to iPhone

## Prerequisites

1. **Xcode 15+** installed on Mac
2. **iPhone paired** with Mac (USB or Wi-Fi)
3. **Developer Mode** enabled on iPhone:
   - Settings → Privacy & Security → Developer Mode → ON
4. **Xcode signed in** to Apple ID (free account works)

## One-Click Deploy

```bash
# Run the full deployment script
./build-and-deploy.sh

# Or use the quick deploy script
./deploy.sh
```

## Manual Deployment (Step by Step)

### 1. Pair Your Device

**Via USB (first time only):**
```bash
# Connect iPhone via USB
# Trust the computer when prompted
xcrun devicectl list devices  # Verify device appears
```

**Via Wi-Fi (after USB pairing):**
```bash
# Open Xcode → Window → Devices and Simulators
# Control-click device → Connect via IP Address
```

### 2. Build the App
```bash
cd Bartender
xcodebuild build \
  -project Bartender.xcodeproj \
  -scheme Bartender \
  -destination 'generic/platform=iOS' \
  -allowProvisioningUpdates
```

### 3. Install to Device
```bash
# Get device ID
DEVICE_ID=$(xcrun devicectl list devices | awk 'NR>1 {print $1}' | head -1)

# Install
xcrun devicectl device install app \
  --device "$DEVICE_ID" \
  ~/Library/Developer/Xcode/DerivedData/.../Bartender.app
```

### 4. Launch
```bash
xcrun devicectl device process launch \
  --device "$DEVICE_ID" \
  com.TPubins.Bartender
```

## Scripts Reference

### `build-and-deploy.sh`
Full-featured deployment script with error handling and progress output.

**Usage:**
```bash
./build-and-deploy.sh              # Deploy to first available device
./build-and-deploy.sh <device-id>  # Deploy to specific device
```

**Features:**
- Checks for device connectivity
- Builds app automatically
- Installs and launches
- Color-coded output
- Detailed error messages

### `deploy.sh`
Quick deploy script for rapid iteration.

**Usage:**
```bash
./deploy.sh          # Quick deploy (uses cached build)
./deploy.sh -r       # Rebuild before deploying
```

## Troubleshooting

### "No devices found"
- Connect iPhone via USB
- Trust the computer
- Wait for pairing to complete

### "Device not paired"
```bash
# List devices
xcrun devicectl list devices

# If device shows but not paired, connect via USB and trust
```

### "Developer Mode not enabled"
- iPhone Settings → Privacy & Security → Developer Mode → ON
- Restart required

### "Failed to install"
- First install may require trust confirmation on iPhone
- Check Settings → General → VPN & Device Management
- Trust the developer certificate

### "App not found"
```bash
# Find built app
find ~/Library/Developer/Xcode/DerivedData -name "Bartender.app" -path "*/Debug-iphoneos/*"
```

## Wireless Deployment Flow

```
1. iPhone connected to same Wi-Fi as Mac
2. Run: ./build-and-deploy.sh
3. Device automatically paired (if not already)
4. App built and installed over network
5. App launched on device
```

## Tips

- **First deployment** takes longer (signing + pairing)
- **Subsequent deploys** are faster (cached build)
- **Use `-r` flag** to force rebuild after code changes
- **Check device list** with `xcrun devicectl list devices`

## CI/CD Alternative

For automated testing on multiple devices, use GitHub Actions:
- `.github/workflows/build-test.yml` - Build and test
- `.github/workflows/testflight.yml` - Release to TestFlight
