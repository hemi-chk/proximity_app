import '../entities/beacon_entity.dart';
import '../entities/scan_status.dart';

abstract class BeaconRepository {
  Future<ScanStatus> checkStatus();
  Stream<ScanStatus> watchStatus();
  Future<ScanStatus> requestPermissions();

  /// Nearby known beacons, nearest first.
  Stream<List<BeaconEntity>> watchBeacons();

  Future<void> stopScanning();
}