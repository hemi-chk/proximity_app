import 'dart:convert';

import 'package:flutter/services.dart';

import 'package:proximity_app/features/alerts/data/models/alert_model.dart';

abstract class AlertLocalDataSource {
  Future<List<AlertModel>> getAlerts();
}

class AlertLocalDataSourceImpl implements AlertLocalDataSource {
  AlertLocalDataSourceImpl(
    this._bundle, {
    this.latency = const Duration(seconds: 2),
  });

  final AssetBundle _bundle;

  /// Synthetic delay simulating network / hardware discovery lag (per the brief).
  final Duration latency;

  static const _path = 'assets/data/alerts.json';

  @override
  Future<List<AlertModel>> getAlerts() async {
    await Future<void>.delayed(latency);
    final raw = await _bundle.loadString(_path);
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => AlertModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}