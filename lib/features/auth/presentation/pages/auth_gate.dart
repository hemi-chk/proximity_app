import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:proximity_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:proximity_app/features/auth/presentation/pages/login_page.dart';
import 'package:proximity_app/features/beacon/presentation/pages/dashboard_page.dart';

/// Decides which screen to show based purely on auth state.
/// No Navigator.push for login/logout: the state change swaps the screen.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) => switch (state) {
        AuthInitial() =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
        Authenticated() => const DashboardPage(),
        AuthLoading() || Unauthenticated() => const LoginPage(),
      },
    );
  }
}
