import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class WatchAuthState {
  const WatchAuthState(this._repository);
  final AuthRepository _repository;

  Stream<UserEntity?> call() => _repository.authStateChanges;
}

class SignInWithGoogle {
  const SignInWithGoogle(this._repository);
  final AuthRepository _repository;

  Future<UserEntity> call() => _repository.signInWithGoogle();
}

class SignInWithApple {
  const SignInWithApple(this._repository);
  final AuthRepository _repository;

  Future<UserEntity> call() => _repository.signInWithApple();
}

class SignOut {
  const SignOut(this._repository);
  final AuthRepository _repository;

  Future<void> call() => _repository.signOut();
}