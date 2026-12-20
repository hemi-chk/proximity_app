import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:proximity_app/core/error/failures.dart';
import 'package:proximity_app/features/alerts/domain/entities/alert_entity.dart';
import 'package:proximity_app/features/alerts/domain/usecases/get_alerts.dart';

// Events
sealed class AlertEvent extends Equatable {
  const AlertEvent();

  @override
  List<Object?> get props => [];
}

final class AlertsRequested extends AlertEvent {
  const AlertsRequested();
}

// States (names match the brief: AlertLoading -> AlertLoaded / AlertError)
sealed class AlertState extends Equatable {
  const AlertState();

  @override
  List<Object?> get props => [];
}

final class AlertInitial extends AlertState {
  const AlertInitial();
}

final class AlertLoading extends AlertState {
  const AlertLoading();
}

final class AlertLoaded extends AlertState {
  const AlertLoaded(this.alerts);
  final List<AlertEntity> alerts;

  @override
  List<Object?> get props => [alerts];
}

final class AlertError extends AlertState {
  const AlertError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}

// Bloc
class AlertBloc extends Bloc<AlertEvent, AlertState> {
  AlertBloc(this._getAlerts) : super(const AlertInitial()) {
    on<AlertsRequested>(_onRequested);
  }

  final GetAlerts _getAlerts;

  Future<void> _onRequested(
    AlertsRequested event,
    Emitter<AlertState> emit,
  ) async {
    // Loading stays visible until data is fully in the state.
    emit(const AlertLoading());
    try {
      emit(AlertLoaded(await _getAlerts()));
    } on Failure catch (f) {
      emit(AlertError(f.message));
    }
  }
}