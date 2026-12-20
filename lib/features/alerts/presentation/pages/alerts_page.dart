import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:proximity_app/core/di/injection.dart';
import 'package:proximity_app/core/theme/app_theme.dart';
import 'package:proximity_app/core/widgets/cards.dart';
import 'package:proximity_app/features/alerts/domain/entities/alert_entity.dart';
import 'package:proximity_app/features/alerts/presentation/bloc/alert_bloc.dart';
import 'package:proximity_app/features/beacon/presentation/bloc/beacon_bloc.dart';

class AlertsPage extends StatelessWidget {
  const AlertsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AlertBloc>()..add(const AlertsRequested()),
      child: const _AlertsView(),
    );
  }
}

class _AlertsView extends StatelessWidget {
  const _AlertsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: const Row(
          children: [
            Icon(Icons.sensors, color: AppColors.primary),
            SizedBox(width: 8),
            Text(
              'Alerts',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
                fontSize: 24,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: () =>
                context.read<AlertBloc>().add(const AlertsRequested()),
          ),
        ],
      ),
      body: BlocBuilder<AlertBloc, AlertState>(
        builder: (context, state) => switch (state) {
          AlertInitial() || AlertLoading() => const _Loading(),
          AlertError(:final message) => _Error(message: message),
          AlertLoaded(:final alerts) => RefreshIndicator(
              onRefresh: () async =>
                  context.read<AlertBloc>().add(const AlertsRequested()),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          label: 'Total alerts',
                          value: '${alerts.length}',
                          accent: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(child: _NearbyCount()),
                    ],
                  ),
                  const SizedBox(height: 20),
                  if (alerts.isEmpty)
                    const Center(child: Text('No alerts yet.'))
                  else
                    ...alerts.map(
                      (a) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _AlertCard(alert: a),
                      ),
                    ),
                ],
              ),
            ),
        },
      ),
    );
  }
}

class _NearbyCount extends StatelessWidget {
  const _NearbyCount();

  @override
  Widget build(BuildContext context) {
    final count = context.select((BeaconBloc b) => b.state.beacons.length);
    return StatCard(
      label: 'Nearby beacons',
      value: count.toString().padLeft(2, '0'),
      accent: AppColors.warning,
    );
  }
}

Color _severityColor(AlertSeverity s) => switch (s) {
      AlertSeverity.info => AppColors.primary,
      AlertSeverity.success => AppColors.success,
      AlertSeverity.warning => AppColors.warning,
      AlertSeverity.critical => AppColors.danger,
    };

class _AlertCard extends StatelessWidget {
  const _AlertCard({required this.alert});
  final AlertEntity alert;

  @override
  Widget build(BuildContext context) {
    final color = _severityColor(alert.severity);
    final (icon, typeLabel) = switch (alert.type) {
      AlertType.proximity => (Icons.my_location, 'PROXIMITY'),
      AlertType.signalLost => (Icons.signal_cellular_off, 'SIGNAL_LOST'),
      AlertType.hardwareError => (Icons.bluetooth_disabled, 'HARDWARE_ERROR'),
      AlertType.permissionDenied => (Icons.location_disabled, 'PERMISSION_DENIED'),
    };

    final t = alert.timestamp.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    final time = '${two(t.hour)}:${two(t.minute)}';

    return AccentCard(
      accent: color,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(typeLabel, style: AppText.label),
                    const SizedBox(height: 2),
                    Text(alert.title, style: AppText.title),
                  ],
                ),
              ),
              Text(time, style: AppText.label),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            alert.message,
            style: AppText.body.copyWith(color: AppColors.textPrimary),
          ),
          if (alert.distance != null || alert.threshold != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.muted,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          alert.distance == null ? 'LAST SEEN' : 'CURRENT DISTANCE',
                          style: AppText.label,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          alert.distance == null
                              ? '-'
                              : '${alert.distance!.toStringAsFixed(1)}m',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                            color: color,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (alert.threshold != null)
                    Text(
                      'Threshold: ${alert.threshold!.toStringAsFixed(1)}m',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
            ),
          ],
          if (alert.beaconId != null) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.muted,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'UUID: ${alert.beaconId}',
                style: AppText.mono,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Fetching alerts...', style: AppText.body),
        ],
      ),
    );
  }
}

class _Error extends StatelessWidget {
  const _Error({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 56, color: AppColors.textSecondary),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center, style: AppText.body),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () =>
                  context.read<AlertBloc>().add(const AlertsRequested()),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}