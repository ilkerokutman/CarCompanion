# Architecture Overview

## System Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                      Mobile App (Flutter)                    │
│  ┌────────────┐  ┌──────────────┐  ┌──────────────────┐    │
│  │   UI Layer │  │ State Layer  │  │  Service Layer   │    │
│  │            │  │              │  │                  │    │
│  │ HvacCard   │→ │ HvacDevice   │→ │   CarBridge      │    │
│  │  Widget    │  │ChangeNotifier│  │ MethodChannel    │    │
│  └────────────┘  └──────────────┘  └──────────────────┘    │
│                                              ↓               │
└──────────────────────────────────────────────┼───────────────┘
                                               │
                        MethodChannel Communication
                                               │
                ┌──────────────────────────────┴───────────────────────┐
                │                                                      │
    ┌───────────▼──────────┐                          ┌──────────────▼────────┐
    │   Android Native     │                          │     iOS Native        │
    │                      │                          │                       │
    │  MainActivity.kt     │                          │  AppDelegate.swift    │
    │  MethodChannel       │                          │  MethodChannel        │
    │         ↓            │                          │         ↓             │
    │  CarMessagingService │                          │  CarPlayManager       │
    │  HvacCarScreen       │                          │  CPInterfaceController│
    │         ↓            │                          │         ↓             │
    │   Android Auto UI    │                          │    CarPlay UI         │
    └──────────────────────┘                          └───────────────────────┘
```

## Component Breakdown

### Flutter Layer

#### 1. **HvacDevice** (`lib/models/hvac_device.dart`)
**Responsibility**: Core business logic and state management

**Key Features**:
- Manages heater state (on/off, target temp, current temp)
- Temperature bounds checking (16°C - 30°C)
- Simulates temperature changes via Timer
- Implements `ChangeNotifier` for reactive updates

**State Properties**:
```dart
bool _isOn
double _targetTemperature
double _currentTemperature
```

**Public Methods**:
- `togglePower()`: Toggle heater on/off
- `setTemperature(double)`: Set target temperature
- `adjustTemperature(double)`: Adjust by delta
- `increaseTemperature()`: +0.5°C
- `decreaseTemperature()`: -0.5°C

#### 2. **CarBridge** (`lib/services/car_bridge.dart`)
**Responsibility**: Platform communication bridge

**Key Features**:
- Manages `MethodChannel` for native communication
- Listens to `HvacDevice` changes and syncs to native
- Handles incoming commands from car interfaces

**Method Channel API**:

**Flutter → Native**:
```dart
syncStatus({
  'isOn': bool,
  'targetTemperature': double,
  'currentTemperature': double
})
```

**Native → Flutter**:
```dart
togglePower()
adjustTemp({'delta': double})
getStatus() → Map<String, dynamic>
```

#### 3. **HvacCard** (`lib/widgets/hvac_card.dart`)
**Responsibility**: Premium UI presentation

**Key Features**:
- Material Design 3 with custom theming
- Animated glow effect when heater is active
- Large, readable temperature display
- Status indicator (HEATING/COOLING/MAINTAINING)
- Tactile control buttons

**Visual Design**:
- Multi-layered shadows for depth
- Primary color glow when active
- Disabled state for controls when off
- Smooth animations (300ms duration)

### Android Native Layer

#### 1. **MainActivity.kt**
**Responsibility**: Main app entry and MethodChannel setup

**Key Features**:
- Configures Flutter engine
- Sets up MethodChannel handler
- Receives state updates from Flutter
- Logs state changes for debugging

#### 2. **CarMessagingService.kt**
**Responsibility**: Android Auto service entry point

**Key Features**:
- Extends `CarAppService`
- Creates car session
- Provides host validation
- Manages car screen lifecycle

#### 3. **HvacCarScreen.kt**
**Responsibility**: Android Auto UI implementation

**Key Features**:
- Displays heater status and temperatures
- Provides control actions (power, temp +/-)
- Uses `PaneTemplate` for simple layout
- Updates UI on state changes

**UI Components**:
- Status row (ON/OFF)
- Current temperature row
- Target temperature row
- Action buttons (Power, Temp -, Temp +)

### iOS Native Layer

#### 1. **AppDelegate.swift**
**Responsibility**: App lifecycle and CarPlay connection

**Key Features**:
- Sets up MethodChannel
- Handles CarPlay connection/disconnection
- Routes state updates to CarPlayManager
- Manages method call handling

#### 2. **CarPlayManager.swift**
**Responsibility**: CarPlay UI management

**Key Features**:
- Creates and updates `CPInformationTemplate`
- Displays heater status and temperatures
- Provides interactive buttons
- Syncs state changes to Flutter

**UI Components**:
- Information items (Status, Current Temp, Target Temp)
- Text buttons (Power, Temp -, Temp +)
- Dynamic button visibility based on state

## Data Flow

### Mobile App Control Flow
```
User Interaction
    ↓
HvacCard Widget
    ↓
HvacDevice.method()
    ↓
State Update + notifyListeners()
    ↓
┌─────────────┬─────────────┐
│             │             │
UI Update   CarBridge    Other Listeners
            syncStatus()
                ↓
            Native Platform
```

### Car Interface Control Flow
```
Car UI Interaction
    ↓
Native Platform Handler
    ↓
MethodChannel.invokeMethod()
    ↓
CarBridge Handler
    ↓
HvacDevice.method()
    ↓
State Update + notifyListeners()
    ↓
┌─────────────┬─────────────┐
│             │             │
UI Update   CarBridge    Car UI Update
            syncStatus()
                ↓
            Native Platform
```

## State Synchronization

### Automatic Sync
- Any state change in `HvacDevice` triggers `notifyListeners()`
- `CarBridge` listens and automatically calls `syncStatus()`
- Native platforms receive updates and refresh UI

### Bidirectional Communication
- Mobile → Car: Automatic via listener pattern
- Car → Mobile: Explicit via MethodChannel calls
- Both paths update the same `HvacDevice` instance

## Temperature Simulation

The app simulates realistic temperature behavior:

**When Heater is ON**:
- If current < target: Increases by 0.3°C every 2 seconds
- If current > target: Decreases by 0.3°C every 2 seconds
- Stops when current reaches target

**When Heater is OFF**:
- Temperature gradually decreases to ambient (18°C)
- Decreases by 0.2°C every 2 seconds

## Design Patterns

### 1. **Observer Pattern**
- `HvacDevice` extends `ChangeNotifier`
- UI and services subscribe to state changes
- Automatic updates across all listeners

### 2. **Bridge Pattern**
- `CarBridge` acts as bridge between Flutter and native
- Abstracts platform-specific communication
- Provides unified interface for car integration

### 3. **MVVM (Model-View-ViewModel)**
- Model: `HvacDevice` (business logic + state)
- View: `HvacCard` (UI presentation)
- ViewModel: Implicit in Flutter's reactive framework

### 4. **Singleton (Implicit)**
- Single `HvacDevice` instance per app session
- Shared state across mobile and car interfaces
- Managed by `HvacHomePage` state

## Thread Safety

### Flutter Side
- All state updates happen on main isolate
- `notifyListeners()` is synchronous
- UI updates are batched by Flutter framework

### Native Side
- MethodChannel calls are dispatched to main thread
- UI updates must happen on main thread
- State is read-only from native perspective

## Performance Considerations

### Optimization Strategies
1. **Minimal Redraws**: Only affected widgets rebuild
2. **Efficient Animations**: Use `AnimatedContainer` and `AnimatedDefaultTextStyle`
3. **Lazy Updates**: Temperature simulation runs every 2 seconds, not every frame
4. **Debouncing**: State changes are batched by `ChangeNotifier`

### Memory Management
- Timer is properly disposed in `HvacDevice.dispose()`
- MethodChannel handlers are cleaned up on destroy
- Weak references used in closures to prevent retain cycles

## Security Considerations

### Current Implementation
- No authentication (prototype)
- No encryption (local communication)
- No data persistence

### Production Recommendations
1. **Authentication**: Add user authentication
2. **Encryption**: Encrypt MethodChannel messages
3. **Validation**: Validate all inputs from car interfaces
4. **Rate Limiting**: Prevent rapid state changes
5. **Secure Storage**: Use encrypted storage for settings

## Testing Strategy

### Unit Tests
- Test `HvacDevice` state management
- Test temperature bounds checking
- Test state transitions

### Widget Tests
- Test `HvacCard` rendering
- Test user interactions
- Test state updates

### Integration Tests
- Test MethodChannel communication
- Test end-to-end flows
- Test car interface integration

### Platform Tests
- Test Android Auto UI
- Test CarPlay UI
- Test on real devices/cars

## Extensibility

### Adding New Features

**New Control (e.g., Fan Speed)**:
1. Add property to `HvacDevice`
2. Add UI controls to `HvacCard`
3. Update `toMap()` method
4. Update native UI templates
5. Add MethodChannel handlers

**New Platform (e.g., Android Automotive)**:
1. Create new native service
2. Reuse existing MethodChannel
3. Implement platform-specific UI
4. No changes needed in Flutter layer

**New State (e.g., Timer)**:
1. Add to `HvacDevice`
2. Update UI to show/control
3. Sync via existing `CarBridge`
4. Update native displays

## Dependencies

### Flutter
- `flutter/material.dart`: UI framework
- `flutter/services.dart`: Platform channels

### Android
- `androidx.car.app:app:1.4.0`: Android Auto library
- Kotlin standard library

### iOS
- CarPlay framework (built-in)
- Swift standard library

## Configuration Files

### Android
- `AndroidManifest.xml`: Service declarations, permissions
- `build.gradle.kts`: Dependencies, build configuration

### iOS
- `Info.plist`: Background modes, capabilities
- `Runner.entitlements`: CarPlay entitlements
- Xcode project settings: Signing, capabilities

## Future Enhancements

### Planned Features
1. **Real Device Integration**: Bluetooth/WiFi connection to actual heater
2. **Voice Control**: Siri/Google Assistant integration
3. **Scheduling**: Timer and schedule management
4. **Multiple Devices**: Support for multiple heaters
5. **Analytics**: Usage tracking and insights
6. **Cloud Sync**: Cross-device synchronization
7. **Geofencing**: Auto-start based on location

### Technical Improvements
1. **State Persistence**: Save state between app restarts
2. **Error Handling**: Robust error recovery
3. **Logging**: Structured logging system
4. **Telemetry**: Performance monitoring
5. **A/B Testing**: Feature flag system
