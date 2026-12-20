import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:proximity_app/core/constants/beacon_config.dart';
import 'package:proximity_app/core/theme/app_theme.dart';
import 'package:proximity_app/core/widgets/cards.dart';
import 'package:proximity_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:proximity_app/features/beacon/domain/entities/scan_status.dart';
import 'package:proximity_app/features/beacon/presentation/bloc/beacon_bloc.dart';
import 'package:proximity_app/features/home/presentation/widgets/proximity_app_bar.dart';
import 'package:proximity_app/features/home/presentation/widgets/user_avatar.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final user = authState is Authenticated ? authState.user : null;
    final beaconState = context.watch<BeaconBloc>().state;

    final strongest = beaconState.beacons.fold<double?>(
      null,
      (m, b) => m == null || b.rssi > m ? b.rssi : m,
    );
    // Rough signal quality: -100 dBm = 0 %, -30 dBm = 100 %.
    final health = strongest == null
        ? null
        : (((strongest + 100) / 70) * 100).clamp(0, 100).round();

    final backgroundOn = beaconState.status == ScanStatus.ready;

    return Scaffold(
      appBar: const ProximityAppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          const SizedBox(height: 8),
          Center(child: UserAvatar(user: user, radius: 44)),
          const SizedBox(height: 16),
          Text(
            user?.displayName ?? 'Signed in',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          ),
          if (user?.email != null) ...[
            const SizedBox(height: 4),
            Text(user!.email!, textAlign: TextAlign.center, style: AppText.body),
          ],
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  label: 'Active nodes',
                  value: '${beaconState.beacons.length}',
                  valueColor: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  label: 'Signal health',
                  value: health == null ? '--' : '$health%',
                  valueColor: const Color(0xFF8A6A00),
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          const Text('CONFIGURATION', style: AppText.label),
          const SizedBox(height: 12),
          AccentCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _ConfigTile(
                  icon: Icons.notifications_active_outlined,
                  title: 'Notification Preferences',
                  subtitle: 'Manage proximity alerts and system logs',
                  sheetTitle: 'Notifications',
                  sheetBody:
                      'You get a notification when a known beacon is first detected, '
                      'and another when it comes within '
                      '${BeaconConfig.alertDistance.toStringAsFixed(0)} m. '
                      'Both use smoothed RSSI, so a single noisy reading cannot '
                      'trigger duplicates.',
                ),
                const Divider(height: 1),
                const _ConfigTile(
                  icon: Icons.settings_input_antenna,
                  title: 'iBeacon Protocol Specs',
                  subtitle: 'UUID, Major, and Minor broadcast settings',
                  sheetTitle: 'Known beacon',
                  sheetBody: 'UUID: ${BeaconConfig.knownUuid}\n'
                      'Major / Minor: any\n\n'
                      'Packet: 0x4C00 (Apple) · 0x0215 (iBeacon) · '
                      '16-byte UUID · 2-byte Major · 2-byte Minor · '
                      '1-byte TX power (RSSI at 1 m).\n\n'
                      'Beacons are identified by UUID + Major + Minor, '
                      'never by MAC address (Android randomises it).',
                ),
                const Divider(height: 1),
                const _ConfigTile(
                  icon: Icons.insights_outlined,
                  title: 'Distance Algorithm Explanation',
                  subtitle: 'RSSI path loss model and smoothing',
                  sheetTitle: 'Distance estimation',
                  sheetBody: 'ratio = RSSI / TX power\n'
                      'ratio < 1  →  distance = ratio^10\n'
                      'otherwise  →  distance = 0.89976 × ratio^7.7095 + 0.111\n\n'
                      'RSSI is first smoothed with a moving average over the '
                      'last 5 readings per beacon, so the distance does not '
                      'jump around with signal noise.',
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: backgroundOn ? AppColors.warning : AppColors.muted,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 18,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.radar, color: AppColors.textPrimary, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        backgroundOn
                            ? 'BACKGROUND SCAN AVAILABLE'
                            : 'BACKGROUND SCAN OFF',
                        style: AppText.label
                            .copyWith(color: AppColors.textPrimary),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        backgroundOn
                            ? '"Always" location permission granted'
                            : 'Allow location "All the time" to enable',
                        style: const TextStyle(fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.dangerSoft,
              foregroundColor: AppColors.danger,
            ),
            onPressed: () =>
                context.read<AuthBloc>().add(const SignOutRequested()),
            icon: const Icon(Icons.logout),
            label: const Text('Sign Out'),
          ),
          const SizedBox(height: 16),
          const Text(
            'VERSION 1.0.0',
            textAlign: TextAlign.center,
            style: AppText.label,
          ),
        ],
      ),
    );
  }
}

class _ConfigTile extends StatelessWidget {
  const _ConfigTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.sheetTitle,
    required this.sheetBody,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String sheetTitle;
  final String sheetBody;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.muted,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: AppColors.textPrimary, size: 20),
      ),
      title: Text(title, style: AppText.title.copyWith(fontSize: 14)),
      subtitle: Text(subtitle, style: AppText.body.copyWith(fontSize: 12)),
      trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
      onTap: () => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (_) => Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(sheetTitle, style: AppText.title.copyWith(fontSize: 18)),
              const SizedBox(height: 12),
              Text(sheetBody, style: AppText.body.copyWith(fontSize: 14)),
            ],
          ),
        ),
      ),
    );
  }
}