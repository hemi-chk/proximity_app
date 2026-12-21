import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'package:proximity_app/core/constants/auth_config.dart';
import 'package:proximity_app/core/error/failures.dart';
import 'package:proximity_app/features/auth/data/models/user_model.dart';

abstract class AuthRemoteDataSource {
  Stream<UserModel?> get authStateChanges;
  Future<UserModel> signInWithGoogle();
  Future<UserModel> signInWithApple();
  Future<void> signOut();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl(this._firebaseAuth, this._googleSignIn);

  final FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;
  bool _googleInitialized = false;

  // google_sign_in v7 must be initialized once before use.
  Future<void> _ensureGoogleInitialized() async {
    if (_googleInitialized) return;
    await _googleSignIn.initialize(
      serverClientId: AuthConfig.googleServerClientId,
    );
    _googleInitialized = true;
  }

  @override
  Stream<UserModel?> get authStateChanges =>
      _firebaseAuth.authStateChanges().map(
            (user) => user == null ? null : UserModel.fromFirebaseUser(user),
          );

  @override
  Future<UserModel> signInWithGoogle() async {
    try {
      await _ensureGoogleInitialized();

      // 1. Google shows the account picker and returns the chosen account.
      final account = await _googleSignIn.authenticate();

      // 2. The ID token proves to Firebase who the user is.
      final idToken = account.authentication.idToken;
      if (idToken == null) {
        throw const AuthFailure('Google did not return an ID token.');
      }

      // 3. Exchange it for a Firebase session.
      final credential = GoogleAuthProvider.credential(idToken: idToken);
      final result = await _firebaseAuth.signInWithCredential(credential);
      return UserModel.fromFirebaseUser(result.user!);
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw const AuthFailure('Sign-in cancelled.');
      }
      throw AuthFailure(e.description ?? 'Google sign-in failed.');
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(e.message ?? 'Authentication failed.');
    }
  }

  @override
  Future<UserModel> signInWithApple() async {
    try {
      final provider = AppleAuthProvider()
        ..addScope('email')
        ..addScope('name');
      final result = await _firebaseAuth.signInWithProvider(provider);
      return UserModel.fromFirebaseUser(result.user!);
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(e.message ?? 'Apple sign-in failed.');
    }
  }

  @override
  Future<void> signOut() async {
    await Future.wait([
      _firebaseAuth.signOut(),
      _googleSignIn.signOut(),
    ]);
  }
}
