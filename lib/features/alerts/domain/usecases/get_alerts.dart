import '../entities/alert_entity.dart';
import '../repositories/alert_repository.dart';

class GetAlerts {
  const GetAlerts(this._repository);
  final AlertRepository _repository;

  Future<List<AlertEntity>> call() => _repository.getAlerts();
}