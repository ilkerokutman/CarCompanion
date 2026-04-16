# Quick Start Guide

Get your Heater Companion app running in 5 minutes!

## 1. Install Dependencies

```bash
flutter pub get
```

## 2. Run the Mobile App

```bash
# For Android
flutter run

# For iOS
flutter run -d <your-iphone-id>
```

## 3. Test Android Auto (Optional)

### Using Desktop Head Unit (DHU)

```bash
# 1. Enable Developer Mode in Android Auto app
# Tap "About" 10 times in Android Auto settings

# 2. Enable "Unknown sources" in Developer settings

# 3. Run the app on your device
flutter run

# 4. Start DHU
~/Library/Android/sdk/extras/google/auto/desktop-head-unit
```

## 4. Test CarPlay (Optional)

### Using Xcode Simulator

```bash
# 1. Open iOS project
open ios/Runner.xcworkspace

# 2. Run the app
flutter run -d <your-iphone-id>

# 3. In Xcode menu: I/O > External Displays > CarPlay
```

## Features to Test

### Mobile App
✅ Toggle heater on/off  
✅ Adjust target temperature (+/- buttons)  
✅ Watch current temperature change  
✅ See status indicator (HEATING/COOLING/MAINTAINING)  
✅ Observe glow effect when heater is on  

### Android Auto
✅ View heater status  
✅ See current and target temperature  
✅ Toggle power from car interface  
✅ Adjust temperature from car  

### CarPlay
✅ View heater information  
✅ Control power from CarPlay  
✅ Adjust temperature when heater is on  

## Common Commands

```bash
# Clean build
flutter clean && flutter pub get

# Run with verbose logging
flutter run -v

# Build for release
flutter build apk --release  # Android
flutter build ios --release  # iOS

# Check for issues
flutter doctor
```

## Need Help?

See `SETUP_GUIDE.md` for detailed instructions and troubleshooting.
