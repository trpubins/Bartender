# Testing the Bartender App on iPhone

## Quick Test (No CI/CD needed)

### Method 1: Direct Xcode Deployment (Recommended for Development)

1. **Connect your iPhone**
   - Use a USB cable to connect your iPhone to your Mac
   - Unlock your iPhone and trust the connection

2. **Open Xcode Project**
   ```bash
   open Bartender.xcodeproj
   ```

3. **Select Your Device**
   - In Xcode toolbar, select your iPhone from the device list
   - The list shows both simulators and connected devices

4. **Build and Run**
   - Press `Cmd + R` or click the Run button
   - Xcode will build and install the app on your device

5. **Trust the Certificate**
   - On iPhone: Settings → General → VPN & Device Management
   - Find "Apple Development: [Your Name]" and trust it

### Method 2: Ad Hoc Distribution

1. **Archive the App**
   - In Xcode: Product → Archive
   - Window → Organizer → Distribute App

2. **Choose Distribution Method**
   - Ad Hoc: Distribute to specific devices (requires device UDIDs)
   - App Store: For public distribution
   - Development: For testing with Xcode

## Automated Testing with GitHub Actions

### Build Workflow
- Automatically runs on push to `main`/`init` branches
- Builds the project and uploads artifacts
- Runs unit tests on simulator

### TestFlight Workflow
- Triggered by version tags (e.g., `v1.0.0`)
- Builds release version
- Uploads to TestFlight for beta testing

**Setup Requirements:**
1. **GitHub Secrets** (Settings → Secrets and variables → Actions):
   - `CERTIFICATE_P12` - Base64 encoded signing certificate
   - `P12_PASSWORD` - Certificate password
   - `PROVISIONING_PROFILE` - Base64 encoded provisioning profile
   - `APP_STORE_CONNECT_API_KEY` - API key for App Store Connect

2. **App Store Connect Setup**:
   - Create app record in App Store Connect
   - Configure bundle ID: `TPubins.Bartender`
   - Add test users for TestFlight

## Quick Test Without Xcode

### Using GitHub Actions Artifacts
1. Check the "Actions" tab on GitHub
2. Find a recent workflow run
3. Download the "build-artifacts" artifact
4. Extract and install via Finder/ Xcode

### Using Diawi (Third-party)
1. Upload IPA file to diawi.com
2. Scan QR code with iPhone to install
3. Trust certificate in Settings

## Troubleshooting

**"Trust this computer?"** - Unlock iPhone and tap "Trust"

**"Cannot install app"** - Check certificate trust in iPhone Settings

**Build fails with signing errors** - Ensure team ID is set in Xcode project settings

## Recommended Testing Flow

1. **Local Development**: Use Xcode direct deployment
2. **Team Testing**: Use TestFlight for wider testing
3. **CI/CD**: Let GitHub Actions handle builds and testing
