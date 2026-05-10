import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;

enum AuthExceptionCode {
  invalidEmail,
  wrongPassword,
  userNotFound,
  emailAlreadyInUse,
  weakPassword,
  userDisabled,
  operationNotAllowed,
  networkRequestFailed,
  tooManyRequests,
  userCancelled,
  unknown,
}

class AuthException implements Exception {
  AuthException({required this.code, required this.message});

  final AuthExceptionCode code;
  final String message;

  factory AuthException.fromFirebase(
    firebase_auth.FirebaseAuthException error,
  ) {
    switch (error.code) {
      case 'invalid-email':
        return AuthException(
          code: AuthExceptionCode.invalidEmail,
          message: 'The email address is invalid.',
        );
      case 'wrong-password':
      case 'invalid-credential':
        return AuthException(
          code: AuthExceptionCode.wrongPassword,
          message: 'Incorrect email or password.',
        );
      case 'user-not-found':
        return AuthException(
          code: AuthExceptionCode.userNotFound,
          message: 'No account found for this email.',
        );
      case 'email-already-in-use':
        return AuthException(
          code: AuthExceptionCode.emailAlreadyInUse,
          message: 'An account with this email already exists.',
        );
      case 'weak-password':
        return AuthException(
          code: AuthExceptionCode.weakPassword,
          message: 'Password is too weak.',
        );
      case 'user-disabled':
        return AuthException(
          code: AuthExceptionCode.userDisabled,
          message: 'This account has been disabled.',
        );
      case 'operation-not-allowed':
        return AuthException(
          code: AuthExceptionCode.operationNotAllowed,
          message: 'This sign-in method is not enabled.',
        );
      case 'network-request-failed':
        return AuthException(
          code: AuthExceptionCode.networkRequestFailed,
          message: 'Network error. Please check your connection.',
        );
      case 'too-many-requests':
        return AuthException(
          code: AuthExceptionCode.tooManyRequests,
          message: 'Too many attempts. Please try again later.',
        );
      default:
        return AuthException(
          code: AuthExceptionCode.unknown,
          message: error.message ?? 'Authentication failed.',
        );
    }
  }

  @override
  String toString() {
    return 'AuthException(code: $code, message: $message)';
  }
}
