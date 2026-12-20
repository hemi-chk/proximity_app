import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:proximity_app/features/auth/presentation/bloc/auth_bloc.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuthBloc>().state;
    final name = state is Authenticated
        ? (state.user.displayName ?? state.user.email ?? 'there')
        : 'there';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Beacons'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sign out',
            onPressed: () =>
                context.read<AuthBloc>().add(const SignOutRequested()),
          ),
        ],
      ),
      body: Center(
        child: Text(
          'Hi $name\nBeacon dashboard coming next.',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
