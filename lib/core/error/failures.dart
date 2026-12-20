/// Errors the app understands, independent of Firebase/Google/plugins.
abstract class Failure implements Exception {
  const Failure(this.message);
  final String message;

  @override
  String toString() => message;
}

class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

class AlertFailure extends Failure {
  const AlertFailure(super.message);
}