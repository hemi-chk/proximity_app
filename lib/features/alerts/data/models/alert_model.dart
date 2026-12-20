import 'package:proximity_app/features/alerts/domain/entities/alert_entity.dart';

class AlertModel extends AlertEntity {
  const AlertModel({
    required super.id,
    required super.type,
    required super.severity,
    required super.title,
    required super.message,
    required super.timestamp,
    super.beaconId,
    super.distance,
    super.threshold,
  });

  /// If Blicq's real dataset uses different keys, only this method changes.
  factory AlertModel.fromJson(Map<String, dynamic> json) {
    final type = _parseType(json['type'] as String);
    return AlertModel(
      id: json['id'] as String,
      type: type,
      severity: _parseSeverity(json['severity'] as String?),
      title: json['title'] as String? ?? _defaultTitle(type),
      message: json['message'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      beaconId: json['beaconId'] as String?,
      distance: (json['distance'] as num?)?.toDouble(),
      threshold: (json['threshold'] as num?)?.toDouble(),
    );
  }

  static AlertType _parseType(String value) => switch (value) {
        'proximity' => AlertType.proximity,
        'signal_lost' => AlertType.signalLost,
        'hardware_error' => AlertType.hardwareError,
        'permission_denied' => AlertType.permissionDenied,
        _ => throw FormatException('Unknown alert type: $value'),
      };

  static AlertSeverity _parseSeverity(String? value) => switch (value) {
        'success' => AlertSeverity.success,
        'warning' => AlertSeverity.warning,
        'critical' => AlertSeverity.critical,
        _ => AlertSeverity.info,
      };

  static String _defaultTitle(AlertType type) => switch (type) {
        AlertType.proximity => 'Proximity Alert',
        AlertType.signalLost => 'Signal Lost',
        AlertType.hardwareError => 'Hardware Error',
        AlertType.permissionDenied => 'Permission Denied',
      };
}