# Proximity — iBeacon-aware Flutter app

A Flutter application that detects nearby iBeacons, estimates distance from RSSI and TX power, and shows context-aware proximity messages. Built for the Blicq Flutter technical assessment.

## Features

| Requirement | Status |
|---|---|
| Clean Architecture (Data / Domain / Presentation) | ✅ |
| Bloc state management + GetIt dependency injection | ✅ |
| Firebase SSO: Google sign-in | ✅ |
| Firebase SSO: Apple sign-in | 🟡 Implemented, not verified (needs Mac / Apple Developer account) |
| Reactive AuthGate | ✅ |
| Dedicated iBeacon wrapper package | ✅ `packages/beacon_scanner_wrapper` |
| Distance from RSSI + TX power | ✅ Unit tested |
| Signal smoothing (moving average) | ✅ Unit tested |
| Beacon Dashboard (UUID, Major, Minor, live distance) | ✅ |
| "Within 5 m" message | ✅ |
| Permissions UI + fallback UI | ✅ |
| Bluetooth / Location turned off mid-scan | ✅ Detected and recovered automatically |
| "Always" location denied | ✅ Foreground scanning continues, banner explains background is unavailable |
| Alert screen: JSON dataset, 2 s simulated latency, Loading → Loaded / Error | ✅ |
| Local notifications | 📝 Approach documented below (not implemented in time) |

## Architecture

```
lib/
├── core/
│   ├── constants/       # Known beacon UUID, alert distance
│   ├── di/              # GetIt service locator
│   └── error/           # Failure types (AuthFailure, AlertFailure)
└── features/
    ├── auth/            # Firebase SSO + AuthGate
    ├── beacon/          # Scanning, distance, dashboard
    └── alerts/          # JSON-backed alert history

packages/
└── beacon_scanner_wrapper/   # The ONLY code that knows the scanning plugin
```

Each feature follows the same three layers:

```
Presentation (Widgets, Bloc)
      │ depends on
      ▼
Domain (Entities, Repository interfaces, Use cases)   ← pure Dart, no Flutter/Firebase/plugin imports
      ▲
      │ implemented by
Data (Repository implementations, Models, Data sources) → Firebase, wrapper package, JSON asset
```

- **Domain** defines *what* the app can do (`AuthRepository`, `BeaconRepository`, `AlertRepository`) as abstract classes.
- **Data** implements those contracts and translates library types into domain entities (e.g. Firebase `User` → `UserEntity`, `ScannedBeacon` → `BeaconEntity`).
- **Presentation** only talks to use cases. Blocs never import Firebase or the beacon plugin.
- **GetIt** (`lib/core/di/injection.dart`) is the single place where implementations are chosen. Interfaces are registered, not implementations, so swapping Firebase or the scanning library is a one-line change.

## The beacon wrapper package

`packages/beacon_scanner_wrapper` abstracts the third-party scanner (`dchs_flutter_beacon`) behind a library-agnostic interface:

```dart
abstract class BeaconScanner {
  Future<ScannerStatus> checkStatus();
  Stream<ScannerStatus> get statusChanges;
  Future<ScannerStatus> requestPermissions();
  Stream<List<ScannedBeacon>> scan(List<BeaconRegion> regions);
  Future<void> stopScanning();
}
```

- `DchsBeaconScanner` is the only file in the project that imports the plugin (under an `as lib` prefix to make the boundary explicit).
- The package exports only its own models, so the app cannot reach the plugin directly.
- Beacons are identified by **UUID + Major + Minor**, never by MAC address. Android randomises advertiser addresses.
- The app's Domain layer has its own `ScanStatus` enum; the Data layer maps the wrapper's `ScannerStatus` onto it, so the Domain does not depend on any external package.

### Distance estimation

Curve-fit model from Annexure II, where `txPower` is the calibrated RSSI at 1 m from the iBeacon packet:

```
ratio = rssi / txPower
distance = ratio < 1 ? ratio^10 : 0.89976 × ratio^7.7095 + 0.111
```

Distance is computed from the **smoothed** RSSI, not the raw reading.

### Signal smoothing

RSSI fluctuates by several dB even when nothing moves. `RssiSmoother` keeps a per-beacon moving average over the last 5 readings, which prevents the "within 5 m" state from flickering on and off around the threshold. Zero readings (no signal on some devices) are ignored.

### Hardware and permission edge cases

All state changes go through a single Bloc handler (`_onStatusChanged`), which decides whether to scan or stop:

| Situation | Behaviour |
|---|---|
| Permissions not granted | Fallback screen with a "Grant permissions" button |
| Permissions permanently denied | Fallback screen explaining how to enable them in Settings |
| Bluetooth turned off mid-scan | Scanning stops, "Bluetooth is off" screen; resumes automatically when turned back on |
| Location services turned off | Same, with a Location-specific message (Android requires Location for BLE scanning) |
| "Always" location denied | Foreground scanning continues; a banner explains background scanning is unavailable |
| Scan stream error | Status is re-checked and the same handler decides what to show |

Android exposes no change stream for Location services, so the wrapper polls status every 2 seconds and emits only distinct changes.

## Alert screen

- Loads `assets/data/alerts.json` (proximity alerts, signal losses, hardware errors).
- `AlertLocalDataSource` adds a **2-second synthetic delay** to simulate network/hardware discovery lag.
- `AlertBloc` transitions `AlertLoading` → `AlertLoaded` or `AlertError`. The loading indicator stays visible until the data is fully in the Bloc state. Pull to refresh and a Retry button are included.
- The dataset referenced in the brief was not included in the materials I received, so I created a mock dataset with the same three categories. If the real dataset uses different keys, only `AlertModel.fromJson` needs to change.

## Background scanning & notifications

Notifications and background scanning were not implemented within the time available. This is the planned approach:

- **Android:** BLE scanning while the app is backgrounded or killed requires a **foreground service** with a persistent notification (Android 8+ background execution limits). The plan is to run the existing `BeaconScanner` stream inside a foreground service and trigger local notifications from the same smoothed distance logic, so foreground and background share one code path. Requires `ACCESS_BACKGROUND_LOCATION` (declared, requested after "While in use" as Android requires).
- **iOS:** use Core Location **region monitoring** (`monitoring(regions)` in the plugin), which the OS keeps alive even when the app is terminated, plus "Always" location permission and the `bluetooth-central` / `location` background modes in `Info.plist`.
- **Notifications:** one notification when a known beacon is first detected, and a separate one when the smoothed distance crosses into 5 m. Because both use the smoothed RSSI, a single noisy reading cannot trigger duplicates.

## Running the project

### Prerequisites
- Flutter (stable), Android SDK with platforms 35–37 and NDK 28.2
- An Android device with Bluetooth LE (tested on a Samsung Galaxy Tab S10 FE, Android 16)

### Firebase
1. Create a Firebase project and enable **Google** under Authentication → Sign-in method.
2. Run `flutterfire configure` to register the Android app.
3. Add your debug **SHA-1** fingerprint to the Android app in Firebase (required for Google sign-in):
   ```
   keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android
   ```

### Run
```bash
flutter pub get
flutter run
```

### Tests
```bash
cd packages/beacon_scanner_wrapper
flutter test
```
Covers the distance formula (near, 1 m, far, monotonicity, invalid input) and the moving-average smoother (windowing, spike damping, per-beacon isolation, zero readings, reset).

### Testing with a simulated beacon
The physical beacon provided was not detectable over BLE during development (verified with nRF Connect: no iBeacon advertisement was present). I validated the app with a simulated iBeacon from a second Android device:

1. Install **nRF Connect** on a second phone → **Advertiser** → add a packet.
2. Add record → **Manufacturer data**, company ID `004C`, data:
   ```
   0215E2C56DB5DFFB48D2B060D0F5A71096E000010001C5
   ```
   This is UUID `E2C56DB5-DFFB-48D2-B060-D0F5A71096E0`, Major 1, Minor 1, TX power −59 dBm, matching `BeaconConfig.knownUuid`.
3. Turn the advertiser on and open the dashboard.

The scanner is beacon-agnostic: pointing the app at another beacon only requires changing `BeaconConfig.knownUuid`.

## Known limitations

- **Apple sign-in** is implemented through `AppleAuthProvider` but could not be tested without a Mac and an Apple Developer account.
- **iOS** was not built or tested for the same reason; the iOS approach is described above.
- **Alert dataset** is a mock with the same structure described in the brief.