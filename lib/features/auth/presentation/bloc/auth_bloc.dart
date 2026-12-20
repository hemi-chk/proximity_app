import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:proximity_app/core/error/failures.dart';
import 'package:proximity_app/features/auth/domain/entities/user_entity.dart';
import 'package:proximity_app/features/auth/domain/usecases/auth_usecases.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(
    this._watchAuthState,
    this._signInWithGoogle,
    this._signInWithApple,
    this._signOut,
  ) : super(const AuthInitial()) {
    on<AuthStarted>(_onStarted);
    on<GoogleSignInRequested>((_, emit) => _signIn(emit, _signInWithGoogle.call));
    on<AppleSignInRequested>((_, emit) => _signIn(emit, _signInWithApple.call));
    on<SignOutRequested>((_, __) => _signOut());
  }

  final WatchAuthState _watchAuthState;
  final SignInWithGoogle _signInWithGoogle;
  final SignInWithApple _signInWithApple;
  final SignOut _signOut;

  /// Listens to Firebase's auth stream for the whole app lifetime.
  /// Sign in or out anywhere, and the state updates here.
  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) {
    return emit.forEach<UserEntity?>(
      _watchAuthState(),
      onData: (user) =>
          user == null ? const Unauthenticated() : Authenticated(user),
    );
  }

  /// Shared by Google and Apple. On success we emit nothing here:
  /// the auth stream above emits Authenticated by itself.
  Future<void> _signIn(
    Emitter<AuthState> emit,
    Future<UserEntity> Function() action,
  ) async {
    emit(const AuthLoading());
    try {
      await action();
    } on Failure catch (failure) {
      emit(Unauthenticated(message: failure.message));
    }
  }
}
