# 📱 MobilityX Controller

An elegant, high-performance Flutter application built to serve as a remote steering interface and telemetry dashboard for the **MobilityX** robotic/IoT platform. It connects directly to an ESP32 host via high-frequency WebSockets to provide real-time control and hardware diagnostics.

[![Flutter Version](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart Version](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![WebSocket](https://img.shields.io/badge/Protocol-WebSockets-010101?logo=socketdotio&logoColor=white)](#-communication-protocol)
[![License](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

---

### ✨ Key Features
* 🕹️ **Virtual Joysticks:** Dynamic, analog-style movement control with automatic coordinate-to-command translation.
* ⚡ **High-Frequency WebSockets:** Ultra-low latency communication for snappy motor controls.
* 🔋 **Live Telemetry:** Continuous battery level tracking directly from the microcontroller.
* 🛡️ **Safety Stops:** Dedicated physical-override emergency **STOP** button to immediately halt device movement.
* 🔇 **Smart Deduplication:** Intelligent command filtering to prevent network congestion by only transmitting changes.

---

### 📡 Communication Protocol
The app communicates with the ESP32 over a WebSocket connection (defaults to `ws://192.168.4.1:81`).

#### Outgoing Commands (App ➡️ ESP32)
* **Handshake (sent immediately on connect):**
  ```json
  { "action": "enable_mobile" }
  ```
* **Movement Commands (sent on joystick drag):**
  ```json
  { "cmd": "forward" }   // or "backward", "left", "right", "stop"
  ```

#### Incoming Telemetry (ESP32 ➡️ App)
* **Battery Level Update:**
  ```json
  { "battery": 85 }
  ```

---

### 🔌 ESP32 Companion Integration
To ensure the controller can successfully interface with your ESP32, include the following code patterns in your Arduino/ESP32 firmware:

```cpp
// 1. Handle incoming JSON commands
void handleJoystickCommand(const char* cmd) {
  if (strcmp(cmd, "forward") == 0) {
    // Move forward logic
  } else if (strcmp(cmd, "stop") == 0) {
    // Stop motors logic
  } else if (strcmp(cmd, "enable_mobile") == 0) {
    mobileMode = true;
    Serial.println("Mobile Mode = ON (app request)");
  } else if (strcmp(cmd, "disable_mobile") == 0) {
    mobileMode = false;
    Serial.println("Mobile Mode = OFF (app request)");
  }
}

// 2. Parse WebSocket Event payloads
// Inside your WebSocket event handler (e.g., onWebSocketEvent)
if (type == WStype_TEXT) {
  DynamicJsonDocument doc(256);
  deserializeJson(doc, payload);
  
  if (doc.containsKey("cmd")) {
    handleJoystickCommand(doc["cmd"]);
  }
  if (doc.containsKey("action")) {
    handleJoystickCommand(doc["action"]);
  }
}
```

---

### 📁 Repository Structure
```
mobilityx-controller/
├── android/            # Native Android runner config
├── ios/                # Native iOS runner config
├── lib/
│   └── main.dart       # Core App Entry & WebSocket logic
├── test/               # Widget test suites
├── pubspec.yaml        # Flutter dependency manager
└── README.md
```

---

### 🚀 Developer Setup

#### Prerequisites
* Flutter SDK (`v3.10.0+`)
* Dart SDK (`v3.0.0+`)
* A configured ESP32 device on the same local network

#### 1. Setup local project
```bash
# Clone the repository
git clone https://github.com/SibghaMursaleen/FYP_MobilityX_MobileAPP.git
cd FYP_MobilityX_MobileAPP

# Get all dependencies
flutter pub get
```

#### 2. Run the app
Ensure your device or emulator is running and execute:
```bash
flutter run
```

---

*Made with ❤️ for the MobilityX Project.*
