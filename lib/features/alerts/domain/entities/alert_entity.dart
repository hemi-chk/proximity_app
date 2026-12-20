import 'package:equatable/equatable.dart';

enum AlertType { proximity, signalLost, hardwareError, permissionDenied }

enum AlertSeverity { info, success, warning, critical }

class AlertEntity extends Equatable {
  const AlertEntity({
    required this.id,
    required this.type,
    required this.severity,
    required this.title,
    required this.message,
    required this.timestamp,
    this.beaconId,
    this.distance,
    this.threshold,
  });

  final String id;
  final AlertType type;
  final AlertSeverity severity;
  final String title;
  final String message;
  final DateTime timestamp;

  /// Null for device-level alerts (e.g. Bluetooth turned off).
  final String? beaconId;

  /// Metres. Null when unknown (e.g. signal lost).
  final double? distance;
  final double? threshold;

  @override
  List<Object?> get props =>
      [id, type, severity, title, message, timestamp, beaconId, distance, threshold];
}