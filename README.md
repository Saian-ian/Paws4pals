# Smart Safe Vest (Flutter + Firebase)

A Flutter app that monitors smart safety vests powered by ESP32. Data is streamed into Firebase (Firestore or Realtime Database). The app shows a live map, vitals with a chart, and detailed vest info with SOS actions and local notifications.

## Features
- Monitoring map with markers and status colors (Normal, Low Battery, SOS, Disconnected)
- Summary bar: Active vests, SOS today, Offline devices
- Health panel: live BPM/temperature/battery and real-time line chart
- Vest details: SOS button (updates Firebase), emergency call, recent updates timeline
- Riverpod for state management, Material 3 dark navy theme
- Local notifications when SOS is detected

## Setup
1. Prereqs: Flutter 3.22+, VS Code, Firebase project
2. Install dependencies:
```bash
flutter pub get
```
3. Add Firebase to Flutter:
```bash
flutterfire configure
# Select your project; enable Firestore and Realtime Database
```
This generates `firebase_options.dart` and sets up platforms. Ensure `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)` is used if you enable generated options.

4. Android/iOS permissions:
- Android: add INTERNET, location, POST_NOTIFICATIONS (for maps/notifications) in `AndroidManifest.xml` and a Google Maps API key meta-data.
- iOS: add location and notifications permissions in `Info.plist` and GMS API key.

5. Google Maps API key:
- Obtain a key and add meta-data `com.google.android.geo.API_KEY` in Android; add `GMSApiKey` in iOS `Info.plist`.

## Choose backend
Run with Firestore (default):
```bash
flutter run --dart-define=BACKEND=firestore
```
Run with Realtime Database:
```bash
flutter run --dart-define=BACKEND=rtdb
```

## Firebase data shape
Firestore:
```
vests/{vestId} -> {
  id: "Vest1",
  bpm: 92,
  temp: 36.7,
  gps: "7.092,125.612",
  battery: "Low" | 0-100,
  status: "Normal" | "SOS" | "Low",
  timestamp: ISO8601
}
vests/{vestId}/history/{autoId} -> same fields per sample
```
Realtime Database:
```
/vests/{vestId}: { id, bpm, temp, gps, battery, status, timestamp }
/history/{vestId}/{pushId}: { ... }
```

ESP32 can `POST` to Firebase REST; sample JSON:
```
{ "id":"Vest1","bpm":92,"temp":36.7,"gps":"7.092,125.612","battery":"Low","status":"SOS","timestamp":"2025-09-26T09:32:00" }
```

## Run
```bash
flutter run
```

## Notes
- SOS button sets `{ sos: true, status: "SOS" }` for the vest doc/node.
- Local notification fires on any incoming `sos: true` or `status: "SOS"`.
- Secure Firebase rules for production: devices write, app reads.