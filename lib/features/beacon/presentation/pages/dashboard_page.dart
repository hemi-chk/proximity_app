import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:proximity_app/core/constants/beacon_config.dart';
import 'package:proximity_app/core/theme/app_theme.dart';
import 'package:proximity_app/core/widgets/cards.dart';
import 'package:proximity_app/features/beacon/domain/entities/beacon_entity.dart';
import 'package:proximity_app/features/beacon/domain/entities/scan_status.dart';
import 'package:proximity_app/features/beacon/presentation/bloc/beacon_bloc.dart';
import 'package:proximity_app/features/beacon/presentation/widgets/setup_permissions_view.dart';
import 'package:proximity_app/features/home/presentation/widgets/proximity_app_bar.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const ProximityAppBar(showSignOut: true),
      body: BlocBuilder<BeaconBloc, BeaconState>(
        builder: (context, state) {
          final status = state.status;
          if (status == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!status.canScan) return SetupPermissionsView(status: status);

          final nearest = state.nearestInRange;
          final strongest = state.beacons.fold<double?>(
            null,
            (m, b) => m == null || b.rssi > m ? b.rssi : m,
          );

          return RefreshIndicator(
            onRefresh: () async =>
                context.read<BeaconBloc>().add(const BeaconMonitoringStarted()),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                const _ScanHeader(),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        label: 'Active nodes',
                        value: '${state.beacons.length}',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatCard(
                        label: 'Strongest RSSI',
                        value: strongest == null ? '--' : '${strongest.round()}',
                        unit: 'dBm',
                        filled: true,
                      ),
                    ),
                  ],
                ),
                if (status == ScanStatus.backgroundPermissionDenied) ...[
                  const SizedBox(height: 16),
                  const InfoBanner(
                    icon: Icons.info_outline,
                    text: 'Background scanning is off. Allow location '
                        '"All the time" to get alerts when the app is closed.',
                  ),
                ],
                if (nearest != null) ...[
                  const SizedBox(height: 16),
                  InfoBanner(
                    icon: Icons.near_me,
                    color: AppColors.warning,
                    background: AppColors.warningSoft,
                    text: 'You are within '
                        '${BeaconConfig.alertDistance.toStringAsFixed(0)} m of '
                        'beacon ${nearest.major}-${nearest.minor} '
                        '(about ${nearest.distance.toStringAsFixed(1)} m away).',
                  ),
                ],
                const SizedBox(height: 28),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Detected Beacons',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => context
                          .read<BeaconBloc>()
                          .add(const BeaconMonitoringStarted()),
                      icon: const Icon(Icons.refresh, size: 16),
                      label: const Text('REFRESH'),
                    ),
                  ],
                ),
                const Text('Nearby localized identifiers', style: AppText.body),
                const SizedBox(height: 12),
                if (state.beacons.isEmpty)
                  const _ScanningEmpty()
                else
                  ...state.beacons.map(
                    (b) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _BeaconCard(beacon: b),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ScanHeader extends StatelessWidget {
  const _ScanHeader();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 8),
        Container(
          width: 76,
          height: 76,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.primary.withValues(alpha: 0.12),
          ),
          alignment: Alignment.center,
          child: Container(
            width: 50,
            height: 50,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary,
            ),
            child: const Icon(Icons.radar, color: Colors.white),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'STATUS: ACTIVE',
          style: AppText.label.copyWith(color: AppColors.primary),
        ),
        const SizedBox(height: 6),
        const Text(
          'Precision Scanning',
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        const Text(
          'Actively monitoring Bluetooth Low Energy signals in your '
          'immediate perimeter.',
          textAlign: TextAlign.center,
          style: AppText.body,
        ),
      ],
    );
  }
}

class _BeaconCard extends StatelessWidget {
  const _BeaconCard({required this.beacon});
  final BeaconEntity beacon;

  @override
  Widget build(BuildContext context) {
    final inRange = beacon.isWithin(BeaconConfig.alertDistance);
    final accent = inRange ? AppColors.warning : null;
    final distanceColor = inRange ? AppColors.warning : AppColors.textPrimary;

    return AccentCard(
      accent: accent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Beacon ${beacon.major}-${beacon.minor}',
                      style: AppText.title,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'UUID: ${beacon.uuid}',
                      style: AppText.mono,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (inRange)
                Container(
                  margin: const EdgeInsets.only(left: 8, right: 8),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.warningSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'WITHIN 5 M',
                    style: AppText.label.copyWith(color: const Color(0xFF8A6A00)),
                  ),
                ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text('DISTANCE', style: AppText.label),
                  const SizedBox(height: 2),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: beacon.distance < 0
                              ? '--'
                              : beacon.distance.toStringAsFixed(1),
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: distanceColor,
                          ),
                        ),
                        const TextSpan(
                          text: ' m',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _IdValue(label: 'MAJOR ID', value: '${beacon.major}'),
              const SizedBox(width: 24),
              _IdValue(label: 'MINOR ID', value: '${beacon.minor}'),
              const SizedBox(width: 24),
              _IdValue(label: 'RSSI', value: '${beacon.rssi.round()} dBm'),
              const Spacer(),
              Icon(
                inRange ? Icons.location_on : Icons.bluetooth,
                color: inRange ? AppColors.warning : AppColors.textSecondary,
                size: 20,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _IdValue extends StatelessWidget {
  const _IdValue({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.label),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class _ScanningEmpty extends StatelessWidget {
  const _ScanningEmpty();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Scanning for beacons...', style: AppText.body),
        ],
      ),
    );
  }
}