import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'auth_exception.dart';

class AuthService {
  AuthService({FirebaseAuth? auth, GoogleSignIn? googleSignIn})
    : _auth = auth ?? (Firebase.apps.isNotEmpty ? FirebaseAuth.instance : null),
      _googleSignIn = googleSignIn ?? GoogleSignIn();

  final FirebaseAuth? _auth;
  final GoogleSignIn _googleSignIn;

  User? get currentUser => _auth?.currentUser;

  Stream<User?> authStateChanges() =>
      _auth?.authStateChanges() ?? const Stream.empty();

  FirebaseAuth get _requiredAuth {
    final auth = _auth;
    if (auth != null) {
      return auth;
    }
    throw AuthException(
      code: AuthExceptionCode.unknown,
      message: 'Firebase is not initialized.',
    );
  }

  Future<UserCredential> signUpWithEmailPassword({
    required String email,
    required String password,
  }) async {
    try {
      return await _requiredAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (error) {
      throw AuthException.fromFirebase(error);
    }
  }

  Future<UserCredential> loginWithEmailPassword({
    required String email,
    required String password,
  }) async {
    try {
      return await _requiredAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (error) {
      throw AuthException.fromFirebase(error);
    }
  }

  Future<void> logout() async {
    try {
      final signOutFutures = <Future<void>>[_googleSignIn.signOut()];
      if (_auth != null) {
        signOutFutures.add(_requiredAuth.signOut());
      }
      await Future.wait(signOutFutures);
    } on FirebaseAuthException catch (error) {
      throw AuthException.fromFirebase(error);
    } catch (_) {
      throw AuthException(
        code: AuthExceptionCode.unknown,
        message: 'Unable to sign out right now.',
      );
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _requiredAuth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (error) {
      throw AuthException.fromFirebase(error);
    }
  }

  Future<void> sendEmailVerification() async {
    final user = _requiredAuth.currentUser;
    if (user == null) {
      throw AuthException(
        code: AuthExceptionCode.userNotFound,
        message: 'No authenticated user found.',
      );
    }

    try {
      await user.sendEmailVerification();
    } on FirebaseAuthException catch (error) {
      throw AuthException.fromFirebase(error);
    }
  }

  Future<void> verifyPhoneNumber({
    required String phoneNumber,
    required PhoneVerificationCompleted verificationCompleted,
    required PhoneVerificationFailed verificationFailed,
    required PhoneCodeSent codeSent,
    required PhoneCodeAutoRetrievalTimeout codeAutoRetrievalTimeout,
    Duration timeout = const Duration(seconds: 60),
  }) async {
    try {
      await _requiredAuth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: verificationCompleted,
        verificationFailed: verificationFailed,
        codeSent: codeSent,
        codeAutoRetrievalTimeout: codeAutoRetrievalTimeout,
        timeout: timeout,
      );
    } on FirebaseAuthException catch (error) {
      throw AuthException.fromFirebase(error);
    }
  }

  Future<UserCredential> signInWithPhoneCredential({
    required String verificationId,
    required String smsCode,
  }) async {
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode,
      );
      return _requiredAuth.signInWithCredential(credential);
    } on FirebaseAuthException catch (error) {
      throw AuthException.fromFirebase(error);
    }
  }

  Future<UserCredential> signInWithGoogle() async {
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        throw AuthException(
          code: AuthExceptionCode.userCancelled,
          message: 'Google sign-in was cancelled.',
        );
      }

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      return _requiredAuth.signInWithCredential(credential);
    } on AuthException {
      rethrow;
    } on FirebaseAuthException catch (error) {
      throw AuthException.fromFirebase(error);
    } catch (_) {
      throw AuthException(
        code: AuthExceptionCode.unknown,
        message: 'Google sign-in failed.',
      );
    }
  }
}
