import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:proximity_app/core/constants/beacon_config.dart';
import 'package:proximity_app/core/di/injection.dart';
import 'package:proximity_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:proximity_app/features/beacon/domain/entities/beacon_entity.dart';
import 'package:proximity_app/features/beacon/domain/entities/scan_status.dart';
import 'package:proximity_app/features/beacon/presentation/bloc/beacon_bloc.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Bloc lives as long as the dashboard: sign out closes it and stops scanning.
    return BlocProvider(
      create: (_) => sl<BeaconBloc>()..add(const BeaconMonitoringStarted()),
      child: const _DashboardView(),
    );
  }
}

class _DashboardView extends StatelessWidget {
  const _DashboardView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nearby Beacons'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sign out',
            onPressed: () =>
                context.read<AuthBloc>().add(const SignOutRequested()),
          ),
        ],
      ),
      body: BlocBuilder<BeaconBloc, BeaconState>(
        builder: (context, state) {
          final status = state.status;
          if (status == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!status.canScan) return _StatusPanel(status: status);

          final nearest = state.nearestInRange;
          return Column(
            children: [
              if (status == ScanStatus.backgroundPermissionDenied)
                const _Banner(
                  icon: Icons.info_outline,
                  text: 'Background scanning is off. Allow location '
                      '"All the time" in Settings to get alerts when the app is closed.',
                ),
              if (nearest != null) _ProximityBanner(beacon: nearest),
              Expanded(
                child: state.beacons.isEmpty
                    ? const _ScanningEmpty()
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: state.beacons.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (_, i) =>
                            _BeaconTile(beacon: state.beacons[i]),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _BeaconTile extends StatelessWidget {
  const _BeaconTile({required this.beacon});
  final BeaconEntity beacon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final inRange = beacon.isWithin(BeaconConfig.alertDistance);
    final distance =
        beacon.distance < 0 ? '--' : '${beacon.distance.toStringAsFixed(1)} m';

    return Card(
      color: inRange ? scheme.primaryContainer : null,
      child: ListTile(
        leading: Icon(
          Icons.sensors,
          color: inRange ? scheme.primary : scheme.onSurfaceVariant,
        ),
        title: Text('Major ${beacon.major}  ·  Minor ${beacon.minor}'),
        subtitle: Text(
          beacon.uuid,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(distance, style: Theme.of(context).textTheme.titleMedium),
            Text('${beacon.rssi.round()} dBm',
                style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _ProximityBanner extends StatelessWidget {
  const _ProximityBanner({required this.beacon});
  final BeaconEntity beacon;

  @override
  Widget build(BuildContext context) {
    return _Banner(
      icon: Icons.near_me,
      text: 'You are within ${BeaconConfig.alertDistance.toStringAsFixed(0)} m '
          'of beacon ${beacon.major}/${beacon.minor} '
          '(about ${beacon.distance.toStringAsFixed(1)} m away).',
      highlight: true,
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.icon, required this.text, this.highlight = false});
  final IconData icon;
  final String text;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: highlight ? scheme.tertiaryContainer : scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

class _ScanningEmpty extends StatelessWidget {
  const _ScanningEmpty();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Scanning for beacons...'),
        ],
      ),
    );
  }
}

/// Fallback UI for every state where scanning can't run.
class _StatusPanel extends StatelessWidget {
  const _StatusPanel({required this.status});
  final ScanStatus status;

  @override
  Widget build(BuildContext context) {
    final (icon, title, message, canRequest) = switch (status) {
      ScanStatus.permissionDenied => (
          Icons.lock_outline,
          'Permissions needed',
          'Bluetooth and Location access are needed to find nearby beacons.',
          true,
        ),
      ScanStatus.permissionPermanentlyDenied => (
          Icons.block,
          'Permissions blocked',
          'Enable Nearby devices and Location for this app in '
              'Settings > Apps > proximity_app > Permissions.',
          false,
        ),
      ScanStatus.bluetoothOff => (
          Icons.bluetooth_disabled,
          'Bluetooth is off',
          'Turn on Bluetooth to scan for beacons. Scanning resumes automatically.',
          false,
        ),
      ScanStatus.locationServicesOff => (
          Icons.location_off,
          'Location is off',
          'Android needs Location turned on for Bluetooth scanning. '
              'Scanning resumes automatically.',
          false,
        ),
      ScanStatus.unsupported => (
          Icons.error_outline,
          'Not supported',
          'This device does not support Bluetooth Low Energy scanning.',
          false,
        ),
      ScanStatus.ready || ScanStatus.backgroundPermissionDenied => (
          Icons.check,
          'Ready',
          '',
          false,
        ),
    };

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64),
            const SizedBox(height: 16),
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            if (canRequest) ...[
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => context
                    .read<BeaconBloc>()
                    .add(const BeaconPermissionsRequested()),
                child: const Text('Grant permissions'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}