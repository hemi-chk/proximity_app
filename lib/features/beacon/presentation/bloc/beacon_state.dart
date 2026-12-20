part of 'beacon_bloc.dart';

final class BeaconState extends Equatable {
  const BeaconState({
    this.status,
    this.beacons = const [],
    this.isScanning = false,
  });

  /// Null until the first status check finishes.
  final ScanStatus? status;

  /// Nearest first.
  final List<BeaconEntity> beacons;

  final bool isScanning;

  /// Nearest beacon inside the alert distance, if any. Drives the 5 m message.
  BeaconEntity? get nearestInRange => beacons
      .where((b) => b.isWithin(BeaconConfig.alertDistance))
      .firstOrNull;

  BeaconState copyWith({
    ScanStatus? status,
    List<BeaconEntity>? beacons,
    bool? isScanning,
  }) {
    return BeaconState(
      status: status ?? this.status,
      beacons: beacons ?? this.beacons,
      isScanning: isScanning ?? this.isScanning,
    );
  }

  @override
  List<Object?> get props => [status, beacons, isScanning];
}