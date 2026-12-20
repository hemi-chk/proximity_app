import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:proximity_app/core/constants/beacon_config.dart';
import 'package:proximity_app/features/beacon/domain/entities/beacon_entity.dart';
import 'package:proximity_app/features/beacon/domain/entities/scan_status.dart';
import 'package:proximity_app/features/beacon/domain/usecases/beacon_usecases.dart';

part 'beacon_event.dart';
part 'beacon_state.dart';

class BeaconBloc extends Bloc<BeaconEvent, BeaconState> {
  BeaconBloc(
    this._checkStatus,
    this._watchStatus,
    this._requestPermissions,
    this._watchBeacons,
    this._stopScanning,
  ) : super(const BeaconState()) {
    on<BeaconMonitoringStarted>(_onStarted);
    on<BeaconPermissionsRequested>(_onPermissionsRequested);
    on<_ScanStatusChanged>(_onStatusChanged);
    on<_BeaconsUpdated>(
      (event, emit) => emit(state.copyWith(beacons: event.beacons)),
    );
  }

  final CheckScanStatus _checkStatus;
  final WatchScanStatus _watchStatus;
  final RequestScanPermissions _requestPermissions;
  final WatchNearbyBeacons _watchBeacons;
  final StopScanning _stopScanning;

  StreamSubscription<ScanStatus>? _statusSub;
  StreamSubscription<List<BeaconEntity>>? _beaconSub;

  Future<void> _onStarted(
    BeaconMonitoringStarted event,
    Emitter<BeaconState> emit,
  ) async {
    final status = await _checkStatus();

    // Keep watching: Bluetooth/Location can be switched off mid-scan.
    await _statusSub?.cancel();
    _statusSub = _watchStatus().listen((s) => add(_ScanStatusChanged(s)));

    add(_ScanStatusChanged(status));
  }

  Future<void> _onPermissionsRequested(
    BeaconPermissionsRequested event,
    Emitter<BeaconState> emit,
  ) async {
    add(_ScanStatusChanged(await _requestPermissions()));
  }

  /// Single place that decides: scan or stop.
  Future<void> _onStatusChanged(
    _ScanStatusChanged event,
    Emitter<BeaconState> emit,
  ) async {
    if (event.status.canScan) {
      _startScanning();
      emit(state.copyWith(status: event.status, isScanning: true));
    } else {
      await _stop();
      emit(BeaconState(status: event.status));
    }
  }

  void _startScanning() {
    if (_beaconSub != null) return; // already scanning
    _beaconSub = _watchBeacons().listen(
      (beacons) => add(_BeaconsUpdated(beacons)),
      onError: (Object _) async {
        // e.g. Bluetooth died mid-scan: re-check and let status decide.
        _beaconSub = null;
        add(_ScanStatusChanged(await _checkStatus()));
      },
      cancelOnError: true,
    );
  }

  Future<void> _stop() async {
    await _beaconSub?.cancel();
    _beaconSub = null;
    await _stopScanning();
  }

  @override
  Future<void> close() async {
    await _statusSub?.cancel();
    await _stop();
    return super.close();
  }
}