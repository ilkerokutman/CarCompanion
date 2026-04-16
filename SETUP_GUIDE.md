# Heater Companion - Setup Guide

This guide will help you set up and test the Heater Companion app on both Android Auto and CarPlay.

## Prerequisites

### For Android Auto
- Android device running Android 6.0 or higher
- Android Auto app installed
- Desktop Head Unit (DHU) for testing without a car

### For CarPlay
- iPhone running iOS 14.0 or higher
- Xcode 14.0 or higher
- CarPlay Simulator in Xcode

## Installation

### 1. Install Dependencies

```bash
flutter pub get
```

### 2. Android Setup

#### Configure Android Auto Testing

1. **Install Desktop Head Unit (DHU)**:
   ```bash
   # Download Android Auto Desktop Head Unit from Android Studio SDK Manager
   # Or use the command line:
   sdkmanager "extras;google;auto"
   ```

2. **Enable Developer Mode on Android Device**:
   - Open Android Auto app
   - Tap the hamburger menu
   - Scroll to "About"
   - Tap "About Android Auto" 10 times
   - Developer settings will appear in the menu

3. **Enable Unknown Sources**:
   - In Android Auto Developer settings
   - Enable "Unknown sources"

4. **Run the App**:
   ```bash
   flutter run
   ```

5. **Test with DHU**:
   ```bash
   # Start DHU (adjust path to your SDK location)
   ~/Library/Android/sdk/extras/google/auto/desktop-head-unit
   ```

### 3. iOS/CarPlay Setup

#### Configure Xcode Project

1. **Open iOS project in Xcode**:
   ```bash
   open ios/Runner.xcworkspace
   ```

2. **Add CarPlay Capability**:
   - Select the Runner target
   - Go to "Signing & Capabilities"
   - Click "+ Capability"
   - Add "CarPlay"
   - Select "Audio" and "Communication" templates

3. **Configure Signing**:
   - Select your development team
   - Ensure automatic signing is enabled

4. **Update Bridging Header** (if needed):
   - Create `ios/Runner/Runner-Bridging-Header.h` if it doesn't exist
   - Add: `#import "GeneratedPluginRegistrant.h"`

5. **Run the App**:
   ```bash
   flutter run -d <your-iphone-device-id>
   ```

6. **Test with CarPlay Simulator**:
   - In Xcode, go to `I/O > External Displays > CarPlay`
   - The CarPlay interface will appear in a separate window

## Features

### Mobile App
- **Power Control**: Toggle heater on/off with visual feedback
- **Temperature Display**: Large, easy-to-read current temperature
- **Temperature Control**: Adjust target temperature in 0.5°C increments
- **Status Indicator**: Shows heating, cooling, or maintaining status
- **Glow Effect**: Visual feedback when heater is active

### Android Auto Interface
- **Status Display**: Shows heater on/off state
- **Temperature Readings**: Current and target temperature
- **Simple Controls**: 
  - Power toggle
  - Temperature increase/decrease buttons
  - Refresh button

### CarPlay Interface
- **Information Template**: Clean display of heater status
- **Temperature Info**: Current and target temperature
- **Control Buttons**:
  - Power toggle
  - Temperature adjustment (when heater is on)

## Testing the Integration

### Test Scenario 1: Basic Control
1. Launch the mobile app
2. Toggle the heater on
3. Adjust the target temperature
4. Observe the current temperature gradually approaching the target

### Test Scenario 2: Android Auto Sync
1. Connect your Android device to DHU
2. Open the Heater Companion app in Android Auto
3. Make changes in the mobile app
4. Observe the Android Auto interface updating in real-time

### Test Scenario 3: CarPlay Sync
1. Connect to CarPlay Simulator
2. Open the Heater Companion app
3. Toggle power or adjust temperature from CarPlay
4. Observe changes reflected in the mobile app

## Architecture

### State Management
- `HvacDevice`: Central state manager using `ChangeNotifier`
- Simulates temperature changes based on target temperature
- Notifies all listeners (UI and car interfaces) of state changes

### Communication Bridge
- `CarBridge`: Manages `MethodChannel` communication
- Syncs state changes to native platforms
- Handles commands from car interfaces

### Method Channel API

#### Flutter → Native
- `syncStatus`: Sends current state to car interface
  ```dart
  {
    'isOn': bool,
    'targetTemperature': double,
    'currentTemperature': double
  }
  ```

#### Native → Flutter
- `togglePower`: Toggle heater on/off
- `adjustTemp`: Adjust temperature by delta
  ```dart
  {'delta': double}
  ```
- `getStatus`: Request current status

## Troubleshooting

### Android Auto Issues

**App doesn't appear in Android Auto**:
- Ensure "Unknown sources" is enabled in Android Auto developer settings
- Check that the service is properly declared in AndroidManifest.xml
- Verify the app is installed and running on the device

**DHU connection fails**:
- Check USB debugging is enabled
- Try restarting adb: `adb kill-server && adb start-server`
- Ensure only one device is connected

### CarPlay Issues

**CarPlay doesn't connect**:
- Verify CarPlay capability is added in Xcode
- Check that Runner.entitlements is included in build
- Ensure Info.plist has UIBackgroundModes with "audio"

**App doesn't appear in CarPlay**:
- CarPlay requires specific entitlements from Apple
- For production, you need to request CarPlay entitlement from Apple
- For development, the simulator should work without special approval

### General Issues

**State not syncing**:
- Check console logs for MethodChannel errors
- Verify channel name matches on both sides: `heethings.companion/car`
- Ensure CarBridge is properly initialized

**Temperature not updating**:
- The simulation runs every 2 seconds
- Changes are gradual (0.3°C per update when heating/cooling)
- Verify the timer is running (check logs)

## Production Considerations

### Android Auto
1. **Google Play Console**:
   - Submit app for Android Auto review
   - Provide screenshots of car interface
   - Complete the Android Auto questionnaire

2. **Testing**:
   - Test on actual Android Auto head units
   - Verify distraction-free design guidelines
   - Test with different screen sizes

### CarPlay
1. **Apple Developer Program**:
   - Request CarPlay entitlement from Apple
   - Provide justification for CarPlay access
   - Submit app for review with CarPlay integration

2. **Entitlements**:
   - Replace development entitlements with production ones
   - Configure proper app categories
   - Follow CarPlay design guidelines

3. **Testing**:
   - Test on actual CarPlay-enabled vehicles
   - Verify all interactions are safe while driving
   - Test with different car manufacturers

## Next Steps

1. **Add Persistent Storage**: Save last state using `shared_preferences`
2. **Real Device Integration**: Connect to actual heater hardware via Bluetooth/WiFi
3. **Voice Control**: Implement Siri/Google Assistant integration
4. **Notifications**: Add alerts for temperature thresholds
5. **Multiple Devices**: Support controlling multiple heaters
6. **Scheduling**: Add timer and scheduling features

## Resources

- [Android Auto Developer Guide](https://developer.android.com/training/cars)
- [CarPlay Developer Guide](https://developer.apple.com/carplay/)
- [Flutter Platform Channels](https://docs.flutter.dev/development/platform-integration/platform-channels)
- [Android Auto Desktop Head Unit](https://developer.android.com/training/cars/testing)
