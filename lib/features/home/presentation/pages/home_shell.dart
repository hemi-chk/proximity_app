import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:proximity_app/core/di/injection.dart';
import 'package:proximity_app/features/alerts/presentation/pages/alerts_page.dart';
import 'package:proximity_app/features/beacon/presentation/bloc/beacon_bloc.dart';
import 'package:proximity_app/features/beacon/presentation/pages/dashboard_page.dart';
import 'package:proximity_app/features/home/presentation/pages/profile_page.dart';

/// Signed-in shell with the Scan / Alerts / Profile bottom navigation.
/// BeaconBloc lives here so all three tabs share the same live scan,
/// and signing out (which removes this widget) stops scanning.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<BeaconBloc>()..add(const BeaconMonitoringStarted()),
      child: Scaffold(
        body: IndexedStack(
          index: _index,
          children: const [DashboardPage(), AlertsPage(), ProfilePage()],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.radar), label: 'Scan'),
            NavigationDestination(
              icon: Icon(Icons.notifications_outlined),
              selectedIcon: Icon(Icons.notifications),
              label: 'Alerts',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}