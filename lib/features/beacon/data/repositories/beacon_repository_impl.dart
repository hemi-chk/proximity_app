import 'package:beacon_scanner_wrapper/beacon_scanner_wrapper.dart';

import 'package:proximity_app/core/constants/beacon_config.dart';
import 'package:proximity_app/features/beacon/domain/entities/beacon_entity.dart';
import 'package:proximity_app/features/beacon/domain/entities/scan_status.dart';
import 'package:proximity_app/features/beacon/domain/repositories/beacon_repository.dart';

class BeaconRepositoryImpl implements BeaconRepository {
  const BeaconRepositoryImpl(this._scanner);

  /// The wrapper's interface. This file never sees the plugin itself.
  final BeaconScanner _scanner;

  static const _regions = [
    BeaconRegion(
      identifier: BeaconConfig.regionId,
      proximityUuid: BeaconConfig.knownUuid,
    ),
  ];

  @override
  Future<ScanStatus> checkStatus() async => _map(await _scanner.checkStatus());

  @override
  Stream<ScanStatus> watchStatus() => _scanner.statusChanges.map(_map);

  @override
  Future<ScanStatus> requestPermissions() async =>
      _map(await _scanner.requestPermissions());

  @override
  Stream<List<BeaconEntity>> watchBeacons() => _scanner.scan(_regions).map(
        (beacons) => beacons.map(_toEntity).toList()..sort(_byDistance),
      );

  @override
  Future<void> stopScanning() => _scanner.stopScanning();

  BeaconEntity _toEntity(ScannedBeacon b) => BeaconEntity(
        uuid: b.proximityUuid,
        major: b.major,
        minor: b.minor,
        rssi: b.smoothedRssi,
        distance: b.distance,
      );

  /// Nearest first; unknown distances (-1) go last.
  static int _byDistance(BeaconEntity a, BeaconEntity b) {
    final da = a.distance < 0 ? double.infinity : a.distance;
    final db = b.distance < 0 ? double.infinity : b.distance;
    return da.compareTo(db);
  }

  static ScanStatus _map(ScannerStatus status) => switch (status) {
        ScannerStatus.ready => ScanStatus.ready,
        ScannerStatus.bluetoothOff => ScanStatus.bluetoothOff,
        ScannerStatus.locationServicesOff => ScanStatus.locationServicesOff,
        ScannerStatus.permissionDenied => ScanStatus.permissionDenied,
        ScannerStatus.permissionPermanentlyDenied =>
          ScanStatus.permissionPermanentlyDenied,
        ScannerStatus.backgroundPermissionDenied =>
          ScanStatus.backgroundPermissionDenied,
        ScannerStatus.unsupported => ScanStatus.unsupported,
      };
}