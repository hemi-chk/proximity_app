import 'models/beacon_region.dart';
import 'models/scanned_beacon.dart';
import 'models/scanner_status.dart';

/// The contract the app depends on. Any scanning library can sit behind it.
abstract class BeaconScanner {
  /// Current hardware/permission state.
  Future<ScannerStatus> checkStatus();

  /// Emits whenever Bluetooth or location services change (e.g. turned off mid-scan).
  Stream<ScannerStatus> get statusChanges;

  /// Asks the OS for Bluetooth + location permissions.
  Future<ScannerStatus> requestPermissions();

  /// Emits the current list of nearby beacons in [regions], with smoothed distance.
  Stream<List<ScannedBeacon>> scan(List<BeaconRegion> regions);

  Future<void> stopScanning();
}
