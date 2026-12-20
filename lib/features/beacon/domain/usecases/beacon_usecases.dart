import '../entities/beacon_entity.dart';
import '../entities/scan_status.dart';
import '../repositories/beacon_repository.dart';

class CheckScanStatus {
  const CheckScanStatus(this._repository);
  final BeaconRepository _repository;

  Future<ScanStatus> call() => _repository.checkStatus();
}

class WatchScanStatus {
  const WatchScanStatus(this._repository);
  final BeaconRepository _repository;

  Stream<ScanStatus> call() => _repository.watchStatus();
}

class RequestScanPermissions {
  const RequestScanPermissions(this._repository);
  final BeaconRepository _repository;

  Future<ScanStatus> call() => _repository.requestPermissions();
}

class WatchNearbyBeacons {
  const WatchNearbyBeacons(this._repository);
  final BeaconRepository _repository;

  Stream<List<BeaconEntity>> call() => _repository.watchBeacons();
}

class StopScanning {
  const StopScanning(this._repository);
  final BeaconRepository _repository;

  Future<void> call() => _repository.stopScanning();
}