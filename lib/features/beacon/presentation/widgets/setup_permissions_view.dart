import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:proximity_app/core/theme/app_theme.dart';
import 'package:proximity_app/features/beacon/domain/entities/scan_status.dart';
import 'package:proximity_app/features/beacon/presentation/bloc/beacon_bloc.dart';

/// Figma "Setup Permissions" screen. Also used as the fallback UI whenever
/// scanning can't run (Bluetooth off, Location off, permissions blocked).
class SetupPermissionsView extends StatelessWidget {
  const SetupPermissionsView({super.key, required this.status});

  final ScanStatus status;

  @override
  Widget build(BuildContext context) {
    final canRequest = status == ScanStatus.permissionDenied;
    final noPermission = status == ScanStatus.permissionDenied ||
        status == ScanStatus.permissionPermanentlyDenied;
    final bluetoothOn = !noPermission && status != ScanStatus.bluetoothOff;
    final locationOn = !noPermission && status != ScanStatus.locationServicesOff;

    final (title, message) = switch (status) {
      ScanStatus.permissionDenied => (
          'Precision is key',
          'To accurately detect proximity, we need access to Bluetooth and '
              'Location. Nothing leaves your device.',
        ),
      ScanStatus.permissionPermanentlyDenied => (
          'Permissions blocked',
          'Enable Nearby devices and Location for this app in '
              'Settings > Apps > proximity_app > Permissions.',
        ),
      ScanStatus.bluetoothOff => (
          'Bluetooth is off',
          'Turn on Bluetooth to resume scanning. It restarts automatically.',
        ),
      ScanStatus.locationServicesOff => (
          'Location is off',
          'Android needs Location turned on for Bluetooth scanning. '
              'It restarts automatically.',
        ),
      ScanStatus.unsupported => (
          'Not supported',
          'This device does not support Bluetooth Low Energy scanning.',
        ),
      ScanStatus.ready || ScanStatus.backgroundPermissionDenied => ('Ready', ''),
    };

    void request() =>
        context.read<BeaconBloc>().add(const BeaconPermissionsRequested());

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 16),
        Center(
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Icon(Icons.radar, size: 56, color: AppColors.primary),
          ),
        ),
        const SizedBox(height: 32),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Text(message, textAlign: TextAlign.center, style: AppText.body),
        const SizedBox(height: 28),
        _ToggleRow(
          title: 'Enable Location Services (Always)',
          subtitle: 'Required for background awareness',
          value: locationOn,
          onChanged: canRequest ? (_) => request() : null,
        ),
        const SizedBox(height: 12),
        _ToggleRow(
          title: 'Enable Bluetooth Scan',
          subtitle: 'Detects nearby trusted devices',
          value: bluetoothOn,
          onChanged: canRequest ? (_) => request() : null,
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: canRequest ? request : null,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(canRequest ? 'Grant Permissions' : 'Waiting for device settings'),
              if (canRequest) ...[
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward, size: 18),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock_outline, size: 14, color: AppColors.textSecondary),
            SizedBox(width: 6),
            Text('DATA STAYS ON THIS DEVICE', style: AppText.label),
          ],
        ),
      ],
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.title.copyWith(fontSize: 13)),
                const SizedBox(height: 2),
                Text(subtitle, style: AppText.body.copyWith(fontSize: 11)),
              ],
            ),
          ),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}