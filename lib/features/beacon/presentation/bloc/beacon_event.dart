part of 'beacon_bloc.dart';

sealed class BeaconEvent extends Equatable {
  const BeaconEvent();

  @override
  List<Object?> get props => [];
}

/// Dashboard opened: check status and start scanning if possible.
final class BeaconMonitoringStarted extends BeaconEvent {
  const BeaconMonitoringStarted();
}

/// User tapped "Grant permissions".
final class BeaconPermissionsRequested extends BeaconEvent {
  const BeaconPermissionsRequested();
}

// Internal events (private): fed by streams, not by the UI.
final class _ScanStatusChanged extends BeaconEvent {
  const _ScanStatusChanged(this.status);
  final ScanStatus status;

  @override
  List<Object?> get props => [status];
}

final class _BeaconsUpdated extends BeaconEvent {
  const _BeaconsUpdated(this.beacons);
  final List<BeaconEntity> beacons;

  @override
  List<Object?> get props => [beacons];
}