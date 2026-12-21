import 'package:dchs_flutter_beacon/dchs_flutter_beacon.dart' as lib;
import 'package:permission_handler/permission_handler.dart';

import 'beacon_scanner.dart';
import 'distance/distance_calculator.dart';
import 'distance/rssi_smoother.dart';
import 'models/beacon_region.dart';
import 'models/scanned_beacon.dart';
import 'models/scanner_status.dart';

/// [BeaconScanner] backed by the dchs_flutter_beacon plugin.
/// This is the ONLY file in the project that imports the plugin.
class DchsBeaconScanner implements BeaconScanner {
  DchsBeaconScanner({RssiSmoother? smoother})
      : _smoother = smoother ?? RssiSmoother();

  final RssiSmoother _smoother;
  final _calculator = const DistanceCalculator();
  bool _initialized = false;

  /// Used when a device doesn't report TX power. -59 dBm is the common
  /// iBeacon default for "RSSI at 1 m".
  static const _defaultTxPower = -59;

  /// Needed for foreground scanning on Android 12+.
  static const _foregroundPermissions = [
    Permission.bluetoothScan,
    Permission.bluetoothConnect,
    Permission.locationWhenInUse,
  ];

  @override
  Future<ScannerStatus> checkStatus() async {
    if (!await _hasForegroundPermissions()) {
      return await _isPermanentlyDenied()
          ? ScannerStatus.permissionPermanentlyDenied
          : ScannerStatus.permissionDenied;
    }

    final bluetooth = await lib.flutterBeacon.bluetoothState;
    if (bluetooth != lib.BluetoothState.stateOn) {
      return ScannerStatus.bluetoothOff;
    }

    if (!await lib.flutterBeacon.checkLocationServicesIfEnabled) {
      return ScannerStatus.locationServicesOff;
    }

    // Foreground scanning works without this; background scanning doesn't.
    if (!await Permission.locationAlways.isGranted) {
      return ScannerStatus.backgroundPermissionDenied;
    }

    return ScannerStatus.ready;
  }

  /// Location services have no change stream on Android, so we poll.
  /// distinct() means listeners only hear about real changes,
  /// e.g. Bluetooth being switched off mid-scan.
  @override
  Stream<ScannerStatus> get statusChanges =>
      Stream<void>.periodic(const Duration(seconds: 2))
          .asyncMap((_) => checkStatus())
          .distinct();

  @override
  Future<ScannerStatus> requestPermissions() async {
    await _foregroundPermissions.request();

    if (await _hasForegroundPermissions()) {
      // Android only allows asking for "Always" AFTER "While in use" is granted.
      await Permission.locationAlways.request();
      await Permission.notification.request();
    }
    return checkStatus();
  }

  /// Cancel the returned subscription to stop ranging.
  @override
  Stream<List<ScannedBeacon>> scan(List<BeaconRegion> regions) async* {
    if (!_initialized) {
      await lib.flutterBeacon.initializeScanning;
      try {
        // Android keeps reporting a beacon ~10 s after its last packet by default.
        // 3 s still absorbs a missed packet but drops switched-off beacons quickly.
        await lib.flutterBeacon.setUseTrackingCache(true);
        await lib.flutterBeacon.setMaxTrackingAge(3000);
      } catch (_) {
        // Not supported on every platform; defaults are fine there.
      }
      _initialized = true;
    }

    final libRegions = regions
        .map(
          (r) => lib.Region(
            identifier: r.identifier,
            proximityUUID: r.proximityUuid,
            major: r.major,
            minor: r.minor,
          ),
        )
        .toList();

    yield* lib.flutterBeacon.ranging(libRegions).map(
          (result) => result.beacons
              .map(_toScannedBeacon)
              .whereType<ScannedBeacon>()
              .toList(),
        );
  }

  /// Clears smoothing history so a fresh scan doesn't reuse stale readings.
  @override
  Future<void> stopScanning() async => _smoother.reset();

  ScannedBeacon? _toScannedBeacon(lib.Beacon beacon) {
    final key =
        '${beacon.proximityUUID.toUpperCase()}:${beacon.major}:${beacon.minor}';
    final smoothed = _smoother.add(key, beacon.rssi);
    if (smoothed == null) return null;

    final txPower = beacon.txPower ?? _defaultTxPower;

    return ScannedBeacon(
      proximityUuid: beacon.proximityUUID,
      major: beacon.major,
      minor: beacon.minor,
      rssi: beacon.rssi,
      smoothedRssi: smoothed,
      txPower: txPower,
      distance: _calculator.calculate(rssi: smoothed, txPower: txPower),
    );
  }

  Future<bool> _hasForegroundPermissions() async {
    for (final permission in _foregroundPermissions) {
      if (!await permission.isGranted) return false;
    }
    return true;
  }

  Future<bool> _isPermanentlyDenied() async {
    for (final permission in _foregroundPermissions) {
      if (await permission.isPermanentlyDenied) return true;
    }
    return false;
  }
}
   