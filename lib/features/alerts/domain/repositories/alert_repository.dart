import '../entities/alert_entity.dart';

abstract class AlertRepository {
  /// Newest first.
  Future<List<AlertEntity>> getAlerts();
}