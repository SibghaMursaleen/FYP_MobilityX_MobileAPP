<h1 align="center">🔷 MobilityX Controller</h1>

<p align="center">
  An elegant, high-performance Flutter application built as a remote steering interface and telemetry dashboard for the <strong>MobilityX</strong> robotic/IoT platform.<br/>
  Connects directly to an ESP32 host via high-frequency WebSockets to provide real-time control and hardware diagnostics.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white"/>
  <img src="https://img.shields.io/badge/Dart-3.x-0175C2?style=for-the-badge&logo=dart&logoColor=white"/>
  <img src="https://img.shields.io/badge/Protocol-WebSockets-010101?style=for-the-badge&logo=socketdotio&logoColor=white"/>
  <img src="https://img.shields.io/badge/License-MIT-green?style=for-the-badge"/>
</p>

---

## 📌 Overview

**MobilityX Controller** is a mobile application developed with **Flutter** that serves as a remote control interface and real-time telemetry dashboard for the **MobilityX** robotic and IoT platform. By establishing a high-frequency **WebSocket** connection to an **ESP32** microcontroller, it provides low-latency steering capabilities and instant hardware diagnostic feedback.

> **Key:** The controller default host address is configured to connect to `ws://192.168.4.1:81`.

---

## ✨ Key Features

| Feature | Description |
|---------|-------------|
| 🕹️ **Virtual Joysticks** | Dynamic, analog-style movement control with automatic coordinate-to-command translation. |
| ⚡ **High-Frequency WebSockets** | Ultra-low latency communication for snappy motor controls. |
| 🔋 **Live Telemetry** | Continuous battery level tracking directly from the microcontroller. |
| 🛡️ **Safety Stops** | Dedicated physical-override emergency **STOP** button to immediately halt device movement. |
| 🔇 **Smart Deduplication** | Intelligent command filtering to prevent network congestion by only transmitting changes. |

---

## ⚙️ How It Works

| Step | Stage | Description |
|------|-------|-------------|
| 1 | **WebSocket Connection** | The mobile app connects to the ESP32 WebSocket host at `ws://192.168.4.1:81`. |
| 2 | **Handshake Activation** | Upon connection, the app transmits `{ "action": "enable_mobile" }` to enable remote control. |
| 3 | **Interactive Control** | Users steer using virtual joysticks, which send movement payloads (e.g., `{ "cmd": "forward" }`). |
| 4 | **Telemetry Feedback** | The ESP32 continuously transmits live updates, such as battery level `{ "battery": 85 }`. |

### 📡 Communication Protocol

#### Outgoing Commands (App ➡️ ESP32)

| Trigger | Payload | Description |
|---------|---------|-------------|
| **On Connect** | `{ "action": "enable_mobile" }` | Sent immediately to enable remote control mode. |
| **On Joystick Drag** | `{ "cmd": "forward" }` | Steering command (can be `forward`, `backward`, `left`, `right`, or `stop`). |

#### Incoming Telemetry (ESP32 ➡️ App)

| Parameter | Payload | Description |
|-----------|---------|-------------|
| **Battery Level** | `{ "battery": 85 }` | Periodic telemetry data showing remaining ESP32 battery life. |

---

## 🔌 ESP32 Companion Integration

To ensure the controller can successfully interface with your ESP32, include the following code patterns in your Arduino/ESP32 firmware:

### Code Snippets

1. **Handle incoming JSON commands:**
   ```cpp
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
   ```

2. **Parse WebSocket Event payloads:**
   ```cpp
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

## 📁 Project Structure

```
mobilityx-controller/
├── android/            # Native Android runner configuration
├── ios/                # Native iOS runner configuration
├── lib/
│   └── main.dart       # Core App Entry & WebSocket logic
├── test/               # Widget test suites
├── pubspec.yaml        # Flutter dependency manager
└── README.md           # Project README documentation
```

---

## 🚀 Getting Started

### Prerequisites

Before you begin, ensure you have the following installed:
- **Flutter SDK** (`v3.10.0+`)
- **Dart SDK** (`v3.0.0+`)
- A configured **ESP32 device** running the companion firmware

### Step 1: Clone the Repository

Clone the project repository to your local machine:
```bash
git clone https://github.com/SibghaMursaleen/FYP_MobilityX_MobileAPP.git
cd FYP_MobilityX_MobileAPP
```

### Step 2: Install Dependencies

Fetch all the required packages:
```bash
flutter pub get
```

### Step 3: Run the Application

Ensure your device or emulator is running and execute:
```bash
flutter run
```

---

## 🛠️ Tech Stack

| Technology | Role |
|------------|------|
| **Flutter** | Cross-platform UI framework for Android and iOS development. |
| **Dart** | Programming language for application structure and logic. |
| **WebSockets** | High-frequency protocol for real-time ESP32 communication. |
| **ESP32** | Embedded micro-controller companion device. |

---

## 👥 Contributors

| Member | GitHub Profile |
|--------|----------------|
| **Sibgha Mursaleen** | [@SibghaMursaleen](https://github.com/SibghaMursaleen) |
| **Soyam Kapoor** | [@SoyamKapoor](https://github.com/SoyamKapoor) |
| **Muhammad Ahsan Kareem** | [@Ahsan654584](https://github.com/Ahsan654584) |

---

## 📄 License

This project is released under the [MIT License](LICENSE) — free to use, modify, and distribute.

---

<p align="center">
  Built with 📱 Flutter &nbsp;·&nbsp; MobilityX Controller
</p>
