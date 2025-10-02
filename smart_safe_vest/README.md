# Smart Safe Vest Monitoring (Flutter)

This app replicates the Smart Safe Vest Monitoring UI with three screens and supports Firebase, MQTT, or BLE as real-time data sources.

## Getting Started

1. Install Flutter and Dart. Ensure `flutter --version` works.
2. From this directory:

```bash
flutter pub get
flutter run -d chrome # or your device
```

## Features
- Monitoring map with colored markers for vest status
- Health panel with live vitals, chart, battery and status chips
- Vest details with SOS action, emergency call, and timeline
- Riverpod for state management
- Local notifications stub via `flutter_local_notifications` (wire in native)
- Firebase/Firestore, MQTT, or BLE repository options

## ESP32 Payload Example
```json
{ "id": 1, "bpm": 89, "temp": 36.7, "battery": 82, "gps": "7.092,125.612", "status": "Normal", "ts": "2025-01-01T12:00:00Z" }
```

Publish to MQTT topic `smartvest/readings` or write documents to `vest_readings` in Firestore.
