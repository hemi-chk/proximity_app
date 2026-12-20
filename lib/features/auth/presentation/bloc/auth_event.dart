part of 'auth_bloc.dart';

/// Things that can HAPPEN (user taps, app start).
sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

final class AuthStarted extends AuthEvent {
  const AuthStarted();
}

final class GoogleSignInRequested extends AuthEvent {
  const GoogleSignInRequested();
}

final class AppleSignInRequested extends AuthEvent {
  const AppleSignInRequested();
}

final class SignOutRequested extends AuthEvent {
  const SignOutRequested();
}
