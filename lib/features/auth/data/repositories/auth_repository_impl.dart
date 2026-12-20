import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._remote);
  final AuthRemoteDataSource _remote;

  @override
  Stream<UserEntity?> get authStateChanges => _remote.authStateChanges;

  @override
  Future<UserEntity> signInWithGoogle() => _remote.signInWithGoogle();

  @override
  Future<UserEntity> signInWithApple() => _remote.signInWithApple();

  @override
  Future<void> signOut() => _remote.signOut();
}