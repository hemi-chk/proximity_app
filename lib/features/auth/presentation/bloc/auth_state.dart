part of 'auth_bloc.dart';

/// What the UI can BE in.
sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

/// App just started, we don't know yet.
final class AuthInitial extends AuthState {
  const AuthInitial();
}

/// A sign-in is in progress.
final class AuthLoading extends AuthState {
  const AuthLoading();
}

final class Authenticated extends AuthState {
  const Authenticated(this.user);
  final UserEntity user;

  @override
  List<Object?> get props => [user];
}

final class Unauthenticated extends AuthState {
  const Unauthenticated({this.message});

  /// Optional error to show (e.g. "Sign-in cancelled.").
  final String? message;

  @override
  List<Object?> get props => [message];
}
