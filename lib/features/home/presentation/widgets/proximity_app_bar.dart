import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:proximity_app/core/theme/app_theme.dart';
import 'package:proximity_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:proximity_app/features/beacon/presentation/bloc/beacon_bloc.dart';
import 'package:proximity_app/features/home/presentation/widgets/user_avatar.dart';

class ProximityAppBar extends StatelessWidget implements PreferredSizeWidget {
  const ProximityAppBar({super.key, this.showSignOut = false});

  final bool showSignOut;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final user = authState is Authenticated ? authState.user : null;
    final isScanning = context.select((BeaconBloc b) => b.state.isScanning);

    return AppBar(
      titleSpacing: 16,
      title: Row(
        children: [
          UserAvatar(user: user, radius: 16),
          const SizedBox(width: 12),
          const Text(
            'Proximity Aware',
            style: TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
              fontSize: 18,
            ),
          ),
        ],
      ),
      actions: [
        Tooltip(
          message: isScanning ? 'Scanning' : 'Not scanning',
          child: Icon(
            Icons.sensors,
            color: isScanning ? AppColors.primary : AppColors.textSecondary,
          ),
        ),
        if (showSignOut)
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sign out',
            onPressed: () =>
                context.read<AuthBloc>().add(const SignOutRequested()),
          ),
        const SizedBox(width: 12),
      ],
    );
  }
}