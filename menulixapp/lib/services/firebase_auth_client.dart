import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../localizations/app_strings.dart';
import '../models/auth_user_model.dart';

/// Structured error raised by [FirebaseAuthClient] operations.
class AuthFailure implements Exception {
  const AuthFailure({
    required this.message,
    this.code,
    this.isCancelled = false,
    this.isNetworkError = false,
  });

  final String message;
  final String? code;
  final bool isCancelled;
  final bool isNetworkError;

  @override
  String toString() => 'AuthFailure(code: $code, message: $message)';
}

/// Testable abstraction over Firebase Authentication & Google Sign-In.
abstract class FirebaseAuthClient {
  AuthUserModel? get currentUser;
  Stream<AuthUserModel?> get authStateChanges;

  Future<AuthUserModel> registerWithEmail({
    required String fullName,
    required String email,
    required String password,
  });

  Future<AuthUserModel> signInWithEmail({
    required String email,
    required String password,
  });

  Future<AuthUserModel> signInWithGoogle();

  Future<void> sendEmailVerification();

  Future<void> sendPasswordResetEmail(String email);

  Future<AuthUserModel?> reloadCurrentUser();

  Future<String?> getIdToken({bool forceRefresh = false});

  Future<void> signOut();
}

/// Production implementation backed by `firebase_auth` and `google_sign_in` v7.
class DefaultFirebaseAuthClient implements FirebaseAuthClient {
  DefaultFirebaseAuthClient({
    FirebaseAuth? firebaseAuth,
    GoogleSignIn? googleSignIn,
  })  : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn.instance;

  final FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;
  bool _googleInitialized = false;

  AuthUserModel? _mapUser(User? user) {
    if (user == null) return null;
    return AuthUserModel(
      uid: user.uid,
      email: user.email ?? '',
      emailVerified: user.emailVerified,
      displayName: user.displayName,
    );
  }

  @override
  AuthUserModel? get currentUser => _mapUser(_firebaseAuth.currentUser);

  @override
  Stream<AuthUserModel?> get authStateChanges =>
      _firebaseAuth.authStateChanges().map(_mapUser);

  @override
  Future<AuthUserModel> registerWithEmail({
    required String fullName,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthFailure(message: AppStrings.serverError);
      }

      await user.updateDisplayName(fullName.trim());
      await user.sendEmailVerification();
      await user.reload();

      return _mapUser(_firebaseAuth.currentUser ?? user)!;
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseError(e);
    }
  }

  @override
  Future<AuthUserModel> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthFailure(message: AppStrings.invalidCredentialsError);
      }
      await user.reload();
      return _mapUser(_firebaseAuth.currentUser ?? user)!;
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseError(e);
    }
  }

  @override
  Future<AuthUserModel> signInWithGoogle() async {
    try {
      if (!_googleInitialized) {
        await _googleSignIn.initialize();
        _googleInitialized = true;
      }

      final account = await _googleSignIn.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw const AuthFailure(message: AppStrings.googleSignInFailedError);
      }

      final credential = GoogleAuthProvider.credential(idToken: idToken);
      final userCredential =
          await _firebaseAuth.signInWithCredential(credential);
      final user = userCredential.user;
      if (user == null) {
        throw const AuthFailure(message: AppStrings.googleSignInFailedError);
      }
      return _mapUser(user)!;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw const AuthFailure(
          message: AppStrings.googleSignInCancelledError,
          code: 'cancelled',
          isCancelled: true,
        );
      }
      throw AuthFailure(
        message: AppStrings.googleSignInFailedError,
        code: e.code.name,
      );
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseError(e);
    }
  }

  @override
  Future<void> sendEmailVerification() async {
    final user = _firebaseAuth.currentUser;
    if (user == null) {
      throw const AuthFailure(message: AppStrings.sessionExpiredMessage);
    }
    try {
      await user.sendEmailVerification();
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseError(e);
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseError(e);
    }
  }

  @override
  Future<AuthUserModel?> reloadCurrentUser() async {
    final user = _firebaseAuth.currentUser;
    if (user == null) return null;
    try {
      await user.reload();
      return _mapUser(_firebaseAuth.currentUser);
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseError(e);
    }
  }

  @override
  Future<String?> getIdToken({bool forceRefresh = false}) async {
    final user = _firebaseAuth.currentUser;
    if (user == null) return null;
    try {
      return await user.getIdToken(forceRefresh);
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseError(e);
    }
  }

  @override
  Future<void> signOut() async {
    try {
      if (_googleInitialized) {
        await _googleSignIn.signOut();
      }
    } catch (_) {
      // Proceed with Firebase sign-out even if Google sign-out fails.
    }
    await _firebaseAuth.signOut();
  }

  AuthFailure _mapFirebaseError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
      case 'invalid-email':
        return AuthFailure(
          message: AppStrings.invalidCredentialsError,
          code: e.code,
        );
      case 'email-already-in-use':
        return AuthFailure(
          message: AppStrings.emailAlreadyInUseError,
          code: e.code,
        );
      case 'weak-password':
        return AuthFailure(
          message: AppStrings.weakPasswordError,
          code: e.code,
        );
      case 'user-disabled':
        return AuthFailure(
          message: AppStrings.userDisabledError,
          code: e.code,
        );
      case 'too-many-requests':
        return AuthFailure(
          message: AppStrings.tooManyRequestsError,
          code: e.code,
        );
      case 'network-request-failed':
        return AuthFailure(
          message: AppStrings.networkUnavailableError,
          code: e.code,
          isNetworkError: true,
        );
      default:
        return AuthFailure(
          message: AppStrings.serverError,
          code: e.code,
        );
    }
  }
}
