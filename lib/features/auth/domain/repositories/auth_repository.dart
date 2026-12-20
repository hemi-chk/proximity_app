import '../entities/user_entity.dart';

/// The contract: WHAT auth can do, not HOW.
abstract class AuthRepository {
  /// Emits the current user, or null when signed out. Drives the AuthGate.
  Stream<UserEntity?> get authStateChanges;

  Future<UserEntity> signInWithGoogle();
  Future<UserEntity> signInWithApple();
  Future<void> signOut();
}