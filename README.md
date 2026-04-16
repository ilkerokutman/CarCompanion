# heethings_companion

This documentation provides a comprehensive overview of your **HVAC Control Prototype**. It outlines the architecture, state management, and the "bridge" logic required to connect the Flutter UI to the native Android Auto and CarPlay environments.

---

# HVAC Companion Prototype Documentation

## 1. Overview
This prototype demonstrates a single-device HVAC control system. It is designed to test the synchronization between a **Premium Flutter Mobile UI** and **Car-based Interfaces (Android Auto/CarPlay)** using a shared state model.

### Key Features
* **Power Control**: Toggle the system state (On/Off).
* **Temperature Management**: Set target temperature ($0.5^\circ$ increments) and observe mock "live" temperature fluctuations.
* **Unified State**: Uses `ChangeNotifier` as the source of truth for both the Mobile app and the Car Head Unit.

---

## 2. Project Structure
The prototype follows a simplified MVVM (Model-View-ViewModel) pattern to keep the logic decoupled from the UI.

* `lib/models/hvac_device.dart`: Contains the business logic and state.
* `lib/widgets/hvac_card.dart`: The "Premium" UI card implementation.
* `lib/main.dart`: Application entry point and theme configuration.
* `lib/services/car_bridge.dart`: The `MethodChannel` handler for car integration.

---

## 3. Technical Implementation

### A. State Management (`HvacDevice`)
The state is managed by a `ChangeNotifier`. It handles bounds checking and notifies listeners (including the Car Bridge) whenever a value changes.

```dart
// Logic Summary:
// - setTemperature: Restricted to a reasonable range (e.g., 16°C - 30°C).
// - currentTemperature: Simulated fluctuation via a Timer for testing "Live" updates.
```

### B. The Car Bridge (Communication)
To communicate with **Android Auto (Kotlin)** and **CarPlay (Swift)**, the app uses a `MethodChannel`. 

| Method Name | Direction | Payload | Description |
| :--- | :--- | :--- | :--- |
| `syncStatus` | Flutter $\rightarrow$ Native | `Map<String, dynamic>` | Pushes `isOn` and `temp` to the car screen. |
| `adjustTemp` | Native $\rightarrow$ Flutter | `{"delta": double}` | Triggered by car physical/virtual buttons. |
| `togglePower`| Native $\rightarrow$ Flutter | `null` | Triggered by car toggle action. |

---

## 4. Visual Design Guidelines
Adhering to the project's high-fidelity requirements:

* **The "Glow" Effect**: When the device is `isOn`, the card employs a primary-colored shadow with a large blur radius ($30.0$) to simulate a status light.
* **Tactile Depth**: Multi-layered `BoxShadow` is used to differentiate the card from the background.
* **Typography**: Uses `displayLarge` for the temperature reading to ensure readability at a glance (crucial for automotive safety).

---

## 5. Testing the Prototype

### Mobile UI
1.  Run the app on a standard emulator or physical device.
2.  Toggle the power and observe the "Glow" and color transitions.
3.  Adjust the temperature and verify the `setTemperature` reflects correctly.

### Car Interfaces (Mocking)
To test the car integration without a vehicle:
1.  **Android**: Open the **Desktop Head Unit (DHU)**. Ensure your `MethodChannel` implementation in `MainActivity.kt` logs the incoming calls.
2.  **iOS**: In Xcode, go to `Hardware > External Displays > CarPlay`. Observe the `CPInformationTemplate` updates.

---

## 6. Future Enhancements
* **Entitlement Acquisition**: Formalize the Apple IoT Entitlement for CarPlay.
* **Voice Integration**: Map `Intent` (Android) and `SiriKit` (iOS) to the `HvacDevice` methods.
* **Persistent Storage**: Use `shared_preferences` to remember the last state between app restarts.

---

### Pro-Tip for 2026 Development
> When testing on the Car Screen, remember the **"No-Touch" safety rules**. Ensure that the most critical information (Current Temp) is the largest element, and avoid complex nested menus. Keep the car interaction to a single "Grid" or "Pane" template whenever possible.