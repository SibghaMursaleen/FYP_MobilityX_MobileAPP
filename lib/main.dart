import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:flutter_joystick/flutter_joystick.dart';

void main() => runApp(const MobilityXApp());

class MobilityXApp extends StatelessWidget {
  const MobilityXApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MobilityX Controller',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF121212),
        primaryColor: Colors.blueGrey,
      ),
      home: const ControllerScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class ControllerScreen extends StatefulWidget {
  const ControllerScreen({super.key});

  @override
  State<ControllerScreen> createState() => _ControllerScreenState();
}

class _ControllerScreenState extends State<ControllerScreen> {
  WebSocketChannel? _channel;
  int _batteryLevel = 100;
  String _currentCommand = "stop";
  bool _isConnected = false;
  bool _mobileMode = false;

  @override
  void initState() {
    super.initState();
    _connect();
  }

  // -------------------------------------------------------
  // Connect (or reconnect) to the ESP32 WebSocket
  // -------------------------------------------------------
  void _connect() {
    try {
      _channel = WebSocketChannel.connect(Uri.parse('ws://192.168.4.1:81'));

      _channel!.stream.listen(
        (message) {
          final data = jsonDecode(message);

          // Battery update from ESP32
          if (data['battery'] != null) {
            setState(() {
              _batteryLevel = data['battery'];
            });
          }
        },
        onError: (error) {
          setState(() {
            _isConnected = false;
          });
          _showSnack('Connection error: $error');
        },
        onDone: () {
          setState(() {
            _isConnected = false;
            _mobileMode = false;
          });
          _showSnack('Disconnected from MobilityX');
        },
      );

      setState(() {
        _isConnected = true;
      });

      // --------------------------------------------------
      // IMPORTANT: Activate Mobile Mode on ESP32 immediately
      // after connecting. Without this the ESP32 ignores all
      // WebSocket commands and won't send battery updates.
      // The ESP32 toggles mobileMode on each 0xAE voice cmd,
      // but since we are connecting via app we send a dedicated
      // JSON action to enable it.
      // --------------------------------------------------
      _enableMobileMode();
    } catch (e) {
      setState(() {
        _isConnected = false;
      });
      _showSnack('Could not connect: $e');
    }
  }

  // -------------------------------------------------------
  // Send {"action": "enable_mobile"} to ESP32.
  // The ESP32 handleJoystickCommand() must handle this key.
  // See note below — you need a tiny addition to the ESP32
  // firmware as well (provided in comments at bottom).
  // -------------------------------------------------------
  void _enableMobileMode() {
    _rawSend(jsonEncode({"action": "enable_mobile"}));
    setState(() {
      _mobileMode = true;
    });
  }

  void _disableMobileMode() {
    _rawSend(jsonEncode({"action": "disable_mobile"}));
    setState(() {
      _mobileMode = false;
    });
  }

  void _toggleMobileMode() {
    if (_mobileMode) {
      _disableMobileMode();
    } else {
      _enableMobileMode();
    }
  }

  // -------------------------------------------------------
  // Low-level send — skips duplicate-command guard
  // -------------------------------------------------------
  void _rawSend(String payload) {
    if (_channel != null && _isConnected) {
      _channel!.sink.add(payload);
    }
  }

  // -------------------------------------------------------
  // Movement commands — deduplication guard kept
  // -------------------------------------------------------
  void _sendCommand(String command) {
    if (!_isConnected) return;

    if (_currentCommand != command) {
      _currentCommand = command;
      _rawSend(jsonEncode({"cmd": command}));
    }
  }

  // -------------------------------------------------------
  // Joystick handler
  // -------------------------------------------------------
  void _handleJoystick(StickDragDetails details) {
    final double x = details.x;
    final double y = details.y;

    if (x.abs() < 0.2 && y.abs() < 0.2) {
      _sendCommand("stop");
    } else if (y.abs() > x.abs()) {
      // Negative Y = stick pushed up = forward
      _sendCommand(y < 0 ? "forward" : "backward");
    } else {
      _sendCommand(x < 0 ? "left" : "right");
    }
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  void dispose() {
    _channel?.sink.close();
    super.dispose();
  }

  // -------------------------------------------------------
  // UI
  // -------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'MobilityX',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          // Battery icon first, then percentage (conventional order)
          const Padding(
            padding: EdgeInsets.only(right: 4.0),
            child: Icon(Icons.battery_std),
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: Text(
                '$_batteryLevel%',
                style: const TextStyle(fontSize: 18),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // ── Connection status banner ──────────────────────
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            decoration: BoxDecoration(
              color: _isConnected
                  ? Colors.green.withValues(alpha: 0.15)
                  : Colors.red.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _isConnected ? Icons.wifi : Icons.wifi_off,
                  color: _isConnected ? Colors.greenAccent : Colors.redAccent,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Text(
                  _isConnected ? 'Connected' : 'Disconnected',
                  style: TextStyle(
                    color: _isConnected ? Colors.greenAccent : Colors.redAccent,
                  ),
                ),
                if (!_isConnected) ...[
                  const SizedBox(width: 12),
                  TextButton(onPressed: _connect, child: const Text('Retry')),
                ],
              ],
            ),
          ),

          // ── Mobile Mode toggle ────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Mobile Mode'),
              const SizedBox(width: 12),
              Switch(
                value: _mobileMode,
                activeThumbColor: Colors.blueAccent,
                onChanged: _isConnected ? (_) => _toggleMobileMode() : null,
              ),
            ],
          ),

          // ── Emergency Stop ────────────────────────────────
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: const CircleBorder(),
              padding: const EdgeInsets.all(40),
            ),
            onPressed: _isConnected ? () => _sendCommand("stop") : null,
            child: const Text(
              'STOP',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ),

          // ── Joystick ──────────────────────────────────────
          Center(
            child: Joystick(
              mode: JoystickMode.all,
              listener: _handleJoystick,
              onStickDragEnd: () => _sendCommand("stop"),
            ),
          ),
        ],
      ),
    );
  }
}

/*
 * ============================================================
 * REQUIRED ESP32 FIRMWARE CHANGE
 * ============================================================
 * Add these two cases inside handleJoystickCommand() so the
 * app can enable/disable mobile mode over WebSocket:
 *
 *   void handleJoystickCommand(const char* cmd) {
 *     ...existing cases...
 *
 *     else if (strcmp(cmd, "enable_mobile") == 0) {
 *       mobileMode = true;
 *       Serial.println("Mobile Mode = ON (app request)");
 *     }
 *     else if (strcmp(cmd, "disable_mobile") == 0) {
 *       mobileMode = false;
 *       Serial.println("Mobile Mode = OFF (app request)");
 *     }
 *   }
 *
 * AND in onWebSocketEvent(), parse the "action" key too:
 *
 *   if (cmd)
 *     handleJoystickCommand(cmd);
 *
 *   const char* action = doc["action"];
 *   if (action)
 *     handleJoystickCommand(action);   // reuse same handler
 *
 * ============================================================
 */
