# Fastlane Configuration

## Setup

1. Install Fastlane
```bash
sudo gem install fastlane -NV
```

2. Navigate to project directory
```bash
cd Bartender
```

3. Initialize Fastlane (creates Fastfile)
```bash
fastlane init
```

## Available Lanes

### Deploy to connected device
```bash
fastlane deploy
```
Builds the app and installs to connected device.

### Run tests
```bash
fastlane test
```
Runs unit tests on iPhone 15 simulator.

### Create archive
```bash
fastlane archive
```
Creates an archive for manual deployment.

## Prerequisites

- Xcode command line tools installed
- Connected iOS device (for deploy lane)
- Proper code signing setup in Xcode

## For GitHub Actions

The `.github/workflows/` directory contains:
- `build-test.yml` - Runs on push/PR for CI/CD
- `testflight.yml` - Releases to TestFlight on tags
