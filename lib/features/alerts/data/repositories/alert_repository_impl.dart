import 'package:proximity_app/core/error/failures.dart';
import 'package:proximity_app/features/alerts/data/datasources/alert_local_data_source.dart';
import 'package:proximity_app/features/alerts/domain/entities/alert_entity.dart';
import 'package:proximity_app/features/alerts/domain/repositories/alert_repository.dart';

class AlertRepositoryImpl implements AlertRepository {
  const AlertRepositoryImpl(this._local);
  final AlertLocalDataSource _local;

  @override
  Future<List<AlertEntity>> getAlerts() async {
    try {
      final alerts = await _local.getAlerts();
      return alerts..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    } on FormatException catch (e) {
      throw AlertFailure('Alert data is malformed: ${e.message}');
    } catch (_) {
      throw const AlertFailure('Could not load alerts. Please try again.');
    }
  }
}